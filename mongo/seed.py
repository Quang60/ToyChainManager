"""seed.py : nạp dữ liệu mẫu MongoDB (toy_content).

- product_details cho đủ 30 sản phẩm: productId/productName lấy từ PostgreSQL HQ để KHỚP 100% mã.
- ~20.000 product_reviews, ~5.000 store_events (sinh ngẫu nhiên có seed cố định).
Chạy lại được: product_details upsert theo productId; review/event seed được sinh lại khi chưa đủ.
"""
import random
import sys
from datetime import datetime, timedelta, timezone

from _common import mongo_db, pg_connect
from product_specs import SPECS

N_REVIEWS = 20000
N_EVENTS = 5000
STORES = ["DONG", "TAY", "NAM", "BAC"]
UPDATED_AT = datetime(2026, 11, 5, 8, 0, 0, tzinfo=timezone.utc)

REVIEW_TEXT = {
    5: ["Bé rất thích, chất lượng tuyệt vời.", "Đóng gói đẹp, đáng đồng tiền.", "Mua tặng sinh nhật, bé mê tít.",
        "Sản phẩm chắc chắn, an toàn cho bé.", "Giao nhanh, đúng mô tả."],
    4: ["Khá tốt, bé chơi vui.", "Chất lượng ổn, giá hợp lý.", "Đẹp, chỉ hơi khó lắp lúc đầu."],
    3: ["Tạm được so với giá tiền.", "Bình thường, không có gì nổi bật."],
    2: ["Hơi thất vọng về chất liệu.", "Thiếu vài chi tiết so với mô tả."],
    1: ["Sản phẩm bị lỗi, mong được đổi.", "Không đúng như mong đợi."],
}
EVENT_TYPES = ["product_scan", "price_check", "shelf_restock"]


def seed_details(db, products):
    for product_id, name in products:
        spec = SPECS[product_id]
        doc = {
            "productId": product_id,
            "productName": name,
            "toyType": spec["toyType"],
            "description": spec["description"],
            "specifications": {
                "minAge": spec["minAge"],
                "pieceCount": spec["pieceCount"],
                "material": spec["material"],
            },
            "tags": spec["tags"],
            "updatedAt": UPDATED_AT,
        }
        db.product_details.replace_one({"productId": product_id}, doc, upsert=True)
    print(f"[seed] product_details: {len(products)} sản phẩm")


def insert_batches(collection, docs, batch=5000):
    for i in range(0, len(docs), batch):
        collection.insert_many(docs[i:i + batch], ordered=False)


def seed_reviews(db, product_ids, rnd, now):
    pattern = {"reviewId": {"$regex": r"^RV\d{5}$"}}
    if db.product_reviews.count_documents(pattern) >= N_REVIEWS:
        print("[seed] product_reviews: đã đủ, bỏ qua")
        return
    db.product_reviews.delete_many(pattern)
    docs = []
    for i in range(1, N_REVIEWS + 1):
        rating = rnd.choices([5, 4, 3, 2, 1], weights=[45, 30, 15, 6, 4])[0]
        docs.append({
            "reviewId": f"RV{i:05d}",
            "productId": rnd.choice(product_ids),
            "storeId": rnd.choice(STORES),
            "rating": rating,
            "content": rnd.choice(REVIEW_TEXT[rating]),
            "mediaIds": [],
            "createdAt": now - timedelta(days=rnd.randint(0, 364), seconds=rnd.randint(0, 86399)),
        })
    insert_batches(db.product_reviews, docs)
    print(f"[seed] product_reviews: {N_REVIEWS}")


def seed_events(db, product_ids, rnd, now):
    pattern = {"eventId": {"$regex": r"^EV\d{5}$"}}
    if db.store_events.count_documents(pattern) >= N_EVENTS:
        print("[seed] store_events: đã đủ, bỏ qua")
        return
    db.store_events.delete_many(pattern)
    docs = []
    for i in range(1, N_EVENTS + 1):
        docs.append({
            "eventId": f"EV{i:05d}",
            "storeId": rnd.choice(STORES),
            "eventType": rnd.choice(EVENT_TYPES),
            "ts": now - timedelta(days=rnd.randint(0, 89), seconds=rnd.randint(0, 86399)),
            "payload": {"productId": rnd.choice(product_ids), "quantity": rnd.randint(1, 3),
                        "source": rnd.choice(["pos", "handheld"])},
        })
    insert_batches(db.store_events, docs)
    print(f"[seed] store_events: {N_EVENTS}")


def main():
    with pg_connect("HQ") as conn:
        products = conn.execute("SELECT product_id, name FROM product ORDER BY product_id").fetchall()
    if not products:
        print("[seed] FAIL: bảng product ở HQ trống - hãy chạy seed PostgreSQL trước")
        sys.exit(1)

    db = mongo_db()
    rnd = random.Random(42)
    now = datetime.now(timezone.utc)
    product_ids = [p[0] for p in products]

    seed_details(db, products)
    seed_reviews(db, product_ids, rnd, now)
    seed_events(db, product_ids, rnd, now)

    mongo_ids = set(db.product_details.distinct("productId"))
    pg_ids = set(product_ids)
    if mongo_ids == pg_ids:
        print(f"[seed] OK {len(mongo_ids)}/{len(pg_ids)} productId khớp giữa MongoDB và PostgreSQL")
    else:
        print("[seed] FAIL: productId không khớp. Chỉ có ở PostgreSQL:", sorted(pg_ids - mongo_ids),
              "| Chỉ có ở MongoDB:", sorted(mongo_ids - pg_ids))
        sys.exit(1)


if __name__ == "__main__":
    main()
