#!/usr/bin/env bash
# init_all.sh : dựng toàn bộ tầng dữ liệu bằng MỘT lệnh (Linux/macOS/Git Bash).
#   docker compose up -> schema/seed/chỉ mục/verify 5 PostgreSQL -> MongoDB (collection, seed, GridFS, chỉ mục)
# Chạy từ thư mục gốc repo:  bash scripts/init_all.sh
# Làm lại từ đầu (xóa sạch dữ liệu):  docker compose down -v  rồi chạy lại script này.
set -euo pipefail
cd "$(dirname "$0")/.."

CURRENT="khởi tạo"
trap 'echo; echo "FAIL tại bước: ${CURRENT}"' ERR

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Đã tạo .env từ .env.example"
fi
set -a; . ./.env; set +a

step() { CURRENT="$1"; echo "==> $1"; }
psql_run() { # service  database  file
  docker compose exec -T "$1" psql -U "$PG_USER" -d "$2" -v ON_ERROR_STOP=1 -f "$3"
}
mongo_run() { # file
  docker compose exec -T mongo mongosh \
    "mongodb://${MONGO_USER}:${MONGO_PASSWORD}@localhost:27017/${MONGO_DB:-toy_content}?authSource=admin" \
    --quiet --file "$1"
}

PY=$(command -v python3 || command -v python || true)
[ -n "$PY" ] || { echo "Không tìm thấy Python (cần để chạy seed MongoDB)"; exit 1; }

step "Khởi động 5 PostgreSQL + MongoDB (chờ healthy)"
docker compose up -d --wait pg_hq pg_dong pg_tay pg_nam pg_bac mongo
docker compose ps

# ---------------- HQ ----------------
step "[HQ] 01 schema danh mục";          psql_run pg_hq hq /sql/hq/01_hq_schema.sql
step "[HQ] 02 dữ liệu mẫu";              psql_run pg_hq hq /sql/hq/02_seed_hq.sql
step "[HQ] analytics 01 schema";         psql_run pg_hq hq /sql/analytics/01_analytics_schema.sql
step "[HQ] analytics 02 chỉ mục";        psql_run pg_hq hq /sql/analytics/02_indexes.sql
step "[HQ] 04 verify";                   psql_run pg_hq hq /sql/hq/04_verify_hq.sql

# ---------------- 4 chi nhánh ----------------
for r in dong tay nam bac; do
  R=$(echo "$r" | tr '[:lower:]' '[:upper:]')
  svc="pg_${r}"; db="store_${r}"
  step "[$R] 01 schema 14 bảng";         psql_run "$svc" "$db" /sql/branch/01_branch_schema.sql
  step "[$R] 02 dữ liệu mẫu + số vàng";  psql_run "$svc" "$db" "/sql/branch/02_seed_${R}.sql"
  step "[$R] 05 dữ liệu lớn 50.000 đơn"; psql_run "$svc" "$db" /sql/branch/05_bulk_seed.sql
  step "[$R] 03 chỉ mục";                psql_run "$svc" "$db" /sql/branch/03_indexes.sql
  step "[$R] 04 verify";                 psql_run "$svc" "$db" /sql/branch/04_verify.sql
done

# ---------------- MongoDB ----------------
[ -d .venv ] || "$PY" -m venv .venv
VPY=.venv/bin/python; [ -x "$VPY" ] || VPY=.venv/Scripts/python.exe   # Git Bash trên Windows
step "[Mongo] cài thư viện Python từ requirements.txt (.venv)"; "$VPY" -m pip install -q -r requirements.txt
step "[Mongo] collection + validation";  mongo_run /mongo/init_collections.js
step "[Mongo] dữ liệu mẫu";              "$VPY" mongo/seed.py
step "[Mongo] upload ảnh GridFS";        "$VPY" mongo/upload_media.py
step "[Mongo] chỉ mục";                  mongo_run /mongo/create_indexes.js

echo
echo "HOÀN TẤT: toàn bộ tầng dữ liệu đã sẵn sàng."
