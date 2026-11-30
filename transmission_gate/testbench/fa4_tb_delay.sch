v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 840 -530 840 -450 {lab=#net1}
N 520 -450 840 -450 {lab=#net1}
N 840 -400 840 -320 {lab=#net2}
N 520 -320 840 -320 {lab=#net2}
N 840 -270 840 -180 {lab=#net3}
N 520 -180 840 -180 {lab=#net3}
N 840 -550 890 -550 {lab=Sum0}
N 840 -420 890 -420 {lab=Sum1}
N 840 -290 900 -290 {lab=Sum2}
N 840 -160 910 -160 {lab=Sum3}
N 840 -140 910 -140 {lab=Cout}
N 420 -530 540 -530 {lab=B0}
N 420 -400 540 -400 {lab=B1}
N 420 -270 540 -270 {lab=B2}
N 420 -140 540 -140 {lab=B3}
N 420 -550 540 -550 {lab=A0}
N 420 -510 540 -510 {lab=Cin}
N 420 -420 540 -420 {lab=A1}
N 420 -290 540 -290 {lab=A2}
N 420 -160 540 -160 {lab=A3}
N 520 -450 520 -380 {lab=#net1}
N 520 -380 540 -380 {lab=#net1}
N 520 -320 520 -250 {lab=#net2}
N 520 -250 540 -250 {lab=#net2}
N 520 -180 520 -120 {lab=#net3}
N 520 -120 540 -120 {lab=#net3}
N 500 -80 540 -80 {lab=0}
N 500 -470 500 -80 {lab=0}
N 500 -470 540 -470 {lab=0}
N 500 -210 540 -210 {lab=0}
N 290 -490 540 -490 {lab=VDD}
N 510 -360 540 -360 {lab=VDD}
N 510 -490 510 -360 {lab=VDD}
N 510 -360 510 -100 {lab=VDD}
N 510 -100 540 -100 {lab=VDD}
N 510 -230 540 -230 {lab=VDD}
N 500 -340 540 -340 {lab=0}
C {vsource.sym} 290 -460 0 0 {name=VDD value=1.8 savecurrent=false}
C {vdd.sym} 290 -490 0 0 {name=l1 lab=VDD}
C {gnd.sym} 290 -430 0 0 {name=l2 lab=0}
C {code_shown.sym} 1530 -510 0 0 {name=tran only_toplevel=false value="
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include /home/dat02/projects/cmos-full-adder-sky130/transmission_gate/layout/fulladder_4bit_pex.spice
Va0  a0  0 0
Va1  a1  0 0
Va2  a2  0 0
Va3  a3  0 0

Vb0  b0  0 1.8
Vb1  b1  0 1.8
Vb2  b2  0 1.8
Vb3  b3  0 1.8

Vcin cin 0 pulse(0 1.8 0 50p 50p 2n 4n)

.tran 1p 20n

.meas tran tpdr_cin_cout trig v(cin) val=0.9 rise=1 targ v(cout) val=0.9 rise=1
.meas tran tpdf_cin_cout trig v(cin) val=0.9 fall=1 targ v(cout) val=0.9 fall=1
"}
C {opin.sym} 890 -550 0 0 {name=p16 lab=Sum0}
C {opin.sym} 890 -420 0 0 {name=p10 lab=Sum1}
C {opin.sym} 900 -290 0 0 {name=p11 lab=Sum2}
C {opin.sym} 910 -160 0 0 {name=p12 lab=Sum3}
C {opin.sym} 910 -140 0 0 {name=p13 lab=Cout}
C {ipin.sym} 420 -550 0 0 {name=p14 lab=A0}
C {ipin.sym} 420 -530 0 0 {name=p1 lab=B0}
C {ipin.sym} 420 -510 0 0 {name=p2 lab=Cin}
C {ipin.sym} 420 -420 0 0 {name=p3 lab=A1}
C {ipin.sym} 420 -400 0 0 {name=p4 lab=B1}
C {ipin.sym} 420 -270 0 0 {name=p5 lab=B2}
C {ipin.sym} 420 -290 0 0 {name=p6 lab=A2}
C {ipin.sym} 420 -140 0 0 {name=p7 lab=B3}
C {ipin.sym} 420 -160 0 0 {name=p8 lab=A3}
C {gnd.sym} 500 -80 0 0 {name=l3 lab=0}
C {capa.sym} 870 -520 0 0 {name=C1
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 870 -490 0 0 {name=l4 lab=0}
C {capa.sym} 870 -390 0 0 {name=C2
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 870 -360 0 0 {name=l5 lab=0}
C {capa.sym} 880 -260 0 0 {name=C3
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 880 -230 0 0 {name=l6 lab=0}
C {capa.sym} 850 -130 0 0 {name=C4
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 850 -100 0 0 {name=l7 lab=0}
C {capa.sym} 900 -110 0 0 {name=C5
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 900 -80 0 0 {name=l8 lab=0}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 690 -510 0 0 {name=x1}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 690 -380 0 0 {name=x2}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 690 -250 0 0 {name=x3}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 690 -120 0 0 {name=x4}
