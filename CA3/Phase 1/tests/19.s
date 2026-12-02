# Test Case 19: Double-Hazard Forwarding Priority (EX/MEM vs MEM/WB)
# 1. Double hazard on rs ($8)
addi $8, $0, 10            # Older write (in MEM/WB)
addi $8, $0, 20            # Newer write (in EX/MEM)
addi $9, $8, 5             # Expected: $9 = 25 (0x19) -> if MEM/WB overrides EX/MEM, $9 = 15 (0x0F)
nop 5

# 2. Double hazard on rt ($10)
addi $10, $0, 100          # Older write (in MEM/WB)
addi $10, $0, 200          # Newer write (in EX/MEM)
add  $11, $0, $10          # Expected: $11 = 200 (0xC8) -> if MEM/WB overrides EX/MEM, $11 = 100 (0x64)
nop 5
halt