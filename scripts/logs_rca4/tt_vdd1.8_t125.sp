* RCA4 Cin->Cout: corner=tt, vdd=1.8, temp=125
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include /home/dat02/projects/cmos-full-adder-sky130/static_cmos/layout/fulladder_4bit.spice
.param vdd = 1.8
.temp 125
Vdd vdd 0 DC 1.8
Va0 a0 0 PWL(
+ 0.000n 0 12.000n 0 12.050n 1.8 24.000n 1.8 24.050n 0 36.000n 0 36.050n 1.8 48.000n 1.8
+ 48.050n 0 60.000n 0 60.050n 1.8 72.000n 1.8 72.050n 0 84.000n 0 84.050n 1.8 96.000n 1.8
+ 96.050n 0 108.000n 0 108.050n 1.8 120.000n 1.8 120.050n 0 132.000n 0 132.050n 1.8 144.000n 1.8
+ 144.050n 0 156.000n 0 156.050n 1.8 168.000n 1.8 168.050n 0 180.000n 0 180.050n 1.8 192.000n 1.8)
Va1 a1 0 PWL(
+ 0.000n 0 24.000n 0 24.050n 1.8 48.000n 1.8 48.050n 0 72.000n 0 72.050n 1.8 96.000n 1.8
+ 96.050n 0 120.000n 0 120.050n 1.8 144.000n 1.8 144.050n 0 168.000n 0 168.050n 1.8 192.000n 1.8)
Va2 a2 0 PWL(
+ 0.000n 0 48.000n 0 48.050n 1.8 96.000n 1.8 96.050n 0 144.000n 0 144.050n 1.8 192.000n 1.8)
Va3 a3 0 PWL(
+ 0.000n 0 96.000n 0 96.050n 1.8 192.000n 1.8)
Vb0 b0 0 PWL(
+ 0.000n 1.8 12.000n 1.8 12.050n 0 24.000n 0 24.050n 1.8 36.000n 1.8 36.050n 0 48.000n 0
+ 48.050n 1.8 60.000n 1.8 60.050n 0 72.000n 0 72.050n 1.8 84.000n 1.8 84.050n 0 96.000n 0
+ 96.050n 1.8 108.000n 1.8 108.050n 0 120.000n 0 120.050n 1.8 132.000n 1.8 132.050n 0 144.000n 0
+ 144.050n 1.8 156.000n 1.8 156.050n 0 168.000n 0 168.050n 1.8 180.000n 1.8 180.050n 0 192.000n 0)
Vb1 b1 0 PWL(
+ 0.000n 1.8 24.000n 1.8 24.050n 0 48.000n 0 48.050n 1.8 72.000n 1.8 72.050n 0 96.000n 0
+ 96.050n 1.8 120.000n 1.8 120.050n 0 144.000n 0 144.050n 1.8 168.000n 1.8 168.050n 0 192.000n 0)
Vb2 b2 0 PWL(
+ 0.000n 1.8 48.000n 1.8 48.050n 0 96.000n 0 96.050n 1.8 144.000n 1.8 144.050n 0 192.000n 0)
Vb3 b3 0 PWL(
+ 0.000n 1.8 96.000n 1.8 96.050n 0 192.000n 0)
Vcin cin 0 PWL(
+ 0.000n 0 4.000n 0 4.050n 1.8 8.000n 1.8 8.050n 0 16.000n 0 16.050n 1.8 20.000n 1.8
+ 20.050n 0 28.000n 0 28.050n 1.8 32.000n 1.8 32.050n 0 40.000n 0 40.050n 1.8 44.000n 1.8
+ 44.050n 0 52.000n 0 52.050n 1.8 56.000n 1.8 56.050n 0 64.000n 0 64.050n 1.8 68.000n 1.8
+ 68.050n 0 76.000n 0 76.050n 1.8 80.000n 1.8 80.050n 0 88.000n 0 88.050n 1.8 92.000n 1.8
+ 92.050n 0 100.000n 0 100.050n 1.8 104.000n 1.8 104.050n 0 112.000n 0 112.050n 1.8 116.000n 1.8
+ 116.050n 0 124.000n 0 124.050n 1.8 128.000n 1.8 128.050n 0 136.000n 0 136.050n 1.8 140.000n 1.8
+ 140.050n 0 148.000n 0 148.050n 1.8 152.000n 1.8 152.050n 0 160.000n 0 160.050n 1.8 164.000n 1.8
+ 164.050n 0 172.000n 0 172.050n 1.8 176.000n 1.8 176.050n 0 184.000n 0 184.050n 1.8 188.000n 1.8
+ 188.050n 0 192.000n 0)
Xdut a0 b0 cin a1 b1 a2 b2 a3 b3 s0 s1 s2 s3 cout 0 vdd fulladder_4bit
.tran 10p 192n
.save v(cin) v(cout) v(a0) v(b0)
* ---- Delay Cin -> Cout: cạnh lên (pha 1) và cạnh xuống (pha 2) của từng tổ hợp ----
.meas tran d_cincout_lh_0000_1111 TRIG AT=4.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=4n
.meas tran d_cincout_hl_0000_1111 TRIG AT=8.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=8n
.meas tran d_cincout_lh_0001_1110 TRIG AT=16.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=16n
.meas tran d_cincout_hl_0001_1110 TRIG AT=20.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=20n
.meas tran d_cincout_lh_0010_1101 TRIG AT=28.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=28n
.meas tran d_cincout_hl_0010_1101 TRIG AT=32.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=32n
.meas tran d_cincout_lh_0011_1100 TRIG AT=40.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=40n
.meas tran d_cincout_hl_0011_1100 TRIG AT=44.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=44n
.meas tran d_cincout_lh_0100_1011 TRIG AT=52.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=52n
.meas tran d_cincout_hl_0100_1011 TRIG AT=56.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=56n
.meas tran d_cincout_lh_0101_1010 TRIG AT=64.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=64n
.meas tran d_cincout_hl_0101_1010 TRIG AT=68.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=68n
.meas tran d_cincout_lh_0110_1001 TRIG AT=76.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=76n
.meas tran d_cincout_hl_0110_1001 TRIG AT=80.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=80n
.meas tran d_cincout_lh_0111_1000 TRIG AT=88.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=88n
.meas tran d_cincout_hl_0111_1000 TRIG AT=92.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=92n
.meas tran d_cincout_lh_1000_0111 TRIG AT=100.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=100n
.meas tran d_cincout_hl_1000_0111 TRIG AT=104.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=104n
.meas tran d_cincout_lh_1001_0110 TRIG AT=112.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=112n
.meas tran d_cincout_hl_1001_0110 TRIG AT=116.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=116n
.meas tran d_cincout_lh_1010_0101 TRIG AT=124.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=124n
.meas tran d_cincout_hl_1010_0101 TRIG AT=128.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=128n
.meas tran d_cincout_lh_1011_0100 TRIG AT=136.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=136n
.meas tran d_cincout_hl_1011_0100 TRIG AT=140.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=140n
.meas tran d_cincout_lh_1100_0011 TRIG AT=148.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=148n
.meas tran d_cincout_hl_1100_0011 TRIG AT=152.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=152n
.meas tran d_cincout_lh_1101_0010 TRIG AT=160.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=160n
.meas tran d_cincout_hl_1101_0010 TRIG AT=164.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=164n
.meas tran d_cincout_lh_1110_0001 TRIG AT=172.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=172n
.meas tran d_cincout_hl_1110_0001 TRIG AT=176.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=176n
.meas tran d_cincout_lh_1111_0000 TRIG AT=184.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=184n
.meas tran d_cincout_hl_1111_0000 TRIG AT=188.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=188n
.control
run
quit
.endc
.end
