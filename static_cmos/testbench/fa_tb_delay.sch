v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 180 130 340 130 {lab=A}
N 180 130 180 170 {lab=A}
N 230 150 340 150 {lab=B}
N 230 150 230 240 {lab=B}
N 230 240 230 250 {lab=B}
N 270 330 270 340 {lab=Cin}
N 70 230 70 280 {lab=VDD}
N 70 220 70 230 {lab=VDD}
N 70 340 70 440 {lab=0}
N 70 400 270 400 {lab=0}
N 230 310 230 400 {lab=0}
N 180 230 180 400 {lab=0}
N 70 90 340 90 {lab=VDD}
N 70 90 70 220 {lab=VDD}
N 110 110 340 110 {lab=0}
N 110 110 110 400 {lab=0}
N 640 90 690 90 {lab=Sum}
N 640 110 690 110 {lab=Cout}
N 270 170 340 170 {lab=Cin}
N 270 170 270 330 {lab=Cin}
N 690 110 780 110 {lab=Cout}
N 690 90 790 90 {lab=Sum}
N 740 90 740 180 {lab=Sum}
N 700 110 700 150 {lab=Cout}
C {vsource.sym} 70 310 0 0 {name=V1 value=1.8 savecurrent=false}
C {vsource.sym} 180 200 0 0 {name=VA value=1.8 savecurrent=false}
C {vsource.sym} 230 280 0 0 {name=VB value="PULSE 0 1.8 0 50p 50p 2n 4n" savecurrent=false}
C {vsource.sym} 270 370 0 0 {name=VCin value=1.8 savecurrent=false}
C {gnd.sym} 70 440 0 0 {name=l1 lab=0}
C {opin.sym} 780 110 0 0 {name=p1 lab=Cout
}
C {opin.sym} 790 90 0 0 {name=p2 lab=Sum
}
C {lab_pin.sym} 180 130 0 0 {name=p3 sig_type=std_logic lab=A}
C {lab_pin.sym} 230 150 0 0 {name=p4 sig_type=std_logic lab=B}
C {lab_pin.sym} 270 170 0 0 {name=p5 sig_type=std_logic lab=Cin}
C {code_shown.sym} 840 80 0 0 {name=s1 only_toplevel=false value="
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt

.control
	tran 1p 10n
	meas tran tpdr trig v(b) val=0.9 rise=1 targ v(sum) val=0.9 rise=1
	meas tran tpdf trig v(b) val=0.9 fall=1 targ v(sum) val=0.9 fall=1
	let tpd = (tpdr + tpdf) / 2
	print tpd
.endc
"}
C {lab_pin.sym} 70 90 0 0 {name=p6 sig_type=std_logic lab=VDD}
C {/home/dat02/projects/cmos-full-adder-sky130/static_cmos/schematic/fulladder.sym} 490 130 0 0 {name=x1}
C {capa.sym} 700 180 0 0 {name=C1
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 700 210 0 0 {name=l2 lab=0}
C {capa.sym} 740 210 0 0 {name=C2
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 740 240 0 0 {name=l3 lab=0}
