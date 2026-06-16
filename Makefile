# ============================================================
#  annemarkisgraham.com — static site Makefile
# ============================================================
#  Common commands:
#    make serve     preview the site locally at localhost:8000
#    make deploy    push the site to Lightsail
#    make diff      show what would change on deploy (dry run)
#    make help      list all targets
# ============================================================

# ── Config ──────────────────────────────────────────────────
# Edit these to match your setup.
# Machine-specific overrides go in .makerc (gitignored), e.g. KEY_PATH := ...
-include .makerc
KEY_PATH    ?= $(HOME)/annemarkisgraham.pem
SERVER_IP   := 52.25.226.94
REMOTE_USER := bitnami
REMOTE_PATH := /var/www/annemarkisgraham.com/public/
LOCAL_DIR   := public/
PORT        := 8000

SSH_OPTS := -e "ssh -i $(KEY_PATH) -o StrictHostKeyChecking=no"

# ── Default target ──────────────────────────────────────────
.DEFAULT_GOAL := help

# ── Local preview ───────────────────────────────────────────
.PHONY: serve
serve: ## Preview the site locally at http://localhost:8000
	@echo "Serving $(LOCAL_DIR) at http://localhost:$(PORT)"
	@echo "Clean URLs (e.g. /2024/09/23/how-llms-unlearn/) work here just like production."
	@echo "Press Ctrl+C to stop."
	@cd $(LOCAL_DIR) && python3 -m http.server $(PORT)

# ── Deploy ──────────────────────────────────────────────────
.PHONY: deploy
deploy: check-key ## Deploy the site to Lightsail
	@echo "Deploying to $(REMOTE_USER)@$(SERVER_IP):$(REMOTE_PATH) ..."
	@rsync -avz --delete $(SSH_OPTS) $(LOCAL_DIR) $(REMOTE_USER)@$(SERVER_IP):$(REMOTE_PATH)
	@echo ""
	@echo "Deploy complete → https://www.annemarkisgraham.com"

# ── Dry-run diff ────────────────────────────────────────────
.PHONY: diff
diff: check-key ## Show what deploy WOULD change, without uploading
	@echo "Dry run — no files will be changed:"
	@rsync -avzn --delete $(SSH_OPTS) $(LOCAL_DIR) $(REMOTE_USER)@$(SERVER_IP):$(REMOTE_PATH)

# ── Guards ──────────────────────────────────────────────────
.PHONY: check-key
check-key:
	@if [ ! -f "$(KEY_PATH)" ]; then \
		echo "Error: SSH key not found at $(KEY_PATH)"; \
		echo "Edit KEY_PATH at the top of the Makefile."; \
		exit 1; \
	fi

# ── Help ────────────────────────────────────────────────────
.PHONY: help
help: ## List available commands
	@echo "annemarkisgraham.com — available commands:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  make %-10s %s\n", $$1, $$2}'
	@echo ""
