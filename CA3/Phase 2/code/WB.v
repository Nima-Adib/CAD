`timescale 1ns / 1ps

// Write Back stage
module WB (
    input [31:0] alu_in,
    input [31:0] mem_in,
    input [1:0] writeback_from_mem,
    input reg_write_in,
    input [31:0] pc_in,
    input [4:0] dest_reg_in,
    output [31:0] wback,
    output reg_write_out,
    output [4:0] dest_reg_out
);
  assign wback = (writeback_from_mem==2'b00) ? alu_in :
                   (writeback_from_mem==2'b01) ? mem_in :
                    (writeback_from_mem==2'b10) ? pc_in+3'd4 : 32'h00000000;
  assign reg_write_out = reg_write_in;
  assign dest_reg_out = dest_reg_in;

endmodule
