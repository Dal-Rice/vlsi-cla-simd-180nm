* inv1x lvs reference: inv 4/7, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt inv1x A Y VDD GND
MN Y A GND GND CMOSN w=0.36u l=0.18u ad=0.162p as=0.162p pd=1.62u ps=1.62u
MP Y A VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
.ends
