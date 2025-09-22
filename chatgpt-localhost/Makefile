MODEL ?=

start:
	@./scripts/start.sh

stop:
	@./scripts/stop.sh

pull:
ifeq ($(MODEL),)
	@echo "❌ ยังไม่ได้เลือกโมเดล (No model selected)"
	@echo "👉 ใช้งาน: make pull MODEL=<model_name>"
	@echo "   ตัวอย่าง: make pull MODEL=qwen2.5:7b-instruct-q5_K_M"
else
	@./scripts/pull-model.sh $(MODEL)
endif
