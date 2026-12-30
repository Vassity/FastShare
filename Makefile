BLOOD ?= $(HOME)/.blood/bin/blood
BLOOD_CC := $(PWD)/scripts/blood-cc
WGPU_CC := $(PWD)/scripts/wgpu-cc

.PHONY: help test check lint build build-headless run clean verify-js verify-secrets

help:
	@echo "FastShare targets:"
	@echo "  make check           - Typecheck & verify ownership"
	@echo "  make test            - Run unit tests"
	@echo "  make lint            - Run Blood linter (includes upstream deps)"
	@echo "  make build-headless  - Build native headless binary -> dist/fastshare"
	@echo "  make build           - Build with wgpu-native renderer (~/.local/wgpu-native)"
	@echo "  make verify-js       - Check embedded web UI JavaScript syntax with node"
	@echo "  make verify-secrets  - Scan git history for leaked secrets with gitleaks"

check:
	BLOOD_CC="$(BLOOD_CC)" $(BLOOD) check

test:
	BLOOD_CC="$(BLOOD_CC)" $(BLOOD) test

lint:
	BLOOD_CC="$(BLOOD_CC)" $(BLOOD) lint

build:
	mkdir -p dist
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) build fastshare.main -o dist/fastshare

build-headless:
	mkdir -p dist
	BLOOD_CC="$(BLOOD_CC)" $(BLOOD) build fastshare.main -o dist/fastshare

verify-js:
	@python3 -c 'import re,sys,subprocess,tempfile; s=open("src/web_page.blood",encoding="utf-8").read(); m=re.search(r"<script>([\s\S]*?)</script>",s); sys.exit("missing script tag") if not m else None; tf=tempfile.NamedTemporaryFile("w",suffix=".js",delete=False,encoding="utf-8"); tf.write(m.group(1)); tf.close(); rc=subprocess.call(["node","--check",tf.name]); import os; os.unlink(tf.name); sys.exit(rc)'
	@echo "ok: embedded JS syntax valid"

verify-secrets:
	@if command -v gitleaks >/dev/null 2>&1; then gitleaks git --redact -v; else echo "gitleaks not installed (skipping)"; fi

run:
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) run

clean:
	rm -rf dist
