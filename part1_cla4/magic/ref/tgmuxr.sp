* tgmuxr lvs reference: tg mux 1x, widths in the device lines
.include ../../ngspice/tsmc_180nm.txt
.subckt tgmux S SB D1 D0 Y VDD GND
MN1 Y S D1 GND CMOSN w=0.36u l=0.18u ad=0.162p as=0.162p pd=1.62u ps=1.62u
MP1 Y SB D1 VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
MN0 Y SB D0 GND CMOSN w=0.36u l=0.18u ad=0.162p as=0.162p pd=1.62u ps=1.62u
MP0 Y S D0 VDD CMOSP w=0.63u l=0.18u ad=0.2835p as=0.2835p pd=2.16u ps=2.16u
.ends
