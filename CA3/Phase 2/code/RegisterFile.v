`timescale 1ns / 1ps

module RegisterFile (
    input clk,
    rst,
    input [4:0] src1,
    src2,
    destWB,
    input [31:0] resultWB,
    input writeBackEn,
    output reg [31:0] reg1,
    reg2
);

  reg [31:0] registers[0:31];
  integer i;

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      for (i = 0; i < 32; i = i + 1) begin
        registers[i] <= 32'b0;
        TopPipeline_tb.shadow_registerFile[i] <= 32'b0;
      end
    end else begin
      if (writeBackEn && (destWB != 5'd0)) begin
        registers[destWB] <= resultWB;
        TopPipeline_tb.shadow_registerFile[destWB] <= resultWB;
      end
    end
  end

  always @(*) begin
    //this gonna handle the forwarding from write back stage
    if ((writeBackEn === 1'b1) && (destWB === src1)) begin
      reg1 = resultWB;
    end else begin
      reg1 = registers[src1];
    end

    if ((writeBackEn === 1'b1) && (destWB === src2)) begin
      reg2 = resultWB;
    end else begin
      reg2 = registers[src2];
    end
  end


endmodule
