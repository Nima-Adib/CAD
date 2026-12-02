`timescale 1ns / 1ps

module ForwardUnit (
    input  [4:0] id_ex_rs,
    input  [4:0] id_ex_rt,
    input        ex_mem_regwrite,
    input  [4:0] ex_mem_rd,
    input        mem_wb_regwrite,
    input  [4:0] mem_wb_rd,
    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);
  always @(*) begin
    // default no-forward
    forward_a = 2'b00;
    forward_b = 2'b00;

    // use case-equality checks to avoid X == comparisons returning X
    if ((ex_mem_regwrite === 1'b1) && (ex_mem_rd !== 5'd0) && (ex_mem_rd === id_ex_rs)) begin
      forward_a = 2'b10;
    end else if ((mem_wb_regwrite === 1'b1) && (mem_wb_rd !== 5'd0) && (mem_wb_rd === id_ex_rs)) begin
      forward_a = 2'b01;
    end

    if ((ex_mem_regwrite === 1'b1) && (ex_mem_rd !== 5'd0) && (ex_mem_rd === id_ex_rt)) begin
      forward_b = 2'b10;
    end else if ((mem_wb_regwrite === 1'b1) && (mem_wb_rd !== 5'd0) && (mem_wb_rd === id_ex_rt)) begin
      forward_b = 2'b01;
    end
  end
endmodule
