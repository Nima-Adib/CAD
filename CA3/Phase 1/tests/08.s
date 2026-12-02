# Test Case 8: Data Memory Load (lw) & Store (sw) Verification
# 1. Verify lw at index 0, 1, 2 (checks word vs. byte addressing)
lw   $8,  0($0)        # Expected: $8  = 0x00000022 (datamem[0])
nop 5
lw   $9,  4($0)        # Expected: $9  = 0x00000007 (datamem[1]; if word-addressed, reads datamem[4] = 0x05)
nop 5
lw   $10, 8($0)        # Expected: $10 = 0x00000017 (datamem[2]; if word-addressed, reads datamem[8] = 0x31)
nop 5

# 2. Verify lw with non-zero base register & negative offset
addi $11, $0, 20       # $11 = 20 (byte address of datamem[5])
nop 5
lw   $12, 0($11)       # Expected: $12 = 0x0000003E (datamem[5])
nop 5
lw   $13, -8($11)      # Expected: $13 = 0x00000020 (20 - 8 = 12 -> datamem[3]; tests signed negative offset)
nop 5

# 3. Verify sw into free zeroed region (datamem[50] = byte addr 200, datamem[51] = byte addr 204)
addi $14, $0, 0x1234   # $14 = 0x00001234 (test pattern 1)
nop 5
addi $15, $0, -42      # $15 = 0xFFFFFFD6 (test pattern 2, negative 32-bit value)
nop 5
addi $16, $0, 200      # $16 = 200 (byte address of datamem[50])
nop 5
sw   $14, 0($16)       # datamem[50] <- 0x00001234
nop 5
sw   $15, 4($16)       # datamem[51] <- 0xFFFFFFD6
nop 5

# 4. Read back stored values to verify sw actually committed to Data Memory
lw   $17, 0($16)       # Expected: $17 = 0x00001234 (read-back from datamem[50])
nop 5
lw   $18, 4($16)       # Expected: $18 = 0xFFFFFFD6 (read-back from datamem[51])
nop 5
halt