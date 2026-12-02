# Isolation Test: Register $8 vs Immediate Bit-Patterns vs Instruction Position
addi $8, $0, -2048     # Expected: $8  = 0xFFFFF800 (tests $8 with -2048 at instruction 0)
nop 5
addi $14, $0, -2048    # Expected: $14 = 0xFFFFF800 (tests another reg at the exact PC where $8 failed before)
nop 5
addi $8, $0, -32768    # Expected: $8  = 0xFFFF8000 (tests $8 with another negative immediate)
nop 5
addi $15, $0, -1024    # Expected: $15 = 0xFFFFFC00 (tests another negative imm with upper bits 1111_11...)
nop 5
addi $16, $0, -4096    # Expected: $16 = 0xFFFFF000 (tests another negative imm with upper bits 1111_00...)
nop 5
addi $8, $0, -2048     # Expected: $8  = 0xFFFFF800 (tests $8 with -2048 at a later PC)
nop 5
halt