v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 560 -570 560 -490 {lab=#net1}
N 240 -490 560 -490 {lab=#net1}
N 560 -440 560 -360 {lab=#net2}
N 240 -360 560 -360 {lab=#net2}
N 560 -310 560 -220 {lab=#net3}
N 240 -220 560 -220 {lab=#net3}
N 560 -590 610 -590 {lab=Sum0}
N 560 -460 610 -460 {lab=Sum1}
N 560 -330 620 -330 {lab=Sum2}
N 560 -200 630 -200 {lab=Sum3}
N 560 -180 630 -180 {lab=Cout}
N 140 -570 260 -570 {lab=B0}
N 140 -440 260 -440 {lab=B1}
N 140 -310 260 -310 {lab=B2}
N 140 -180 260 -180 {lab=B3}
N 140 -590 260 -590 {lab=A0}
N 140 -550 260 -550 {lab=Cin}
N 140 -460 260 -460 {lab=A1}
N 140 -330 260 -330 {lab=A2}
N 140 -200 260 -200 {lab=A3}
N 240 -490 240 -420 {lab=#net1}
N 240 -420 260 -420 {lab=#net1}
N 240 -360 240 -290 {lab=#net2}
N 240 -290 260 -290 {lab=#net2}
N 240 -220 240 -160 {lab=#net3}
N 240 -160 260 -160 {lab=#net3}
N 220 -120 260 -120 {lab=0}
N 220 -510 220 -120 {lab=0}
N 220 -510 260 -510 {lab=0}
N 220 -250 260 -250 {lab=0}
N 10 -530 260 -530 {lab=VDD}
N 230 -400 260 -400 {lab=VDD}
N 230 -530 230 -400 {lab=VDD}
N 230 -400 230 -140 {lab=VDD}
N 230 -140 260 -140 {lab=VDD}
N 230 -270 260 -270 {lab=VDD}
N 220 -380 260 -380 {lab=0}
C {vsource.sym} 10 -500 0 0 {name=VDD value=1.8 savecurrent=false}
C {vdd.sym} 10 -530 0 0 {name=l1 lab=VDD}
C {gnd.sym} 10 -470 0 0 {name=l2 lab=0}
C {opin.sym} 610 -590 0 0 {name=p16 lab=Sum0}
C {opin.sym} 610 -460 0 0 {name=p10 lab=Sum1}
C {opin.sym} 620 -330 0 0 {name=p11 lab=Sum2}
C {opin.sym} 630 -200 0 0 {name=p12 lab=Sum3}
C {opin.sym} 630 -180 0 0 {name=p13 lab=Cout}
C {ipin.sym} 140 -590 0 0 {name=p14 lab=A0}
C {ipin.sym} 140 -570 0 0 {name=p1 lab=B0}
C {ipin.sym} 140 -550 0 0 {name=p2 lab=Cin}
C {ipin.sym} 140 -460 0 0 {name=p3 lab=A1}
C {ipin.sym} 140 -440 0 0 {name=p4 lab=B1}
C {ipin.sym} 140 -310 0 0 {name=p5 lab=B2}
C {ipin.sym} 140 -330 0 0 {name=p6 lab=A2}
C {ipin.sym} 140 -180 0 0 {name=p7 lab=B3}
C {ipin.sym} 140 -200 0 0 {name=p8 lab=A3}
C {gnd.sym} 220 -120 0 0 {name=l3 lab=0}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 410 -550 0 0 {name=x1}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 410 -420 0 0 {name=x2}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 410 -290 0 0 {name=x3}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 410 -160 0 0 {name=x4}
C {code_shown.sym} 740 -610 0 0 {name=tran only_toplevel=false value="
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
Va0  a0  0 pulse(0 1.8 1n   100p 100p 0.8n   2n)
Va1  a1  0 pulse(0 1.8 2n   100p 100p 1.8n   4n)
Va2  a2  0 pulse(0 1.8 4n   100p 100p 3.8n   8n)
Va3  a3  0 pulse(0 1.8 8n   100p 100p 7.8n   16n)
Vb0  b0  0 pulse(0 1.8 16n  100p 100p 15.8n  32n)
Vb1  b1  0 pulse(0 1.8 32n  100p 100p 31.8n  64n)
Vb2  b2  0 pulse(0 1.8 64n  100p 100p 63.8n  128n)
Vb3  b3  0 pulse(0 1.8 128n 100p 100p 127.8n 256n)
Vcin cin 0 pulse(0 1.8 256n 100p 100p 255.8n 512n)
.tran 10p 512n
.control
run
plot v(Cin) v(a3)-2 v(a2)-4 v(a1)-6 v(a0)-8 v(b3)-10 v(b2)-12 v(b1)-14 v(b0)-16 v(sum3)-18 v(sum2)-20 v(sum1)-22 v(sum0)-24 v(cout)-26
.endc
"}
