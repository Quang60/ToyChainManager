"""Hàm dùng chung cho các script Python của TV1: đọc .env, kết nối PostgreSQL và MongoDB."""
import os
from pathlib import Path
from urllib.parse import quote_plus

ROOT = Path(__file__).resolve().parent.parent


def load_env():
    """Đọc .env (nếu chưa có thì dùng .env.example); biến môi trường thật được ưu tiên."""
    path = ROOT / ".env"
    if not path.exists():
        path = ROOT / ".env.example"
    env = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        env[key.strip()] = value.strip()
    env.update({k: v for k, v in os.environ.items() if k in env})
    return env


def pg_connect(region):
    """Kết nối PostgreSQL. region: 'HQ' | 'DONG' | 'TAY' | 'NAM' | 'BAC'."""
    import psycopg

    env = load_env()
    region = region.upper()
    dbname = "hq" if region == "HQ" else f"store_{region.lower()}"
    return psycopg.connect(
        host=env.get("PG_HOST", "localhost"),
        port=int(env[f"PG_{region}_PORT"]),
        user=env["PG_USER"],
        password=env["PG_PASSWORD"],
        dbname=dbname,
    )


def mongo_db():
    """Trả về database MongoDB toy_content."""
    from pymongo import MongoClient

    env = load_env()
    uri = "mongodb://{u}:{p}@{h}:{port}/?authSource=admin".format(
        u=quote_plus(env["MONGO_USER"]),
        p=quote_plus(env["MONGO_PASSWORD"]),
        h=env.get("MONGO_HOST", "localhost"),
        port=env.get("MONGO_PORT", "27017"),
    )
    client = MongoClient(uri, serverSelectionTimeoutMS=5000)
    return client[env.get("MONGO_DB", "toy_content")]
