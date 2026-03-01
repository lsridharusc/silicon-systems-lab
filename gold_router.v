`timescale 1ns/1ps

module gold_router(
  input         clk,
  input         reset,

  // West port
  input         west_si,
  output reg    west_ri,
  input  [0:63] west_di,
  input         west_ro,
  output reg    west_so,
  output reg [0:63] west_do,

  // East port
  input         east_si,
  output reg    east_ri,
  input  [0:63] east_di,
  input         east_ro,
  output reg    east_so,
  output reg [0:63] east_do,

  // North port
  input         north_si,
  output reg    north_ri,
  input  [0:63] north_di,
  input         north_ro,
  output reg    north_so,
  output reg [0:63] north_do,

  // South port
  input         south_si,
  output reg    south_ri,
  input  [0:63] south_di,
  input         south_ro,
  output reg    south_so,
  output reg [0:63] south_do,

  // PE port
  input         pe_si,
  output reg    pe_ri,
  input  [0:63] pe_di,
  input         pe_ro,
  output reg    pe_so,
  output reg [0:63] pe_do,

  // Virtual-channel polarity
  input         polarity
);

  // Buffer for one flit + valid flag
  reg [0:63] flit_buf;
  reg        flit_valid;

  // Handshake any-input
  wire any_input = west_si | east_si | north_si | south_si | pe_si;

  // reset & capture
  always @(posedge clk) begin
    if (reset) begin
      west_ri   <= 1;
      east_ri   <= 1;
      north_ri  <= 1;
      south_ri  <= 1;
      pe_ri     <= 1;
    end else begin
      if (!flit_valid) begin
        // accept from first asserted SI (fixed priority)
        if (pe_si) begin pe_ri <= 0; end
        else if (north_si) begin north_ri <= 0; end
        else if (south_si) begin south_ri <= 0; end
        else if (east_si)  begin east_ri  <= 0; end
        else if (west_si)  begin west_ri  <= 0; end
      end else begin
        // re-open all when buffered
        west_ri  <= 1;
        east_ri  <= 1;
        north_ri <= 1;
        south_ri <= 1;
        pe_ri    <= 1;
      end
    end
  end

  // break header fields
  wire        vc     = flit_buf[0];
  wire [1:0]  dir    = flit_buf[1:2];
  wire [3:0]  hopx   = flit_buf[55:58];  // bit-positions use big-endian mapping
  wire [3:0]  hopy   = flit_buf[59:62];
  wire [0:39] payload= flit_buf[23:62];

  // next header regs
  reg [1:0]  next_dir;
  reg [3:0]  next_hopx, next_hopy;
  integer    chosen;  // 0=E,1=W,2=N,3=S,4=PE

  // compute next hop & port
  always @(*) begin
    next_dir  = dir;
    next_hopx = hopx;
    next_hopy = hopy;
    chosen    = 4;  // default PE

    if (hopx != 0) begin
      // MSB of hopx indicates wrap direction
      if (hopx[3]) begin
        chosen    = 1;      // West
        next_dir  = 2'b01;
      end else begin
        chosen    = 0;      // East
        next_dir  = 2'b00;
      end
      next_hopx = hopx - 1;
    end else if (hopy != 0) begin
      if (hopy[3]) begin
        chosen    = 3;    // South
        next_dir  = 2'b11;
      end else begin
        chosen    = 2;    // North
        next_dir  = 2'b10;
      end
      next_hopy = hopy - 1;
    end
    // else both zero ? PE (chosen=4)
  end

  // send on selected port
  always @(posedge clk) begin
    if (reset) begin
      west_so  <= 0; east_so  <= 0;
      north_so <= 0; south_so <= 0;
      pe_so    <= 0;
      west_do  <= 0; east_do  <= 0;
      north_do <= 0; south_do <= 0;
      pe_do    <= 0;
      flit_valid <= 0;
    end else if (flit_valid) begin
      // build new flit
      flit_valid <= 0;
      // pack fields: big-endian concatenation
      { flit_buf[0], flit_buf[1:2],
        flit_buf[3:54],      // reserved/payload split
        flit_buf[55:58],
        flit_buf[59:62],
        flit_buf[63:63] } = { 
          vc, next_dir,
          52'b0,
          next_hopx,
          next_hopy,
          payload
      };

      // handshake on chosen
      west_so  <= (chosen==1) && west_ro;
      east_so  <= (chosen==0) && east_ro;
      north_so <= (chosen==2) && north_ro;
      south_so <= (chosen==3) && south_ro;
      pe_so    <= (chosen==4) && pe_ro;

      // drive data when so asserted
      if (west_so ) west_do  <= flit_buf;
      if (east_so ) east_do  <= flit_buf;
      if (north_so) north_do <= flit_buf;
      if (south_so) south_do <= flit_buf;
      if (pe_so   ) pe_do    <= flit_buf;
    end else begin
      // clear handshakes
      west_so  <= 0;  east_so  <= 0;
      north_so <= 0;  south_so <= 0;
      pe_so    <= 0;
    end
  end

endmodule
