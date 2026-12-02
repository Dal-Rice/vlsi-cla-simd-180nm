* oai21r lvs reference: oai21 1x, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt oai21 A B C Y VDD GND
MNA Y A nc GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB Y B nc GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNC nc C GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MPA Y A pb VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPB pb B VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPC Y C VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
.ends
