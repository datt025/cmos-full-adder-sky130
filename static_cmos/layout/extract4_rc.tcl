# Bỏ các ngưỡng lọc điện trở
extresist threshold 0
extresist mindelay 0
extresist minres 0

# Không đơn giản hóa mạng điện trở
extresist simplify off

# Bật trích xuất điện trở
extract do resistance

# Trích xuất lại toàn bộ cell
extract all

ext2spice lvs
ext2spice extresist on
ext2spice rthresh 0
ext2spice cthresh 0
ext2spice -o fulladder_4bit_pex.spice

