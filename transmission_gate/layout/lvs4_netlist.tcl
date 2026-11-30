gds read fulladder_4bit.gds
load TOP
flatten fulladder_4bit
load fulladder_4bit
extract all
ext2spice lvs
ext2spice -o fulladder_4bit_lvs.spice
