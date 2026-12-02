# MIPS 5-Stage Pipeline Processor — Verification & Hardware Bug Report

## Executive Summary & Validation Status

All six bug reports (`bug_1.md` through `bug_6.md`) have been audited against our testbench results (Test Cases 1–23) and **all 6 are valid, reproducible hardware defects** isolated to specific datapath, control, and hazard-handling blocks.

| Bug ID | Summary | Affected Instructions / Signals | Primary Hardware Module | Validation Status |
| :--- | :--- | :--- | :--- | :--- |
| **Bug #1** | Transient `$0` (`$zero`) Write Leak to Next `$0` Reader | Any write to `$0` followed by a read of `$0` | Register File / Forwarding Unit | **VALID** (TC 4, TC 5) |
| **Bug #2** | Sign-Extension Instead of Zero-Extension on Logical I-Types | `andi`, `ori`, `xori` (`imm[15] == 1`) | Main Control / Immediate Extender | **VALID** (TC 2, TC 6) |
| **Bug #3** | Missing 16-Bit Left Shift (`<< 16`) on `lui` | `lui` (`opcode = 6'b001111`) | Main Control / ID-EX Datapath | **VALID** (TC 2) |
| **Bug #4** | Ignored `shamt` Field (`0`-Bit Shift) on Immediate Shifts | `sll`, `srl`, `sra` (`instr[10:6]`) | EX-Stage Shifter / `ID/EX` Reg | **VALID** |
| **Bug #5** | Missing `IF/ID` Pipeline Flush on `jal` (`PC + 4` Leak) | `jal` (`opcode = 6'b000011`) | Hazard / Control Flush Logic | **VALID** (TC 16, TC 17) |
| **Bug #6** | Missing ID-Stage Data Forwarding & Stall on `jr $rs` | `jr` (`funct = 6'b001000`) | ID-Stage `jr` MUX / Hazard Unit | **VALID** (TC 20, TC 21) |

---

## Bug #1: Transient `$0` (`$zero`) Write Leak to Subsequent `$0` Reader

### 1. Exact Behavior & Test Evidence
When an instruction targets `$0` (`$zero`) with a non-zero result (e.g., `addi $0, $0, X`), `$0` itself reads back as `0x00000000` once the pipeline drains, **but** a transient residual value derived from `X` (`X << k`) leaks into the **very next instruction that reads `$0` as a source operand**, corrupting its computation to `(X << k) + Y` instead of `Y`.

* **Test Case 4 (Trigger & Corruption):**
  * `addi $19, $0, 50` immediately after `addi $0, $0, 88` (`0x58`) produced **`0x58000032`** (`(0x58 << 24) + 0x32`) instead of `0x00000032`.
  * `addi $21, $0, 60` immediately after `addi $0, $0, 99` (`0x63`) produced **`0x00000354`** (`(0x63 << 3) + 0x3C`) instead of `0x0000003C`.
* **Single-Shot / Self-Clearing Behavior:** Once one subsequent instruction executes or clears the write-back/forwarding latch, subsequent reads of `$0` (`$16`, `$20`, `$22`, `$23` in TC 4) return `0x00000000` as expected.
* **Test Case 5 (Bypassed When Not Reading `$0`):** When `addi $15, $10, -100` (which read `$10 = 0` rather than `$0`) executed right after `addi $0, $0, 55`, `$15` produced the exact expected **`0xFFFFFF9C`**, and the following `addi $16, $0, -100` also produced **`0xFFFFFF9C`**.

### 2. Hardware Root Cause
This fault stems from two interacting omissions around `WriteReg == 5'd0`:

1. **Forwarding Unit Missing `RegRd != 5'd0` Guard:**
   In a pipelined processor, the Forwarding Unit checks whether an in-flight instruction in `EX/MEM` or `MEM/WB` is writing to a source register (`Rs` or `Rt`) of the instruction in `EX`:
   ```verilog
   // Buggy logic:
   if (EX_MEM_RegWrite && (EX_MEM_WriteReg == ID_EX_Rs))
       ForwardA = 2'b10;
   ```
   Because `addi $0, $0, X` asserts `RegWrite = 1` with `WriteReg = 5'd0`, any following instruction with `Rs == 5'd0` triggers a false forwarding match, routing the un-gated ALU/WB data bus into ALU Operand A instead of `0x00000000`. *(In TC 5, `addi $15, $10, -100` had `Rs = 5'd10 != 0`, avoiding the false match while flushing `EX/MEM` with `WriteReg = 5'd15` before `addi $16, $0, -100` reached EX.)*
2. **Incomplete `$0` Write-Protection in the Register File:**
   If `regs[0]` is implemented as a standard flip-flop rather than hardwired `32'b0` (or if `RegWrite` is not gated with `(WriteReg != 5'd0)`), writing to `$0` temporarily stores non-zero state in the register/bypass path until overwritten or cleared.

### 3. Recommended Fix
* **Forwarding Unit:** Explicitly exclude `$0` from all forwarding comparisons (`EX/MEM -> EX`, `MEM/WB -> EX`, `EX/MEM -> ID`, `MEM/WB -> ID`):
  ```verilog
  if (EX_MEM_RegWrite && (EX_MEM_WriteReg != 5'd0) && (EX_MEM_WriteReg == ID_EX_Rs))
  ```
* **Register File:** Hardwire read port outputs to `32'b0` whenever `read_addr == 5'd0` and gate write-enable with `(write_en && write_addr != 5'd0)`.

---

## Bug #2: Sign-Extension Instead of Zero-Extension on Logical I-Type Instructions

### 1. Exact Behavior & Test Evidence
When executing bitwise immediate instructions (`andi`, `ori`, `xori`), the processor **sign-extends** the 16-bit immediate (`{{16{imm[15]}}, imm[15:0]}`) instead of **zero-extending** it (`{16'b0, imm[15:0]}`), corrupting bits `[31:16]` to `0xFFFF` whenever `imm[15] == 1`.

* **Test Case 6 (`imm[15]` Boundary Isolation):**
  * `ori $8, $0, 0x7FFF` (`imm[15] == 0`) produced **`0x00007FFF`** (passed because bit 15 is `0`).
  * `ori $9, $0, 0x8000` (`imm[15] == 1`) produced **`0xFFFF8000`** instead of **`0x00008000`**.
* **Test Case 2 (All Bitwise I-Types):**
  * `ori $10, $0, 0xFFFF` produced **`0xFFFFFFFF`** instead of **`0x0000FFFF`**.
  * `andi $11, $8, 0xFFFF` (with `$8 = 0xFFFFFFFF`) produced **`0xFFFFFFFF`** instead of **`0x0000FFFF`**.
  * `xori $12, $8, 0xFFFF` (with `$8 = 0xFFFFFFFF`) produced **`0x00000000`** instead of **`0xFFFF0000`**.

### 2. Hardware Root Cause
In the **ID stage**, MIPS requires `SignExt = 1` for arithmetic/memory/branch I-types (`addi`, `addiu`, `slti`, `sltiu`, `lw`, `sw`, `beq`, `bne`) and `SignExt = 0` (zero-extension) for logical I-types (`andi` `6'b001100`, `ori` `6'b001101`, `xori` `6'b001110`):
1. The **Main Control Unit** fails to de-assert `SignExt` (or `ExtOp`) for opcodes `6'b001100`, `6'b001101`, and `6'b001110`, OR
2. The **Immediate Extension Unit** hardwires `{{16{instr[15]}}, instr[15:0]}` instead of multiplexing between sign-extension and zero-extension.

### 3. Recommended Fix
* Assert `SignExt = 1'b0` in the Main Control Unit for `andi`, `ori`, and `xori`, and update the ID-stage extender:
  ```verilog
  assign imm_ext = SignExt ? {{16{instr[15]}}, instr[15:0]} : {16'b0, instr[15:0]};
  ```

---

## Bug #3: Missing 16-Bit Left Shift (`<< 16`) on `lui`

### 1. Exact Behavior & Test Evidence
When executing `lui $rt, imm` (`opcode = 6'b001111`), the processor omits the 16-bit left shift (`{imm[15:0], 16'b0}`) and instead places `imm[15:0]` in the lower halfword with **16-bit sign-extension**, making `lui $rt, imm` behave identically to `addi $rt, $0, imm`.

* **Test Case 2:**
  * `lui $8, 0x1234` (`imm[15] == 0`) wrote **`0x00001234`** instead of **`0x12340000`**.
  * `lui $9, 0x8000` (`imm[15] == 1`) wrote **`0xFFFF8000`** instead of **`0x80000000`**.
  * Subsequent `ori $14, $13, 0x0004` (after `lui $13, 0x8000`) read the unshifted value from the Register File and produced **`0xFFFF8004`** instead of **`0x80000004`**.

### 2. Hardware Root Cause
In MIPS encoding, `lui` (`opcode = 6'b001111`) sets `rs = 5'b00000` (`$0`). Either:
1. The **Main Control Unit** does not decode `opcode == 6'b001111` (`Lui = 1'b0`) and treats `lui` like `addi` (`ALUSrc = 1`, `SignExt = 1`, `ALUOp = ADD`), computing `$0 + sign_ext(imm)`, OR
2. The `{instr[15:0], 16'b0}` shift-left-16 path/MUX in the **Immediate Extension Unit** (or EX/WB stage) is missing or disconnected.

### 3. Recommended Fix
* Decode `opcode == 6'b001111` (`Lui = 1'b1`) in the Main Control Unit and provide `{instr[15:0], 16'b0}` to the ALU / `ID/EX` immediate bus (or dedicated WB MUX):
  ```verilog
  assign imm_ext = Lui     ? {instr[15:0], 16'b0} :
                   SignExt ? {{16{instr[15]}}, instr[15:0]} :
                             {16'b0, instr[15:0]};
  ```

---

## Bug #4: Ignored `shamt` Field (`0`-Bit Shift) on Immediate-Shift Instructions

### 1. Exact Behavior & Test Evidence
All immediate-shift R-type instructions (`sll`, `srl`, `sra`) ignore their 5-bit `shamt` field (`instr[10:6]`) and perform a **0-bit shift**, passing operand `rt` unchanged to `rd`:

* **Positive Input (`$8 = 0x00000080`):**
  * `sll $14, $8, 1`, `srl $15, $8, 3`, and `sra $16, $8, 5` all output **`0x00000080`** instead of `0x00000100`, `0x00000010`, and `0x00000004`.
* **Negative Input (`$9 = 0xFFFFFF80`):**
  * `sll $17, $9, 3`, `srl $18, $9, 5`, and `sra $19, $9, 7` all output **`0xFFFFFF80`** instead of `0xFFFFFC00`, `0x07FFFFFC`, and `0xFFFFFFFF`.
* **Variable Shifts (`sllv`, `srlv`, `srav`) Pass:** Variable shifts using the exact same operands and shift counts from `rs` (`$20 = 0x00000100`, `$21 = 0x00000010`, `$22 = 0x00000004`, `$23 = 0xFFFFFC00`, `$24 = 0x07FFFFFC`, `$25 = 0xFFFFFFFF`) all pass, proving the barrel shifter itself works properly.

### 2. Hardware Root Cause
In MIPS R-type encoding, `sll` (`funct = 6'h00`), `srl` (`6'h02`), and `sra` (`6'h03`) encode `rs = 5'b00000` (`$0`) and store the shift amount in `shamt = instr[10:6]`, whereas `sllv` (`6'h04`), `srlv` (`6'h06`), and `srav` (`6'h07`) store the shift amount in `rs[4:0]`:
1. The **EX-stage shifter** wires its 5-bit shift-amount input directly to `ALU_OperandA[4:0]` (`rs[4:0]`) without a MUX selecting `ID/EX.shamt` for immediate shifts, causing `sll`/`srl`/`sra` to always shift by `$0 = 0`, OR
2. `instr[10:6]` is not propagated through the **`ID/EX` pipeline register**.

### 3. Recommended Fix
* Latch `ID_EX_shamt <= IF_ID_instr[10:6]` in `ID/EX` and add a shift-amount MUX in EX controlled by `ShiftVar` (`funct[2]`):
  ```verilog
  wire [4:0] shift_amt = ShiftVar ? alu_in_a[4:0] : ID_EX_shamt;
  ```

---

## Bug #5: Missing `IF/ID` Pipeline Flush on `jal` (`PC + 4` Delay-Slot Leak)

### 1. Exact Behavior & Test Evidence
When executing `jal target` without a `nop` immediately after it, the processor jumps to `target`, executes the subroutine, and saves `PC + 8` into `$31` (`$ra`) so `jr $31` returns cleanly to `PC + 8`. However, **`jal` fails to flush the `IF/ID` pipeline register**, allowing the single instruction already fetched at **`PC + 4`** to leak through and execute once as an unintended delay slot:

* **Test Case 16:** `addi $20, $0, 7` immediately after `jal tc16_func` executed (`$20 = 0x00000007` instead of `0x00000000`), whereas `beq`, `bne`, `j`, and `jr` all flushed their trailing instructions cleanly (`$11 = $12 = $14 = $15 = $17 = $18 = $22 = 0x00000000`).
* **Test Case 17 (Isolated):**
  * `addi $8, $8, 1` at `PC + 4` executed **once** (`$8 = 0x00000001` instead of `0`).
  * `$31` and `$12` both equaled `0x00000028` (`PC + 8`), and `$13` (snapshot of `$9` inside `tc17_sub`) equaled `0x00000000`, proving `PC + 8` only executed after `jr $31` returned and `PC + 4` was never re-executed.

### 2. Hardware Root Cause
In the ID-stage control-hazard logic, `IF_Flush` clears `IF/ID` when a control transfer redirects `PC` (`BranchTaken || Jump || Jr`). Because `jal` (`opcode = 6'b000011`) uses a separate `Jal` control signal (distinct from `Jump`) to write `PC + 8` into `$31`, `|| Jal` was omitted from the `IF_Flush` combinational expression.

### 3. Recommended Fix
* Include `Jal` in the `IF/ID` flush condition (and ensure `IF_Flush` is masked during a data-hazard stall):
  ```verilog
  assign IF_Flush = (BranchTaken || Jump || Jal || Jr) && !Stall;
  ```

---

## Bug #6: Missing ID-Stage Data Forwarding & Stall Logic on `jr $rs`

### 1. Exact Behavior & Test Evidence
When an instruction modifies a register (e.g., `addi $31, $31, 8` or `addi $9, $9, 24`) and is immediately followed—without `nop`s—by `jr $rs`, the `jr` instruction **jumps to the stale pre-modification value of `$rs`** instead of the newly computed value:

* **Test Case 20:** `addi $31, $31, 8` followed immediately by `jr $31` wrote `0x0000000C` into `$31` by the WB stage (`[31] = 0x0000000c`), but `jr $31` jumped to stale `$31 = 0x00000004` (`tc20_ret_base`), executing `j tc20_fail` (`$8 = 0x00000BAD` instead of `0x00000088`).
* **Test Case 21 (Minimal Isolation):** `addi $9, $9, 24` followed immediately by `jr $9` updated `$9` to `0x00000034` (`0x1C + 0x18`), but `jr $9` jumped to stale `$9 = 0x0000001C` (`tc21_stale_target`), setting `$8 = 0x00000BAD` instead of `0x00000011`.
* **Contrast with Branches (Test Case 18):** Conditional branches (`beq`/`bne`) properly forward from `EX/MEM` and `MEM/WB` into the ID-stage branch comparator and stall on load-use hazards.

### 2. Hardware Root Cause
Because `jr` (`opcode = 6'b000000, funct = 6'b001000`) resolves its jump target (`PC_Next = rs_val`) in the **ID stage**, it has a RAW data hazard whenever an instruction in `EX` (`ID/EX` $\rightarrow$ `EX/MEM`) or `MEM` (`EX/MEM` $\rightarrow$ `MEM/WB`) writes to `IF/ID.rs`:
1. **Unforwarded `jr` Target MUX:** The `jr` jump-target path taps the raw Register File output `ReadData1` directly instead of the ID-stage forwarded `rs` operand (`ForwardA_ID`).
2. **Missing `jr` Stall Condition in Hazard Detection Unit:** Even with `EX/MEM -> ID` and `MEM/WB -> ID` forwarding, if the immediately preceding instruction in `ID/EX` is a load (`lw $rs, ...`, `ID_EX_MemRead == 1`) or an ALU instruction whose result is not yet latched into `EX/MEM` during the ID-stage `PC` setup, the Hazard Detection Unit must stall `PC` and `IF/ID` (inserting a bubble into `ID/EX`) just as it does for load-to-branch hazards.

### 3. Recommended Fix
* **ID-Stage Forwarding MUX for `jr`:** Route the forwarded `rs` value (shared with the branch comparator's `rs` forwarding MUX) to the `jr` next-PC multiplexer:
  ```verilog
  wire [31:0] id_rs_forwarded =
      (EX_MEM_RegWrite && (EX_MEM_WriteReg != 5'd0) && (EX_MEM_WriteReg == IF_ID_Rs) && !EX_MEM_MemRead) ? EX_MEM_ALUResult :
      (MEM_WB_RegWrite && (MEM_WB_WriteReg != 5'd0) && (MEM_WB_WriteReg == IF_ID_Rs))                    ? MEM_WB_WriteData :
                                                                                                         rf_rdata1;
  assign jr_target = id_rs_forwarded;
  ```
* **Hazard Detection Unit Stall for `jr`:** Assert `Stall` when `Jr` is in `ID` and either:
  * `ID_EX_RegWrite && (ID_EX_WriteReg != 5'd0) && (ID_EX_WriteReg == IF_ID_Rs)` (1-cycle stall so the ALU/load result advances to `EX/MEM` or `MEM/WB`), or
  * `EX_MEM_MemRead && (EX_MEM_WriteReg != 5'd0) && (EX_MEM_WriteReg == IF_ID_Rs)` (2nd stall cycle if a `lw` immediately preceded `jr`, allowing `lw` to reach `MEM/WB` for forwarding).