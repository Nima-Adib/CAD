# Test Case 14: Function Call (jal) & Return (jr $31 / $ra)
addi $8, $0, 10            # Argument 1: $8 = 10
nop 5
addi $9, $0, 25            # Argument 2: $9 = 25
nop 5

jal  add_func              # Calls add_func; saves return PC into $31 ($ra)
nop 5
addi $12, $0, 0x55         # Expected: $12 = 0x00000055 (proves jr $31 returned right after jal!)
nop 5
j    end_prog              # Jump over function body to halt
nop 5
addi $13, $0, 0x3333       # Poison: should stay 0x00000000
nop 5

add_func:
add  $10, $8, $9           # Expected: $10 = 0x00000023 (35 = 10 + 25; proves jal jumped to func)
nop 5
addi $11, $0, 1            # Expected: $11 = 0x00000001 (function flag)
nop 5
jr   $31                   # Return to caller via $31 ($ra)
nop 5
addi $14, $0, 0x4444       # Poison: should stay 0x00000000 (proves jr jumped away)
nop 5

end_prog:
halt