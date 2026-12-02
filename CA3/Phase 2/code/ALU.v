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

module ALU (val1, val2, EXE_CMD, aluOut , zero);
  input [`WORD_LEN-1:0] val1, val2;
  input [`EXE_CMD_LEN-1:0] EXE_CMD;
  output reg [`WORD_LEN-1:0] aluOut;
  output wire zero;

  always @ ( * ) begin
    case (EXE_CMD)
      `EXE_ADD: aluOut = val1 + val2;
      `EXE_SUB: aluOut = val1 - val2;
      `EXE_AND: aluOut = val1 & val2;
      `EXE_OR:  aluOut = val1 | val2;
      `EXE_NOR: aluOut = ~(val1 | val2);
      `EXE_XOR: aluOut = val1 ^ val2;
      // shifts: val2 = value (rt), val1 = shift amount (rs or shamt)
      `EXE_SLA: aluOut = val2 << val1[4:0];
      `EXE_SLL: aluOut = val2 << val1[4:0];
      `EXE_SRA: aluOut = $signed(val2) >>> val1[4:0];
      `EXE_SRL: aluOut = val2 >> val1[4:0];
      `EXE_LUI: aluOut = {val2[15:0], 16'b0};
      `EXE_SLT: aluOut = ($signed(val1) < $signed(val2)) ? 32'b1 : 32'b0;
      `EXE_SLTU: aluOut= (val1 < val2) ? 32'b1 : 32'b0;
      default:  aluOut = {`WORD_LEN{1'b0}};
    endcase
  end

  assign zero = (aluOut == 0);

endmodule
