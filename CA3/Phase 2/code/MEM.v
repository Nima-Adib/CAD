`timescale 1ns / 1ps

module MEM (
    input clk,
    input [31:0] alu_in,
    input [31:0] rt_in,
    input mem_read,
    input mem_write,
    input [4:0] dest_reg_in,
    input reg_write_in,
    output [31:0] mem_data_out,
    output [4:0] dest_reg_out,
    output reg_write_out
);
  wire [31:0] mem_rdata;
  DataMemory dmem (
      .clk(clk),
      .memWrite(mem_write),
      .memRead(mem_read),
      .addr(alu_in),
      .writeData(rt_in),
      .readData(mem_rdata)
  );
  assign mem_data_out  = mem_rdata;
  assign dest_reg_out  = dest_reg_in;
  assign reg_write_out = reg_write_in;

endmodule
