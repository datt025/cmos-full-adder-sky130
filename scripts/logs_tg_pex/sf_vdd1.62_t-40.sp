* PVT: corner=sf, vdd=1.62, temp=-40
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice sf
.include /home/dat02/projects/cmos-full-adder-sky130/transmission_gate/layout/fulladder_pex.spice
.param vdd = 1.62
.temp -40
Vdd vdd 0 DC 1.62
Va a 0 PWL(
+ 0.000n 0 14.000n 0 14.050n 1.62 16.000n 1.62 16.050n 0 18.000n 0 18.050n 1.62 20.000n 1.62
+ 20.050n 0 22.000n 0 22.050n 1.62 24.000n 1.62 24.050n 0 26.000n 0 26.050n 1.62 28.000n 1.62
+ 28.050n 0 38.000n 0 38.050n 1.62 40.000n 1.62 40.050n 0 42.000n 0 42.050n 1.62 44.000n 1.62
+ 44.050n 0 46.000n 0 46.050n 1.62 48.000n 1.62 48.050n 0 50.000n 0 50.050n 1.62 52.000n 1.62
+ 52.050n 0 58.000n 0 58.050n 1.62 60.000n 1.62 60.050n 0 62.000n 0 62.050n 1.62 64.000n 1.62
+ 64.050n 0 66.000n 0 66.050n 1.62 68.000n 1.62 68.050n 0 70.000n 0 70.050n 1.62 72.000n 1.62
+ 72.050n 0 74.000n 0 74.050n 1.62 76.000n 1.62 76.050n 0 78.000n 0 78.050n 1.62 80.000n 1.62
+ 80.050n 0 82.000n 0 82.050n 1.62 84.000n 1.62 84.050n 0 86.000n 0 86.050n 1.62 112.000n 1.62
+ 112.050n 0 114.000n 0)
Vb b 0 PWL(
+ 0.000n 0 6.000n 0 6.050n 1.62 8.000n 1.62 8.050n 0 10.000n 0 10.050n 1.62 12.000n 1.62
+ 12.050n 0 22.000n 0 22.050n 1.62 24.000n 1.62 24.050n 0 26.000n 0 26.050n 1.62 28.000n 1.62
+ 28.050n 0 30.000n 0 30.050n 1.62 32.000n 1.62 32.050n 0 34.000n 0 34.050n 1.62 36.000n 1.62
+ 36.050n 0 46.000n 0 46.050n 1.62 48.000n 1.62 48.050n 0 50.000n 0 50.050n 1.62 58.000n 1.62
+ 58.050n 0 60.000n 0 60.050n 1.62 62.000n 1.62 62.050n 0 64.000n 0 64.050n 1.62 74.000n 1.62
+ 74.050n 0 76.000n 0 76.050n 1.62 78.000n 1.62 78.050n 0 80.000n 0 80.050n 1.62 88.000n 1.62
+ 88.050n 0 94.000n 0 94.050n 1.62 96.000n 1.62 96.050n 0 98.000n 0 98.050n 1.62 100.000n 1.62
+ 100.050n 0 102.000n 0 102.050n 1.62 104.000n 1.62 104.050n 0 106.000n 0 106.050n 1.62 112.000n 1.62
+ 112.050n 0 114.000n 0)
Vcin cin 0 PWL(
+ 0.000n 0 2.000n 0 2.050n 1.62 4.000n 1.62 4.050n 0 10.000n 0 10.050n 1.62 12.000n 1.62
+ 12.050n 0 18.000n 0 18.050n 1.62 20.000n 1.62 20.050n 0 26.000n 0 26.050n 1.62 30.000n 1.62
+ 30.050n 0 32.000n 0 32.050n 1.62 38.000n 1.62 38.050n 0 40.000n 0 40.050n 1.62 46.000n 1.62
+ 46.050n 0 48.000n 0 48.050n 1.62 52.000n 1.62 52.050n 0 54.000n 0 54.050n 1.62 56.000n 1.62
+ 56.050n 0 62.000n 0 62.050n 1.62 64.000n 1.62 64.050n 0 70.000n 0 70.050n 1.62 74.000n 1.62
+ 74.050n 0 76.000n 0 76.050n 1.62 82.000n 1.62 82.050n 0 84.000n 0 84.050n 1.62 88.000n 1.62
+ 88.050n 0 90.000n 0 90.050n 1.62 92.000n 1.62 92.050n 0 98.000n 0 98.050n 1.62 102.000n 1.62
+ 102.050n 0 104.000n 0 104.050n 1.62 108.000n 1.62 108.050n 0 110.000n 0 110.050n 1.62 112.000n 1.62
+ 112.050n 0 114.000n 0)
Xdut a sum b cin vdd cout 0 fulladder
Cl_sum sum 0 1e-14
Cl_cout cout 0 1e-14
.tran 10p 114n
.save v(a) v(b) v(cin) v(sum) v(cout) i(Vdd)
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
.meas tran d_cout_HL_111_000 TRIG AT=112.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=112n
.control
run
quit
.endc
.end
