`timescale 1ns/1ps
`include "./design/register_file.v"

module ID(
  input         clk,
  input         reset,
  input         en,
  input  [0:31] instruction,

  // WB ? ID feedback
  input  [0:4]  wb_rd,
  input  [0:63] wr_data,
  input         wb_write_en,
  input  [0:2]  wb_ppp,

  // ID ? EX pipeline
  output reg        Mem_en,
  output reg        Mem_Write,
  output reg [0:5]  Alu_Op,
  output reg        Mem_2_Reg,
  output reg        reg_write,
  output reg        Branch,
  output reg [0:63] Ra_data,
  output reg [0:63] Rb_data,
  output reg [0:31] branch_add,
  output reg [0:15] imm_add,
  output reg [0:2]  ppp,
  output reg [0:1]  ww,
  output reg [0:4]  rd,
  output reg        mul,
  output reg        div,
  output reg        mod,
  output reg        sqrt,

  // to HDU
  output reg [0:4]  rs1,
  output reg [0:4]  rs2,

  // mr gpt: NIC access flag
  output reg        Id_EX_nic_access
);

  // mr gpt: detect NIC vs DMEM accesses
  wire is_nic_access = instruction[16] & instruction[17];

  // ISA fields
  wire [5:0] opcode      = instruction[0:5];
  wire [4:0] w_rd        = instruction[6:10];
  wire [4:0] w_rs1       = instruction[11:15];
  wire [4:0] w_rs2       = instruction[16:20];
  wire [2:0] w_ppp       = instruction[21:23];
  wire [1:0] w_ww        = instruction[24:25];
  wire [5:0] w_func      = instruction[26:31];
  wire [15:0] w_imm      = instruction[16:31];

  // Register file
  wire [0:63] rf_ra, rf_rb;
  register_file RF (
    .clk        (clk),
    .rst        (reset),
    .we         (wb_write_en),
    .sel_write  (wb_ppp),
    .write_addr (wb_rd),
    .write_data (wr_data),
    .read_addr1 (w_rs1),
    .read_addr2 (w_rs2),
    .read_data1 (rf_ra),
    .read_data2 (rf_rb)
  );

  // Control signals (combinational)
  reg w_mem_en, w_mem_w_en, w_mem2reg, w_reg_write;
  reg w_branch, w_mul, w_div, w_mod, w_sqrt, w_nic;

  // Opcodes
  localparam [5:0]
    OP_R     = 6'b101010,
    OP_VLD   = 6'b100000,
    OP_VSD   = 6'b100001,
    OP_VBEZ  = 6'b100010,
    OP_VBNEZ = 6'b100011;

  always @(*) begin
    // defaults
    w_mem_en    = 0;
    w_mem_w_en  = 0;
    w_mem2reg   = 0;
    w_reg_write = 0;
    w_branch    = 0;
    w_mul       = 0;
    w_div       = 0;
    w_mod       = 0;
    w_sqrt      = 0;
    w_nic       = 0;             // mr gpt

    case (opcode)
      OP_R: begin
        w_reg_write = 1;
        w_mul       = (w_func == 6'b001000 || w_func == 6'b001001);
        w_div       = (w_func == 6'b001110);
        w_mod       = (w_func == 6'b001111);
        w_sqrt      = (w_func == 6'b010010);
      end

      OP_VLD: begin              // mr gpt
        w_mem_en    = 1;
        w_mem2reg   = 1;
        w_reg_write = 1;
        w_nic       = is_nic_access;
      end

      OP_VSD: begin              // mr gpt
        w_mem_en    = 1;
        w_mem_w_en  = 1;
        w_nic       = is_nic_access;
      end

      OP_VBEZ: begin             // mr gpt
        w_branch = (rf_ra == 64'b0);
      end

      OP_VBNEZ: begin            // mr gpt
        w_branch = (rf_ra != 64'b0);
      end

      default: ;
    endcase
  end

  // Pipeline registers
  always @(posedge clk) begin
    if (reset) begin
      Mem_en           <= 0;
      Mem_Write        <= 0;
      Alu_Op           <= 0;
      Mem_2_Reg        <= 0;
      reg_write        <= 0;
      Branch           <= 0;
      Ra_data          <= 0;
      Rb_data          <= 0;
      branch_add       <= 0;
      imm_add          <= 0;
      ppp              <= 0;
      ww               <= 0;
      rd               <= 0;
      rs1              <= 0;
      rs2              <= 0;
      mul              <= 0;
      div              <= 0;
      mod              <= 0;
      sqrt             <= 0;
      Id_EX_nic_access <= 0;    // mr gpt
    end else if (en) begin
      Mem_en           <= w_mem_en;
      Mem_Write        <= w_mem_w_en;
      Alu_Op           <= w_func;
      Mem_2_Reg        <= w_mem2reg;
      reg_write        <= w_reg_write;
      Branch           <= w_branch;
      Ra_data          <= rf_ra;
      Rb_data          <= rf_rb;
      branch_add       <= {16'b0, w_imm};
      imm_add          <= w_imm;
      ppp              <= w_ppp;
      ww               <= w_ww;
      rd               <= w_rd;
      rs1              <= w_rs1;   
      rs2              <= w_rs2;   
      mul              <= w_mul;
      div              <= w_div;
      mod              <= w_mod;
      sqrt             <= w_sqrt;
      Id_EX_nic_access <= w_nic;   // mr gpt
    end
  end

endmodule
