# Test Case 21: Minimal Isolation of Bug #6 (EX/MEM -> ID Data Hazard on jr $rs)
addi $8, $0, 0             # $8 = 0 (Result flag: 0x00000011 = PASS, 0x00000BAD = BUG #6)
nop 5

# Capture base target address into $9 safely (with nop 5)
jal  tc21_setup
nop 5
tc21_stale_target:
j    tc21_fail             # Address = tc21_stale_target + 0 (jumped to if jr reads stale $9!)
nop 5                      # Address = tc21_stale_target + 4..20 (5 NOPs)
addi $8, $0, 0x11          # Address = tc21_stale_target + 24: Expected $8 = 0x11 (jr forwarded!)
j    tc21_done
nop 5

tc21_setup:
add  $9, $31, $0           # $9 = tc21_stale_target (preloaded with stale target address)
nop 5

# --- EXACT BUG #6 TRIGGER (0 instructions between addi and jr) ---
addi $9, $9, 24            # Updates $9 to (tc21_stale_target + 24) in EX stage
jr   $9                    # Reads $9 in ID stage immediately (EX/MEM hazard!)
nop 5

tc21_fail:
addi $8, $0, 0xBAD         # Reached ONLY if jr ignored EX/MEM and jumped to stale $9
nop 5

tc21_done:
halt