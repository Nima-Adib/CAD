# Test Case 17: Isolated JAL IF/ID Flush Failure & Return Address ($31) Check
addi $8,  $0, 0            # $8  = 0 (counter for PC+4 leak: if IF/ID isn't flushed, becomes 1; if re-executed on return, becomes 2)
addi $9,  $0, 0            # $9  = 0 (flag for PC+8 before return: must stay 0 until jr $31 returns!)
addi $10, $0, 0            # $10 = 0 (flag inside function)
addi $11, $0, 0            # $11 = 0 (post-return completion flag)
nop 5

# Call function with NO nop immediately after jal
jal  tc17_sub              # PC     : Calls tc17_sub, saves return address in $31 ($ra)
addi $8,  $8, 1            # PC + 4 : Should be FLUSHED! (If IF/ID fails to flush, $8 becomes 1)
addi $9,  $0, 0x55         # PC + 8 : Expected return target ($9 becomes 0x55 AFTER tc17_sub runs)
addi $11, $0, 0x99         # PC + 12: Expected $11 = 0x99
nop 5
halt

tc17_sub:
add  $12, $31, $0          # Copy $31 ($ra) into $12 so we can inspect exact return address stored by jal
add  $13, $9,  $0          # Snapshot $9 inside function: Expected $13 = 0 (proves PC+8 did NOT run before function!)
addi $10, $0,  0x77        # Expected: $10 = 0x77 (proves jal jumped to tc17_sub)
nop 5
jr   $31                   # Return to $31 ($ra)
nop 5