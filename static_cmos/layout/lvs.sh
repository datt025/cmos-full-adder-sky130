#!/bin/bash
netgen -batch lvs \
    "fulladder_lvs.spice fulladder" \
    "fulladder.spice fulladder" \
    "$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl" \
    lvs_1bit.log
