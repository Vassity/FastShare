BLOOD ?= $(HOME)/.blood/bin/blood
BLOOD_CC := $(PWD)/scripts/blood-cc
WGPU_CC := $(PWD)/scripts/wgpu-cc

.PHONY: test check lint build build-gpu run clean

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

run:
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) run

clean:
	rm -rf dist
