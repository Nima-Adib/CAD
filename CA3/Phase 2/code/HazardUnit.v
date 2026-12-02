`timescale 1ns / 1ps

module HazardUnit (
    input        id_rs_used,
    input        id_rt_used,
    input  [4:0] id_rs_idx,
    input  [4:0] id_rt_idx,
    input        exe_mem_read,
    input  [4:0] exe_dest_idx,
    input        exe_branch_taken,
    output       stall_if,
    output       stall_id,
    output       flush_ifid,
    output       flush_idexe
);
  // Only assert load-use hazard when exe_mem_read is definitively 1
  // and the destination matches a source in ID (use case-equality so X mismatches are false).
  wire exe_mem_rd_match_rs = (exe_dest_idx === id_rs_idx);
  wire exe_mem_rd_match_rt = (exe_dest_idx === id_rt_idx);
  wire load_use_hazard = (exe_mem_read === 1'b1) && (
                          ((id_rs_used === 1'b1) && exe_mem_rd_match_rs) ||
                          ((id_rt_used === 1'b1) && exe_mem_rd_match_rt)
                         );

  assign stall_if = load_use_hazard ? 1'b1 : 1'b0;
  assign stall_id = load_use_hazard ? 1'b1 : 1'b0;

  // Avoid propagating X from exe_branch_taken into flush signals.
  assign flush_ifid = (exe_branch_taken === 1'b1) ? 1'b1 : 1'b0;
  assign flush_idexe = ((exe_branch_taken === 1'b1) || load_use_hazard) ? 1'b1 : 1'b0;
endmodule
