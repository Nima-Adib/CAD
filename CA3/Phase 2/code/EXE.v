`timescale 1ns / 1ps

// Execute stage

module EXE (
    input [31:0] pc_in,
    input [31:0] rs_val,
    input [31:0] rt_val,
    input [31:0] imm,
    input [4:0] alu_cmd,
    input alu_src_imm,
    input [4:0] dest_reg_in,
    input reg_write_in,
    input mem_read_in,
    input mem_write_in,
    input branch_in,
    input branch_ne_in,
    input jump_in,
    input jumpreg_in,
    input imm_shift,
    input [25:0] addr26_in,
    output [31:0] alu_result,
    output [31:0] rt_forward,
    output [4:0] dest_reg_out,
    output reg_write_out,
    output mem_read_out,
    output mem_write_out,
    output branch_taken,
    output [31:0] branch_target
);

  // immediate shifts: shamt goes to operand A, rt stays on operand B
  wire [31:0] exe_op_a = rs_val;
  wire [31:0] exe_op_b = alu_src_imm ? imm : rt_val;
  wire [31:0] exe_alu_out;
  wire exe_zero;
  ALU alu (
      .val1(exe_op_a),
      .val2(exe_op_b),
      .EXE_CMD(alu_cmd),
      .aluOut(exe_alu_out),
      .zero(exe_zero)
  );

  assign alu_result = exe_alu_out;
  assign rt_forward = rt_val;
  assign dest_reg_out = dest_reg_in;
  assign reg_write_out = reg_write_in;
  assign mem_read_out = mem_read_in;
  assign mem_write_out = mem_write_in;

  wire [31:0] exe_imm_shift = imm << 2;
  assign branch_target = pc_in + 32'd4 + exe_imm_shift;
  wire exe_eq = exe_zero;
  wire exe_neq = !exe_zero;
  assign branch_taken = (branch_in && exe_eq) || (branch_ne_in && exe_neq);

endmodule
