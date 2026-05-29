.PHONY: lint test-unit build secret-scan vuln-check security-audit coderabbit-review coderabbit-severity-gate coderabbit-auth-status coderabbit-auth-login coderabbit-agent-auth-status coderabbit-agent-auth-login coderabbit-doctor coderabbit-update verify-aws ci-checks smoke security-smoke test install-hooks help

CODERABBIT_BIN ?= $(shell command -v cr 2>/dev/null || command -v coderabbit 2>/dev/null)
CODERABBIT_BASE ?= main
CODERABBIT_TYPE ?= all
CODERABBIT_CONTEXT ?= AGENTS.md README.md .coderabbit.yaml
CODERABBIT_BLOCK_SEVERITIES ?= critical major

help:
	@echo "Targets:"
	@echo "  lint            gofmt + go vet on lambda/"
	@echo "  test-unit       go test ./... in lambda/"
	@echo "  build           build both lambda zips (delegates to lambda/Makefile)"
	@echo "  secret-scan     gitleaks scan of the working tree"
	@echo "  vuln-check      govulncheck against lambda/"
	@echo "  security-audit  secret-scan + vuln-check"
	@echo "  coderabbit-review       run local CodeRabbit CLI review against CODERABBIT_BASE (default: main)"
	@echo "  coderabbit-severity-gate  block on CODERABBIT_BLOCK_SEVERITIES (default: critical major)"
	@echo "  coderabbit-auth-status  show CodeRabbit CLI auth status"
	@echo "  coderabbit-auth-login   start CodeRabbit CLI OAuth login"
	@echo "  coderabbit-agent-auth-status  show structured CodeRabbit auth status"
	@echo "  coderabbit-agent-auth-login   start structured CodeRabbit OAuth login"
	@echo "  coderabbit-doctor       diagnose CodeRabbit CLI when supported; falls back to auth status"
	@echo "  coderabbit-update       update CodeRabbit CLI"
	@echo "  verify-aws      read-only drift checks against deployed AWS resources"
	@echo "  ci-checks       lint + test-unit + build + secret-scan (run by pre-commit hook and CI)"
	@echo "  smoke           run tests/smoke.sh against deployed dev"
	@echo "  security-smoke  run tests/security-smoke.sh (EICAR upload + remediation check)"
	@echo "  test            smoke + security-smoke (E2E against deployed dev)"
	@echo "  install-hooks   symlink repo hooks into .git/hooks/"

lint:
	@output=$$(gofmt -l lambda/); \
	if [ -n "$$output" ]; then \
		echo "gofmt: files needing formatting:"; echo "$$output"; exit 1; \
	fi
	cd lambda && go vet ./...

test-unit:
	cd lambda && go test ./...

build:
	$(MAKE) -C lambda build-all

secret-scan:
	@command -v gitleaks >/dev/null 2>&1 || { \
		echo "gitleaks not installed. Install with: brew install gitleaks"; exit 1; \
	}
	gitleaks detect --source . --no-banner --redact

vuln-check:
	@command -v govulncheck >/dev/null 2>&1 || { \
		echo "govulncheck not installed. Install with: go install golang.org/x/vuln/cmd/govulncheck@latest"; exit 1; \
	}
	cd lambda && govulncheck ./...

security-audit: secret-scan vuln-check

coderabbit-review:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" review --plain --base "$(CODERABBIT_BASE)" --type "$(CODERABBIT_TYPE)" -c $(CODERABBIT_CONTEXT)

coderabbit-severity-gate:
	CODERABBIT_BIN="$(CODERABBIT_BIN)" \
	CODERABBIT_BASE="$(CODERABBIT_BASE)" \
	CODERABBIT_TYPE="$(CODERABBIT_TYPE)" \
	CODERABBIT_CONTEXT="$(CODERABBIT_CONTEXT)" \
	CODERABBIT_BLOCK_SEVERITIES="$(CODERABBIT_BLOCK_SEVERITIES)" \
	bash scripts/coderabbit-severity-gate.sh

coderabbit-auth-status:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" auth status

coderabbit-auth-login:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" auth login

coderabbit-agent-auth-status:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" auth status --agent

coderabbit-agent-auth-login:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" auth login --agent

coderabbit-doctor:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	@if "$(CODERABBIT_BIN)" help doctor >/dev/null 2>&1; then \
		"$(CODERABBIT_BIN)" doctor; \
	else \
		echo "This CodeRabbit CLI version does not support doctor; running auth status instead."; \
		"$(CODERABBIT_BIN)" auth status; \
		echo "Run 'make coderabbit-update' for the latest diagnostics support."; \
	fi

coderabbit-update:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" update

verify-aws:
	bash scripts/verify-aws.sh

ci-checks: lint test-unit build secret-scan

smoke:
	bash tests/smoke.sh

security-smoke:
	bash tests/security-smoke.sh

test: smoke security-smoke

install-hooks:
	@mkdir -p .git/hooks
	ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit
	ln -sf ../../scripts/pre-push.sh .git/hooks/pre-push
	chmod +x scripts/pre-commit.sh
	chmod +x scripts/pre-push.sh
	@echo "pre-commit and pre-push hooks installed"
