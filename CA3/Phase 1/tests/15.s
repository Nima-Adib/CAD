# Test Case 15: Pipeline Data Hazards (EX/MEM, MEM/WB, Load-Use, Store-Data)
addi $8,  $0, 10           # $8 = 10
addi $9,  $8, 5            # EX/MEM hazard on rs ($8): Expected $9 = 15
add  $10, $8, $9           # EX/MEM hazard on rt ($9) + MEM/WB hazard on rs ($8): Expected $10 = 25
nop 5

# Load-Use Hazard (datamem[0] = 0x22 = 34)
lw   $11, 0($0)            # $11 = 34 (0x22)
addi $12, $11, 6           # Load-Use hazard on rs ($11): Expected $12 = 40 (0x28)
nop 5

# Store-Data Forwarding Hazard (writes to datamem[52] = byte addr 208)
addi $13, $0, 208          # $13 = 208 (datamem[52])
addi $14, $0, 0x77         # $14 = 0x77
sw   $14, 0($13)           # EX/MEM hazard on sw data ($14) & base ($13): datamem[52] <- 0x77
nop 5
lw   $15, 0($13)           # Read back datamem[52]: Expected $15 = 0x00000077
nop 5
halt