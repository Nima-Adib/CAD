# Test Case: ORI Zero-Extension vs. Sign-Extension Check
ori  $8, $0, 0x7FFF    # Expected: $8 = 0x00007FFF (imm[15] = 0 -> both Zero-Ext and Sign-Ext give 0x00007FFF)
nop 5
ori  $9, $0, 0x8000    # Expected: $9 = 0x00008000 (imm[15] = 1 -> Zero-Ext gives 0x00008000; if buggy Sign-Ext, gives 0xFFFF8000)
nop 5
halt