* nor2x2 lvs reference: nor2 2x (two 14+14 pmos stacks), widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt nor2x2 A B Y VDD GND
MNA Y A GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB Y B GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MPA1 Y A pb1 VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPB1 pb1 B VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPA2 Y A pb2 VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPB2 pb2 B VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
.ends
