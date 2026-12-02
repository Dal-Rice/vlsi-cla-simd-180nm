* aoi21r lvs reference: aoi21 1x, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt aoi21 A B C Y VDD GND
MNA Y A na GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB na B GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNC Y C GND GND CMOSN w=0.36u l=0.18u ad=0.162p as=0.162p pd=1.62u ps=1.62u
MPC pc C VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPA Y A pc VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPB Y B pc VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
.ends
