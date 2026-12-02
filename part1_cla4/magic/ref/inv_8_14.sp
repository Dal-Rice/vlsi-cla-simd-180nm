* inv_8_14 lvs reference: inv 8/14, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt inv_8_14 A Y VDD GND
MN Y A GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MP Y A VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
.ends
