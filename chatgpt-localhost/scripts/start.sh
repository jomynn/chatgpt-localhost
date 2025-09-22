#!/bin/bash
set -euo pipefail

find_ollama() {
  if command -v ollama >/dev/null 2>&1; then
    command -v ollama
  elif [ -x "/opt/homebrew/bin/ollama" ]; then
    echo "/opt/homebrew/bin/ollama"
  elif [ -x "/usr/local/bin/ollama" ]; then
    echo "/usr/local/bin/ollama"
  else
    echo ""
  fi
}

OLLAMA_BIN="${OLLAMA_BIN:-$(find_ollama)}"
if [ -z "${OLLAMA_BIN}" ]; then
  echo "❌ ไม่พบคำสั่ง 'ollama' (command not found)"
  echo "👉 ติดตั้งด้วย: brew install --cask ollama"
  exit 127
fi

echo "🚀 Starting ChatGPT Localhost..."

# ถ้ายังไม่มี ollama serve ให้เปิดขึ้นมา
if ! pgrep -f "ollama serve" >/dev/null 2>&1; then
  echo "👉 Launching Ollama service..."
  nohup "${OLLAMA_BIN}" serve >/dev/null 2>&1 &
  sleep 3
fi

# เช็กว่า API ของ Ollama ตอบ
if ! curl -fsS http://localhost:11434/api/tags >/dev/null; then
  echo "❌ Ollama ยังไม่พร้อมที่ :11434"
  exit 1
fi

# สตาร์ท Open WebUI
docker compose up -d

echo "✅ Open WebUI: http://localhost:3000"
echo "✅ Ollama API: http://localhost:11434/v1"
