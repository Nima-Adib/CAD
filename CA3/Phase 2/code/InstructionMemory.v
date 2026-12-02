`timescale 1ns / 1ps

module InstructionMemory #(
    parameter WIDTH    = 32,            // Instruction width
    parameter DEPTH    = 1024,          // Number of words
    parameter MEM_FILE = "program.mem"  // Initialization file
) (
    input  wire [WIDTH-1:0] addr,
    output wire [WIDTH-1:0] instr
);

  reg [WIDTH-1:0] mem[0:DEPTH-1];
  integer i;
  initial begin
    // words not listed in the file read as 0 (= nop)
    for (i = 0; i < DEPTH; i = i + 1) mem[i] = {WIDTH{1'b0}};
    $readmemh(MEM_FILE, mem);
    for (i = 0; i < DEPTH; i = i + 1)
      TopPipeline_tb.shadow_imem[i] = mem[i];
  end

  assign instr = mem[addr[31:2]];

endmodule
