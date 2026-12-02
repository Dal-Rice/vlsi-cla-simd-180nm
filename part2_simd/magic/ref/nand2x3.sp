* nand2x3 lvs reference: nand2 3x (three 8+8 stacks), widths in the device lines
.include ../../../part1_cla4/ngspice/tsmc_180nm.txt
.subckt nand2x3 A B Y VDD GND
MNA1 Y A x1 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB1 x1 B GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNA2 Y A x2 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB2 x2 B GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNA3 Y A x3 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB3 x3 B GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MPA Y A VDD VDD CMOSP w=1.89u l=0.18u ad=0.8505p as=0.8505p pd=4.68u ps=4.68u
MPB Y B VDD VDD CMOSP w=1.89u l=0.18u ad=0.8505p as=0.8505p pd=4.68u ps=4.68u
.ends
