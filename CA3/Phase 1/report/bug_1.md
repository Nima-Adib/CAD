### 1. Exact Behavior of the Bug (What Happens)
When an instruction attempts to write a non-zero value into **`$0` (`$zero`)** (such as `addi $0, $0, X`), `$0` itself remains `0x00000000` in the final Register File, **but** a transient residual value derived from `X` (`(X << k)`) leaks into the **very next instruction that reads `$0` as a source operand** (`addi $rd, $0, Y`), producing `(X << k) + Y` instead of `Y`.

Specifically, our isolation tests proved four exact properties:
* **Trigger:** Any instruction targeting `$0` with a non-zero result (`addi $0, $0, 55`, `77`, `88`, `99`).
* **Target of Corruption:** Only the **first subsequent instruction that reads `$0`** (`rs = $0`) is corrupted.
  * In **Test Case 4**, `addi $19, $0, 50` after `addi $0, $0, 88` (`0x58`) produced **`0x58000032`** (`(0x58 << 24) + 0x32`), and `addi $21, $0, 60` after `addi $0, $0, 99` (`0x63`) produced **`0x00000354`** (`(0x63 << 3) + 0x3C`).
* **Self-Clearing / Single-Shot:** Once one subsequent instruction executes (or reads `$0`), the corrupted state clears itself and normal operation resumes (`$16`, `$20`, `$22`, and `$23` in Test Case 4 all produced exact expected values).
* **Bypassed When Not Reading `$0`:** In **Test Case 5**, when `addi $15, $10, -100` (reading `$10`, which held `0`, instead of `$0`) ran immediately after `addi $0, $0, 55`, `$15` produced the exact expected **`0xFFFFFF9C`**, and the following `addi $16, $0, -100` also produced **`0xFFFFFF9C`**.

---

### 2. Where It Comes From (Hardware Root Cause)
This fault originates in the **Register File (`$0` hardwiring / write-suppression logic)** or the **Forwarding / Write-Back bypass path** when `WriteReg == 5'd0`:

1. **Incomplete `$0` Write-Protection in the Register File:**
   In MIPS, register `$0` must always read as `0`, and writes to `$0` must be completely ignored (`RegWrite` gated off whenever `WriteReg == 5'd0`). If the Register File implements `regs[0]` as a physical storage element (or relies on resetting `regs[0] <= 0` on a subsequent non-`$0` write cycle instead of blocking `WriteEnable` for `addr == 0`), an instruction like `addi $0, $0, X` temporarily latches `X` into `$0`'s storage/output path until the next write cycle overwrites or clears it.
2. **Forwarding Unit Failing to Exclude `$0` (`ExMem.RegRd != 0` / `MemWb.RegRd != 0`):**
   A classic pipeline bug occurs when the Forwarding Unit checks `if (RegWrite && (RegRd == Rs))` **without** checking `&& (RegRd != 5'd0)`. If `addi $0, $0, X` asserts `RegWrite = 1` with `RegRd = 0`, any subsequent instruction using `$0` (`Rs = 0`) triggers a false forwarding match—routing stale/shifted data from the `$0` write-back/pipeline latch into ALU input A instead of `0x00000000`. *(In Test Case 5, `addi $15, $10, -100` avoided this false match because `Rs = 10 != 0`, and by the time `addi $16, $0, -100` ran, `$15` had already overwritten the pipeline/write-back latch with `RegRd = 15`.)*