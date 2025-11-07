#!/bin/sh
# 台灣FDA藥品查詢MCP服務器啟動腳本
set -e

# 切換到腳本目錄
cd "$(dirname "$0")"

# 檢查Python版本
if ! command -v python3 >/dev/null 2>&1; then
    echo "錯誤：未找到Python3，請先安裝Python 3.10或更高版本" >&2
    exit 1
fi

# 檢查Python版本是否為3.10+
python_version=$(python3 -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
required_version="3.10"

if ! python3 -c "import sys; exit(0 if sys.version_info >= (3, 10) else 1)"; then
    echo "錯誤：需要Python 3.10或更高版本，當前版本：$python_version" >&2
    exit 1
fi

# 創建虛擬環境（如果不存在）
if [ ! -d ".venv" ]; then
    echo "正在創建虛擬環境..." >&2
    python3 -m venv .venv
    echo "虛擬環境創建完成" >&2
fi

# 激活虛擬環境
echo "激活虛擬環境..." >&2
. .venv/bin/activate

# 安裝/更新依賴
echo "正在安裝依賴..." >&2
echo "注意：依賴安裝可能需要幾分鐘時間，請耐心等待..." >&2
python3 -m pip install --upgrade pip setuptools wheel >/dev/null 2>&1 || true
uv sync

echo "台灣FDA藥品查詢MCP服務器啟動中..." >&2

# 啟動STDIO模式MCP服務器
exec uv run python3 server.py --transport stdio