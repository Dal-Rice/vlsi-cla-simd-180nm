* inv_16_28 lvs reference: inv 16/28, widths in the device lines
.include ../../../part1_cla4/ngspice/tsmc_180nm.txt
.subckt inv_16_28 A Y VDD GND
MN Y A GND GND CMOSN w=1.44u l=0.18u ad=0.648p as=0.648p pd=3.78u ps=3.78u
MP Y A VDD VDD CMOSP w=2.52u l=0.18u ad=1.134p as=1.134p pd=5.94u ps=5.94u
.ends
