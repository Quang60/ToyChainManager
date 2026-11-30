# Toy Chain – hệ thống quản lý chuỗi cửa hàng đồ chơi

Tầng dữ liệu: 5 PostgreSQL (HQ + 4 chi nhánh Đông/Tây/Nam/Bắc) + MongoDB, chạy bằng Docker Compose.

## Chạy

```powershell
# Windows PowerShell
powershell -ExecutionPolicy Bypass -File scripts/init_all.ps1
```

```bash
# Linux / macOS / Git Bash
bash scripts/init_all.sh
```

Script tự tạo `.env` từ `.env.example`, khởi động container, nạp schema + dữ liệu + chỉ mục và chạy kiểm tra
(mỗi bước in OK/FAIL). Làm lại từ đầu: `docker compose down -v` rồi chạy lại script.

Cần: Docker Desktop (Compose v2), Python 3.10+. Thư viện Python nằm trong `requirements.txt` ở thư mục gốc (script tự cài vào `.venv`; cài tay: `python -m pip install -r requirements.txt`).

## Cổng và database

| Nút | Cổng | Database |
|---|---|---|
| pg_hq | 5430 | hq (+ schema `analytics`) |
| pg_dong | 5431 | store_dong |
| pg_tay | 5432 | store_tay |
| pg_nam | 5433 | store_nam |
| pg_bac | 5434 | store_bac |
| mongo | 27017 | toy_content |

User/mật khẩu mẫu trong `.env.example` (PostgreSQL và MongoDB: `toy` / `toy123`; Mongo dùng `authSource=admin`).

## Quy ước dữ liệu (cho TV2, TV3)

- Mã miền = `region_id` = `store_id`: `DONG`, `TAY`, `NAM`, `BAC` (mỗi miền 1 cửa hàng). Sản phẩm `SP001`–`SP030`,
  dùng chung `product.product_id` và Mongo `productId`. `order_id`, `po_id`, `transfer_id` là UUID.
- `order_item.discount` là **số tiền** giảm của dòng (VND). Thành tiền dòng = `quantity * unit_price - discount`;
  `sales_order.total_amount` = tổng thành tiền các dòng. `order_item.unit_price` là giá tại thời điểm bán.
- Trạng thái đơn: `pending`, `completed`, `cancelled`. Sản phẩm: `active`, `inactive`.
- Không có cột/bảng/trigger ngoài thiết kế giữa kỳ. Ràng buộc "nhân viên thuộc đúng cửa hàng lập đơn" do API kiểm tra.
- Số vàng để đối soát: SP001 bán Đông 20, Tây 15, Nam 10, Bắc 5 (tổng 50). Dữ liệu sinh thêm không dùng SP001.
- Mỗi chi nhánh có ≥ 50.000 đơn (ngày rải trong 12 tháng), vài đơn `pending` gần đây, 3 mặt hàng sắp hết (SP005, SP010, SP020).
- Danh mục (category, supplier, product, promotion, promotion_product) ghi ở HQ, bản sao ở chi nhánh chỉ để đọc.
- Ảnh trong `mongo/media/` hiện là ảnh mẫu; thay bằng ảnh thật cùng tên (`SP001.jpg`…) rồi chạy lại `upload_media.py`.
