`include "./design/Processing_element.v"
`include "./design/gold_mesh4x4.v"
`include "./design/cardincal_nic.v"


module cardinal_cmp(
	input clk,
	input reset,
	

//node 0
	input [0:31] node0_inst_in,
    output [0:31]node0_pc_out,

	output [0:63]node0_d_out,
	input [0:63]node0_d_in,
	output [0:31]node0_addr_out,
	output node0_memWrEn,
    output node0_memEn,


//node 1
	input [0:31] node1_inst_in,
    output [0:31]node1_pc_out,

	output [0:63]node1_d_out,
	input [0:63]node1_d_in,
	output [0:31]node1_addr_out,
	output node1_memWrEn,
    output node1_memEn,

//node 2
	input [0:31] node2_inst_in,
    output [0:31]node2_pc_out,

	output [0:63]node2_d_out,
	input [0:63]node2_d_in,
	output [0:31]node2_addr_out,
	output node2_memWrEn,
    output node2_memEn,

//node 3
	input [0:31] node3_inst_in,
    output [0:31]node3_pc_out,

	output [0:63]node3_d_out,
	input [0:63]node3_d_in,
	output [0:31]node3_addr_out,
	output node3_memWrEn,
    output node3_memEn,



    //node 4
	input [0:31] node4_inst_in,
    output [0:31]node4_pc_out,

	output [0:63]node4_d_out,
	input [0:63]node4_d_in,
	output [0:31]node4_addr_out,
	output node4_memWrEn,
    output node4_memEn,

    //node 5
	input [0:31] node5_inst_in,
    output [0:31]node5_pc_out,

	output [0:63]node5_d_out,
	input [0:63]node5_d_in,
	output [0:31]node5_addr_out,
	output node5_memWrEn,
    output node5_memEn,

    //node 6
	input [0:31] node6_inst_in,
    output [0:31]node6_pc_out,

	output [0:63]node6_d_out,
	input [0:63]node6_d_in,
	output [0:31]node6_addr_out,
	output node6_memWrEn,
    output node6_memEn,

    //node 7
	input [0:31] node7_inst_in,
    output [0:31]node7_pc_out,

	output [0:63]node7_d_out,
	input [0:63]node7_d_in,
	output [0:31]node7_addr_out,
	output node7_memWrEn,
    output node7_memEn,

    //node 8
	input [0:31] node8_inst_in,
    output [0:31]node8_pc_out,

	output [0:63]node8_d_out,
	input [0:63]node8_d_in,
	output [0:31]node8_addr_out,
	output node8_memWrEn,
    output node8_memEn,

    //node 9
	input [0:31] node9_inst_in,
    output [0:31]node9_pc_out,

	output [0:63]node9_d_out,
	input [0:63]node9_d_in,
	output [0:31]node9_addr_out,
	output node9_memWrEn,
    output node9_memEn,

    //node 10
	input [0:31] node10_inst_in,
    output [0:31]node10_pc_out,

	output [0:63]node10_d_out,
	input [0:63]node10_d_in,
	output [0:31]node10_addr_out,
	output node10_memWrEn,
    output node10_memEn,

    //node 11
	input [0:31] node11_inst_in,
    output [0:31]node11_pc_out,

	output [0:63]node11_d_out,
	input [0:63]node11_d_in,
	output [0:31]node11_addr_out,
	output node11_memWrEn,
    output node11_memEn,

    //node 12
	input [0:31] node12_inst_in,
    output [0:31]node12_pc_out,

	output [0:63]node12_d_out,
	input [0:63]node12_d_in,
	output [0:31]node12_addr_out,
	output node12_memWrEn,
    output node12_memEn,

    //node 13
	input [0:31] node13_inst_in,
    output [0:31]node13_pc_out,

	output [0:63]node13_d_out,
	input [0:63]node13_d_in,
	output [0:31]node13_addr_out,
	output node13_memWrEn,
    output node13_memEn,

    //node 14
	input [0:31] node14_inst_in,
    output [0:31]node14_pc_out,

	output [0:63]node14_d_out,
	input [0:63]node14_d_in,
	output [0:31]node14_addr_out,
	output node14_memWrEn,
    output node14_memEn,

    //node 15
	input [0:31] node15_inst_in,
    output [0:31]node15_pc_out,

	output [0:63]node15_d_out,
	input [0:63]node15_d_in,
	output [0:31]node15_addr_out,
	output node15_memWrEn,
    output node15_memEn



	);

	
//instantiating processing elements

reg [15:0]pe_si;
wire [15:0]pe_ro;
wire [63:0] pe_output[15:0];
wire [63:0] pe_input[15:0];
wire pe_so[15:0];
wire pe_ri[15:0];

wire [0:1]node0_nic_addr;
    wire [0:63]node0_nic_d_in;
    wire node0_nic_en;
    wire node0_nic_wr_en;
    wire [0:63]node0_nic_dout;
    
    wire [0:1]node1_nic_addr;
    wire [0:63]node1_nic_d_in;
    wire node1_nic_en;
    wire node1_nic_wr_en;
    wire [0:63]node1_nic_dout;
    
    wire [0:1]node2_nic_addr;
    wire [0:63]node2_nic_d_in;
    wire node2_nic_en;
    wire node2_nic_wr_en;
    wire [0:63]node2_nic_dout;
    
    wire [0:1]node3_nic_addr;
    wire [0:63]node3_nic_d_in;
    wire node3_nic_en;
    wire node3_nic_wr_en;
    wire [0:63]node3_nic_dout;
    
    wire [0:1]node4_nic_addr;
    wire [0:63]node4_nic_d_in;
    wire node4_nic_en;
    wire node4_nic_wr_en;
    wire [0:63]node4_nic_dout;
    
    wire [0:1]node5_nic_addr;
    wire [0:63]node5_nic_d_in;
    wire node5_nic_en;
    wire node5_nic_wr_en;
    wire [0:63]node5_nic_dout;
    
    wire [0:1]node6_nic_addr;
    wire [0:63]node6_nic_d_in;
    wire node6_nic_en;
    wire node6_nic_wr_en;
    wire [0:63]node6_nic_dout;
    
    wire [0:1]node7_nic_addr;
    wire [0:63]node7_nic_d_in;
    wire node7_nic_en;
    wire node7_nic_wr_en;
    wire [0:63]node7_nic_dout;
    
    wire [0:1]node8_nic_addr;
    wire [0:63]node8_nic_d_in;
    wire node8_nic_en;
    wire node8_nic_wr_en;
    wire [0:63]node8_nic_dout;
    
    wire [0:1]node9_nic_addr;
    wire [0:63]node9_nic_d_in;
    wire node9_nic_en;
    wire node9_nic_wr_en;
    wire [0:63]node9_nic_dout;
    
    wire [0:1]node10_nic_addr;
    wire [0:63]node10_nic_d_in;
    wire node10_nic_en;
    wire node10_nic_wr_en;
    wire [0:63]node10_nic_dout;
    
    wire [0:1]node11_nic_addr;
    wire [0:63]node11_nic_d_in;
    wire node11_nic_en;
    wire node11_nic_wr_en;
    wire [0:63]node11_nic_dout;
    
    wire [0:1]node12_nic_addr;
    wire [0:63]node12_nic_d_in;
    wire node12_nic_en;
    wire node12_nic_wr_en;
    wire [0:63]node12_nic_dout;
    
    wire [0:1]node13_nic_addr;
    wire [0:63]node13_nic_d_in;
    wire node13_nic_en;
    wire node13_nic_wr_en;
    wire [0:63]node13_nic_dout;
    
    wire [0:1]node14_nic_addr;
    wire [0:63]node14_nic_d_in;
    wire node14_nic_en;
    wire node14_nic_wr_en;
    wire [0:63]node14_nic_dout;
    
    wire [0:1]node15_nic_addr;
    wire [0:63]node15_nic_d_in;
    wire node15_nic_en;
    wire node15_nic_wr_en;
    wire [0:63]node15_nic_dout;

reg polarity;
always@(posedge clk)
begin
if(reset) polarity<=1;
else polarity<=~ polarity;
end

//####### node 0 ###########
    processor node0(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node0_inst_in),
    .pc_out(node0_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node0_d_out),
    .mem_en(node0_memEn),
    .mem_w_en(node0_memWrEn),
    .addr_out(node0_addr_out),
    .d_out(node0_d_in),

    // to NIC
    .nic_addr(node0_nic_addr),
    .nic_d_in(node0_nic_d_in),
    .nic_en(node0_nic_en),
    .nic_wr_en(node0_nic_wr_en),
    .nic_dout(node0_nic_dout)

    );



cardinal_nic nic_node0(

    //processor side
    .addr(node0_nic_addr),
    .d_in(node0_nic_d_in),
    .d_out(node0_nic_dout),
    .nicEn(node0_nic_en),
    .nicWrEN(node0_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[0]),
    .net_ri(pe_ro[0]),
    .net_di(pe_output[0]),

    //data_out side
    .net_ro(pe_ri[0]),
    .net_so(pe_so[0]),
    .net_do(pe_input[0]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 1 ###########
    processor node1(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node1_inst_in),
    .pc_out(node1_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node1_d_out),
    .mem_en(node1_memEn),
    .mem_w_en(node1_memWrEn),
    .addr_out(node1_addr_out),
    .d_out(node1_d_in),

    // to NIC
    .nic_addr(node1_nic_addr),
    .nic_d_in(node1_nic_d_in),
    .nic_en(node1_nic_en),
    .nic_wr_en(node1_nic_wr_en),
    .nic_dout(node1_nic_dout)

    );


cardinal_nic nic_node1(

    //processor side
    .addr(node1_nic_addr),
    .d_in(node1_nic_d_in),
    .d_out(node1_nic_dout),
    .nicEn(node1_nic_en),
    .nicWrEN(node1_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[1]),
    .net_ri(pe_ro[1]),
    .net_di(pe_output[1]),

    //data_out side
    .net_ro(pe_ri[1]),
    .net_so(pe_so[1]),
    .net_do(pe_input[1]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 2 ###########
    processor node2(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node2_inst_in),
    .pc_out(node2_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node2_d_out),
    .mem_en(node2_memEn),
    .mem_w_en(node2_memWrEn),
    .addr_out(node2_addr_out),
    .d_out(node2_d_in),

    // to NIC
    .nic_addr(node2_nic_addr),
    .nic_d_in(node2_nic_d_in),
    .nic_en(node2_nic_en),
    .nic_wr_en(node2_nic_wr_en),
    .nic_dout(node2_nic_dout)

    );


cardinal_nic nic_node2(

    //processor side
    .addr(node2_nic_addr),
    .d_in(node2_nic_d_in),
    .d_out(node2_nic_dout),
    .nicEn(node2_nic_en),
    .nicWrEN(node2_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[2]),
    .net_ri(pe_ro[2]),
    .net_di(pe_output[2]),

    //data_out side
    .net_ro(pe_ri[2]),
    .net_so(pe_so[2]),
    .net_do(pe_input[2]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 3 ###########
    processor node3(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node3_inst_in),
    .pc_out(node3_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node3_d_out),
    .mem_en(node3_memEn),
    .mem_w_en(node3_memWrEn),
    .addr_out(node3_addr_out),
    .d_out(node3_d_in),

    // to NIC
    .nic_addr(node3_nic_addr),
    .nic_d_in(node3_nic_d_in),
    .nic_en(node3_nic_en),
    .nic_wr_en(node3_nic_wr_en),
    .nic_dout(node3_nic_dout)

    );


cardinal_nic nic_node3(

    //processor side
    .addr(node3_nic_addr),
    .d_in(node3_nic_d_in),
    .d_out(node3_nic_dout),
    .nicEn(node3_nic_en),
    .nicWrEN(node3_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[3]),
    .net_ri(pe_ro[3]),
    .net_di(pe_output[3]),

    //data_out side
    .net_ro(pe_ri[3]),
    .net_so(pe_so[3]),
    .net_do(pe_input[3]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 4 ###########
    processor node4(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node4_inst_in),
    .pc_out(node4_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node4_d_out),
    .mem_en(node4_memEn),
    .mem_w_en(node4_memWrEn),
    .addr_out(node4_addr_out),
    .d_out(node4_d_in),

    // to NIC
    .nic_addr(node4_nic_addr),
    .nic_d_in(node4_nic_d_in),
    .nic_en(node4_nic_en),
    .nic_wr_en(node4_nic_wr_en),
    .nic_dout(node4_nic_dout)

    );


cardinal_nic nic_node4(

    //processor side
    .addr(node4_nic_addr),
    .d_in(node4_nic_d_in),
    .d_out(node4_nic_dout),
    .nicEn(node4_nic_en),
    .nicWrEN(node4_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[4]),
    .net_ri(pe_ro[4]),
    .net_di(pe_output[4]),

    //data_out side
    .net_ro(pe_ri[4]),
    .net_so(pe_so[4]),
    .net_do(pe_input[4]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 5 ###########
    processor node5(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node5_inst_in),
    .pc_out(node5_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node5_d_out),
    .mem_en(node5_memEn),
    .mem_w_en(node5_memWrEn),
    .addr_out(node5_addr_out),
    .d_out(node5_d_in),

    // to NIC
    .nic_addr(node5_nic_addr),
    .nic_d_in(node5_nic_d_in),
    .nic_en(node5_nic_en),
    .nic_wr_en(node5_nic_wr_en),
    .nic_dout(node5_nic_dout)

    );


cardinal_nic nic_node5(

    //processor side
    .addr(node5_nic_addr),
    .d_in(node5_nic_d_in),
    .d_out(node5_nic_dout),
    .nicEn(node5_nic_en),
    .nicWrEN(node5_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[5]),
    .net_ri(pe_ro[5]),
    .net_di(pe_output[5]),

    //data_out side
    .net_ro(pe_ri[5]),
    .net_so(pe_so[5]),
    .net_do(pe_input[5]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 6 ###########
    processor node6(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node6_inst_in),
    .pc_out(node6_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node6_d_out),
    .mem_en(node6_memEn),
    .mem_w_en(node6_memWrEn),
    .addr_out(node6_addr_out),
    .d_out(node6_d_in),

    // to NIC
    .nic_addr(node6_nic_addr),
    .nic_d_in(node6_nic_d_in),
    .nic_en(node6_nic_en),
    .nic_wr_en(node6_nic_wr_en),
    .nic_dout(node6_nic_dout)

    );


cardinal_nic nic_node6(

    //processor side
    .addr(node6_nic_addr),
    .d_in(node6_nic_d_in),
    .d_out(node6_nic_dout),
    .nicEn(node6_nic_en),
    .nicWrEN(node6_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[6]),
    .net_ri(pe_ro[6]),
    .net_di(pe_output[6]),

    //data_out side
    .net_ro(pe_ri[6]),
    .net_so(pe_so[6]),
    .net_do(pe_input[6]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 7 ###########
    processor node7(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node7_inst_in),
    .pc_out(node7_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node7_d_out),
    .mem_en(node7_memEn),
    .mem_w_en(node7_memWrEn),
    .addr_out(node7_addr_out),
    .d_out(node7_d_in),

    // to NIC
    .nic_addr(node7_nic_addr),
    .nic_d_in(node7_nic_d_in),
    .nic_en(node7_nic_en),
    .nic_wr_en(node7_nic_wr_en),
    .nic_dout(node7_nic_dout)

    );


cardinal_nic nic_node7(

    //processor side
    .addr(node7_nic_addr),
    .d_in(node7_nic_d_in),
    .d_out(node7_nic_dout),
    .nicEn(node7_nic_en),
    .nicWrEN(node7_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[7]),
    .net_ri(pe_ro[7]),
    .net_di(pe_output[7]),

    //data_out side
    .net_ro(pe_ri[7]),
    .net_so(pe_so[7]),
    .net_do(pe_input[7]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );


//####### node 8 ###########
    processor node8(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node8_inst_in),
    .pc_out(node8_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node8_d_out),
    .mem_en(node8_memEn),
    .mem_w_en(node8_memWrEn),
    .addr_out(node8_addr_out),
    .d_out(node8_d_in),

    // to NIC
    .nic_addr(node8_nic_addr),
    .nic_d_in(node8_nic_d_in),
    .nic_en(node8_nic_en),
    .nic_wr_en(node8_nic_wr_en),
    .nic_dout(node8_nic_dout)

    );


cardinal_nic nic_node8(

    //processor side
    .addr(node8_nic_addr),
    .d_in(node8_nic_d_in),
    .d_out(node8_nic_dout),
    .nicEn(node8_nic_en),
    .nicWrEN(node8_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[8]),
    .net_ri(pe_ro[8]),
    .net_di(pe_output[8]),

    //data_out side
    .net_ro(pe_ri[8]),
    .net_so(pe_so[8]),
    .net_do(pe_input[8]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 9 ###########
    processor node9(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node9_inst_in),
    .pc_out(node9_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node9_d_out),
    .mem_en(node9_memEn),
    .mem_w_en(node9_memWrEn),
    .addr_out(node9_addr_out),
    .d_out(node9_d_in),

    // to NIC
    .nic_addr(node9_nic_addr),
    .nic_d_in(node9_nic_d_in),
    .nic_en(node9_nic_en),
    .nic_wr_en(node9_nic_wr_en),
    .nic_dout(node9_nic_dout)

    );


cardinal_nic nic_node9(

    //processor side
    .addr(node9_nic_addr),
    .d_in(node9_nic_d_in),
    .d_out(node9_nic_dout),
    .nicEn(node9_nic_en),
    .nicWrEN(node9_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[9]),
    .net_ri(pe_ro[9]),
    .net_di(pe_output[9]),

    //data_out side
    .net_ro(pe_ri[9]),
    .net_so(pe_so[9]),
    .net_do(pe_input[9]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 10 ###########
    processor node10(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node10_inst_in),
    .pc_out(node10_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node10_d_out),
    .mem_en(node10_memEn),
    .mem_w_en(node10_memWrEn),
    .addr_out(node10_addr_out),
    .d_out(node10_d_in),

    // to NIC
    .nic_addr(node10_nic_addr),
    .nic_d_in(node10_nic_d_in),
    .nic_en(node10_nic_en),
    .nic_wr_en(node10_nic_wr_en),
    .nic_dout(node10_nic_dout)

    );


cardinal_nic nic_node10(

    //processor side
    .addr(node10_nic_addr),
    .d_in(node10_nic_d_in),
    .d_out(node10_nic_dout),
    .nicEn(node10_nic_en),
    .nicWrEN(node10_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[10]),
    .net_ri(pe_ro[10]),
    .net_di(pe_output[10]),

    //data_out side
    .net_ro(pe_ri[10]),
    .net_so(pe_so[10]),
    .net_do(pe_input[10]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 11 ###########
    processor node11(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node11_inst_in),
    .pc_out(node11_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node11_d_out),
    .mem_en(node11_memEn),
    .mem_w_en(node11_memWrEn),
    .addr_out(node11_addr_out),
    .d_out(node11_d_in),

    // to NIC
    .nic_addr(node11_nic_addr),
    .nic_d_in(node11_nic_d_in),
    .nic_en(node11_nic_en),
    .nic_wr_en(node11_nic_wr_en),
    .nic_dout(node11_nic_dout)

    );


cardinal_nic nic_node11(

    //processor side
    .addr(node11_nic_addr),
    .d_in(node11_nic_d_in),
    .d_out(node11_nic_dout),
    .nicEn(node11_nic_en),
    .nicWrEN(node11_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[11]),
    .net_ri(pe_ro[11]),
    .net_di(pe_output[11]),

    //data_out side
    .net_ro(pe_ri[11]),
    .net_so(pe_so[11]),
    .net_do(pe_input[11]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 12 ###########
    processor node12(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node12_inst_in),
    .pc_out(node12_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node12_d_out),
    .mem_en(node12_memEn),
    .mem_w_en(node12_memWrEn),
    .addr_out(node12_addr_out),
    .d_out(node12_d_in),

    // to NIC
    .nic_addr(node12_nic_addr),
    .nic_d_in(node12_nic_d_in),
    .nic_en(node12_nic_en),
    .nic_wr_en(node12_nic_wr_en),
    .nic_dout(node12_nic_dout)

    );


cardinal_nic nic_node12(

    //processor side
    .addr(node12_nic_addr),
    .d_in(node12_nic_d_in),
    .d_out(node12_nic_dout),
    .nicEn(node12_nic_en),
    .nicWrEN(node12_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[12]),
    .net_ri(pe_ro[12]),
    .net_di(pe_output[12]),

    //data_out side
    .net_ro(pe_ri[12]),
    .net_so(pe_so[12]),
    .net_do(pe_input[12]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 13 ###########
    processor node13(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node13_inst_in),
    .pc_out(node13_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node13_d_out),
    .mem_en(node13_memEn),
    .mem_w_en(node13_memWrEn),
    .addr_out(node13_addr_out),
    .d_out(node13_d_in),

    // to NIC
    .nic_addr(node13_nic_addr),
    .nic_d_in(node13_nic_d_in),
    .nic_en(node13_nic_en),
    .nic_wr_en(node13_nic_wr_en),
    .nic_dout(node13_nic_dout)

    );


cardinal_nic nic_node13(

    //processor side
    .addr(node13_nic_addr),
    .d_in(node13_nic_d_in),
    .d_out(node13_nic_dout),
    .nicEn(node13_nic_en),
    .nicWrEN(node13_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[13]),
    .net_ri(pe_ro[13]),
    .net_di(pe_output[13]),

    //data_out side
    .net_ro(pe_ri[13]),
    .net_so(pe_so[13]),
    .net_do(pe_input[13]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 14 ###########
    processor node14(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node14_inst_in),
    .pc_out(node14_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node14_d_out),
    .mem_en(node14_memEn),
    .mem_w_en(node14_memWrEn),
    .addr_out(node14_addr_out),
    .d_out(node14_d_in),

    // to NIC
    .nic_addr(node14_nic_addr),
    .nic_d_in(node14_nic_d_in),
    .nic_en(node14_nic_en),
    .nic_wr_en(node14_nic_wr_en),
    .nic_dout(node14_nic_dout)

    );


cardinal_nic nic_node14(

    //processor side
    .addr(node14_nic_addr),
    .d_in(node14_nic_d_in),
    .d_out(node14_nic_dout),
    .nicEn(node14_nic_en),
    .nicWrEN(node14_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[14]),
    .net_ri(pe_ro[14]),
    .net_di(pe_output[14]),

    //data_out side
    .net_ro(pe_ri[14]),
    .net_so(pe_so[14]),
    .net_do(pe_input[14]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );



//####### node 15 ###########
    processor node15(
    .clk(clk),
    .reset(reset),

    // if stage < --->IMEM
    .inst(node15_inst_in),
    .pc_out(node15_pc_out),

    // ex-mem stage < --->DMEM
    .d_in(node15_d_out),
    .mem_en(node15_memEn),
    .mem_w_en(node15_memWrEn),
    .addr_out(node15_addr_out),
    .d_out(node15_d_in),

    // to NIC
    .nic_addr(node15_nic_addr),
    .nic_d_in(node15_nic_d_in),
    .nic_en(node15_nic_en),
    .nic_wr_en(node15_nic_wr_en),
    .nic_dout(node15_nic_dout)

    );


cardinal_nic nic_node15(

    //processor side
    .addr(node15_nic_addr),
    .d_in(node15_nic_d_in),
    .d_out(node15_nic_dout),
    .nicEn(node15_nic_en),
    .nicWrEN(node15_nic_wr_en),

    //router side
    //data input side
    .net_si(pe_si[15]),
    .net_ri(pe_ro[15]),
    .net_di(pe_output[15]),

    //data_out side
    .net_ro(pe_ri[15]),
    .net_so(pe_so[15]),
    .net_do(pe_input[15]),
    .nic_polarity(polarity),

    .clk(clk),
    .reset(reset)
    );




//################################# mesh connection ###############################
gold_mesh4x4 dut(
.clk(clk),
.reset(reset),

//node 0 signals
.pe_0_si(pe_si[0]),
.pe_0_ro(pe_ro[0]),
.pe_0_di(pe_input[0]),
.pe_0_so(pe_so[0]),
.pe_0_ri(pe_ri[0]),
.pe_0_do(pe_output[0]),

//node 1 signals
.pe_1_si(pe_si[1]),
.pe_1_ro(pe_ro[1]),
.pe_1_di(pe_input[1]),
.pe_1_so(pe_so[1]),
.pe_1_ri(pe_ri[1]),
.pe_1_do(pe_output[1]),

//node 2 signals
.pe_2_si(pe_si[2]),
.pe_2_ro(pe_ro[2]),
.pe_2_di(pe_input[2]),
.pe_2_so(pe_so[2]),
.pe_2_ri(pe_ri[2]),
.pe_2_do(pe_output[2]),

.pe_3_si(pe_si[3]),
.pe_3_ro(pe_ro[3]),
.pe_3_di(pe_input[3]),
.pe_3_so(pe_so[3]),
.pe_3_ri(pe_ri[3]),
.pe_3_do(pe_output[3]),

.pe_4_si(pe_si[4]),
.pe_4_ro(pe_ro[4]),
.pe_4_di(pe_input[4]),
.pe_4_so(pe_so[4]),
.pe_4_ri(pe_ri[4]),
.pe_4_do(pe_output[4]),

.pe_5_si(pe_si[5]),
.pe_5_ro(pe_ro[5]),
.pe_5_di(pe_input[5]),
.pe_5_so(pe_so[5]),
.pe_5_ri(pe_ri[5]),
.pe_5_do(pe_output[5]),

.pe_6_si(pe_si[6]),
.pe_6_ro(pe_ro[6]),
.pe_6_di(pe_input[6]),
.pe_6_so(pe_so[6]),
.pe_6_ri(pe_ri[6]),
.pe_6_do(pe_output[6]),

.pe_7_si(pe_si[7]),
.pe_7_ro(pe_ro[7]),
.pe_7_di(pe_input[7]),
.pe_7_so(pe_so[7]),
.pe_7_ri(pe_ri[7]),
.pe_7_do(pe_output[7]),

.pe_8_si(pe_si[8]),
.pe_8_ro(pe_ro[8]),
.pe_8_di(pe_input[8]),
.pe_8_so(pe_so[8]),
.pe_8_ri(pe_ri[8]),
.pe_8_do(pe_output[8]),

.pe_9_si(pe_si[9]),
.pe_9_ro(pe_ro[9]),
.pe_9_di(pe_input[9]),
.pe_9_so(pe_so[9]),
.pe_9_ri(pe_ri[9]),
.pe_9_do(pe_output[9]),

.pe_10_si(pe_si[10]),
.pe_10_ro(pe_ro[10]),
.pe_10_di(pe_input[10]),
.pe_10_so(pe_so[10]),
.pe_10_ri(pe_ri[10]),
.pe_10_do(pe_output[10]),

.pe_11_si(pe_si[11]),
.pe_11_ro(pe_ro[11]),
.pe_11_di(pe_input[11]),
.pe_11_so(pe_so[11]),
.pe_11_ri(pe_ri[11]),
.pe_11_do(pe_output[11]),

.pe_12_si(pe_si[12]),
.pe_12_ro(pe_ro[12]),
.pe_12_di(pe_input[12]),
.pe_12_so(pe_so[12]),
.pe_12_ri(pe_ri[12]),
.pe_12_do(pe_output[12]),

.pe_13_si(pe_si[13]),
.pe_13_ro(pe_ro[13]),
.pe_13_di(pe_input[13]),
.pe_13_so(pe_so[13]),
.pe_13_ri(pe_ri[13]),
.pe_13_do(pe_output[13]),

.pe_14_si(pe_si[14]),
.pe_14_ro(pe_ro[14]),
.pe_14_di(pe_input[14]),
.pe_14_so(pe_so[14]),
.pe_14_ri(pe_ri[14]),
.pe_14_do(pe_output[14]),

.pe_15_si(pe_si[15]),
.pe_15_ro(pe_ro[15]),
.pe_15_di(pe_input[15]),
.pe_15_so(pe_so[15]),
.pe_15_ri(pe_ri[15]),
.pe_15_do(pe_output[15]),

.polarity(polarity)

);

endmodule
