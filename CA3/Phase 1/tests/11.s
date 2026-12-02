# Test Case 11: Comprehensive Shift Isolation (Immediate vs. Register Shifts, Positive & Negative)
addi $8,  $0, 128          # $8  = 0x00000080 (+128, MSB = 0)
nop 5
addi $9,  $0, -128         # $9  = 0xFFFFFF80 (-128, MSB = 1)
nop 5
addi $10, $0, 1            # $10 = 1 (shift amount 1)
nop 5
addi $11, $0, 3            # $11 = 3 (shift amount 3)
nop 5
addi $12, $0, 5            # $12 = 5 (shift amount 5)
nop 5
addi $13, $0, 7            # $13 = 7 (shift amount 7)
nop 5

# --- PART A: Immediate Shifts (shamt) on Positive Value ($8 = 0x00000080) ---
sll  $14, $8, 1            # Expected: $14 = 0x00000100 (if shamt=0 bug -> 0x00000080)
nop 5
srl  $15, $8, 3            # Expected: $15 = 0x00000010 (if shamt=0 bug -> 0x00000080)
nop 5
sra  $16, $8, 5            # Expected: $16 = 0x00000004 (if shamt=0 bug -> 0x00000080)
nop 5

# --- PART B: Immediate Shifts (shamt) on Negative Value ($9 = 0xFFFFFF80) ---
sll  $17, $9, 3            # Expected: $17 = 0xFFFFFC00 (if shamt=0 bug -> 0xFFFFFF80)
nop 5
srl  $18, $9, 5            # Expected: $18 = 0x07FFFFFC (if shamt=0 bug -> 0xFFFFFF80)
nop 5
sra  $19, $9, 7            # Expected: $19 = 0xFFFFFFFF (if shamt=0 bug -> 0xFFFFFF80)
nop 5

# --- PART C: Register Shifts (rs) on Positive Value ($8 = 0x00000080) ---
sllv $20, $8, $10          # Expected: $20 = 0x00000100 (shift left by $10 = 1)
nop 5
srlv $21, $8, $11          # Expected: $21 = 0x00000010 (shift right logical by $11 = 3)
nop 5
srav $22, $8, $12          # Expected: $22 = 0x00000004 (shift right arith by $12 = 5)
nop 5

# --- PART D: Register Shifts (rs) on Negative Value ($9 = 0xFFFFFF80) ---
sllv $23, $9, $11          # Expected: $23 = 0xFFFFFC00 (shift left by $11 = 3)
nop 5
srlv $24, $9, $12          # Expected: $24 = 0x07FFFFFC (shift right logical by $12 = 5)
nop 5
srav $25, $9, $13          # Expected: $25 = 0xFFFFFFFF (shift right arith by $13 = 7)
nop 5
halt