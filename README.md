ChatGPT Localhost (Mac mini M4)

Run a “ChatGPT-style” stack fully on your Mac with Apple Silicon acceleration.

Ollama — local LLM runtime (Metal on Apple Silicon)

Open WebUI — clean chat UI in the browser

OpenAI-compatible API — call it from your apps just like OpenAI

You’ll use open-source models (Qwen, Llama, Mistral, Phi). OpenAI’s GPT-4/4o are not downloadable.

Project Structure
chatgpt-localhost/
├── docker-compose.yml          # Runs Open WebUI (talks to host’s Ollama)
├── scripts/
│   ├── start.sh                # Start Ollama (if needed) + WebUI
│   ├── stop.sh                 # Stop WebUI container
│   └── pull-model.sh           # Download a model into Ollama
├── Makefile                    # make start | make pull MODEL=... | make stop
└── README.md                   # This file

Prerequisites

macOS on Apple Silicon (M-series; M4 recommended)

Docker Desktop for Mac

Homebrew (to install Ollama)

Install and verify Ollama:

brew install --cask ollama

# ensure PATH includes Homebrew bin (Apple Silicon default):
echo 'export PATH="/opt/homebrew/bin:$PATH"' >> ~/.zprofile
source ~/.zprofile

# verify
which ollama
ollama --version

Quick Start (TL;DR)
# 1) Start services (Ollama + WebUI)
./scripts/start.sh

# 2) Pull a model (Thai-friendly default)
./scripts/pull-model.sh qwen2.5:7b-instruct-q5_K_M

# 3) Open the UI
open http://localhost:3000

# 4) Test the local OpenAI-style API
curl http://localhost:11434/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ollama" \
  -d '{
    "model":"qwen2.5:7b-instruct-q5_K_M",
    "messages":[{"role":"user","content":"Hello from Mac mini M4!"}]
  }'


If port 3000 is busy, change the compose mapping to 3001:8080 and visit http://localhost:3001.

Using the Makefile (optional)
make start
make pull MODEL=qwen2.5:7b-instruct-q5_K_M
make stop

docker-compose.yml

Compose v2 doesn’t require the version: key (omit it to avoid warnings).

services:
  open-webui:
    image: ghcr.io/open-webui/open-webui:latest
    container_name: open-webui
    ports:
      - "3000:8080"
    environment:
      - OLLAMA_BASE_URL=http://host.docker.internal:11434
      - ENABLE_OLLAMA_API=true
      - WEBUI_AUTH=false        # set true later if you want login
    volumes:
      - webui_data:/app/backend/data
    restart: unless-stopped

volumes:
  webui_data:


Why host.docker.internal?
Open WebUI runs in Docker, while Ollama runs on the host (best Metal performance). This hostname lets the container reach the host’s Ollama on 11434.

Scripts

Make scripts executable once:

chmod +x scripts/*.sh

scripts/start.sh

Verifies ollama exists

Starts ollama serve if not already running

Health-checks http://localhost:11434/api/tags

Brings up Open WebUI with docker compose up -d

scripts/pull-model.sh

Requires a model name, e.g.:

./scripts/pull-model.sh qwen2.5:7b-instruct-q5_K_M


Downloads the model into Ollama’s local store

scripts/stop.sh

Stops the WebUI container:

./scripts/stop.sh

Recommended Models
Purpose	Model	Notes
Default, multilingual (TH/EN)	qwen2.5:7b-instruct-q5_K_M	Great balance of quality/speed
General assistant	llama3.1:8b-instruct-q5_K_M	Strong baseline
Lightweight / fast	mistral:7b-instruct-q5_K_M	Quick on small RAM

Manage models:

ollama pull <model_name>
ollama list

Use from Code (OpenAI-compatible)

Python (openai ≥ 1.30):

from openai import OpenAI
client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")
resp = client.chat.completions.create(
    model="qwen2.5:7b-instruct-q5_K_M",
    messages=[{"role":"user","content":"สรุปอาหารสตรีทฟู้ดกรุงเทพ 3 ข้อ"}],
)
print(resp.choices[0].message.content)


Node.js (openai ≥ 4):

import OpenAI from "openai";
const client = new OpenAI({ baseURL: "http://localhost:11434/v1", apiKey: "ollama" });

const r = await client.chat.completions.create({
  model: "llama3.1:8b-instruct-q5_K_M",
  messages: [{ role: "user", content: "Explain RAG in one paragraph." }],
});
console.log(r.choices[0].message.content);

Open WebUI Tips

Visit http://localhost:3000

Set a default model: Settings → Models → Default Model

If you change the API port mapping, update OLLAMA_BASE_URL accordingly

Troubleshooting
ollama: command not found

Install: brew install --cask ollama

Ensure PATH:

echo 'export PATH="/opt/homebrew/bin:$PATH"' >> ~/.zprofile
source ~/.zprofile
which ollama && ollama --version

WebUI shows /error

Check container + logs:

docker ps --filter name=open-webui
docker logs open-webui --tail 200


Verify Ollama is running & responsive:

pgrep -f "ollama serve" || ollama serve &
curl -s http://localhost:11434/api/tags | head


From inside container, confirm it can reach host:

docker exec -it open-webui sh -lc 'apk add --no-cache curl >/dev/null 2>&1 || true; curl -s http://host.docker.internal:11434/api/tags | head'


Ensure at least one model exists:

ollama list
ollama pull qwen2.5:7b-instruct-q5_K_M

“ยังไม่ได้เลือกโมเดล” (No model selected)

Pull a model:

ollama pull qwen2.5:7b-instruct-q5_K_M


In WebUI → Settings → Models → set Default Model.

In API calls, include "model": "<name>".

Port in use / change port

Change ports: to "3001:8080" in compose, then:

docker compose up -d
open http://localhost:3001

Data & Persistence

Open WebUI data (history/settings): Docker volume webui_data

Ollama models (macOS):
~/Library/Application Support/Ollama/models

Maintenance
# Update Open WebUI image
docker compose pull
docker compose up -d

# Update Ollama
brew upgrade ollama

FAQ

Can I download GPT-4/4o locally?
No. Use open-source models via ollama pull.

Does it use my Mac’s GPU?
Yes. Ollama uses Apple Metal automatically on Apple Silicon.

Where do I set the default model?
Open WebUI → Settings → Models, or specify "model" per API call.

License

MIT — do what you like, no warranty.
