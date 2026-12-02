# Test Case 20: JR Data Hazard (EX/MEM -> ID forwarding for jr $rs)
jal  tc20_func             # $31 = address of tc20_ret_base
nop 5
tc20_ret_base:
j    tc20_fail             # Address = tc20_ret_base + 0 (skipped if $31 + 8 works)
nop 5                      # Address = tc20_ret_base + 4 (skipped if $31 + 8 works)
addi $8, $0, 0x88          # Address = tc20_ret_base + 8: Expected $8 = 0x88 (jr landed here!)
j    tc20_done
nop 5

tc20_func:
addi $31, $31, 8           # Modifies $31 immediately before jr $31
jr   $31                   # Must forward updated $31 from EX/MEM!
nop 5

tc20_fail:
addi $8, $0, 0xBAD         # Poison: reached only if jr used stale $31!
nop 5

tc20_done:
halt