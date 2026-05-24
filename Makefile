.PHONY: lint test-unit build secret-scan vuln-check security-audit coderabbit-review coderabbit-doctor verify-aws ci-checks smoke security-smoke test install-hooks help

CODERABBIT_BIN ?= $(shell command -v cr 2>/dev/null || command -v coderabbit 2>/dev/null)
CODERABBIT_BASE ?= main

help:
	@echo "Targets:"
	@echo "  lint            gofmt + go vet on lambda/"
	@echo "  test-unit       go test ./... in lambda/"
	@echo "  build           build both lambda zips (delegates to lambda/Makefile)"
	@echo "  secret-scan     gitleaks scan of the working tree"
	@echo "  vuln-check      govulncheck against lambda/"
	@echo "  security-audit  secret-scan + vuln-check"
	@echo "  coderabbit-review  run CodeRabbit CLI review against CODERABBIT_BASE (default: main)"
	@echo "  coderabbit-doctor  diagnose CodeRabbit CLI install/auth/connectivity"
	@echo "  verify-aws      read-only drift checks against deployed AWS resources"
	@echo "  ci-checks       lint + test-unit + build + secret-scan (run by pre-commit hook and CI)"
	@echo "  smoke           run tests/smoke.sh against deployed dev"
	@echo "  security-smoke  run tests/security-smoke.sh (EICAR upload + remediation check)"
	@echo "  test            smoke + security-smoke (E2E against deployed dev)"
	@echo "  install-hooks   symlink scripts/pre-commit.sh into .git/hooks/pre-commit"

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
	"$(CODERABBIT_BIN)" review --plain --base "$(CODERABBIT_BASE)"

coderabbit-doctor:
	@if [ -z "$(CODERABBIT_BIN)" ]; then \
		echo "CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"; \
		exit 1; \
	fi
	"$(CODERABBIT_BIN)" doctor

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
	chmod +x scripts/pre-commit.sh
	@echo "pre-commit hook installed"
