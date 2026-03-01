`include "./design/gold_router.v"

module gold_hypercube4D(
    input clk, reset,
    // PE Interfaces (individual ports)
    input pe_0000_si, pe_0000_ro,
    input [63:0] pe_0000_di,
    output pe_0000_so, pe_0000_ri,
    output [63:0] pe_0000_do,

    input pe_0001_si, pe_0001_ro,
    input [63:0] pe_0001_di,
    output pe_0001_so, pe_0001_ri,
    output [63:0] pe_0001_do,

    input pe_0010_si, pe_0010_ro,
    input [63:0] pe_0010_di,
    output pe_0010_so, pe_0010_ri,
    output [63:0] pe_0010_do,

    input pe_0011_si, pe_0011_ro,
    input [63:0] pe_0011_di,
    output pe_0011_so, pe_0011_ri,
    output [63:0] pe_0011_do,

    input pe_0100_si, pe_0100_ro,
    input [63:0] pe_0100_di,
    output pe_0100_so, pe_0100_ri,
    output [63:0] pe_0100_do,

    input pe_0101_si, pe_0101_ro,
    input [63:0] pe_0101_di,
    output pe_0101_so, pe_0101_ri,
    output [63:0] pe_0101_do,

    input pe_0110_si, pe_0110_ro,
    input [63:0] pe_0110_di,
    output pe_0110_so, pe_0110_ri,
    output [63:0] pe_0110_do,

    input pe_0111_si, pe_0111_ro,
    input [63:0] pe_0111_di,
    output pe_0111_so, pe_0111_ri,
    output [63:0] pe_0111_do,

    input pe_1000_si, pe_1000_ro,
    input [63:0] pe_1000_di,
    output pe_1000_so, pe_1000_ri,
    output [63:0] pe_1000_do,

    input pe_1001_si, pe_1001_ro,
    input [63:0] pe_1001_di,
    output pe_1001_so, pe_1001_ri,
    output [63:0] pe_1001_do,

    input pe_1010_si, pe_1010_ro,
    input [63:0] pe_1010_di,
    output pe_1010_so, pe_1010_ri,
    output [63:0] pe_1010_do,

    input pe_1011_si, pe_1011_ro,
    input [63:0] pe_1011_di,
    output pe_1011_so, pe_1011_ri,
    output [63:0] pe_1011_do,

    input pe_1100_si, pe_1100_ro,
    input [63:0] pe_1100_di,
    output pe_1100_so, pe_1100_ri,
    output [63:0] pe_1100_do,

    input pe_1101_si, pe_1101_ro,
    input [63:0] pe_1101_di,
    output pe_1101_so, pe_1101_ri,
    output [63:0] pe_1101_do,

    input pe_1110_si, pe_1110_ro,
    input [63:0] pe_1110_di,
    output pe_1110_so, pe_1110_ri,
    output [63:0] pe_1110_do,

    input pe_1111_si, pe_1111_ro,
    input [63:0] pe_1111_di,
    output pe_1111_so, pe_1111_ri,
    output [63:0] pe_1111_do,

    input polarity
);

// Directional buses (corrected dimensions)
wire [15:0] west_s, west_r, north_s, north_r, east_s, east_r, south_s, south_r;
wire [63:0] west_d [0:15];
wire [63:0] north_d [0:15];
wire [63:0] east_d [0:15];
wire [63:0] south_d [0:15];

// PE signal arrays (for generate block)
wire [15:0] pe_ri, pe_ro;
wire [15:0] pe_si, pe_so;
wire [63:0] pe_di [0:15];
wire [63:0] pe_do [0:15];

generate
genvar i;
for(i = 0; i < 16; i = i + 1) begin: NODE
    // Parity-based directional mapping
    wire parity = ^i[3:0];  // XOR reduction for parity check

    wire node_polarity = parity ? ~polarity : polarity;
    
    // Conditional direction mapping
    function [3:0] get_west; input [3:0] n;
        get_west = parity ? (n ^ 4'b0010) : (n ^ 4'b0001); // Flip Y-axis for odd parity
    endfunction
    
    function [3:0] get_east; input [3:0] n;
        get_east = parity ? (n ^ 4'b0001) : (n ^ 4'b0010); // Flip X-axis for odd parity
    endfunction
    
    function [3:0] get_north; input [3:0] n;
        get_north = parity ? (n ^ 4'b1000) : (n ^ 4'b0100); // Flip Z-axis for odd parity
    endfunction
    
    function [3:0] get_south; input [3:0] n;
        get_south = parity ? (n ^ 4'b0100) : (n ^ 4'b1000); // Flip W-axis for odd parity
    endfunction

    gold_router #(.NODE_ID(i)) node (
        .clk(clk),
        .reset(reset),
        .polarity(node_polarity),
        // Conditional hypercube connections
        .west_ri(east_r[get_west(i)]),
        .west_si(east_s[get_west(i)]),
        .west_di(east_d[get_west(i)]),
        .north_ri(south_r[get_north(i)]),
        .north_si(south_s[get_north(i)]),
        .north_di(south_d[get_north(i)]),
        .east_ri(west_r[get_east(i)]),
        .east_si(west_s[get_east(i)]),
        .east_di(west_d[get_east(i)]),
        .south_ri(north_r[get_south(i)]),
        .south_si(north_s[get_south(i)]),
        .south_di(north_d[get_south(i)]),
        // PE interface
        .pe_ri(pe_ri[i]),
        .pe_si(pe_si[i]),
        .pe_di(pe_di[i]),
        .pe_ro(pe_ro[i]),
        .pe_so(pe_so[i]),
        .pe_do(pe_do[i])
    );
end
endgenerate

// Map individual PE ports to array indices
assign pe_0000_ri = pe_ri[0];
assign pe_0000_so = pe_so[0];
assign pe_0000_do = pe_do[0];
assign pe_ro[0] = pe_0000_ro;
assign pe_si[0] = pe_0000_si;
assign pe_di[0] = pe_0000_di;

assign pe_0001_ri = pe_ri[1];
assign pe_0001_so = pe_so[1];
assign pe_0001_do = pe_do[1];
assign pe_ro[1] = pe_0001_ro;
assign pe_si[1] = pe_0001_si;
assign pe_di[1] = pe_0001_di;

assign pe_0010_ri = pe_ri[2];
assign pe_0010_so = pe_so[2];
assign pe_0010_do = pe_do[2];
assign pe_ro[2] = pe_0010_ro;
assign pe_si[2] = pe_0010_si;
assign pe_di[2] = pe_0010_di;

assign pe_0011_ri = pe_ri[3];
assign pe_0011_so = pe_so[3];
assign pe_0011_do = pe_do[3];
assign pe_ro[3] = pe_0011_ro;
assign pe_si[3] = pe_0011_si;
assign pe_di[3] = pe_0011_di;

assign pe_0100_ri = pe_ri[4];
assign pe_0100_so = pe_so[4];
assign pe_0100_do = pe_do[4];
assign pe_ro[4] = pe_0100_ro;
assign pe_si[4] = pe_0100_si;
assign pe_di[4] = pe_0100_di;

assign pe_0101_ri = pe_ri[5];
assign pe_0101_so = pe_so[5];
assign pe_0101_do = pe_do[5];
assign pe_ro[5] = pe_0101_ro;
assign pe_si[5] = pe_0101_si;
assign pe_di[5] = pe_0101_di;

assign pe_0110_ri = pe_ri[6];
assign pe_0110_so = pe_so[6];
assign pe_0110_do = pe_do[6];
assign pe_ro[6] = pe_0110_ro;
assign pe_si[6] = pe_0110_si;
assign pe_di[6] = pe_0110_di;

assign pe_0111_ri = pe_ri[7];
assign pe_0111_so = pe_so[7];
assign pe_0111_do = pe_do[7];
assign pe_ro[7] = pe_0111_ro;
assign pe_si[7] = pe_0111_si;
assign pe_di[7] = pe_0111_di;

assign pe_1000_ri = pe_ri[8];
assign pe_1000_so = pe_so[8];
assign pe_1000_do = pe_do[8];
assign pe_ro[8] = pe_1000_ro;
assign pe_si[8] = pe_1000_si;
assign pe_di[8] = pe_1000_di;

assign pe_1001_ri = pe_ri[9];
assign pe_1001_so = pe_so[9];
assign pe_1001_do = pe_do[9];
assign pe_ro[9] = pe_1001_ro;
assign pe_si[9] = pe_1001_si;
assign pe_di[9] = pe_1001_di;

assign pe_1010_ri = pe_ri[10];
assign pe_1010_so = pe_so[10];
assign pe_1010_do = pe_do[10];
assign pe_ro[10] = pe_1010_ro;
assign pe_si[10] = pe_1010_si;
assign pe_di[10] = pe_1010_di;

assign pe_1011_ri = pe_ri[11];
assign pe_1011_so = pe_so[11];
assign pe_1011_do = pe_do[11];
assign pe_ro[11] = pe_1011_ro;
assign pe_si[11] = pe_1011_si;
assign pe_di[11] = pe_1011_di;

assign pe_1100_ri = pe_ri[12];
assign pe_1100_so = pe_so[12];
assign pe_1100_do = pe_do[12];
assign pe_ro[12] = pe_1100_ro;
assign pe_si[12] = pe_1100_si;
assign pe_di[12] = pe_1100_di;

assign pe_1101_ri = pe_ri[13];
assign pe_1101_so = pe_so[13];
assign pe_1101_do = pe_do[13];
assign pe_ro[13] = pe_1101_ro;
assign pe_si[13] = pe_1101_si;
assign pe_di[13] = pe_1101_di;

assign pe_1110_ri = pe_ri[14];
assign pe_1110_so = pe_so[14];
assign pe_1110_do = pe_do[14];
assign pe_ro[14] = pe_1110_ro;
assign pe_si[14] = pe_1110_si;
assign pe_di[14] = pe_1110_di;

assign pe_1111_ri = pe_ri[15];
assign pe_1111_so = pe_so[15];
assign pe_1111_do = pe_do[15];
assign pe_ro[15] = pe_1111_ro;
assign pe_si[15] = pe_1111_si;
assign pe_di[15] = pe_1111_di;

endmodule