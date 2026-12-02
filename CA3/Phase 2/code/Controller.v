`timescale 1ns / 1ps

`ifndef CPU_DEFINES_VH
`define CPU_DEFINES_VH
`define OPC_RTYPE 6'b000000

// I-type opcodes
`define OPC_ADDI 6'b001000
`define OPC_ADDIU 6'b001001
`define OPC_ANDI 6'b001100
`define OPC_ORI 6'b001101
`define OPC_XORI 6'b001110
`define OPC_LUI 6'b001111
`define OPC_SLTI 6'b001010
`define OPC_SLTIU 6'b001011

`define OPC_LW 6'b100011
`define OPC_SW 6'b101011

`define OPC_BEQ 6'b000100
`define OPC_BNE 6'b000101

// J-type opcodes
`define OPC_J 6'b000010
`define OPC_JAL 6'b000011

// R-type function codes
`define FUNC_ADD 6'b100000
`define FUNC_ADDU 6'b100001
`define FUNC_SUB 6'b100010
`define FUNC_SUBU 6'b100011
`define FUNC_SLT 6'b101010
`define FUNC_SLTU 6'b101011
`define FUNC_AND 6'b100100
`define FUNC_OR 6'b100101
`define FUNC_XOR 6'b100110
`define FUNC_NOR 6'b100111
`define FUNC_SLL 6'b000000
`define FUNC_SRL 6'b000010
`define FUNC_SRA 6'b000011
`define FUNC_SLLV 6'b000100
`define FUNC_SRLV 6'b000110
`define FUNC_SRAV 6'b000111
`define FUNC_JR 6'b001000
`define FUNC_JALR 6'b001001


// ALU /EXE command encoding
`define WORD_LEN 32
`define EXE_CMD_LEN 5

`define EXE_ADD 5'b00000
`define EXE_SUB 5'b00001
`define EXE_AND 5'b00010
`define EXE_OR 5'b00011
`define EXE_NOR 5'b00100
`define EXE_XOR 5'b00101

`define EXE_SLA 5'b00110 // logical left
`define EXE_SLL 5'b00111 // logical left (alternate)
`define EXE_SRA 5'b01000 // arithmetic right
`define EXE_SRL 5'b01001 // logical right

`define EXE_SLT 5'b01010
`define EXE_SLTU 5'b01011
`define EXE_LUI 5'b01100
`endif

module Controller (
    input      [             5:0] opc,
    input      [             5:0] func,
    output reg [             1:0] RegDst,
    output reg                    RegWrite,
    output reg                    ALUSrc,
    output reg                    ExtSel,
    output reg                    MemRd,
    output reg                    MemWr,
    output reg [             1:0] WBSrc,
    output reg                    Branch,
    output reg                    BranchNe,
    output reg                    Jump,
    output reg                    JumpReg,
    output reg [`EXE_CMD_LEN-1:0] EXE_CMD,
    output reg 			  imm_shift
    //output reg 			  imm_reg;
);

  always @(*) begin
    // defaults
    RegDst   = 0;
    RegWrite = 0;
    ALUSrc   = 0;
    ExtSel   = 1;
    MemRd    = 0;
    MemWr    = 0;
    WBSrc    = 2'b00;
    Branch   = 0;
    BranchNe = 0;
    Jump     = 0;
    JumpReg  = 0;
    imm_shift = 0;
    EXE_CMD  = `EXE_ADD;

    case (opc)
      `OPC_RTYPE: begin
        RegDst   = 2'b01;
        RegWrite = 1;
        ALUSrc   = 0;
        WBSrc    = 2'b00;
        case (func)
          `FUNC_ADD, `FUNC_ADDU: EXE_CMD = `EXE_ADD;
          `FUNC_SUB, `FUNC_SUBU: EXE_CMD = `EXE_SUB;
          `FUNC_AND: EXE_CMD = `EXE_AND;
          `FUNC_OR: EXE_CMD = `EXE_OR;
          `FUNC_XOR: EXE_CMD = `EXE_XOR;
          `FUNC_NOR: EXE_CMD = `EXE_NOR;
          `FUNC_SLL: begin
		EXE_CMD = `EXE_SLA;
		imm_shift = 1'b1;
	   end
	  `FUNC_SLLV: EXE_CMD = `EXE_SLA;

          `FUNC_SRL: begin
		EXE_CMD = `EXE_SRL;
		imm_shift = 1'b1;
	   end
	  `FUNC_SRLV: EXE_CMD = `EXE_SRL;
          `FUNC_SRA: begin
		EXE_CMD = `EXE_SRA;
		imm_shift = 1'b1;
	   end
	  `FUNC_SRAV: EXE_CMD = `EXE_SRA;
          `FUNC_SLT: EXE_CMD = `EXE_SLT;
          `FUNC_SLTU: EXE_CMD = `EXE_SLTU;
          `FUNC_JR: begin
            JumpReg  = 1;
            RegWrite = 0;
          end
          `FUNC_JALR: begin
            JumpReg = 1;
            RegWrite = 1;  // write PC+4 to rd
            RegDst = 2'b01;
            WBSrc = 2'b10;
          end
          default: EXE_CMD = `EXE_ADD;
        endcase
      end

      // I-type
      `OPC_ADDI, `OPC_ADDIU: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 1;
        EXE_CMD  = `EXE_ADD;
      end

      `OPC_ANDI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 0;
        EXE_CMD  = `EXE_AND;
      end
      `OPC_ORI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 0;
        EXE_CMD  = `EXE_OR;
      end
      `OPC_XORI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 0;
        EXE_CMD  = `EXE_XOR;
      end
      `OPC_LUI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 0;
        EXE_CMD  = `EXE_ADD;
      end

      `OPC_SLTI: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 1;
        EXE_CMD  = `EXE_SLT;
      end
      `OPC_SLTIU: begin
        RegWrite = 1;
        ALUSrc   = 1;
        ExtSel   = 1;
        EXE_CMD  = `EXE_SLTU;
      end

      `OPC_LW: begin
        RegWrite = 1;
        ALUSrc = 1;
        MemRd = 1;
        WBSrc = 2'b01;
        EXE_CMD = `EXE_ADD;
      end
      `OPC_SW: begin
        ALUSrc  = 1;
        MemWr   = 1;
        EXE_CMD = `EXE_ADD;
      end

      `OPC_BEQ: begin
        Branch  = 1;
        EXE_CMD = `EXE_SUB;
      end
      `OPC_BNE: begin
        BranchNe = 1;
        EXE_CMD  = `EXE_SUB;
      end

      `OPC_J: begin
        Jump = 1;
      end
      `OPC_JAL: begin
        Jump = 1;
        RegWrite = 1;
        WBSrc = 2'b10;
        RegDst = 2'b10;
      end

      default: begin
      end
    endcase
  end
endmodule
