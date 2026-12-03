GHDL ?= $(or $(shell command -v ghdl 2>/dev/null),$(wildcard ../contador_fpga/.tools/ghdl/bin/ghdl))
GHDL_FLAGS := --std=08 --workdir=build/ghdl
TOOL_BIN := $(abspath ../contador_fpga/.venv/bin)
TOOL_PYTHON ?= $(TOOL_BIN)/python
export XDG_CACHE_HOME := $(abspath build/cache)

.DELETE_ON_ERROR:

RTL := \
	src/dec_to_mayan_pkg.vhd \
	src/keypad_4x4.vhd \
	src/decimal_entry.vhd \
	src/decimal_to_mayan.vhd \
	src/mayan_decoder.vhd \
	src/dec_to_mayan_top.vhd

TESTBENCHES := \
	tb_mayan_decoder \
	tb_decimal_to_mayan \
	tb_decimal_entry \
	tb_keypad_4x4 \
	tb_dec_to_mayan_top

.PHONY: all analyze test synth bitstream detect diagrams clean program-sram program-flash diagnostic-test diagnostic-bitstream diagnostic-sram diagnostic-flash led-sequence-test led-sequence-bitstream led-sequence-sram led-sequence-flash

all: test

build/ghdl:
	mkdir -p $@

analyze: build/ghdl
	@test -n "$(GHDL)" || { echo "Falta GHDL: instálalo o ejecuta make test GHDL=/ruta/a/ghdl"; exit 1; }
	$(GHDL) -a $(GHDL_FLAGS) $(RTL) \
		sim/tb_mayan_decoder.vhd \
		sim/tb_decimal_to_mayan.vhd \
		sim/tb_decimal_entry.vhd \
		sim/tb_keypad_4x4.vhd \
		sim/tb_dec_to_mayan_top.vhd

test: analyze
	@set -e; for tb in $(TESTBENCHES); do \
		$(GHDL) -e $(GHDL_FLAGS) $$tb; \
		$(GHDL) -r $(GHDL_FLAGS) $$tb --assert-level=error --ieee-asserts=disable-at-0; \
	done

synth: build/dec_to_mayan_top.v

build/dec_to_mayan_top.v: analyze
	$(GHDL) synth $(GHDL_FLAGS) --out=verilog dec_to_mayan_top > $@

build/synth.json: build/dec_to_mayan_top.v
	@test -x $(TOOL_PYTHON) -a -f $(TOOL_BIN)/yowasp-yosys || { echo "Falta YoWASP Yosys en $(TOOL_BIN)"; exit 1; }
	$(TOOL_PYTHON) $(TOOL_BIN)/yowasp-yosys -q -p 'read_verilog $<; synth_gowin -top dec_to_mayan_top -json $@'

build/pnr.json: build/synth.json constraints/tang_nano_1k.cst
	@test -x $(TOOL_PYTHON) -a -f $(TOOL_BIN)/yowasp-nextpnr-himbaechel-gowin || { echo "Falta YoWASP nextpnr en $(TOOL_BIN)"; exit 1; }
	$(TOOL_PYTHON) $(TOOL_BIN)/yowasp-nextpnr-himbaechel-gowin --json $< --write $@ --device GW1NZ-LV1QN48C6/I5 --vopt family=GW1NZ-1 --vopt cst=constraints/tang_nano_1k.cst

build/dec_to_mayan.fs: build/pnr.json
	@test -x $(TOOL_PYTHON) -a -f $(TOOL_BIN)/gowin_pack || { echo "Falta gowin_pack en $(TOOL_BIN)"; exit 1; }
	$(TOOL_PYTHON) $(TOOL_BIN)/gowin_pack -d GW1NZ-1 -o $@ $<

bitstream: build/dec_to_mayan.fs

diagnostic-test: build/ghdl
	$(GHDL) -a $(GHDL_FLAGS) src/dec_to_mayan_pkg.vhd src/keypad_4x4.vhd src/decimal_entry.vhd src/keypad_diagnostic_top.vhd sim/tb_keypad_diagnostic_top.vhd
	$(GHDL) -r $(GHDL_FLAGS) tb_keypad_diagnostic_top --assert-level=error --ieee-asserts=disable-at-0

build/diagnostic.v: src/dec_to_mayan_pkg.vhd src/keypad_4x4.vhd src/decimal_entry.vhd src/keypad_diagnostic_top.vhd | build/ghdl
	$(GHDL) --synth --std=08 --out=verilog $^ -e keypad_diagnostic_top > $@

build/diagnostic_synth.json: build/diagnostic.v
	$(TOOL_PYTHON) $(TOOL_BIN)/yowasp-yosys -q -p 'read_verilog $<; synth_gowin -top keypad_diagnostic_top -json $@'

build/diagnostic_pnr.json: build/diagnostic_synth.json constraints/tang_nano_1k.cst
	$(TOOL_PYTHON) $(TOOL_BIN)/yowasp-nextpnr-himbaechel-gowin --json $< --write $@ --device GW1NZ-LV1QN48C6/I5 --vopt family=GW1NZ-1 --vopt cst=constraints/tang_nano_1k.cst

build/diagnostic.fs: build/diagnostic_pnr.json
	$(TOOL_PYTHON) $(TOOL_BIN)/gowin_pack -d GW1NZ-1 -o $@ $<

diagnostic-bitstream: diagnostic-test build/diagnostic.fs

diagnostic-sram: diagnostic-bitstream detect
	openFPGALoader -b tangnano1k --freq 1000000 build/diagnostic.fs

diagnostic-flash: diagnostic-bitstream detect
	openFPGALoader -b tangnano1k --freq 1000000 -f build/diagnostic.fs

led-sequence-test: build/ghdl
	$(GHDL) -a $(GHDL_FLAGS) src/dec_to_mayan_pkg.vhd src/led_sequence_top.vhd sim/tb_led_sequence_top.vhd
	$(GHDL) -r $(GHDL_FLAGS) tb_led_sequence_top --assert-level=error

build/led_sequence.v: src/dec_to_mayan_pkg.vhd src/led_sequence_top.vhd | build/ghdl
	$(GHDL) --synth --std=08 --out=verilog $^ -e led_sequence_top > $@

build/led_sequence_synth.json: build/led_sequence.v
	$(TOOL_PYTHON) $(TOOL_BIN)/yowasp-yosys -q -p 'read_verilog $<; synth_gowin -top led_sequence_top -json $@'

build/led_sequence_pnr.json: build/led_sequence_synth.json constraints/tang_nano_1k.cst
	$(TOOL_PYTHON) $(TOOL_BIN)/yowasp-nextpnr-himbaechel-gowin --json $< --write $@ --device GW1NZ-LV1QN48C6/I5 --vopt family=GW1NZ-1 --vopt cst=constraints/tang_nano_1k.cst

build/led_sequence.fs: build/led_sequence_pnr.json
	$(TOOL_PYTHON) $(TOOL_BIN)/gowin_pack -d GW1NZ-1 -o $@ $<

led-sequence-bitstream: led-sequence-test build/led_sequence.fs

led-sequence-sram: led-sequence-bitstream detect
	openFPGALoader -b tangnano1k --freq 1000000 build/led_sequence.fs

led-sequence-flash: led-sequence-bitstream detect
	openFPGALoader -b tangnano1k --freq 1000000 -f build/led_sequence.fs

detect:
	@result=$$(openFPGALoader -b tangnano1k --freq 1000000 --detect 2>&1); \
	printf '%s\n' "$$result"; \
	printf '%s\n' "$$result" | rg -q '^index 0:' || { echo "No se detectó la FPGA por JTAG; revisa alimentación y cable USB."; exit 1; }

diagrams:
	@for source in docs/diagramas_logicos/*.dot; do \
		base="$${source%.dot}"; \
		dot -Tsvg "$$source" -o "$$base.svg"; \
		dot -Tpng -Gdpi=180 "$$source" -o "$$base.png"; \
		dot -Tpdf "$$source" -o "$$base.pdf"; \
	done

program-sram: bitstream detect
	openFPGALoader -b tangnano1k --freq 1000000 build/dec_to_mayan.fs

program-flash: bitstream detect
	openFPGALoader -b tangnano1k --freq 1000000 -f build/dec_to_mayan.fs

clean:
	rm -rf build
