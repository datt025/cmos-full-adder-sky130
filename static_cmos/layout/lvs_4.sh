#!/bin/bash
netgen -batch lvs \
    "fulladder_4bit_lvs.spice fulladder_4bit" \
    "fulladder_4bit.spice fulladder_4bit" \
    "$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl" \
    lvs_4bit.log
