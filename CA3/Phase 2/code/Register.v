`timescale 1ns / 1ps

module Register #(
    parameter WIDTH = 32,
    parameter [WIDTH-1:0] RESET_VALUE = {WIDTH{1'b0}}
) (
    input clk,
    input rst,
    input loaden,
    input [WIDTH-1:0] pin,
    output [WIDTH-1:0] pout
);
  reg [WIDTH-1:0] regVal;
  always @(posedge clk or posedge rst) begin
    if (rst) regVal <= RESET_VALUE;
    else if (loaden) regVal <= pin;
  end
  assign pout = regVal;
endmodule

module RegisterWithFlush #(
    parameter WIDTH = 32,
    parameter [WIDTH-1:0] RESET_VALUE = {WIDTH{1'b0}},
    parameter [WIDTH-1:0] FLUSH_VALUE = {WIDTH{1'b0}}
) (
    input clk,
    input rst,
    input flush,
    input loaden,
    input [WIDTH-1:0] pin,
    output [WIDTH-1:0] pout
);
  reg [WIDTH-1:0] regVal;
  always @(posedge clk or posedge rst) begin
    if (rst) regVal <= RESET_VALUE;
    else if (flush) regVal <= FLUSH_VALUE;
    else if (loaden) regVal <= pin;
  end
  assign pout = regVal;
endmodule
