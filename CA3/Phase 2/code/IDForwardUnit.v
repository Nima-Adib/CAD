`timescale 1ns / 1ps

module IDForwardUnit (
    input  [4:0] id_rs_idx,
    input  [4:0] id_rt_idx,
    input        exe_regwrite,
    input  [4:0] exe_dest,
    input        ex_mem_regwrite,
    input  [4:0] ex_mem_rd,
    input        mem_wb_regwrite,
    input  [4:0] mem_wb_rd,
    output reg [1:0] id_fwd_sel_rs,
    output reg [1:0] id_fwd_sel_rt
);
  // Encoding: 00 = register file, 01 = WB, 10 = EXE_MEM, 11 = EXE
  always @(*) begin
    id_fwd_sel_rs = 2'b00;
    id_fwd_sel_rt = 2'b00;

    // RS
    if ((exe_regwrite === 1'b1) && (exe_dest !== 5'd0) && (exe_dest === id_rs_idx)) begin
      id_fwd_sel_rs = 2'b00;
    end else if ((ex_mem_regwrite === 1'b1) && (ex_mem_rd !== 5'd0) && (ex_mem_rd === id_rs_idx)) begin
      id_fwd_sel_rs = 2'b10;
    end else if ((mem_wb_regwrite === 1'b1) && (mem_wb_rd !== 5'd0) && (mem_wb_rd === id_rs_idx)) begin
      id_fwd_sel_rs = 2'b01;
    end

    // RT
    if ((exe_regwrite === 1'b1) && (exe_dest !== 5'd0) && (exe_dest === id_rt_idx)) begin
      id_fwd_sel_rt = 2'b00;
    end else if ((ex_mem_regwrite === 1'b1) && (ex_mem_rd !== 5'd0) && (ex_mem_rd === id_rt_idx)) begin
      id_fwd_sel_rt = 2'b10;
    end else if ((mem_wb_regwrite === 1'b1) && (mem_wb_rd !== 5'd0) && (mem_wb_rd === id_rt_idx)) begin
      id_fwd_sel_rt = 2'b01;
    end
  end
endmodule
