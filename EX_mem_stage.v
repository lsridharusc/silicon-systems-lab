`timescale 1ns/1ps
`include "./design/alu.v"

module EX_mem(
  input         EX_clk,
  input         EX_reset,
  input         EX_en,

  // from ID
  input  [0:63] EX_Ra,
  input  [0:63] EX_Rb,
  input  [0:4]  EX_Rd,
  input         EX_mem_en,
  input         EX_mem_w_en,
  input  [0:5]  EX_func_code,
  input  [0:2]  EX_ppp,
  input  [0:1]  EX_ww,
  input         EX_reg_write,
  input         EX_mem2reg,
  input  [0:15] EX_imm_add,

  // mr�gpt: NIC-vs-DMEM selector
  input         EX_nic_access,

  // to WB
  output reg [0:63] EX_data_out,
  output reg        Ex_mem2reg_out,
  output reg [0:2]  EX_ppp_out,
  output reg        EX_reg_write_out,
  output reg [0:4]  EX_Rd_out,

  // to DMEM
  output reg        EX_dmem_mem_en_out,
  output reg        EX_dmem_mem_w_en,
  output reg [0:31] EX_dmem_mem_addr_out,
  output reg [0:63] EX_data_in_dmem,
  input      [0:63] EX_data_out_dmem,

  // mr�gpt: to NIC
  output reg [0:1]  nic_addr,
  output reg [0:63] nic_d_in,
  output reg        nic_en,
  output reg        nic_wr_en,
  input      [0:63] nic_dout,

  // mr�gpt: NIC load return
  output reg        nic_op,
  output reg [0:63] nic_data
);

  // Compute ALU result from EX_Ra/EX_Rb (64-bit!)
  wire [0:63] alu_result;
  ALU alu_inst(
    .rA_in         (EX_Ra),           // <� corrected
    .rB_in         (EX_Rb),           // <� corrected
    .function_code (EX_func_code),
    .ww_field      (EX_ww),
    .rD_out        (alu_result)
  );

  // Steering logic: default to DMEM
  always @(*) begin
    // DMEM defaults
    EX_dmem_mem_en_out   = EX_mem_en;
    EX_dmem_mem_w_en     = EX_mem_w_en;
    EX_dmem_mem_addr_out = {16'b0, EX_imm_add};
    EX_data_in_dmem      = EX_Ra;

    // NIC defaults
    nic_en      = 1'b0;
    nic_wr_en   = 1'b0;
    nic_addr    = 2'b00;
    nic_d_in    = 64'b0;
    nic_op      = 1'b0;
    nic_data    = 64'b0;

    if (EX_nic_access) begin
      // Drive NIC instead of DMEM
      nic_en      = EX_mem_en;
      nic_wr_en   = EX_mem_w_en;
      nic_addr    = EX_imm_add[14:15];  // select NIC register
      nic_d_in    = EX_Ra;
      EX_dmem_mem_en_out = 1'b0;
      EX_dmem_mem_w_en   = 1'b0;

      // On a NIC load, capture the return
      nic_op   = EX_mem_en & ~EX_mem_w_en;
      nic_data = nic_dout;
    end
  end

  // Pipeline-register the outputs
  always @(posedge EX_clk) begin
    if (EX_reset) begin
      EX_data_out        <= 64'b0;
      Ex_mem2reg_out     <= 1'b0;
      EX_ppp_out         <= 3'b000;
      EX_reg_write_out   <= 1'b0;
      EX_Rd_out          <= 5'b0;
    end 
    else if (EX_en) begin
      EX_data_out        <= alu_result;
      Ex_mem2reg_out     <= EX_mem2reg;
      EX_ppp_out         <= EX_ppp;
      EX_reg_write_out   <= EX_reg_write;
      EX_Rd_out          <= EX_Rd;
    end
  end

endmodule
