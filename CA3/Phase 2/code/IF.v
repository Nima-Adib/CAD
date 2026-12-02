`timescale 1ns / 1ps

module IF (
    input         clk,
    input         rst,
    input         pc_en,
    input  [31:0] pc_in,
    input         pc_load,
    output [31:0] pc_out,
    output [31:0] instr
);
  reg [31:0] if_pc;
  always @(posedge clk or posedge rst) begin
    if (rst) if_pc <= 32'h0;
    else if (pc_load) if_pc <= pc_in;       // branch/jump update should override stalls
    else if (!pc_en) if_pc <= if_pc;        // stall: hold current PC
    else if_pc <= if_pc + 32'd4;
  end

  assign pc_out = if_pc;

  InstructionMemory imem (
      .addr (if_pc),
      .instr(instr)
  );

endmodule
