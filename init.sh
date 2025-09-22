#!/bin/bash
# Init script to scaffold ChatGPT Localhost project
# Tested on macOS (Apple Silicon, M-series)

PROJECT_DIR="chatgpt-localhost"

echo "🚀 Creating project structure at $PROJECT_DIR ..."

# Create folders
mkdir -p $PROJECT_DIR/scripts

# --- docker-compose.yml ---
cat > $PROJECT_DIR/docker-compose.yml <<'EOF'
version: "3.8"
services:
  open-webui:
    image: ghcr.io/open-webui/open-webui:latest
    container_name: open-webui
    ports:
      - "3000:8080"
    environment:
      - OLLAMA_BASE_URL=http://host.docker.internal:11434
    restart: unless-stopped
EOF

# --- scripts/start.sh ---
cat > $PROJECT_DIR/scripts/start.sh <<'EOF'
#!/bin/bash
set -e

echo "🚀 Starting ChatGPT Localhost..."

# Ensure Ollama is running
if ! pgrep -x "ollama" >/dev/null; then
  echo "👉 Launching Ollama service..."
  ollama serve &
  sleep 3
fi

# Start Docker Compose
docker compose up -d

echo "✅ Open WebUI available at: http://localhost:3000"
echo "✅ Ollama API available at: http://localhost:11434/v1"
EOF

# --- scripts/stop.sh ---
cat > $PROJECT_DIR/scripts/stop.sh <<'EOF'
#!/bin/bash
echo "🛑 Stopping ChatGPT Localhost..."
docker compose down
EOF

# --- scripts/pull-model.sh ---
cat > $PROJECT_DIR/scripts/pull-model.sh <<'EOF'
#!/bin/bash
MODEL=${1:-"qwen2.5:7b-instruct-q5_K_M"}

echo "⬇️ Downloading model: $MODEL ..."
ollama pull $MODEL

echo "✅ Model $MODEL downloaded into Ollama store!"
EOF

# --- Makefile ---
cat > $PROJECT_DIR/Makefile <<'EOF'
MODEL ?= qwen2.5:7b-instruct-q5_K_M

start:
	@./scripts/start.sh

stop:
	@./scripts/stop.sh

pull:
	@./scripts/pull-model.sh $(MODEL)
EOF

# --- README.md ---
cat > $PROJECT_DIR/README.md <<'EOF'
# ChatGPT Localhost (Mac mini M4)

This project sets up an **offline ChatGPT-like environment** using:
- **Ollama** for running open-source LLMs with Metal GPU acceleration
- **Open WebUI** as a browser-based chat interface
- An **OpenAI-compatible API** for integrating into apps

---

## 🚀 Setup

1. Install [Ollama](https://ollama.com/download)
2. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/)
3. Initialize project (this script already created the structure!)

---

## ▶️ Usage

### Start system
```bash
./scripts/start.sh
