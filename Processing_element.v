`timescale 1ns/1ps
`include "./design/IF_Stage.v"
`include "./design/ID_Stage.v"
`include "./design/EX_mem_stage.v"
`include "./design/WB_stage.v"
`include "./design/HDU.v"

module processor(
  input         clk,
  input         reset,

  // IF <-> IMEM
  input  [0:31] inst,
  output [0:31] pc_out,

  // EX/MEM <-> DMEM
  output [0:63] d_in,
  output        mem_en,
  output        mem_w_en,
  output [0:31] addr_out,
  input  [0:63] d_out,

  // EX/MEM <-> NIC
  output [0:1]  nic_addr,    // mr gpt
  output [0:63] nic_d_in,    // mr gpt
  output        nic_en,      // mr gpt
  output        nic_wr_en,   // mr gpt
  input  [0:63] nic_dout     // mr gpt
);

  // pipeline-enable (always on)
  wire en = 1'b1;  // mr gpt

  // IF stage wires
  wire [0:31] Br_Add;
  wire [0:31] id_ins;
  wire        Branch_taken;

  // HDU wires
  wire        stall;
  wire [0:4]  id_rs1, id_rs2;

  // WB->ID feedback wires
  wire [0:63] Wb_ID_data_out;
  wire [0:4]  Wb_ID_Rd_out;
  wire        Wb_ID_reg_write_out;
  wire [0:2]  Wb_ID_ppp_out;

  // ID->EX pipeline wires
  wire [0:63] Id_EX_Ra, Id_EX_Rb;
  wire [0:4]  Id_EX_Rd;
  wire        Id_EX_mem_en, Id_EX_mem_w_en;
  wire [0:5]  Id_EX_func_code;
  wire [0:2]  Id_EX_ppp;
  wire [0:1]  Id_EX_ww;
  wire        Id_EX_reg_write, Id_EX_mem2reg;
  wire [0:15] Id_EX_imm_add;
  wire        is_mul, is_div, is_mod, is_sqrt;
  wire        Id_EX_nic_access;      // mr gpt

  // EX->WB pipeline wires
  wire [0:63] EX_Wb_data_out;
  wire [0:4]  EX_Wb_Rd_out;
  wire        EX_Wb_reg_write_out;
  wire [0:2]  EX_Wb_ppp_out;
  wire        EX_wb_mem2reg;

  // EX->NIC wires
  wire [0:1]  EX_nic_addr;   // mr gpt
  wire [0:63] EX_nic_d_in;   // mr gpt
  wire        EX_nic_en;     // mr gpt
  wire        EX_nic_wr_en;  // mr gpt
  wire        nic_op_w;      // mr gpt
  wire [0:63] nic_data_w;    // mr gpt

  // hook NIC nets to top ports
  assign nic_addr   = EX_nic_addr;   // mr gpt
  assign nic_d_in   = EX_nic_d_in;   // mr gpt
  assign nic_en     = EX_nic_en;     // mr gpt
  assign nic_wr_en  = EX_nic_wr_en;  // mr gpt

  //========================================================================
  // IF Stage
  //========================================================================
  IF_stage IF_inst (
    .clk            (clk),
    .reset          (reset),
    .en             (en),           // mr gpt
    .imem_instruct  (inst),
    .ID_instruct    (id_ins),
    .instr_addr     (pc_out),
    .Br_taken       (Branch_taken),
    .Br_Add         (Br_Add)
  );

  //========================================================================
  // HDU (Hazard Detection)
  //========================================================================
  HDU hdu_inst (
    .clk        (clk),
    .reset      (reset),
    .rs1_id     (id_rs1),
    .rs2_id     (id_rs2),
    .rd_ex      (Id_EX_Rd),
    .regWrite_ex(Id_EX_reg_write),
    .mul        (is_mul),
    .div        (is_div),
    .mod        (is_mod),
    .sqrt       (is_sqrt),
    .stall      (stall)
  );

  //========================================================================
  // ID Stage
  //========================================================================
  ID id_inst (
    .clk               (clk),
    .reset             (reset),
    .instruction       (id_ins),
    .en                (en),               // mr gpt

    // WB->ID
    .wb_rd             (Wb_ID_Rd_out),
    .wr_data           (Wb_ID_data_out),
    .wb_write_en       (Wb_ID_reg_write_out),
    .wb_ppp            (Wb_ID_ppp_out),

    // ID->EX
    .Mem_en            (Id_EX_mem_en),
    .Mem_Write         (Id_EX_mem_w_en),
    .Alu_Op            (Id_EX_func_code),
    .Mem_2_Reg         (Id_EX_mem2reg),
    .reg_write         (Id_EX_reg_write),
    .Branch            (Branch_taken),
    .Ra_data           (Id_EX_Ra),
    .Rb_data           (Id_EX_Rb),
    .branch_add        (Br_Add),
    .imm_add           (Id_EX_imm_add),
    .ppp               (Id_EX_ppp),
    .ww                (Id_EX_ww),
    .mul               (is_mul),
    .div               (is_div),
    .mod               (is_mod),
    .sqrt              (is_sqrt),

    // to HDU
    .rs1               (id_rs1),
    .rs2               (id_rs2),
    .rd                (Id_EX_Rd),

    // mr gpt: NIC access flag to EX
    .Id_EX_nic_access  (Id_EX_nic_access)
  );

  //========================================================================
  // EX/MEM Stage
  //========================================================================
  EX_mem EX_inst (
    // from ID
    .EX_clk              (clk),
    .EX_reset            (reset),
    .EX_en               (en),              // mr gpt
    .EX_Ra               (Id_EX_Ra),
    .EX_Rb               (Id_EX_Rb),
    .EX_Rd               (Id_EX_Rd),
    .EX_mem_en           (Id_EX_mem_en),
    .EX_mem_w_en         (Id_EX_mem_w_en),
    .EX_func_code        (Id_EX_func_code),
    .EX_ppp              (Id_EX_ppp),
    .EX_ww               (Id_EX_ww),
    .EX_reg_write        (Id_EX_reg_write),
    .EX_mem2reg          (Id_EX_mem2reg),
    .EX_imm_add          (Id_EX_imm_add),

    // mr gpt: steer into NIC instead of DMEM
    .EX_nic_access       (Id_EX_nic_access),

    // to WB
    .EX_data_out         (EX_Wb_data_out),
    .EX_Rd_out           (EX_Wb_Rd_out),
    .EX_reg_write_out    (EX_Wb_reg_write_out),
    .EX_ppp_out          (EX_Wb_ppp_out),
    .Ex_mem2reg_out      (EX_wb_mem2reg),

    // mr gpt: NIC load return
    .nic_op             (nic_op_w),
    .nic_data           (nic_data_w),

    // to DMEM
    .EX_dmem_mem_en_out  (mem_en),
    .EX_dmem_mem_w_en    (mem_w_en),
    .EX_dmem_mem_addr_out(addr_out),
    .EX_data_in_dmem     (d_in),
    .EX_data_out_dmem    (d_out),

    // to NIC
    .nic_addr            (EX_nic_addr),   // mr gpt
    .nic_d_in            (EX_nic_d_in),   // mr gpt
    .nic_en              (EX_nic_en),     // mr gpt
    .nic_wr_en           (EX_nic_wr_en),  // mr gpt
    .nic_dout            (nic_dout)
  );

  //========================================================================
  // WB Stage
  //========================================================================
  wb_stage wb_inst (
    .Wb_data_in        (EX_Wb_data_out),
    .dmem_Wb_data_in   (d_out),
    .Wb_Rd_in          (EX_Wb_Rd_out),
    .Wb_reg_write_in   (EX_Wb_reg_write_out),
    .Wb_ppp_in         (EX_Wb_ppp_out),
    .wb_mem2reg        (EX_wb_mem2reg),
    .nic_op            (nic_op_w),     // mr gpt
    .nic_data          (nic_data_w),   // mr gpt
    .Wb_data_out       (Wb_ID_data_out),
    .Wb_Rd_out         (Wb_ID_Rd_out),
    .Wb_reg_write_out  (Wb_ID_reg_write_out),
    .Wb_ppp_out        (Wb_ID_ppp_out)
  );

endmodule
