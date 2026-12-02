* invload lvs reference: load inv 10/20, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt invload A Y VDD GND
MN Y A GND GND CMOSN w=0.9u l=0.18u ad=0.405p as=0.405p pd=2.7u ps=2.7u
MP Y A VDD VDD CMOSP w=1.8u l=0.18u ad=0.81p as=0.81p pd=4.5u ps=4.5u
.ends
