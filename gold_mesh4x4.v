`timescale 1ns/1ps
`include "./design/gold_router.v"

// 4×4 toroidal mesh wrapper, fully flattened ports
module gold_mesh4x4(
    input         clk,
    input         reset,
    
    input         pe_0_si, inout pe_0_ro,
    input  [0:63] pe_0_di,
    output        pe_0_so, pe_0_ri,
    output [0:63] pe_0_do,
   
    input         pe_1_si, inout pe_1_ro,
    input  [0:63] pe_1_di,
    output        pe_1_so, pe_1_ri,
    output [0:63] pe_1_do,
    
    input         pe_2_si, inout pe_2_ro,
    input  [0:63] pe_2_di,
    output        pe_2_so, pe_2_ri,
    output [0:63] pe_2_do,
    
    input         pe_3_si, inout pe_3_ro,
    input  [0:63] pe_3_di,
    output        pe_3_so, pe_3_ri,
    output [0:63] pe_3_do,
   
    input         pe_4_si, inout pe_4_ro,
    input  [0:63] pe_4_di,
    output        pe_4_so, pe_4_ri,
    output [0:63] pe_4_do,
   
    input         pe_5_si, inout pe_5_ro,
    input  [0:63] pe_5_di,
    output        pe_5_so, pe_5_ri,
    output [0:63] pe_5_do,
   
    input         pe_6_si, inout pe_6_ro,
    input  [0:63] pe_6_di,
    output        pe_6_so, pe_6_ri,
    output [0:63] pe_6_do,
    
    input         pe_7_si, inout pe_7_ro,
    input  [0:63] pe_7_di,
    output        pe_7_so, pe_7_ri,
    output [0:63] pe_7_do,
    
    input         pe_8_si, inout pe_8_ro,
    input  [0:63] pe_8_di,
    output        pe_8_so, pe_8_ri,
    output [0:63] pe_8_do,
    
    input         pe_9_si, inout pe_9_ro,
    input  [0:63] pe_9_di,
    output        pe_9_so, pe_9_ri,
    output [0:63] pe_9_do,
    
    input         pe_10_si, inout pe_10_ro,
    input  [0:63] pe_10_di,
    output        pe_10_so, pe_10_ri,
    output [0:63] pe_10_do,
    
    input         pe_11_si, inout pe_11_ro,
    input  [0:63] pe_11_di,
    output        pe_11_so, pe_11_ri,
    output [0:63] pe_11_do,
    
    input         pe_12_si, inout pe_12_ro,
    input  [0:63] pe_12_di,
    output        pe_12_so, pe_12_ri,
    output [0:63] pe_12_do,
   
    input         pe_13_si, inout pe_13_ro,
    input  [0:63] pe_13_di,
    output        pe_13_so, pe_13_ri,
    output [0:63] pe_13_do,
   
    input         pe_14_si, inout pe_14_ro,
    input  [0:63] pe_14_di,
    output        pe_14_so, pe_14_ri,
    output [0:63] pe_14_do,
   
    input         pe_15_si, inout pe_15_ro,
    input  [0:63] pe_15_di,
    output        pe_15_so, pe_15_ri,
    output [0:63] pe_15_do,
    // polarity for VC fairness
    input         polarity
);

  // internal nets: west channel
  wire west_si0, west_si1, west_si2, west_si3, west_si4, west_si5, west_si6, west_si7,
       west_si8, west_si9, west_si10,west_si11,west_si12,west_si13,west_si14,west_si15;
  wire west_ri0, west_ri1, west_ri2, west_ri3, west_ri4, west_ri5, west_ri6, west_ri7,
       west_ri8, west_ri9, west_ri10,west_ri11,west_ri12,west_ri13,west_ri14,west_ri15;
  wire west_ro0, west_ro1, west_ro2, west_ro3, west_ro4, west_ro5, west_ro6, west_ro7,
       west_ro8, west_ro9, west_ro10,west_ro11,west_ro12,west_ro13,west_ro14,west_ro15;
  wire west_so0, west_so1, west_so2, west_so3, west_so4, west_so5, west_so6, west_so7,
       west_so8, west_so9, west_so10,west_so11,west_so12,west_so13,west_so14,west_so15;
  wire [0:63] west_di0, west_di1, west_di2, west_di3, west_di4, west_di5, west_di6, west_di7,
               west_di8, west_di9, west_di10,west_di11,west_di12,west_di13,west_di14,west_di15;
  wire [0:63] west_do0, west_do1, west_do2, west_do3, west_do4, west_do5, west_do6, west_do7,
               west_do8, west_do9, west_do10,west_do11,west_do12,west_do13,west_do14,west_do15;

  // internal nets: east channel
  wire east_si0, east_si1, east_si2, east_si3, east_si4, east_si5, east_si6, east_si7,
       east_si8, east_si9, east_si10,east_si11,east_si12,east_si13,east_si14,east_si15;
  wire east_ri0, east_ri1, east_ri2, east_ri3, east_ri4, east_ri5, east_ri6, east_ri7,
       east_ri8, east_ri9, east_ri10,east_ri11,east_ri12,east_ri13,east_ri14,east_ri15;
  wire east_ro0, east_ro1, east_ro2, east_ro3, east_ro4, east_ro5, east_ro6, east_ro7,
       east_ro8, east_ro9, east_ro10,east_ro11,east_ro12,east_ro13,east_ro14,east_ro15;
  wire east_so0, east_so1, east_so2, east_so3, east_so4, east_so5, east_so6, east_so7,
       east_so8, east_so9, east_so10,east_so11,east_so12,east_so13,east_so14,east_so15;
  wire [0:63] east_di0, east_di1, east_di2, east_di3, east_di4, east_di5, east_di6, east_di7,
               east_di8, east_di9, east_di10,east_di11,east_di12,east_di13,east_di14,east_di15;
  wire [0:63] east_do0, east_do1, east_do2, east_do3, east_do4, east_do5, east_do6, east_do7,
               east_do8, east_do9, east_do10,east_do11,east_do12,east_do13,east_do14,east_do15;

  // internal nets: north channel
  wire north_si0, north_si1, north_si2, north_si3, north_si4, north_si5, north_si6, north_si7,
       north_si8, north_si9, north_si10,north_si11,north_si12,north_si13,north_si14,north_si15;
  wire north_ri0, north_ri1, north_ri2, north_ri3, north_ri4, north_ri5, north_ri6, north_ri7,
       north_ri8, north_ri9, north_ri10,north_ri11,north_ri12,north_ri13,north_ri14,north_ri15;
  wire north_ro0, north_ro1, north_ro2, north_ro3, north_ro4, north_ro5, north_ro6, north_ro7,
       north_ro8, north_ro9, north_ro10,north_ro11,north_ro12,north_ro13,north_ro14,north_ro15;
  wire north_so0, north_so1, north_so2, north_so3, north_so4, north_so5, north_so6, north_so7,
       north_so8, north_so9, north_so10,north_so11,north_so12,north_so13,north_so14,north_so15;
  wire [0:63] north_di0, north_di1, north_di2, north_di3, north_di4, north_di5, north_di6, north_di7,
               north_di8, north_di9, north_di10,north_di11,north_di12,north_di13,north_di14,north_di15;
  wire [0:63] north_do0, north_do1, north_do2, north_do3, north_do4, north_do5, north_do6, north_do7,
               north_do8, north_do9, north_do10,north_do11,north_do12,north_do13,north_do14,north_do15;

  // internal nets: south channel
  wire south_si0, south_si1, south_si2, south_si3, south_si4, south_si5, south_si6, south_si7,
       south_si8, south_si9, south_si10,south_si11,south_si12,south_si13,south_si14,south_si15;
  wire south_ri0, south_ri1, south_ri2, south_ri3, south_ri4, south_ri5, south_ri6, south_ri7,
       south_ri8, south_ri9, south_ri10,south_ri11,south_ri12,south_ri13,south_ri14,south_ri15;
  wire south_ro0, south_ro1, south_ro2, south_ro3, south_ro4, south_ro5, south_ro6, south_ro7,
       south_ro8, south_ro9, south_ro10,south_ro11,south_ro12,south_ro13,south_ro14,south_ro15;
  wire south_so0, south_so1, south_so2, south_so3, south_so4, south_so5, south_so6, south_so7,
       south_so8, south_so9, south_so10,south_so11,south_so12,south_so13,south_so14,south_so15;
  wire [0:63] south_di0, south_di1, south_di2, south_di3, south_di4, south_di5, south_di6, south_di7,
               south_di8, south_di9, south_di10,south_di11,south_di12,south_di13,south_di14,south_di15;
  wire [0:63] south_do0, south_do1, south_do2, south_do3, south_do4, south_do5, south_do6, south_do7,
               south_do8, south_do9, south_do10,south_do11,south_do12,south_do13,south_do14,south_do15;

  // wrap connections
  // router 0: W=3,E=1,N=4,S=12
  assign west_si0  = east_so3;   assign west_di0  = east_do3;   assign west_ro0  = east_ri3;
  assign east_si0  = west_so1;   assign east_di0  = west_do1;   assign east_ro0  = west_ri1;
  assign north_si0 = south_so4;  assign north_di0 = south_do4;  assign north_ro0 = south_ri4;
  assign south_si0 = north_so12; assign south_di0 = north_do12; assign south_ro0 = north_ri12;
  // router 1: W=0,E=2,N=5,S=13
  assign west_si1  = east_so0;   assign west_di1  = east_do0;   assign west_ro1  = east_ri0;
  assign east_si1  = west_so2;   assign east_di1  = west_do2;   assign east_ro1  = west_ri2;
  assign north_si1 = south_so5;  assign north_di1 = south_do5;  assign north_ro1 = south_ri5;
  assign south_si1 = north_so13; assign south_di1 = north_do13; assign south_ro1 = north_ri13;
  // router 2: W=1,E=3,N=6,S=14
  assign west_si2  = east_so1;   assign west_di2  = east_do1;   assign west_ro2  = east_ri1;
  assign east_si2  = west_so3;   assign east_di2  = west_do3;   assign east_ro2  = west_ri3;
  assign north_si2 = south_so6;  assign north_di2 = south_do6;  assign north_ro2 = south_ri6;
  assign south_si2 = north_so14; assign south_di2 = north_do14; assign south_ro2 = north_ri14;
  // router 3: W=2,E=0,N=7,S=15
  assign west_si3  = east_so2;   assign west_di3  = east_do2;   assign west_ro3  = east_ri2;
  assign east_si3  = west_so0;   assign east_di3  = west_do0;   assign east_ro3  = west_ri0;
  assign north_si3 = south_so7;  assign north_di3 = south_do7;  assign north_ro3 = south_ri7;
  assign south_si3 = north_so15; assign south_di3 = north_do15; assign south_ro3 = north_ri15;
  // router 4: W=7,E=5,N=8,S=0
  assign west_si4  = east_so7;   assign west_di4  = east_do7;   assign west_ro4  = east_ri7;
  assign east_si4  = west_so5;   assign east_di4  = west_do5;   assign east_ro4  = west_ri5;
  assign north_si4 = south_so8;  assign north_di4 = south_do8;  assign north_ro4 = south_ri8;
  assign south_si4 = north_so0;  assign south_di4 = north_do0;  assign south_ro4 = north_ri0;
  // router 5: W=4,E=6,N=9,S=1
  assign west_si5  = east_so4;   assign west_di5  = east_do4;   assign west_ro5  = east_ri4;
  assign east_si5  = west_so6;   assign east_di5  = west_do6;   assign east_ro5  = west_ri6;
  assign north_si5 = south_so9;  assign north_di5 = south_do9;  assign north_ro5 = south_ri9;
  assign south_si5 = north_so1;  assign south_di5 = north_do1;  assign south_ro5 = north_ri1;
  // router 6: W=5,E=7,N=10,S=2
  assign west_si6  = east_so5;   assign west_di6  = east_do5;   assign west_ro6  = east_ri5;
  assign east_si6  = west_so7;   assign east_di6  = west_do7;   assign east_ro6  = west_ri7;
  assign north_si6 = south_so10; assign north_di6 = south_do10; assign north_ro6 = south_ri10;
  assign south_si6 = north_so2;  assign south_di6 = north_do2;  assign south_ro6 = north_ri2;
  // router 7: W=6,E=4,N=11,S=3
  assign west_si7  = east_so6;   assign west_di7  = east_do6;   assign west_ro7  = east_ri6;
  assign east_si7  = west_so4;   assign east_di7  = west_do4;   assign east_ro7  = west_ri4;
  assign north_si7 = south_so11; assign north_di7 = south_do11; assign north_ro7 = south_ri11;
  assign south_si7 = north_so3;  assign south_di7 = north_do3;  assign south_ro7 = north_ri3;
  // router 8: W=11,E=9,N=12,S=4
  assign west_si8  = east_so11;  assign west_di8  = east_do11;  assign west_ro8  = east_ri11;
  assign east_si8  = west_so9;   assign east_di8  = west_do9;   assign east_ro8  = west_ri9;
  assign north_si8 = south_so12; assign north_di8 = south_do12; assign north_ro8 = south_ri12;
  assign south_si8 = north_so4;  assign south_di8 = north_do4;  assign south_ro8 = north_ri4;
  // router 9: W=8,E=10,N=13,S=5
  assign west_si9  = east_so8;   assign west_di9  = east_do8;   assign west_ro9  = east_ri8;
  assign east_si9  = west_so10;  assign east_di9  = west_do10;  assign east_ro9  = west_ri10;
  assign north_si9 = south_so13; assign north_di9 = south_do13; assign north_ro9 = south_ri13;
  assign south_si9 = north_so5;  assign south_di9 = north_do5;  assign south_ro9 = north_ri5;
  // router10: W=9,E=11,N=14,S=6
  assign west_si10 = east_so9;   assign west_di10 = east_do9;   assign west_ro10 = east_ri9;
  assign east_si10 = west_so11;  assign east_di10 = west_do11;  assign east_ro10 = west_ri11;
  assign north_si10= south_so14; assign north_di10= south_do14; assign north_ro10= south_ri14;
  assign south_si10= north_so6;  assign south_di10= north_do6;  assign south_ro10= north_ri6;
  // router11: W=10,E=8,N=15,S=7
  assign west_si11 = east_so10;  assign west_di11 = east_do10;  assign west_ro11 = east_ri10;
  assign east_si11 = west_so8;   assign east_di11 = west_do8;   assign east_ro11 = west_ri8;
  assign north_si11= south_so15; assign north_di11= south_do15; assign north_ro11= south_ri15;
  assign south_si11= north_so7;  assign south_di11= north_do7;  assign south_ro11= north_ri7;
  // router12: W=15,E=13,N=0,S=8
  assign west_si12 = east_so15;  assign west_di12 = east_do15;  assign west_ro12 = east_ri15;
  assign east_si12 = west_so13;  assign east_di12 = west_do13;  assign east_ro12 = west_ri13;
  assign north_si12= south_so0;  assign north_di12= south_do0;  assign north_ro12= south_ri0;
  assign south_si12= north_so8;  assign south_di12= north_do8;  assign south_ro12= north_ri8;
  // router13: W=12,E=14,N=1,S=9
  assign west_si13 = east_so12;  assign west_di13 = east_do12;  assign west_ro13 = east_ri12;
  assign east_si13 = west_so14;  assign east_di13 = west_do14;  assign east_ro13 = west_ri14;
  assign north_si13= south_so1;  assign north_di13= south_do1;  assign north_ro13= south_ri1;
  assign south_si13= north_so9;  assign south_di13= north_do9;  assign south_ro13= north_ri9;
  // router14: W=13,E=15,N=2,S=10
  assign west_si14 = east_so13;  assign west_di14 = east_do13;  assign west_ro14 = east_ri13;
  assign east_si14 = west_so15;  assign east_di14 = west_do15;  assign east_ro14 = west_ri15;
  assign north_si14= south_so2;  assign north_di14= south_do2;  assign north_ro14= south_ri2;
  assign south_si14= north_so10; assign south_di14= north_do10; assign south_ro14= north_ri10;
  // router15: W=14,E=12,N=3,S=11
  assign west_si15 = east_so14;  assign west_di15 = east_do14;  assign west_ro15 = east_ri14;
  assign east_si15 = west_so12;  assign east_di15 = west_do12;  assign east_ro15 = west_ri12;
  assign north_si15= south_so3;  assign north_di15= south_do3;  assign north_ro15= south_ri3;
  assign south_si15= north_so11; assign south_di15= north_do11; assign south_ro15= north_ri11;

  
  gold_router router_0 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri0), .west_si(west_si0), .west_di(west_di0),
    .west_ro(west_ro0), .west_so(west_so0), .west_do(west_do0),
    .east_ri(east_ri0), .east_si(east_si0), .east_di(east_di0),
    .east_ro(east_ro0), .east_so(east_so0), .east_do(east_do0),
    .north_ri(north_ri0), .north_si(north_si0), .north_di(north_di0),
    .north_ro(north_ro0), .north_so(north_so0), .north_do(north_do0),
    .south_ri(south_ri0), .south_si(south_si0), .south_di(south_di0),
    .south_ro(south_ro0), .south_so(south_so0), .south_do(south_do0),
    .pe_si(pe_0_si), .pe_ri(pe_0_ro), .pe_di(pe_0_di),
    .pe_so(pe_0_so), .pe_ro(pe_0_ri), .pe_do(pe_0_do),
    .polarity(polarity)
  );
  gold_router router_1 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri1), .west_si(west_si1), .west_di(west_di1),
    .west_ro(west_ro1), .west_so(west_so1), .west_do(west_do1),
    .east_ri(east_ri1), .east_si(east_si1), .east_di(east_di1),
    .east_ro(east_ro1), .east_so(east_so1), .east_do(east_do1),
    .north_ri(north_ri1), .north_si(north_si1), .north_di(north_di1),
    .north_ro(north_ro1), .north_so(north_so1), .north_do(north_do1),
    .south_ri(south_ri1), .south_si(south_si1), .south_di(south_di1),
    .south_ro(south_ro1), .south_so(south_so1), .south_do(south_do1),
    .pe_si(pe_1_si), .pe_ri(pe_1_ro), .pe_di(pe_1_di),
    .pe_so(pe_1_so), .pe_ro(pe_1_ri), .pe_do(pe_1_do),
    .polarity(polarity)
  );
  gold_router router_2 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri2), .west_si(west_si2), .west_di(west_di2),
    .west_ro(west_ro2), .west_so(west_so2), .west_do(west_do2),
    .east_ri(east_ri2), .east_si(east_si2), .east_di(east_di2),
    .east_ro(east_ro2), .east_so(east_so2), .east_do(east_do2),
    .north_ri(north_ri2), .north_si(north_si2), .north_di(north_di2),
    .north_ro(north_ro2), .north_so(north_so2), .north_do(north_do2),
    .south_ri(south_ri2), .south_si(south_si2), .south_di(south_di2),
    .south_ro(south_ro2), .south_so(south_so2), .south_do(south_do2),
    .pe_si(pe_2_si), .pe_ri(pe_2_ro), .pe_di(pe_2_di),
    .pe_so(pe_2_so), .pe_ro(pe_2_ri), .pe_do(pe_2_do),
    .polarity(polarity)
  );
  gold_router router_3 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri3), .west_si(west_si3), .west_di(west_di3),
    .west_ro(west_ro3), .west_so(west_so3), .west_do(west_do3),
    .east_ri(east_ri3), .east_si(east_si3), .east_di(east_di3),
    .east_ro(east_ro3), .east_so(east_so3), .east_do(east_do3),
    .north_ri(north_ri3), .north_si(north_si3), .north_di(north_di3),
    .north_ro(north_ro3), .north_so(north_so3), .north_do(north_do3),
    .south_ri(south_ri3), .south_si(south_si3), .south_di(south_di3),
    .south_ro(south_ro3), .south_so(south_so3), .south_do(south_do3),
    .pe_si(pe_3_si), .pe_ri(pe_3_ro), .pe_di(pe_3_di),
    .pe_so(pe_3_so), .pe_ro(pe_3_ri), .pe_do(pe_3_do),
    .polarity(polarity)
  );
  gold_router router_4 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri4), .west_si(west_si4), .west_di(west_di4),
    .west_ro(west_ro4), .west_so(west_so4), .west_do(west_do4),
    .east_ri(east_ri4), .east_si(east_si4), .east_di(east_di4),
    .east_ro(east_ro4), .east_so(east_so4), .east_do(east_do4),
    .north_ri(north_ri4), .north_si(north_si4), .north_di(north_di4),
    .north_ro(north_ro4), .north_so(north_so4), .north_do(north_do4),
    .south_ri(south_ri4), .south_si(south_si4), .south_di(south_di4),
    .south_ro(south_ro4), .south_so(south_so4), .south_do(south_do4),
    .pe_si(pe_4_si), .pe_ri(pe_4_ro), .pe_di(pe_4_di),
    .pe_so(pe_4_so), .pe_ro(pe_4_ri), .pe_do(pe_4_do),
    .polarity(polarity)
  );
  gold_router router_5 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri5), .west_si(west_si5), .west_di(west_di5),
    .west_ro(west_ro5), .west_so(west_so5), .west_do(west_do5),
    .east_ri(east_ri5), .east_si(east_si5), .east_di(east_di5),
    .east_ro(east_ro5), .east_so(east_so5), .east_do(east_do5),
    .north_ri(north_ri5), .north_si(north_si5), .north_di(north_di5),
    .north_ro(north_ro5), .north_so(north_so5), .north_do(north_do5),
    .south_ri(south_ri5), .south_si(south_si5), .south_di(south_di5),
    .south_ro(south_ro5), .south_so(south_so5), .south_do(south_do5),
    .pe_si(pe_5_si), .pe_ri(pe_5_ro), .pe_di(pe_5_di),
    .pe_so(pe_5_so), .pe_ro(pe_5_ri), .pe_do(pe_5_do),
    .polarity(polarity)
  );
  gold_router router_6 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri6), .west_si(west_si6), .west_di(west_di6),
    .west_ro(west_ro6), .west_so(west_so6), .west_do(west_do6),
    .east_ri(east_ri6), .east_si(east_si6), .east_di(east_di6),
    .east_ro(east_ro6), .east_so(east_so6), .east_do(east_do6),
    .north_ri(north_ri6), .north_si(north_si6), .north_di(north_di6),
    .north_ro(north_ro6), .north_so(north_so6), .north_do(north_do6),
    .south_ri(south_ri6), .south_si(south_si6), .south_di(south_di6),
    .south_ro(south_ro6), .south_so(south_so6), .south_do(south_do6),
    .pe_si(pe_6_si), .pe_ri(pe_6_ro), .pe_di(pe_6_di),
    .pe_so(pe_6_so), .pe_ro(pe_6_ri), .pe_do(pe_6_do),
    .polarity(polarity)
  );
  gold_router router_7 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri7), .west_si(west_si7), .west_di(west_di7),
    .west_ro(west_ro7), .west_so(west_so7), .west_do(west_do7),
    .east_ri(east_ri7), .east_si(east_si7), .east_di(east_di7),
    .east_ro(east_ro7), .east_so(east_so7), .east_do(east_do7),
    .north_ri(north_ri7), .north_si(north_si7), .north_di(north_di7),
    .north_ro(north_ro7), .north_so(north_so7), .north_do(north_do7),
    .south_ri(south_ri7), .south_si(south_si7), .south_di(south_di7),
    .south_ro(south_ro7), .south_so(south_so7), .south_do(south_do7),
    .pe_si(pe_7_si), .pe_ri(pe_7_ro), .pe_di(pe_7_di),
    .pe_so(pe_7_so), .pe_ro(pe_7_ri), .pe_do(pe_7_do),
    .polarity(polarity)
  );
  gold_router router_8 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri8), .west_si(west_si8), .west_di(west_di8),
    .west_ro(west_ro8), .west_so(west_so8), .west_do(west_do8),
    .east_ri(east_ri8), .east_si(east_si8), .east_di(east_di8),
    .east_ro(east_ro8), .east_so(east_so8), .east_do(east_do8),
    .north_ri(north_ri8), .north_si(north_si8), .north_di(north_di8),
    .north_ro(north_ro8), .north_so(north_so8), .north_do(north_do8),
    .south_ri(south_ri8), .south_si(south_si8), .south_di(south_di8),
    .south_ro(south_ro8), .south_so(south_so8), .south_do(south_do8),
    .pe_si(pe_8_si), .pe_ri(pe_8_ro), .pe_di(pe_8_di),
    .pe_so(pe_8_so), .pe_ro(pe_8_ri), .pe_do(pe_8_do),
    .polarity(polarity)
  );
  gold_router router_9 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri9), .west_si(west_si9), .west_di(west_di9),
    .west_ro(west_ro9), .west_so(west_so9), .west_do(west_do9),
    .east_ri(east_ri9), .east_si(east_si9), .east_di(east_di9),
    .east_ro(east_ro9), .east_so(east_so9), .east_do(east_do9),
    .north_ri(north_ri9), .north_si(north_si9), .north_di(north_di9),
    .north_ro(north_ro9), .north_so(north_so9), .north_do(north_do9),
    .south_ri(south_ri9), .south_si(south_si9), .south_di(south_di9),
    .south_ro(south_ro9), .south_so(south_so9), .south_do(south_do9),
    .pe_si(pe_9_si), .pe_ri(pe_9_ro), .pe_di(pe_9_di),
    .pe_so(pe_9_so), .pe_ro(pe_9_ri), .pe_do(pe_9_do),
    .polarity(polarity)
  );
  gold_router router_10 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri10), .west_si(west_si10), .west_di(west_di10),
    .west_ro(west_ro10), .west_so(west_so10), .west_do(west_do10),
    .east_ri(east_ri10), .east_si(east_si10), .east_di(east_di10),
    .east_ro(east_ro10), .east_so(east_so10), .east_do(east_do10),
    .north_ri(north_ri10), .north_si(north_si10), .north_di(north_di10),
    .north_ro(north_ro10), .north_so(north_so10), .north_do(north_do10),
    .south_ri(south_ri10), .south_si(south_si10), .south_di(south_di10),
    .south_ro(south_ro10), .south_so(south_so10), .south_do(south_do10),
    .pe_si(pe_10_si), .pe_ri(pe_10_ro), .pe_di(pe_10_di),
    .pe_so(pe_10_so), .pe_ro(pe_10_ri), .pe_do(pe_10_do),
    .polarity(polarity)
  );
  gold_router router_11 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri11), .west_si(west_si11), .west_di(west_di11),
    .west_ro(west_ro11), .west_so(west_so11), .west_do(west_do11),
    .east_ri(east_ri11), .east_si(east_si11), .east_di(east_di11),
    .east_ro(east_ro11), .east_so(east_so11), .east_do(east_do11),
    .north_ri(north_ri11), .north_si(north_si11), .north_di(north_di11),
    .north_ro(north_ro11), .north_so(north_so11), .north_do(north_do11),
    .south_ri(south_ri11), .south_si(south_si11), .south_di(south_di11),
    .south_ro(south_ro11), .south_so(south_so11),
    .south_do(south_do11),
    .pe_si(pe_11_si), .pe_ri(pe_11_ro), .pe_di(pe_11_di),
    .pe_so(pe_11_so), .pe_ro(pe_11_ri), .pe_do(pe_11_do),
    .polarity(polarity)
  );
  gold_router router_12 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri12), .west_si(west_si12), .west_di(west_di12),
    .west_ro(west_ro12), .west_so(west_so12), .west_do(west_do12),
    .east_ri(east_ri12), .east_si(east_si12), .east_di(east_di12),
    .east_ro(east_ro12), .east_so(east_so12), .east_do(east_do12),
    .north_ri(north_ri12), .north_si(north_si12), .north_di(north_di12),
    .north_ro(north_ro12), .north_so(north_so12), .north_do(north_do12),
    .south_ri(south_ri12), .south_si(south_si12), .south_di(south_di12),
    .south_ro(south_ro12), .south_so(south_so12), .south_do(south_do12),
    .pe_si(pe_12_si), .pe_ri(pe_12_ro), .pe_di(pe_12_di),
    .pe_so(pe_12_so), .pe_ro(pe_12_ri), .pe_do(pe_12_do),
    .polarity(polarity)
  );
  gold_router router_13 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri13), .west_si(west_si13), .west_di(west_di13),
    .west_ro(west_ro13), .west_so(west_so13), .west_do(west_do13),
    .east_ri(east_ri13), .east_si(east_si13), .east_di(east_di13),
    .east_ro(east_ro13), .east_so(east_so13), .east_do(east_do13),
    .north_ri(north_ri13), .north_si(north_si13), .north_di(north_di13),
    .north_ro(north_ro13), .north_so(north_so13), .north_do(north_do13),
    .south_ri(south_ri13), .south_si(south_si13), .south_di(south_di13),
    .south_ro(south_ro13), .south_so(south_so13), .south_do(south_do13),
    .pe_si(pe_13_si), .pe_ri(pe_13_ro), .pe_di(pe_13_di),
    .pe_so(pe_13_so), .pe_ro(pe_13_ri), .pe_do(pe_13_do),
    .polarity(polarity)
  );
  gold_router router_14 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri14), .west_si(west_si14), .west_di(west_di14),
    .west_ro(west_ro14), .west_so(west_so14), .west_do(west_do14),
    .east_ri(east_ri14), .east_si(east_si14), .east_di(east_di14),
    .east_ro(east_ro14), .east_so(east_so14), .east_do(east_do14),
    .north_ri(north_ri14), .north_si(north_si14), .north_di(north_di14),
    .north_ro(north_ro14), .north_so(north_so14), .north_do(north_do14),
    .south_ri(south_ri14), .south_si(south_si14), .south_di(south_di14),
    .south_ro(south_ro14), .south_so(south_so14), .south_do(south_do14),
    .pe_si(pe_14_si), .pe_ri(pe_14_ro), .pe_di(pe_14_di),
    .pe_so(pe_14_so), .pe_ro(pe_14_ri), .pe_do(pe_14_do),
    .polarity(polarity)
  );
  gold_router router_15 (
    .clk(clk), .reset(reset),
    .west_ri(west_ri15), .west_si(west_si15), .west_di(west_di15),
    .west_ro(west_ro15), .west_so(west_so15), .west_do(west_do15),
    .east_ri(east_ri15), .east_si(east_si15), .east_di(east_di15),
    .east_ro(east_ro15), .east_so(east_so15), .east_do(east_do15),
    .north_ri(north_ri15), .north_si(north_si15), .north_di(north_di15),
    .north_ro(north_ro15), .north_so(north_so15), .north_do(north_do15),
    .south_ri(south_ri15), .south_si(south_si15), .south_di(south_di15),
    .south_ro(south_ro15), .south_so(south_so15), .south_do(south_do15),
    .pe_si(pe_15_si), .pe_ri(pe_15_ro), .pe_di(pe_15_di),
    .pe_so(pe_15_so), .pe_ro(pe_15_ri), .pe_do(pe_15_do),
    .polarity(polarity)
  );

endmodule
