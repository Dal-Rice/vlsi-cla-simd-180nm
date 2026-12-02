* oai21rx2 lvs reference: oai21 2x (two 1x in parallel), widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt oai21x2 A B C Y VDD GND
MNA_1 Y A nc_1 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB_1 Y B nc_1 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNC_1 nc_1 C GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MPA_1 Y A pb_1 VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPB_1 pb_1 B VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPC_1 Y C VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
MNA_2 Y A nc_2 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNB_2 Y B nc_2 GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MNC_2 nc_2 C GND GND CMOSN w=0.72u l=0.18u ad=0.324p as=0.324p pd=2.34u ps=2.34u
MPA_2 Y A pb_2 VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPB_2 pb_2 B VDD VDD CMOSP w=1.26u l=0.18u ad=0.567p as=0.567p pd=3.42u ps=3.42u
MPC_2 Y C VDD VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
.ends
