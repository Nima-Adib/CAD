# Test Case 18: Branch/Jump Data Hazards, Load-to-Store, & WB-to-ID Hazard
# 1. ALU-to-Branch Hazard (no nop between addi and beq)
addi $8, $0, 42
beq  $8, $8, tc18_br1_ok
addi $9, $0, 0x11          # Poison: must stay 0 if beq works
tc18_br1_ok:

addi $10, $0, 77
addi $11, $0, 77
beq  $10, $11, tc18_br2_ok # EX/MEM -> ID branch comparator forwarding on rt ($11) & MEM/WB on rs ($10)
addi $12, $0, 0x22         # Poison: must stay 0 if beq forwards properly
tc18_br2_ok:
nop 5

# 2. Load-to-Branch Hazard (lw immediately followed by beq; datamem[0] = 0x22)
addi $13, $0, 0x22
nop 5
lw   $14, 0($0)            # $14 = 0x22
beq  $14, $13, tc18_lbr_ok # Must stall & forward loaded $14 into branch comparator
addi $15, $0, 0x33         # Poison: must stay 0 if load-to-branch works
tc18_lbr_ok:
nop 5

# 3. Load-to-Store Hazard (lw immediately followed by sw storing loaded word into datamem[53] = addr 212)
addi $16, $0, 212          # datamem[53]
nop 5
lw   $17, 0($0)            # $17 = 0x22
sw   $17, 0($16)           # MEM/WB -> MEM store-data forwarding: datamem[53] <- 0x22
nop 5
lw   $18, 0($16)           # Expected: $18 = 0x00000022
nop 5

# 4. WB-to-ID Simultaneous Read/Write Hazard (exact 2-instruction gap between write & read)
addi $19, $0, 99           # Writes $19 in cycle 5 (WB)
addi $20, $0, 1            # Cycle 3
addi $21, $0, 2            # Cycle 4
addi $22, $19, 1           # Reads $19 in cycle 5 (ID) -> Expected: $22 = 100 (0x64)
nop 5
halt