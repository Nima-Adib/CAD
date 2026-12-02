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

module ID (
    input                         clk,
    input                         rst,
    input      [            31:0] pc_in,
    input      [            31:0] instr_in,
    input      [            31:0] wb_wdata,
    input                         wb_we,
    input      [             4:0] wb_dest,
    // ID-stage forwarding inputs
    input      [1:0]               id_fwd_sel_rs,
    input      [1:0]               id_fwd_sel_rt,
    input      [31:0]              fwd_exe_data,
    input      [31:0]              fwd_exemem_data,
    input      [31:0]              fwd_wb_data,
    output     [            31:0] pc_out,
    output     [            31:0] instr_out,
    output     [            31:0] reg_rs,
    output     [            31:0] reg_rt,
  output     [             4:0] rs_idx_out,
  output     [             4:0] rt_idx_out,
  output                        rs_used,
  output                        rt_used,
    output     [            31:0] imm_ext,
    output                        pc_load,
    output     [            31:0] pc_target,
    output reg                    reg_write,
    output reg                    mem_read,
    output reg                    mem_write,
    output reg                    alu_src_imm,
    output reg [`EXE_CMD_LEN-1:0] alu_cmd,
    output                        branch,
    output                        branch_ne,
    output                        jump,
    output                        jumpreg,
    output 		          imm_shift,
    output     [            25:0] addr26_out,
    output reg [             1:0] WbSrcOut,
    output reg [             4:0] dest_reg
);

  assign pc_out = pc_in;
  assign instr_out = instr_in;

  wire [4:0] id_rs_idx = instr_in[25:21];
  wire [4:0] id_rt_idx = instr_in[20:16];
  wire [4:0] id_rd_idx = instr_in[15:11];

  assign rs_idx_out = id_rs_idx;
  assign rt_idx_out = id_rt_idx;

  wire id_ctrl_ExtSel;

  ImmExtend imm (
      .instruction(instr_in),
      .sign_ext(1'b1),
      .imm_shift(imm_shift),
      .imm32(imm_ext)
  );

  wire [1:0] id_ctrl_RegDst;
  wire id_ctrl_RegWrite;
  wire id_ctrl_ALUSrc;
  wire id_ctrl_MemRd;
  wire id_ctrl_MemWr;
  wire [1:0] id_ctrl_WBSrc;

  wire id_ctrl_Jump;
  wire id_ctrl_JumpReg;
  wire [`EXE_CMD_LEN-1:0] id_ctrl_EXE_CMD;

  Controller ctrl (
      .opc(instr_in[31:26]),
      .func(instr_in[5:0]),
      .RegDst(id_ctrl_RegDst),
      .RegWrite(id_ctrl_RegWrite),
      .ALUSrc(id_ctrl_ALUSrc),
      .ExtSel(id_ctrl_ExtSel),
      .MemRd(id_ctrl_MemRd),
      .MemWr(id_ctrl_MemWr),
      .WBSrc(id_ctrl_WBSrc),
      .Branch(branch),
      .BranchNe(branch_ne),
      .Jump(id_ctrl_Jump),
      .JumpReg(id_ctrl_JumpReg),
      .EXE_CMD(id_ctrl_EXE_CMD),
      .imm_shift(imm_shift)
  );

  wire [31:0] id_rf_r1, id_rf_r2;

  RegisterFile rf (
      .clk(clk),
      .rst(rst),
      .src1(id_rs_idx),
      .src2(id_rt_idx),
      .destWB(wb_dest),
      .resultWB(wb_wdata),
      .writeBackEn(wb_we),
      .reg1(id_rf_r1),
      .reg2(id_rf_r2)
  );

  // Select forwarded values for ID-stage (used by branch/jr)
  reg [31:0] reg_rs_r;
  reg [31:0] reg_rt_r;

  always @(*) begin
    case (id_fwd_sel_rs)
      2'b11: reg_rs_r = fwd_exe_data;
      2'b10: reg_rs_r = fwd_exemem_data;
      2'b01: reg_rs_r = fwd_wb_data;
      default: reg_rs_r = id_rf_r1;
    endcase

    case (id_fwd_sel_rt)
      2'b11: reg_rt_r = fwd_exe_data;
      2'b10: reg_rt_r = fwd_exemem_data;
      2'b01: reg_rt_r = fwd_wb_data;
      default: reg_rt_r = id_rf_r2;
    endcase
  end

  assign reg_rs = reg_rs_r;
  assign reg_rt = reg_rt_r;
  assign rs_used = ~(id_ctrl_Jump & ~id_ctrl_JumpReg);  // pure jump ignores rs register
  assign rt_used = (~id_ctrl_ALUSrc) | id_ctrl_MemWr;    // ALU register ops or stores use rt as source


  wire [31:0] id_imm_shift = imm_ext << 2;
  wire [31:0] id_pc_plus4 = pc_in + 32'd4;
  wire [31:0] id_j_target = {id_pc_plus4[31:28], instr_in[25:0], 2'b00};
  assign jump = id_ctrl_Jump;
  assign jumpreg = id_ctrl_JumpReg;
  assign addr26_out = instr_in[25:0];
  assign pc_target = (id_ctrl_JumpReg) ? reg_rs : (id_ctrl_Jump) ? id_j_target : 32'bx;
  assign pc_load = id_ctrl_Jump | id_ctrl_JumpReg;

  always @(*) begin
    reg_write = id_ctrl_RegWrite;
    mem_read = id_ctrl_MemRd;
    mem_write = id_ctrl_MemWr;
    alu_src_imm = id_ctrl_ALUSrc;
    WbSrcOut = id_ctrl_WBSrc;
    alu_cmd = id_ctrl_EXE_CMD;

    case (id_ctrl_RegDst)
      2'b00:   dest_reg = id_rt_idx;
      2'b01:   dest_reg = id_rd_idx;
      2'b10:   dest_reg = 5'd31;
      default: dest_reg = id_rt_idx;
    endcase

  end
endmodule
