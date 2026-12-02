#!/usr/bin/env bash
# compile and run both testbenches (iverilog), 'wave' also opens gtkwave
set -e
cd "$(dirname "$0")"
command -v iverilog >/dev/null || { echo "iverilog not found (sudo dnf install iverilog / sudo apt install iverilog)"; exit 1; }
iverilog -g2005 -Wall -I . -o tb_cla4.vvp tb_cla4.v
vvp -n tb_cla4.vvp | tee tb_cla4.log
iverilog -g2005 -Wall -I . -o tb_simd8.vvp tb_simd8.v
vvp -n tb_simd8.vvp | tee tb_simd8.log
grep -q "^PASS" tb_cla4.log && grep -q "^PASS" tb_simd8.log && echo "both testbenches PASS"
if [ "$1" = "wave" ]; then
  gtkwave tb_cla4.vcd tb_cla4.gtkw &
  gtkwave tb_simd8.vcd tb_simd8.gtkw &
fi
