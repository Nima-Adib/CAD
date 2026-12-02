### 1. Exact Behavior of the Bug (What Happens)
When executing bitwise immediate instructions (`ori`, `andi`, `xori`), the processor performs **16-bit sign-extension** (`{{16{imm[15]}}, imm[15:0]}`) instead of **16-bit zero-extension** (`{16'b0, imm[15:0]}`), corrupting the upper 16 bits (`[31:16]`) whenever the immediate's most significant bit is `1`.

Specifically, our isolation tests proved three exact properties:
* **MSB-Dependent Trigger (`imm[15]`):**
  * In **Test Case 6**, `ori $8, $0, 0x7FFF` (`imm[15] == 0`) produced the exact expected **`0x00007FFF`**, because both zero-extension and sign-extension pad bits `[31:16]` with `0`.
  * Conversely, `ori $9, $0, 0x8000` (`imm[15] == 1`) produced **`0xFFFF8000`** instead of **`0x00008000`**, replicating `imm[15]` (`1`) across bits `[31:16]`.
* **Affects All Bitwise I-Type Instructions:** In **Test Case 2**, `ori $10, $0, 0xFFFF` produced `0xFFFFFFFF` instead of `0x0000FFFF`, `andi $11, $8, 0xFFFF` (with `$8 = 0xFFFFFFFF`) produced `0xFFFFFFFF` instead of `0x0000FFFF`, and `xori $12, $8, 0xFFFF` produced `0x00000000` instead of `0xFFFF0000`.
* **Persistent Datapath Behavior:** Unlike the `$0`-write fault, this behavior is stateless and deterministic—every bitwise immediate instruction with `imm[15] == 1` is sign-extended regardless of surrounding instructions or register destinations[cite: 2, 9].

---

### 2. Where It Comes From (Hardware Root Cause)
This fault originates in the **Main Control Unit** or the **Immediate Extension Unit** in the **ID stage**:

1. **Missing Zero-Extend Control Signal (`SignExt` / `ExtOp`) in the Main Control Unit:**
   In a standard MIPS pipeline, the Control Unit must distinguish between arithmetic/memory I-types (`addi`, `lw`, `sw`, `beq`, `bne`), which require `SignExt = 1`, and logical I-types (`andi` `6'b001100`, `ori` `6'b001101`, `xori` `6'b001110`), which require `SignExt = 0`. The Control Unit fails to de-assert `SignExt` for bitwise immediate opcodes, leaving `SignExt` stuck at `1`.
2. **Hardwired Sign-Extension in the Immediate Extension Module:**
   Alternatively, the Immediate Extension module omits the zero-extension multiplexer altogether (`assign imm_ext = SignExt ? {{16{imm[15]}}, imm} : {16'b0, imm};`) and hardwires sign-extension (`{{16{imm[15]}}, imm[15:0]}`) for all 16-bit immediates before latching the value into the **ID/EX pipeline register**[cite: 2, 9].