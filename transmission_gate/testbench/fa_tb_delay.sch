v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 490 -1780 630 -1780 {lab=A}
N 930 -1780 1070 -1780 {lab=Sum}
N 430 -1780 490 -1780 {lab=A}
N 540 -1760 630 -1760 {lab=B}
N 550 -1760 550 -1650 {lab=B}
N 620 -1740 630 -1740 {lab=Cin}
N 590 -1740 620 -1740 {lab=Cin}
N 600 -1740 600 -1680 {lab=Cin}
N 600 -1720 630 -1720 {lab=Cin}
N 350 -1640 350 -1580 {lab=0}
N 350 -1580 600 -1580 {lab=0}
N 550 -1590 550 -1580 {lab=0}
N 600 -1620 600 -1580 {lab=0}
N 930 -1760 1020 -1760 {lab=Cout}
N 630 -1700 630 -1580 {lab=0}
N 600 -1580 630 -1580 {lab=0}
N 960 -1780 960 -1720 {lab=Sum}
N 1010 -1760 1010 -1680 {lab=Cout}
C {opin.sym} 1020 -1760 0 0 {name=p9 lab=Cout}
C {ipin.sym} 430 -1780 0 0 {name=p10 lab=A}
C {ipin.sym} 540 -1760 0 0 {name=p11 lab=B}
C {ipin.sym} 590 -1740 0 0 {name=p12 lab=Cin}
C {opin.sym} 1060 -1780 0 0 {name=p6 lab=Sum}
C {vsource.sym} 460 -1750 0 0 {name=VA value=1.8
savecurrent=false}
C {gnd.sym} 460 -1720 0 0 {name=l1 lab=GND}
C {code_shown.sym} 430 -2070 0 0 {name="sim" only_toplevel=false value="
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt

.control
tran 1p 20n
meas tran tpdr trig v(b) val=0.9 fall=2 targ v(sum) val=0.9 rise=2
meas tran tpdf trig v(b) val=0.9 rise=2 targ v(sum) val=0.9 fall=2
let tpd = (tpdr + tpdf) / 2
print tpd
.endc
"}
C {vsource.sym} 550 -1620 0 0 {name=VB value="PULSE 0 1.8 0 50p 50p 2n 4n" 
 savecurrent=false}
C {vsource.sym} 350 -1670 0 0 {name=V1 value=1.8
 savecurrent=false}
C {vdd.sym} 350 -1700 0 0 {name=l13 lab=VDD}
C {vsource.sym} 600 -1650 0 0 {name=VCin value=0
 savecurrent=false}
C {gnd.sym} 350 -1580 0 0 {name=l2 lab=0}
C {capa.sym} 960 -1690 0 0 {name=C1
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {capa.sym} 1010 -1650 0 0 {name=C2
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 960 -1660 0 0 {name=l3 lab=0}
C {gnd.sym} 1010 -1620 0 0 {name=l4 lab=0}
C {/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/schematic/fulladder.sym} 780 -1740 0 0 {name=x1}
