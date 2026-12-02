# Test Case 23: Remaining Narrow Edge Cases
# 1. Load-Use Stall into NOT-Taken Branch (verifies stall releases cleanly without corrupting next PC)
addi $8,  $0, 0x99         # $8 = 0x99
nop 5
lw   $9,  0($0)            # $9 = 0x22 (datamem[0])
beq  $9,  $8, tc23_fail    # Stalls 1 cycle, compares 0x22 != 0x99 (NOT taken)
addi $10, $0, 0x11         # Must execute immediately after not-taken branch: Expected $10 = 0x11
j    tc23_part2
nop 5

tc23_fail:
addi $10, $0, 0xBAD        # Poison: reached only if stalled beq wrongly took branch
nop 5

# 2. Simultaneous MEM/WB Forwarding to Both rs and rt
tc23_part2:
addi $11, $0, 15           # Writes $11 = 15 (0x0F)
addi $12, $0, 1            # 1-instruction gap -> pushes $11 write into MEM/WB
add  $13, $11, $11         # Reads $11 on BOTH rs and rt from MEM/WB: Expected $13 = 30 (0x1E)
nop 5
halt