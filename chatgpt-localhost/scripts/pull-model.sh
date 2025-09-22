#!/bin/bash
set -euo pipefail

# ค้นหาไบนารี ollama แบบฉลาด ๆ (รองรับ PATH ไม่ครบ)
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
  echo "👉 แก้ไข: ติดตั้งด้วย 'brew install --cask ollama' แล้วเพิ่ม PATH: /opt/homebrew/bin"
  echo "   หรือเปิด Terminal ใหม่แล้วลองอีกครั้ง"
  exit 127
fi

if [ $# -eq 0 ]; then
  echo "❌ ยังไม่ได้เลือกโมเดล (No model selected)"
  echo "👉 ใช้งาน: $0 <model_name>"
  echo "   ตัวอย่าง: $0 qwen2.5:7b-instruct-q5_K_M"
  exit 1
fi

MODEL="$1"
echo "⬇️ กำลังดาวน์โหลดโมเดล: $MODEL ..."
"${OLLAMA_BIN}" pull "$MODEL"
echo "✅ โมเดล $MODEL ถูกดาวน์โหลดเรียบร้อยแล้ว!"
