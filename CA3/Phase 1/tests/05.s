# Quick Verification: Does the leaked value come from reading $0?
addi $10, $0, 0        # $10 = 0 (clean non-zero register holding 0)
nop 5
addi $0, $0, 55        # Writes 55 into $0's internal latch
nop 5
addi $15, $10, -100    # Reads $10 (NOT $0!) -> Expected: 0xFFFFFF9C
nop 5
addi $16, $0, -100     # Reads $0 -> Check if $0 leaks the value
nop 5
halt