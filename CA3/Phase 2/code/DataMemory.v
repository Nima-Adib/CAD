`timescale 1ns / 1ps

module DataMemory #(
    parameter WIDTH    = 32,            // Data width
    parameter DEPTH    = 1024,          // Number of words
    parameter MEM_FILE = "data50.mem"   // Initialization file
) (
    input                  clk,
    input                  memWrite,
    input                  memRead,
    input      [     31:0] addr,
    input      [WIDTH-1:0] writeData,
    output reg [WIDTH-1:0] readData
);
  reg [WIDTH-1:0] mem[0:DEPTH-1];
  integer i;

  initial begin
    // words not listed in the file start at 0
    for (i = 0; i < DEPTH; i = i + 1) mem[i] = {WIDTH{1'b0}};
    $readmemh(MEM_FILE, mem);
    for (i = 0; i < DEPTH; i = i + 1)
      TopPipeline_tb.shadow_dmem[i] = mem[i];
  end

  // Asynchronous read
  always @(*) begin
    if (memRead) readData = mem[addr[31:2]];
    else readData = {WIDTH{1'b0}};
  end

  // Synchronous write
  always @(posedge clk) begin
    if (memWrite) begin
      mem[addr[31:2]] <= writeData;
      TopPipeline_tb.shadow_dmem[addr[31:2]] <= writeData;
    end
  end


endmodule
