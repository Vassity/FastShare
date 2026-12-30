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
	@python3 -c 'import os,re,subprocess,sys,tempfile; files=["src/web_page.blood","site/index.html"]; total=0; [((blocks:=re.findall(r"<script(?:\s[^>]*)?>([\s\S]*?)</script>",open(p,encoding="utf-8").read())) or sys.exit("missing script tag in "+p), [((tf:=tempfile.NamedTemporaryFile("w",suffix=".js",delete=False,encoding="utf-8")), tf.write(code), tf.close(), rc:=subprocess.call(["node","--check",tf.name]), os.unlink(tf.name), rc!=0 and sys.exit("JS syntax error in "+p)) for code in blocks], total:=total+len(blocks)) for p in files]; print(f"ok: {total} embedded JS block(s) valid across {len(files)} files")'

verify-secrets:
	@if command -v gitleaks >/dev/null 2>&1; then \
		gitleaks git --redact -v && \
		python3 -c 'import os,shutil,subprocess,sys,tempfile; files=subprocess.check_output(["git","ls-files","-z"]).decode().split("\0"); tmp=tempfile.mkdtemp(prefix="fs_leak_"); \
		[None for f in files if f and os.path.isfile(f) and (os.makedirs(os.path.join(tmp,os.path.dirname(f)),exist_ok=True) or shutil.copy2(f,os.path.join(tmp,f)))]; \
		rc=subprocess.call(["gitleaks","dir","--redact","--no-banner",tmp]); shutil.rmtree(tmp); sys.exit(rc)'; \
	else echo "gitleaks not installed (skipping)"; fi

run:
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) run

clean:
	rm -rf dist
