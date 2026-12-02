`timescale 1ns / 1ps

module ImmExtend (
    input  wire [31:0] instruction,
    input  wire        sign_ext,
    input  wire        imm_shift,
    output wire [31:0] imm32
);

    wire [15:0] imm16;
    wire [4:0]  shamt;

    assign imm16 = instruction[15:0];
    assign shamt = instruction[10:6];

    assign imm32 = imm_shift
                 ? {27'b0, shamt}
                 : (sign_ext
                     ? {{16{imm16[15]}}, imm16}
                     : {16'b0, imm16});

endmodule
