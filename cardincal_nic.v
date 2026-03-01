`timescale 1ns/1ps

module cardinal_nic(
    // Processor side
    input  [0:1]  addr,        // 00=in_buffer, 01=in_status, 10=out_buffer, 11=out_status
    input  [0:63] d_in,        // data from PE
    output reg [0:63] d_out,   // data to PE
    input         nicEn,       // enable
    input         nicWrEN,     // write enable

    // Network input channel (router ? NIC)
    input         net_si,
    output reg    net_ri,
    input  [0:63] net_di,

    // Network output channel (NIC ? router)
    input         net_ro,
    output reg    net_so,
    output reg [0:63] net_do,

    // Virtual-channel polarity (even/odd)
    input         nic_polarity,

    input         clk,
    input         reset
);

  // single-packet buffers + flags
  reg [0:63] in_buffer, out_buffer;
  reg        in_full,    out_full;

  // reset and sequential behavior
  always @(posedge clk) begin
    if (reset) begin
      in_full   <= 1'b0;
      out_full  <= 1'b0;
      net_ri    <= 1'b1;
      net_so    <= 1'b0;
    end else begin
      // ---- router ? NIC (input channel) ----
      if (net_si && net_ri) begin
        in_buffer <= net_di;
        in_full   <= 1'b1;
        net_ri    <= 1'b0;
      end else if (nicEn && !nicWrEN && addr==2'b00) begin
        // PE reads the data; free buffer
        in_full <= 1'b0;
        net_ri  <= 1'b1;
      end

      // ---- PE ? NIC (output channel) ----
      if (nicEn && nicWrEN && addr==2'b10 && !out_full) begin
        out_buffer <= d_in;
        out_full   <= 1'b1;
      end

      // ---- NIC ? router (output channel) ----
      // Only drive when buffer full, router ready, and VC matches polarity
      if (out_full && net_ro && (out_buffer[0] == nic_polarity)) begin
        net_so <= 1'b1;
        net_do <= out_buffer;
        // once accepted, clear
        if (net_so && net_ro) begin
          out_full <= 1'b0;
          net_so   <= 1'b0;
        end
      end else begin
        net_so <= 1'b0;
      end
    end
  end

  // combinational readback for PE
  always @(*) begin
    case (addr)
      2'b00: d_out = in_buffer;
      2'b01: d_out = {63'b0, in_full};
      2'b10: d_out = out_buffer;
      2'b11: d_out = {63'b0, out_full};
      default: d_out = 64'b0;
    endcase
  end

endmodule
