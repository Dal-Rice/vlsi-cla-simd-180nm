* nand2 lvs reference: nand2 1x, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt nand2 A B Y VDD GND
MNA Y A x GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB x B GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MPA Y A VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
MPB Y B VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
.ends
