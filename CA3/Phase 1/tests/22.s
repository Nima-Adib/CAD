# Test Case 22: Corner-Case Sweep (LW Self-Overwrite, Negative Offsets, Stall+Flush, SLTI/SLTIU Edge Cases)

# 1. LW Overwriting Its Own Base Register (datamem[1] = 0x07)
addi $8, $0, 0             # $8 = 0
nop 5
lw   $8, 4($8)             # Expected: $8 = 0x00000007 (datamem[1])
nop 5

# 2. Negative Offset Addressing in LW & SW (datamem[55] = byte addr 220; access via 228 - 8)
addi $9,  $0, 228          # Base address = 228
addi $10, $0, 0x5A         # Value to store = 0x5A
nop 5
sw   $10, -8($9)           # Writes 0x5A to (228 - 8 = 220 = datamem[55])
nop 5
lw   $11, -8($9)           # Reads from (228 - 8 = 220): Expected $11 = 0x0000005A
nop 5

# 3. Load-Use Stall Followed Immediately by Taken Branch + IF_Flush (datamem[0] = 0x22)
addi $12, $0, 0x22
nop 5
lw   $13, 0($0)            # $13 = 0x22 (triggers 1-cycle Load-Use stall for beq)
beq  $13, $12, tc22_br_ok  # Must stall 1 cycle, forward $13, take branch, AND flush $14!
addi $14, $0, 0xDEAD       # Poison: must be FLUSHED (stay 0x00000000)
tc22_br_ok:
addi $15, $0, 0x44         # Expected: $15 = 0x00000044
nop 5

# 4. Signed vs. Unsigned Immediate Comparison Edge Cases (slti vs. sltiu)
addi  $16, $0, -1          # $16 = 0xFFFFFFFF (-1 signed, 4294967295 unsigned)
nop 5
slti  $17, $16, 1          # Signed:   -1 < 1  -> Expected $17 = 0x00000001
nop 5
sltiu $18, $16, 1          # Unsigned: 0xFFFFFFFF < 1 -> Expected $18 = 0x00000000
nop 5
sltiu $19, $16, -2         # Unsigned: 0xFFFFFFFF < 0xFFFFFFFE (sign-ext -2!) -> Expected $19 = 0x00000000
nop 5
halt