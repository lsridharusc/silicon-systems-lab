
`timescale 1ns/1ps

module wb_stage(
  input  [0:63] Wb_data_in,       
  input  [0:63] dmem_Wb_data_in,  
  input  [0:4]  Wb_Rd_in,
  input         Wb_reg_write_in,
  input  [0:2]  Wb_ppp_in,
  input         wb_mem2reg,
  input         nic_op,           // mr gpt
  input  [0:63] nic_data,         // mr gpt

  output reg [0:63] Wb_data_out,
  output reg [0:4]  Wb_Rd_out,
  output reg        Wb_reg_write_out,
  output reg [0:2]  Wb_ppp_out
);

  always @(*) begin
    // mr gpt: pick NIC return vs. DMEM
    if (wb_mem2reg) begin
      Wb_data_out = nic_op ? nic_data : dmem_Wb_data_in;
    end else begin
      Wb_data_out = Wb_data_in;
    end
    Wb_Rd_out        = Wb_Rd_in;
    Wb_reg_write_out = Wb_reg_write_in;
    Wb_ppp_out       = Wb_ppp_in;
  end

endmodule
