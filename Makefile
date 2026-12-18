FACE ?= poster
DEVICE ?= fenix6xpro
DEVICES := fenix6 fenix6pro fenix6s fenix6spro fenix6xpro
KEY ?= $(HOME)/.garmin-ciq/developer_key.der

SDK_CFG := $(HOME)/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg
SDK = $(shell cat "$(SDK_CFG)" 2>/dev/null)
BIN = $(SDK)bin
FACE_DIR := faces/$(FACE)
PRG := bin/$(FACE)-$(DEVICE).prg
TEST_PRG := bin/$(FACE)-$(DEVICE)-test.prg

DIGIT_CHARS := 0123456789
SMALL_CHARS := 0123456789 %:-ABCDEFGHIJLMNOPRSTUVWY

.PHONY: build build-all sim test fonts preset install key sdk-check key-check

sdk-check:
	@test -n "$(SDK)" && test -x "$(BIN)/monkeyc" || { echo "Connect IQ SDK not found: open ~/Applications/SdkManager.app, sign in, download the latest SDK and the fenix 6 devices, then click Use as SDK"; exit 1; }

key-check:
	@test -f "$(KEY)" || { echo "Developer key missing at $(KEY): run make key"; exit 1; }

key:
	@test ! -e "$(KEY)" || { echo "$(KEY) already exists; refusing to overwrite"; exit 1; }
	mkdir -p "$(dir $(KEY))"
	openssl genrsa -out "$(dir $(KEY))developer_key.pem" 4096
	openssl pkcs8 -topk8 -inform PEM -outform DER -in "$(dir $(KEY))developer_key.pem" -out "$(KEY)" -nocrypt
	chmod 600 "$(dir $(KEY))developer_key.pem" "$(KEY)"

build: sdk-check key-check
	mkdir -p bin
	"$(BIN)/monkeyc" -d $(DEVICE) -f $(FACE_DIR)/monkey.jungle -o $(PRG) -y "$(KEY)" -w

build-all:
	@for d in $(DEVICES); do $(MAKE) --no-print-directory build DEVICE=$$d || exit 1; done

sim: build
	@pgrep -f "ConnectIQ.app|simulator" >/dev/null || { open "$(BIN)/ConnectIQ.app" 2>/dev/null || "$(BIN)/connectiq" & sleep 4; }
	"$(BIN)/monkeydo" $(PRG) $(DEVICE)

test: sdk-check key-check
	mkdir -p bin
	"$(BIN)/monkeyc" -d $(DEVICE) -f $(FACE_DIR)/monkey.jungle -o $(TEST_PRG) -y "$(KEY)" --unit-test
	@pgrep -f "ConnectIQ.app|simulator" >/dev/null || { open "$(BIN)/ConnectIQ.app" 2>/dev/null || "$(BIN)/connectiq" & sleep 4; }
	@"$(BIN)/monkeydo" $(TEST_PRG) $(DEVICE) -t | tee bin/test-output.txt; grep -q "^PASSED" bin/test-output.txt

fonts:
	@for size in 240 260 280; do \
		digits=$$(( size * 31 / 100 )); small=$$(( size * 6 / 100 )); \
		uv run --script tools/make_font.py --ttf fonts/BarlowCondensed-Black.ttf --cap $$digits --chars "$(DIGIT_CHARS)" --tabular --out $(FACE_DIR)/resources-round-$${size}x$${size}/fonts/digits || exit 1; \
		uv run --script tools/make_font.py --ttf fonts/BarlowCondensed-Bold.ttf --cap $$small --chars "$(SMALL_CHARS)" --out $(FACE_DIR)/resources-round-$${size}x$${size}/fonts/small || exit 1; \
	done

preset:
	uv run --script tools/make_preset.py $(FACE_DIR)/settings.json $(FACE_DIR)/source/DevPreset.mc

install: preset build
	tools/install_mtp.sh $(PRG) $(FACE)
