`timescale 1ns / 1ps

module TopPipeline (
    input         clk,
    input         rst
);
  wire [31:0] if_pc, if_instr;

  wire hazard_stall_if;
  wire hazard_stall_id;
  wire hazard_flush_ifid;
  wire hazard_flush_idexe;

  wire id_pc_load;
  // don't take an ID-stage jump (jr/jalr) while a load-use stall holds ID
  wire id_jump_go = id_pc_load & ~hazard_stall_id;
  wire if_pc_load;
  wire [31:0] id_pc_target, if_pc_target;
  IF if_stage (
      .clk(clk),
      .rst(rst),
      .pc_en((hazard_stall_if === 1'b1) ? 1'b0 : 1'b1),
      .pc_in(if_pc_target),
      .pc_load(if_pc_load),
      .pc_out(if_pc),
      .instr(if_instr)
  );
  wire [31:0] wb_wdata;
  wire [4:0] wb_dest_reg;
  wire wb_regwrite;
    // ID forwarding / EXE forward signals (declare before use)
    wire [31:0] exe_alu_res;
    wire [31:0] exe_rt_forward;
    wire [31:0] ex_mem_forward_data;
    wire [1:0] id_fwd_sel_rs, id_fwd_sel_rt;

  wire [31:0] if_id_pc, if_id_instr;
  RegisterWithFlush #(
      .WIDTH(32)
  ) IF_ID_PC (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_ifid | id_jump_go),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(if_pc),
      .pout(if_id_pc)
  );
  RegisterWithFlush #(
      .WIDTH(32),
      .FLUSH_VALUE(32'h0000_0000)
  ) IF_ID_IR (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_ifid | id_jump_go),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(if_instr),
      .pout(if_id_instr)
  );




    wire [31:0] id_pc_out, id_instr_out, id_rs, id_rt, id_imm;
  wire id_reg_write, id_mem_read, id_mem_write, id_alu_src_imm;
  wire [1:0] id_wb_src;
  wire [4:0] id_alu_cmd, id_dest_reg;
  wire id_branch, id_branch_ne, id_jump, id_jumpreg;
  wire [25:0] id_addr26;
  wire [4:0] id_rs_idx, id_rt_idx;
  wire id_rs_used, id_rt_used;
  wire imm_shift;
  ID id_stage (
      .clk(clk),
      .rst(rst),
      .pc_in(if_id_pc),
      .instr_in(if_id_instr),
      .wb_wdata(wb_wdata),
      .wb_we(wb_regwrite),
      .wb_dest(wb_dest_reg),
      .id_fwd_sel_rs(id_fwd_sel_rs),
      .id_fwd_sel_rt(id_fwd_sel_rt),
      .fwd_exe_data(exe_alu_res),
      .fwd_exemem_data(ex_mem_forward_data),
      .fwd_wb_data(wb_wdata),
      .pc_out(id_pc_out),
      .instr_out(id_instr_out),
      .reg_rs(id_rs),
      .reg_rt(id_rt),
      .rs_idx_out(id_rs_idx),
      .rt_idx_out(id_rt_idx),
      .rs_used(id_rs_used),
      .rt_used(id_rt_used),
      .imm_ext(id_imm),
      .pc_load(id_pc_load),
      .pc_target(id_pc_target),
      .reg_write(id_reg_write),
      .mem_read(id_mem_read),
      .mem_write(id_mem_write),
      .alu_cmd(id_alu_cmd),
      .alu_src_imm(id_alu_src_imm),
      .WbSrcOut(id_wb_src),
      .dest_reg(id_dest_reg),
      .branch(id_branch),
      .branch_ne(id_branch_ne),
      .jump(id_jump),
      .jumpreg(id_jumpreg),
      .imm_shift(imm_shift),
      .addr26_out(id_addr26)
  );


  wire [31:0] id_exe_pc, id_exe_rs, id_exe_rt, id_exe_imm;
  wire id_exe_reg_write, id_exe_mem_read, id_exe_mem_write, id_exe_alu_src;
  wire [4:0] id_exe_alu_cmd, id_exe_dest;
    wire [4:0] id_exe_rs_idx, id_exe_rt_idx;

  RegisterWithFlush #(
      .WIDTH(32)
  ) ID_EXE_PC (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_pc_out),
      .pout(id_exe_pc)
  );
  RegisterWithFlush #(
      .WIDTH(32)
  ) ID_EXE_RS (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_rs),
      .pout(id_exe_rs)
  );
  RegisterWithFlush #(
      .WIDTH(32)
  ) ID_EXE_RT (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_rt),
      .pout(id_exe_rt)
  );
  RegisterWithFlush #(
      .WIDTH(32)
  ) ID_EXE_IMM (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_imm),
      .pout(id_exe_imm)
  );
  RegisterWithFlush #(
      .WIDTH(5)
  ) ID_EXE_ALU_CMD (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_alu_cmd),
      .pout(id_exe_alu_cmd)
  );
  RegisterWithFlush #(
      .WIDTH(5)
  ) ID_EXE_DEST (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_dest_reg),
      .pout(id_exe_dest)
  );
  RegisterWithFlush #(
      .WIDTH(5)
  ) ID_EXE_RS_IDX (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_rs_idx),
      .pout(id_exe_rs_idx)
  );
  RegisterWithFlush #(
      .WIDTH(5)
  ) ID_EXE_RT_IDX (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_rt_idx),
      .pout(id_exe_rt_idx)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_REGW (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_reg_write),
      .pout(id_exe_reg_write)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_MEMR (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_mem_read),
      .pout(id_exe_mem_read)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_MEMW (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_mem_write),
      .pout(id_exe_mem_write)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_ALUSRC (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_alu_src_imm),
      .pout(id_exe_alu_src)
  );
 wire imm_shift_exe;
 RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_imm_shift (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(imm_shift),
      .pout(imm_shift_exe)
  );
  wire [1:0] exe_wb_src;
  RegisterWithFlush #(
      .WIDTH(2)
  ) ID_EXE_WBSEL (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_wb_src),
      .pout(exe_wb_src)
  );

  wire id_exe_branch, id_exe_branch_ne, id_exe_jump, id_exe_jumpreg;
  wire [25:0] id_exe_addr26;
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_BR (
      .clk(clk),
      .rst(rst),
      .flush(1'b0),
      .loaden((hazard_stall_id === 1'b1) ? 1'b0 : 1'b1),
      .pin(id_branch),
      .pout(id_exe_branch)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_BRNE (
      .clk(clk),
      .rst(rst),
      .flush(1'b0),
      .loaden(~hazard_stall_id),
      .pin(id_branch_ne),
      .pout(id_exe_branch_ne)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_J (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden(~hazard_stall_id),
      .pin(id_jump),
      .pout(id_exe_jump)
  );
  RegisterWithFlush #(
      .WIDTH(1)
  ) ID_EXE_JR (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden(~hazard_stall_id),
      .pin(id_jumpreg),
      .pout(id_exe_jumpreg)
  );
  RegisterWithFlush #(
      .WIDTH(26)
  ) ID_EXE_ADDR (
      .clk(clk),
      .rst(rst),
      .flush(hazard_flush_idexe),
      .loaden(~hazard_stall_id),
      .pin(id_addr26),
      .pout(id_exe_addr26)
  );
  wire [1:0] mem_wb_src, wb_wb_src;
  Register #(
      .WIDTH(2)
  ) EXE_MEM_WBSEL (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_wb_src),
      .pout(mem_wb_src)
  );
  Register #(
      .WIDTH(2)
  ) MEM_WB_WBSEL (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(mem_wb_src),
      .pout(wb_wb_src)
  );


    wire [4:0] exe_dest;
    wire exe_regw, exe_memr, exe_memw;
    wire [31:0] exe_mem_alu, exe_mem_rt;
    wire [4:0] exe_mem_dest;
    wire exe_mem_regw, exe_mem_memr, exe_mem_memw;
    wire [31:0] mem_rddata;
    wire [4:0] mem_dest;
    wire mem_regw;
    wire [1:0] forward_a_sel, forward_b_sel;
    wire [31:0] exe_rs_value, exe_rt_value;

    ForwardUnit forward_unit (
            .id_ex_rs(id_exe_rs_idx),
            .id_ex_rt(id_exe_rt_idx),
            .ex_mem_regwrite(exe_mem_regw),
            .ex_mem_rd(exe_mem_dest),
            .mem_wb_regwrite(wb_regwrite),
            .mem_wb_rd(wb_dest_reg),
            .forward_a(forward_a_sel),
            .forward_b(forward_b_sel)
    );

    // ID-stage forwarding unit: forwards EXE/EXE-MEM/WB results to ID for branch/jr
    IDForwardUnit id_forward (
        .id_rs_idx(id_rs_idx),
        .id_rt_idx(id_rt_idx),
        .exe_regwrite(exe_regw),
        .exe_dest(exe_dest),
        .ex_mem_regwrite(exe_mem_regw),
        .ex_mem_rd(exe_mem_dest),
        .mem_wb_regwrite(wb_regwrite),
        .mem_wb_rd(wb_dest_reg),
        .id_fwd_sel_rs(id_fwd_sel_rs),
        .id_fwd_sel_rt(id_fwd_sel_rt)
    );

    assign ex_mem_forward_data = exe_mem_memr ? mem_rddata : exe_mem_alu;
    assign exe_rs_value = (forward_a_sel == 2'b10) ? ex_mem_forward_data
                                            : (forward_a_sel == 2'b01) ? wb_wdata
                                            : id_exe_rs;
    assign exe_rt_value = (forward_b_sel == 2'b10) ? ex_mem_forward_data
                                            : (forward_b_sel == 2'b01) ? wb_wdata
                                            : id_exe_rt;

  wire exe_branch_taken;
  wire [31:0] exe_branch_target;
  wire [31:0] exe_alu_raw;
  // jal/jalr: carry the link address (PC+4) so forwarding sees the right value
  assign exe_alu_res = (exe_wb_src == 2'b10) ? id_exe_pc + 32'd4 : exe_alu_raw;
  EXE exe_stage (
      .pc_in(id_exe_pc),
      .rs_val(exe_rs_value),
      .rt_val(exe_rt_value),
      .imm(id_exe_imm),
      .alu_cmd(id_exe_alu_cmd),
      .alu_src_imm(id_exe_alu_src),
      .dest_reg_in(id_exe_dest),
      .reg_write_in(id_exe_reg_write),
      .mem_read_in(id_exe_mem_read),
      .mem_write_in(id_exe_mem_write),
      .branch_in(id_exe_branch),
      .branch_ne_in(id_exe_branch_ne),
      .jump_in(id_exe_jump),
      .jumpreg_in(id_exe_jumpreg),
      .addr26_in(id_exe_addr26),
      .alu_result(exe_alu_raw),
      .rt_forward(exe_rt_forward),
      .dest_reg_out(exe_dest),
      .reg_write_out(exe_regw),
      .mem_read_out(exe_memr),
      .mem_write_out(exe_memw),
      .branch_taken(exe_branch_taken),
      .branch_target(exe_branch_target),
      .imm_shift(imm_shift_exe)
  );
    wire [31:0] exe_mem_pc, mem_wb_pc;
  Register #(
      .WIDTH(32)
  ) EXE_MEM_PC (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(id_exe_pc),
      .pout(exe_mem_pc)
  );
  Register #(
      .WIDTH(32)
  ) MEM_WB_PC (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_mem_pc),
      .pout(mem_wb_pc)
  );
  Register #(
      .WIDTH(32)
  ) EXE_MEM_ALU (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_alu_res),
      .pout(exe_mem_alu)
  );
  Register #(
      .WIDTH(32)
  ) EXE_MEM_RT (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_rt_forward),
      .pout(exe_mem_rt)
  );
  Register #(
      .WIDTH(5)
  ) EXE_MEM_DEST (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_dest),
      .pout(exe_mem_dest)
  );
  Register #(
      .WIDTH(1)
  ) EXE_MEM_REGW (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_regw),
      .pout(exe_mem_regw)
  );
  Register #(
      .WIDTH(1)
  ) EXE_MEM_MEMR (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_memr),
      .pout(exe_mem_memr)
  );
  Register #(
      .WIDTH(1)
  ) EXE_MEM_MEMW (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_memw),
      .pout(exe_mem_memw)
  );

    // MEM stage
  MEM mem_stage (
      .clk(clk),
      .alu_in(exe_mem_alu),
      .rt_in(exe_mem_rt),
      .mem_read(exe_mem_memr),
      .mem_write(exe_mem_memw),
      .dest_reg_in(exe_mem_dest),
      .reg_write_in(exe_mem_regw),
      .mem_data_out(mem_rddata),
      .dest_reg_out(mem_dest),
      .reg_write_out(mem_regw)
  );

  // MEM/WB registers
  wire [31:0] mem_wb_alu, mem_wb_mem;
  wire [4:0] mem_wb_dest;
  wire mem_wb_regw;
  Register #(
      .WIDTH(32)
  ) MEM_WB_ALU (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(exe_mem_alu),
      .pout(mem_wb_alu)
  );
  Register #(
      .WIDTH(32)
  ) MEM_WB_MEM (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(mem_rddata),
      .pout(mem_wb_mem)
  );
  Register #(
      .WIDTH(5)
  ) MEM_WB_DEST (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(mem_dest),
      .pout(mem_wb_dest)
  );
  Register #(
      .WIDTH(1)
  ) MEM_WB_REGW (
      .clk(clk),
      .rst(rst),
      .loaden(1'b1),
      .pin(mem_regw),
      .pout(mem_wb_regw)
  );


  WB wb_stage (
      .alu_in(mem_wb_alu),
      .mem_in(mem_wb_mem),
      .writeback_from_mem(wb_wb_src),
      .reg_write_in(mem_wb_regw),
      .dest_reg_in(mem_wb_dest),
      .wback(wb_wdata),
      .reg_write_out(wb_regwrite),
      .dest_reg_out(wb_dest_reg),
      .pc_in(mem_wb_pc)
  );


  assign if_pc_load   = exe_branch_taken | id_jump_go;
  assign if_pc_target = (exe_branch_taken) ? exe_branch_target : id_pc_target;

    HazardUnit hazard_unit (
            .id_rs_used(id_rs_used),
            .id_rt_used(id_rt_used),
            .id_rs_idx(id_rs_idx),
            .id_rt_idx(id_rt_idx),
            .exe_mem_read(exe_memr),
            .exe_dest_idx(exe_dest),
            .exe_branch_taken(exe_branch_taken),
            .stall_if(hazard_stall_if),
            .stall_id(hazard_stall_id),
            .flush_ifid(hazard_flush_ifid),
            .flush_idexe(hazard_flush_idexe)
    );

endmodule
