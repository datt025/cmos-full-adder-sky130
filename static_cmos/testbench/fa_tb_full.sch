v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 360 -1020 520 -1020 {lab=A}
N 360 -1020 360 -980 {lab=A}
N 410 -1000 520 -1000 {lab=B}
N 410 -1000 410 -910 {lab=B}
N 410 -910 410 -900 {lab=B}
N 450 -820 450 -810 {lab=Cin}
N 250 -920 250 -870 {lab=VDD}
N 250 -930 250 -920 {lab=VDD}
N 250 -810 250 -710 {lab=0}
N 250 -750 450 -750 {lab=0}
N 410 -840 410 -750 {lab=0}
N 360 -920 360 -750 {lab=0}
N 250 -1060 520 -1060 {lab=VDD}
N 250 -1060 250 -930 {lab=VDD}
N 290 -1040 520 -1040 {lab=0}
N 290 -1040 290 -750 {lab=0}
N 820 -1060 870 -1060 {lab=Sum}
N 820 -1040 870 -1040 {lab=Cout}
N 450 -980 520 -980 {lab=Cin}
N 450 -980 450 -820 {lab=Cin}
N 870 -1060 900 -1060 {lab=Sum}
N 900 -1060 900 -1050 {lab=Sum}
N 870 -1040 870 -1010 {lab=Cout}
N 900 -1060 970 -1060 {lab=Sum}
N 870 -1040 960 -1040 {lab=Cout}
C {vsource.sym} 250 -840 0 0 {name=VDD value=1.8 savecurrent=false}
C {vsource.sym} 360 -950 0 0 {name=VA value="PWL(
+ 0n 0 14n 0 14.05n 1.8 16n 1.8 16.05n 0 18n 0 18.05n 1.8 20n 1.8 20.05n 0 22n 0
+ 22.05n 1.8 24n 1.8 24.05n 0 26n 0 26.05n 1.8 28n 1.8 28.05n 0 38n 0 38.05n 1.8 40n 1.8
+ 40.05n 0 42n 0 42.05n 1.8 44n 1.8 44.05n 0 46n 0 46.05n 1.8 48n 1.8 48.05n 0 50n 0
+ 50.05n 1.8 52n 1.8 52.05n 0 58n 0 58.05n 1.8 60n 1.8 60.05n 0 62n 0 62.05n 1.8 64n 1.8
+ 64.05n 0 66n 0 66.05n 1.8 68n 1.8 68.05n 0 70n 0 70.05n 1.8 72n 1.8 72.05n 0 74n 0
+ 74.05n 1.8 76n 1.8 76.05n 0 78n 0 78.05n 1.8 80n 1.8 80.05n 0 82n 0 82.05n 1.8 84n 1.8
+ 84.05n 0 86n 0 86.05n 1.8 112n 1.8 112.05n 0 114n 0)" savecurrent=false}
C {vsource.sym} 410 -870 0 0 {name=VB value="PWL(
+ 0n 0 6n 0 6.05n 1.8 8n 1.8 8.05n 0 10n 0 10.05n 1.8 12n 1.8 12.05n 0 22n 0 22.05n 1.8
+ 24n 1.8 24.05n 0 26n 0 26.05n 1.8 28n 1.8 28.05n 0 30n 0 30.05n 1.8 32n 1.8 32.05n 0
+ 34n 0 34.05n 1.8 36n 1.8 36.05n 0 46n 0 46.05n 1.8 48n 1.8 48.05n 0 50n 0 50.05n 1.8
+ 58n 1.8 58.05n 0 60n 0 60.05n 1.8 62n 1.8 62.05n 0 64n 0 64.05n 1.8 74n 1.8 74.05n 0
+ 76n 0 76.05n 1.8 78n 1.8 78.05n 0 80n 0 80.05n 1.8 88n 1.8 88.05n 0 94n 0 94.05n 1.8
+ 96n 1.8 96.05n 0 98n 0 98.05n 1.8 100n 1.8 100.05n 0 102n 0 102.05n 1.8 104n 1.8
+ 104.05n 0 106n 0 106.05n 1.8 112n 1.8 112.05n 0 114n 0)" savecurrent=false}
C {vsource.sym} 450 -780 0 0 {name=VCin value="PWL(
+ 0n 0 2n 0 2.05n 1.8 4n 1.8 4.05n 0 10n 0 10.05n 1.8 12n 1.8 12.05n 0 18n 0 18.05n 1.8
+ 20n 1.8 20.05n 0 26n 0 26.05n 1.8 30n 1.8 30.05n 0 32n 0 32.05n 1.8 38n 1.8 38.05n 0
+ 40n 0 40.05n 1.8 46n 1.8 46.05n 0 48n 0 48.05n 1.8 52n 1.8 52.05n 0 54n 0 54.05n 1.8
+ 56n 1.8 56.05n 0 62n 0 62.05n 1.8 64n 1.8 64.05n 0 70n 0 70.05n 1.8 74n 1.8 74.05n 0
+ 76n 0 76.05n 1.8 82n 1.8 82.05n 0 84n 0 84.05n 1.8 88n 1.8 88.05n 0 90n 0 90.05n 1.8
+ 92n 1.8 92.05n 0 98n 0 98.05n 1.8 102n 1.8 102.05n 0 104n 0 104.05n 1.8 108n 1.8
+ 108.05n 0 110n 0 110.05n 1.8 112n 1.8 112.05n 0 114n 0)" savecurrent=false}
C {gnd.sym} 250 -710 0 0 {name=l1 lab=0}
C {opin.sym} 960 -1040 0 0 {name=p1 lab=Cout
}
C {opin.sym} 970 -1060 0 0 {name=p2 lab=Sum
}
C {lab_pin.sym} 360 -1020 0 0 {name=p3 sig_type=std_logic lab=A}
C {lab_pin.sym} 410 -1000 0 0 {name=p4 sig_type=std_logic lab=B}
C {lab_pin.sym} 450 -980 0 0 {name=p5 sig_type=std_logic lab=Cin}
C {code_shown.sym} 1120 -1250 0 0 {name=s1 only_toplevel=false value="
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include /home/dat02/projects/cmos-full-adder-sky130/static_cmos/layout/fulladder_pex.spice
.param vdd = 1.98
.temp 27
.tran 10p 114n
* ---- Công suất (sau khi đổi tên Vdd nếu cần) ----
.meas tran iavg AVG i(Vdd) FROM=0 TO=114n
.meas tran pavg PARAM='-iavg*vdd'
.meas tran etot INTEG i(Vdd) FROM=0 TO=114n

* ---- Delay: Sum ----
.meas tran d_sum_LH_000_001 TRIG AT=2.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=2n
.meas tran d_sum_HL_001_000 TRIG AT=4.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=4n
.meas tran d_sum_LH_000_010 TRIG AT=6.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=6n
.meas tran d_sum_HL_010_000 TRIG AT=8.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=8n
.meas tran d_sum_LH_000_100 TRIG AT=14.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=14n
.meas tran d_sum_HL_100_000 TRIG AT=16.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=16n
.meas tran d_sum_LH_000_111 TRIG AT=26.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=26n
.meas tran d_sum_HL_001_011 TRIG AT=34.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=34n
.meas tran d_sum_LH_011_001 TRIG AT=36.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=36n
.meas tran d_sum_HL_001_101 TRIG AT=42.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=42n
.meas tran d_sum_LH_101_001 TRIG AT=44.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=44n
.meas tran d_sum_HL_001_110 TRIG AT=46.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=46n
.meas tran d_sum_LH_110_001 TRIG AT=48.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=48n
.meas tran d_sum_HL_010_011 TRIG AT=54.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=54n
.meas tran d_sum_LH_011_010 TRIG AT=56.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=56n
.meas tran d_sum_HL_010_101 TRIG AT=62.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=62n
.meas tran d_sum_LH_101_010 TRIG AT=64.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=64n
.meas tran d_sum_HL_010_110 TRIG AT=66.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=66n
.meas tran d_sum_LH_110_010 TRIG AT=68.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=68n
.meas tran d_sum_HL_111_011 TRIG AT=72.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=72n
.meas tran d_sum_LH_011_100 TRIG AT=74.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=74n
.meas tran d_sum_HL_100_011 TRIG AT=76.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=76n
.meas tran d_sum_LH_011_111 TRIG AT=86.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=86n
.meas tran d_sum_HL_100_101 TRIG AT=90.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=90n
.meas tran d_sum_LH_101_100 TRIG AT=92.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=92n
.meas tran d_sum_HL_100_110 TRIG AT=94.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=94n
.meas tran d_sum_LH_110_100 TRIG AT=96.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=96n
.meas tran d_sum_HL_111_101 TRIG AT=100.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=100n
.meas tran d_sum_LH_101_111 TRIG AT=106.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=106n
.meas tran d_sum_HL_111_110 TRIG AT=108.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=108n
.meas tran d_sum_LH_110_111 TRIG AT=110.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=110n
.meas tran d_sum_HL_111_000 TRIG AT=112.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=112n

* ---- Delay: Cout ----
.meas tran d_cout_LH_000_011 TRIG AT=10.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=10n
.meas tran d_cout_HL_011_000 TRIG AT=12.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=12n
.meas tran d_cout_LH_000_101 TRIG AT=18.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=18n
.meas tran d_cout_HL_101_000 TRIG AT=20.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=20n
.meas tran d_cout_LH_000_110 TRIG AT=22.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=22n
.meas tran d_cout_HL_110_000 TRIG AT=24.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=24n
.meas tran d_cout_LH_000_111 TRIG AT=26.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=26n
.meas tran d_cout_HL_111_001 TRIG AT=28.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=28n
.meas tran d_cout_LH_001_011 TRIG AT=34.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=34n
.meas tran d_cout_HL_011_001 TRIG AT=36.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=36n
.meas tran d_cout_LH_001_101 TRIG AT=42.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=42n
.meas tran d_cout_HL_101_001 TRIG AT=44.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=44n
.meas tran d_cout_LH_001_110 TRIG AT=46.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=46n
.meas tran d_cout_HL_110_001 TRIG AT=48.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=48n
.meas tran d_cout_LH_001_111 TRIG AT=50.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=50n
.meas tran d_cout_HL_111_010 TRIG AT=52.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=52n
.meas tran d_cout_LH_010_011 TRIG AT=54.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=54n
.meas tran d_cout_HL_011_010 TRIG AT=56.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=56n
.meas tran d_cout_LH_010_101 TRIG AT=62.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=62n
.meas tran d_cout_HL_101_010 TRIG AT=64.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=64n
.meas tran d_cout_LH_010_110 TRIG AT=66.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=66n
.meas tran d_cout_HL_110_010 TRIG AT=68.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=68n
.meas tran d_cout_LH_010_111 TRIG AT=70.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=70n
.meas tran d_cout_HL_011_100 TRIG AT=74.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=74n
.meas tran d_cout_LH_100_011 TRIG AT=76.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=76n
.meas tran d_cout_HL_111_100 TRIG AT=88.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=88n
.meas tran d_cout_LH_100_101 TRIG AT=90.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=90n
.meas tran d_cout_HL_101_100 TRIG AT=92.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=92n
.meas tran d_cout_LH_100_110 TRIG AT=94.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=94n
.meas tran d_cout_HL_110_100 TRIG AT=96.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=96n
.meas tran d_cout_LH_100_111 TRIG AT=98.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=98n
.meas tran d_cout_HL_111_000 TRIG AT=112.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=112n"}
C {lab_pin.sym} 250 -1060 0 0 {name=p6 sig_type=std_logic lab=VDD}
C {/home/dat02/projects/cmos-full-adder-sky130/static_cmos/schematic/fulladder.sym} 670 -1020 0 0 {name=x1}
C {capa.sym} 900 -1020 0 0 {name=C1
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {capa.sym} 870 -980 0 0 {name=C2
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} 870 -950 0 0 {name=l2 lab=0}
C {gnd.sym} 900 -990 0 0 {name=l3 lab=0}
