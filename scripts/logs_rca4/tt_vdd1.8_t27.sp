* RCA4 Cin->Cout: corner=tt, vdd=1.8, temp=27
.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include /home/dat02/projects/cmos-full-adder-sky130/sim/logs_rca4/dut_with_diffusion.spice
.param vdd = 1.8
.temp 27
Vdd vdd 0 DC 1.8
Vcin cin 0 PULSE(0 1.8 0 50p 50p 2n 4n)
Va0 a0 0 PWL(
+ 0.000n 0 3.000n 0 3.050n 1.8 7.000n 1.8 7.050n 0 11.000n 0 11.050n 1.8 15.000n 1.8
+ 15.050n 0 19.000n 0 19.050n 1.8 23.000n 1.8 23.050n 0 27.000n 0 27.050n 1.8 31.000n 1.8
+ 31.050n 0 35.000n 0 35.050n 1.8 39.000n 1.8 39.050n 0 43.000n 0 43.050n 1.8 47.000n 1.8
+ 47.050n 0 51.000n 0 51.050n 1.8 55.000n 1.8 55.050n 0 59.000n 0 59.050n 1.8 64.000n 1.8)
Vb0 b0 0 PWL(
+ 0.000n 1.8 3.000n 1.8 3.050n 0 7.000n 0 7.050n 1.8 11.000n 1.8 11.050n 0 15.000n 0
+ 15.050n 1.8 19.000n 1.8 19.050n 0 23.000n 0 23.050n 1.8 27.000n 1.8 27.050n 0 31.000n 0
+ 31.050n 1.8 35.000n 1.8 35.050n 0 39.000n 0 39.050n 1.8 43.000n 1.8 43.050n 0 47.000n 0
+ 47.050n 1.8 51.000n 1.8 51.050n 0 55.000n 0 55.050n 1.8 59.000n 1.8 59.050n 0 64.000n 0)
Va1 a1 0 PWL(
+ 0.000n 0 7.000n 0 7.050n 1.8 15.000n 1.8 15.050n 0 23.000n 0 23.050n 1.8 31.000n 1.8
+ 31.050n 0 39.000n 0 39.050n 1.8 47.000n 1.8 47.050n 0 55.000n 0 55.050n 1.8 64.000n 1.8)
Vb1 b1 0 PWL(
+ 0.000n 1.8 7.000n 1.8 7.050n 0 15.000n 0 15.050n 1.8 23.000n 1.8 23.050n 0 31.000n 0
+ 31.050n 1.8 39.000n 1.8 39.050n 0 47.000n 0 47.050n 1.8 55.000n 1.8 55.050n 0 64.000n 0)
Va2 a2 0 PWL(
+ 0.000n 0 15.000n 0 15.050n 1.8 31.000n 1.8 31.050n 0 47.000n 0 47.050n 1.8 64.000n 1.8)
Vb2 b2 0 PWL(
+ 0.000n 1.8 15.000n 1.8 15.050n 0 31.000n 0 31.050n 1.8 47.000n 1.8 47.050n 0 64.000n 0)
Va3 a3 0 PWL(
+ 0.000n 0 31.000n 0 31.050n 1.8 64.000n 1.8)
Vb3 b3 0 PWL(
+ 0.000n 1.8 31.000n 1.8 31.050n 0 64.000n 0)
Xdut a0 b0 cin vdd 0 a1 b1 a2 b2 a3 b3 s0 s1 s2 s3 cout fulladder_4bit
Cl_cout cout 0 1e-14
Cl_s0 s0 0 1e-14
Cl_s1 s1 0 1e-14
Cl_s2 s2 0 1e-14
Cl_s3 s3 0 1e-14
.tran 10p 64n
.save v(cin) v(cout) v(a0) v(b0)
* ---- Delay Cin -> Cout: cạnh lên và cạnh xuống của Cin trong từng tổ hợp ----
.meas tran d_cincout_lh_0000_1111 TRIG AT=0.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=0n
.meas tran d_cincout_hl_0000_1111 TRIG AT=2.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=2.05n
.meas tran d_cincout_lh_0001_1110 TRIG AT=4.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=4n
.meas tran d_cincout_hl_0001_1110 TRIG AT=6.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=6.05n
.meas tran d_cincout_lh_0010_1101 TRIG AT=8.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=8n
.meas tran d_cincout_hl_0010_1101 TRIG AT=10.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=10.05n
.meas tran d_cincout_lh_0011_1100 TRIG AT=12.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=12n
.meas tran d_cincout_hl_0011_1100 TRIG AT=14.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=14.05n
.meas tran d_cincout_lh_0100_1011 TRIG AT=16.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=16n
.meas tran d_cincout_hl_0100_1011 TRIG AT=18.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=18.05n
.meas tran d_cincout_lh_0101_1010 TRIG AT=20.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=20n
.meas tran d_cincout_hl_0101_1010 TRIG AT=22.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=22.05n
.meas tran d_cincout_lh_0110_1001 TRIG AT=24.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=24n
.meas tran d_cincout_hl_0110_1001 TRIG AT=26.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=26.05n
.meas tran d_cincout_lh_0111_1000 TRIG AT=28.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=28n
.meas tran d_cincout_hl_0111_1000 TRIG AT=30.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=30.05n
.meas tran d_cincout_lh_1000_0111 TRIG AT=32.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=32n
.meas tran d_cincout_hl_1000_0111 TRIG AT=34.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=34.05n
.meas tran d_cincout_lh_1001_0110 TRIG AT=36.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=36n
.meas tran d_cincout_hl_1001_0110 TRIG AT=38.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=38.05n
.meas tran d_cincout_lh_1010_0101 TRIG AT=40.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=40n
.meas tran d_cincout_hl_1010_0101 TRIG AT=42.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=42.05n
.meas tran d_cincout_lh_1011_0100 TRIG AT=44.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=44n
.meas tran d_cincout_hl_1011_0100 TRIG AT=46.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=46.05n
.meas tran d_cincout_lh_1100_0011 TRIG AT=48.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=48n
.meas tran d_cincout_hl_1100_0011 TRIG AT=50.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=50.05n
.meas tran d_cincout_lh_1101_0010 TRIG AT=52.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=52n
.meas tran d_cincout_hl_1101_0010 TRIG AT=54.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=54.05n
.meas tran d_cincout_lh_1110_0001 TRIG AT=56.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=56n
.meas tran d_cincout_hl_1110_0001 TRIG AT=58.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=58.05n
.meas tran d_cincout_lh_1111_0000 TRIG AT=60.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=60n
.meas tran d_cincout_hl_1111_0000 TRIG AT=62.075n TARG v(cout) VAL='vdd/2' FALL=1 TD=62.05n
.control
run
quit
.endc
.end
