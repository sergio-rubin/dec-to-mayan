GHDL ?= ghdl
GHDL_FLAGS := --std=08 --workdir=build/ghdl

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

.PHONY: all analyze test synth diagrams clean program-sram program-flash

all: test

build/ghdl:
	mkdir -p $@

analyze: build/ghdl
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

synth: analyze
	$(GHDL) synth $(GHDL_FLAGS) --out=verilog dec_to_mayan_top > build/dec_to_mayan_top.v

diagrams:
	@for source in docs/diagramas_logicos/*.dot; do \
		base="$${source%.dot}"; \
		dot -Tsvg "$$source" -o "$$base.svg"; \
		dot -Tpng -Gdpi=180 "$$source" -o "$$base.png"; \
		dot -Tpdf "$$source" -o "$$base.pdf"; \
	done

program-sram:
	openFPGALoader -b tangnano1k impl/pnr/dec_to_mayan.fs

program-flash:
	openFPGALoader -b tangnano1k -f impl/pnr/dec_to_mayan.fs

clean:
	rm -rf build
