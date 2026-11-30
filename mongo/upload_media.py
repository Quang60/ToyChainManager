"""upload_media.py : upload ảnh JPEG trong mongo/media/ vào GridFS và ghi product_media.

- Tên file: SP001.jpg, SP002.jpg ... (SPxxx_2.jpg nếu một sản phẩm có nhiều ảnh).
- Ảnh là TỆP thật lưu trong MongoDB (fs.files + fs.chunks), không phải URL.
- Chạy lại được: file không đổi thì giữ nguyên; file đổi nội dung thì thay bản mới.
- Sau khi upload, tải lại từng ảnh và so checksum MD5 với bản gốc.
"""
import hashlib
import sys
from pathlib import Path

import gridfs

from _common import mongo_db

MEDIA_DIR = Path(__file__).resolve().parent / "media"


def md5(data):
    return hashlib.md5(data).hexdigest()


def main():
    files = sorted(MEDIA_DIR.glob("SP*.jpg"))
    if not files:
        print(f"[media] FAIL: không có ảnh SP*.jpg trong {MEDIA_DIR}")
        sys.exit(1)

    db = mongo_db()
    fs = gridfs.GridFS(db)
    ok = 0
    for path in files:
        product_id = path.stem.split("_")[0]
        data = path.read_bytes()

        existing = fs.find_one({"filename": path.name})
        if existing is not None and md5(existing.read()) != md5(data):
            fs.delete(existing._id)  # ảnh đã được thay bằng bản mới
            existing = None
        file_id = existing._id if existing is not None else fs.put(
            data, filename=path.name, contentType="image/jpeg", productId=product_id)

        if md5(fs.get(file_id).read()) != md5(data):
            print(f"[media] FAIL: checksum không khớp sau khi tải lại {path.name}")
            sys.exit(1)

        db.product_media.replace_one(
            {"mediaId": f"MD-{path.stem}"},
            {"mediaId": f"MD-{path.stem}", "productId": product_id, "fileId": file_id,
             "mimeType": "image/jpeg", "mediaType": "image", "filename": path.name,
             "sizeBytes": len(data)},
            upsert=True,
        )
        ok += 1

    # mọi fileId trong product_media phải tồn tại trong fs.files
    missing = [m["mediaId"] for m in db.product_media.find({}, {"fileId": 1, "mediaId": 1})
               if db["fs.files"].count_documents({"_id": m["fileId"]}) == 0]
    if missing:
        print("[media] FAIL: fileId không tồn tại trong fs.files:", missing)
        sys.exit(1)
    print(f"[media] OK {ok} ảnh đã vào GridFS, checksum MD5 khớp bản gốc, fileId hợp lệ")


if __name__ == "__main__":
    main()
