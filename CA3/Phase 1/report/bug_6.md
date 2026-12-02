### 2. Exact Behavior of the Bug (What Happens)
When an instruction modifies a register (such as `addi $31, $31, 8`) and is immediately followed—without `nop`s—by `jr $rs` (`jr $31`), the `jr` instruction **jumps to the stale pre-modification register value** (`0x00000004`, executing `j tc20_fail` and setting `$8 = 0x00000BAD`) rather than the newly computed target address (`0x0000000C`):
* Register `$31` itself eventually updates to `0x0000000C` when `addi $31, $31, 8` reaches the WB stage (`[31] = 0x0000000c`), proving the arithmetic instruction executed properly.
* However, `jr $31` resolves its jump target in the ID stage using the unforwarded Register File read port (`ReadData1`), ignoring the in-flight result in `EX/MEM` (and `MEM/WB`).
* By contrast, Test Case 18 confirmed that conditional branches (`beq`/`bne`) properly forward in-flight operands into the ID-stage branch comparator.

---

### 3. Probable Hardware Root Cause (Where It Arises From)
* **Missing ID-Stage Forwarding Multiplexer (and Load-Use Stall Check) on the `jr` Target Path:** Because `jr` resolves its next-PC target in the ID stage (`PC_Next = rs_val`), it suffers a RAW data hazard whenever a preceding instruction in EX (`EX/MEM`) or MEM (`MEM/WB`) writes to `IF/ID.rs`. While the designer implemented ID-stage forwarding (and load-to-branch stalling) for `beq`/`bne` comparator inputs (`BranchForwardA` / `BranchForwardB`), the `jr` jump-target path was wired directly to the raw Register File output `ReadData1` without a forwarding MUX (and without stalling in the Hazard Detection Unit when `ID/EX` or `EX/MEM` writes to `IF/ID.rs` during a `jr`).