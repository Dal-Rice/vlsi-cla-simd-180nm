* flop_ab lvs reference: tspc flop, inv1 16/28 (q) + inv2 4/7 (qn), widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt flop_ab D CLK Q QN VDD GND
MP1A n1 D VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MP1B X CLK n1 VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MN1 X D GND GND CMOSN w=0.36u l=0.18u ad=0.162p as=0.162p pd=1.62u ps=1.62u
MP2 Y CLK VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
MN2A Y X n2 GND CMOSN w=1.08u l=0.18u ad=0.486p as=0.486p pd=3.06u ps=3.06u
MN2B n2 CLK GND GND CMOSN w=1.08u l=0.18u ad=0.486p as=0.486p pd=3.06u ps=3.06u
MP3 QB Y VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MN3A QB CLK n3 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MN3B n3 Y GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNO1 Q QB GND GND CMOSN w=1.44u l=0.18u ad=0.648p as=0.648p pd=3.78u ps=3.78u
MPO1 Q QB VDD VDD CMOSP w=2.52u l=0.18u ad=1.134p as=1.134p pd=5.94u ps=5.94u
MNO2 QN Q GND GND CMOSN w=0.36u l=0.18u ad=0.162p as=0.162p pd=1.62u ps=1.62u
MPO2 QN Q VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
.ends
