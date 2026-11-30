# init_all.ps1 : dựng toàn bộ tầng dữ liệu bằng MỘT lệnh (Windows PowerShell).
#   docker compose up -> schema/seed/chỉ mục/verify 5 PostgreSQL -> MongoDB (collection, seed, GridFS, chỉ mục)
# Chạy từ thư mục gốc repo:  powershell -ExecutionPolicy Bypass -File scripts/init_all.ps1
# Làm lại từ đầu (xóa sạch dữ liệu):  docker compose down -v  rồi chạy lại script này.
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

if (-not (Test-Path .env)) {
    Copy-Item .env.example .env
    Write-Host 'Đã tạo .env từ .env.example'
}
Get-Content .env | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith('#') -and $line.Contains('=')) {
        $kv = $line.Split('=', 2)
        [Environment]::SetEnvironmentVariable($kv[0].Trim(), $kv[1].Trim(), 'Process')
    }
}
if (-not $env:MONGO_DB) { $env:MONGO_DB = 'toy_content' }

function Step([string]$Name, [scriptblock]$Cmd) {
    Write-Host "==> $Name" -ForegroundColor Cyan
    $global:LASTEXITCODE = 0
    & $Cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAIL tại bước: $Name" -ForegroundColor Red
        exit 1
    }
}
function PsqlRun([string]$Svc, [string]$Db, [string]$File) {
    docker compose exec -T $Svc psql -U $env:PG_USER -d $Db -v ON_ERROR_STOP=1 -f $File
}
function MongoRun([string]$File) {
    $uri = 'mongodb://{0}:{1}@localhost:27017/{2}?authSource=admin' -f $env:MONGO_USER, $env:MONGO_PASSWORD, $env:MONGO_DB
    docker compose exec -T mongo mongosh $uri --quiet --file $File
}

$py = $null
foreach ($c in 'python', 'py') {
    if (Get-Command $c -ErrorAction SilentlyContinue) { $py = $c; break }
}
if (-not $py) { Write-Host 'Không tìm thấy Python (cần để chạy seed MongoDB)' -ForegroundColor Red; exit 1 }

Step 'Khởi động 5 PostgreSQL + MongoDB (chờ healthy)' { docker compose up -d --wait pg_hq pg_dong pg_tay pg_nam pg_bac mongo }
docker compose ps

# ---------------- HQ ----------------
Step '[HQ] 01 schema danh mục'    { PsqlRun 'pg_hq' 'hq' '/sql/hq/01_hq_schema.sql' }
Step '[HQ] 02 dữ liệu mẫu'        { PsqlRun 'pg_hq' 'hq' '/sql/hq/02_seed_hq.sql' }
Step '[HQ] analytics 01 schema'   { PsqlRun 'pg_hq' 'hq' '/sql/analytics/01_analytics_schema.sql' }
Step '[HQ] analytics 02 chỉ mục'  { PsqlRun 'pg_hq' 'hq' '/sql/analytics/02_indexes.sql' }
Step '[HQ] 04 verify'             { PsqlRun 'pg_hq' 'hq' '/sql/hq/04_verify_hq.sql' }

# ---------------- 4 chi nhánh ----------------
foreach ($low in 'dong', 'tay', 'nam', 'bac') {
    $code = $low.ToUpper(); $svc = "pg_$low"; $db = "store_$low"
    Step "[$code] 01 schema 14 bảng"         { PsqlRun $svc $db '/sql/branch/01_branch_schema.sql' }
    Step "[$code] 02 dữ liệu mẫu + số vàng"  { PsqlRun $svc $db "/sql/branch/02_seed_$code.sql" }
    Step "[$code] 05 dữ liệu lớn 50.000 đơn" { PsqlRun $svc $db '/sql/branch/05_bulk_seed.sql' }
    Step "[$code] 03 chỉ mục"                { PsqlRun $svc $db '/sql/branch/03_indexes.sql' }
    Step "[$code] 04 verify"                 { PsqlRun $svc $db '/sql/branch/04_verify.sql' }
}

# ---------------- MongoDB ----------------
if (-not (Test-Path .venv)) { & $py -m venv .venv }
$vpy = '.venv\Scripts\python.exe'
Step '[Mongo] cài thư viện Python từ requirements.txt (.venv)' { & $vpy -m pip install -q -r requirements.txt }
Step '[Mongo] collection + validation'  { MongoRun '/mongo/init_collections.js' }
Step '[Mongo] dữ liệu mẫu'              { & $vpy mongo/seed.py }
Step '[Mongo] upload ảnh GridFS'        { & $vpy mongo/upload_media.py }
Step '[Mongo] chỉ mục'                  { MongoRun '/mongo/create_indexes.js' }

Write-Host ''
Write-Host 'HOÀN TẤT: toàn bộ tầng dữ liệu đã sẵn sàng.' -ForegroundColor Green
