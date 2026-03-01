`include "./design/DW01_addsub.v"
`include "./design/DW02_mult.v"
`include "./design/DW_div.v"
`include "./design/DW_sqrt.v"
`include "./design/DW_shifter.v"

module ALU(rA_in,rB_in,function_code,ww_field,rD_out);
input [0:63] rA_in,rB_in;
input [0:1]ww_field;
input [0:5] function_code;//function code differentiates between R-type instructions
output reg [0:63] rD_out;

//we need ALU to perform R-type instructions since memory and branch instructions are given with address field in advance


parameter VAND = 6'b000001,
		  VOR = 6'b000010,
		  VXOR = 6'b000011,
		  VNOT = 6'b000100,
		  VMOV = 6'b000101,
		  VADD = 6'b000110,
		  VSUB = 6'b000111,
		  VMULEU = 6'b001000,
		  VMULOU = 6'b001001,
		  VSLL = 6'b001010,
		  VSRL = 6'b001011,
		  VSRA = 6'b001100,
		  VRTTH = 6'b001101,
		  VDIV = 6'b001110,
		  VMOD = 6'b001111, 
		  VSQEU = 6'b010000,
		  VSQOU = 6'b010001,
		  VSQRT = 6'b010010;
		  
//based on the ww field the operands in the ALU operations changes 
//we have 2 bit field for ww bits
//assigning parameter values for these ww bits

parameter b_mode = 2'b00,
		  h_mode = 2'b01,
		  w_mode = 2'b10,
		  d_mode = 2'b11;
		  
//Implementing the adder and substractor unit inside the ALU using synopsis designware modules 
//we are changing and setting the parameters value to 8 bit 

// We designed the VADD and VSUB opcodes using eight 8-bit DW01 addsub 
wire [0:63] sum; // the sum will specify addition output if add_sub is 0 or else difference if add_sub is 1
wire [0:7] c_in, c_out; // declaring c_in and c_out wires
wire add_sub; // if value of add_sub is 1 it performs substraction and if it is 0 it performs addition

function calc_c_in;
    input [0:2]index;
    input [0:1] ww_field;
    input [0:7] c_out;

    case (index)
        0: calc_c_in = (ww_field == b_mode) ? 1'b0 : c_out[1];
        1: calc_c_in = ((ww_field == b_mode) || (ww_field == h_mode)) ? 1'b0 : c_out[2];
        2: calc_c_in = (ww_field == b_mode) ? 1'b0 : c_out[3];
        3: calc_c_in = ((ww_field == b_mode) || (ww_field == h_mode) || (ww_field == w_mode)) ? 1'b0 : c_out[4];
        4: calc_c_in = (ww_field == b_mode) ? 1'b0 : c_out[5];
        5: calc_c_in = ((ww_field == b_mode) || (ww_field == h_mode)) ? 1'b0 : c_out[6];
        6: calc_c_in = (ww_field == b_mode) ? 1'b0 : c_out[7];
        7: calc_c_in = 1'b0; // c_in[7] is always 0
        default: calc_c_in = 1'b0;
    endcase
endfunction

// Assigning c_in using the function
assign c_in[0] = calc_c_in(0, ww_field, c_out);
assign c_in[1] = calc_c_in(1, ww_field, c_out);
assign c_in[2] = calc_c_in(2, ww_field, c_out);
assign c_in[3] = calc_c_in(3, ww_field, c_out);
assign c_in[4] = calc_c_in(4, ww_field, c_out);
assign c_in[5] = calc_c_in(5, ww_field, c_out);
assign c_in[6] = calc_c_in(6, ww_field, c_out);
assign c_in[7] = calc_c_in(7, ww_field, c_out);

assign add_sub = (function_code == VADD) ? 1'b0 : 1'b1;

DW01_addsub #(.width(8)) addsub_0 (.A(rA_in[0:7]),.B(rB_in[0:7]),.CI(c_in[0]),.CO(c_out[0]),.ADD_SUB(add_sub),.SUM(sum[0:7]));
DW01_addsub #(.width(8)) addsub_1 (.A(rA_in[8:15]),.B(rB_in[8:15]),.CI(c_in[1]),.CO(c_out[1]),.ADD_SUB(add_sub),.SUM(sum[8:15]));
DW01_addsub #(.width(8)) addsub_2 (.A(rA_in[16:23]),.B(rB_in[16:23]),.CI(c_in[2]),.CO(c_out[2]),.ADD_SUB(add_sub),.SUM(sum[16:23]));
DW01_addsub #(.width(8)) addsub_3 (.A(rA_in[24:31]),.B(rB_in[24:31]),.CI(c_in[3]),.CO(c_out[3]),.ADD_SUB(add_sub),.SUM(sum[24:31]));
DW01_addsub #(.width(8)) addsub_4 (.A(rA_in[32:39]),.B(rB_in[32:39]),.CI(c_in[4]),.CO(c_out[4]),.ADD_SUB(add_sub),.SUM(sum[32:39]));
DW01_addsub #(.width(8)) addsub_5 (.A(rA_in[40:47]),.B(rB_in[40:47]),.CI(c_in[5]),.CO(c_out[5]),.ADD_SUB(add_sub),.SUM(sum[40:47]));
DW01_addsub #(.width(8)) addsub_6 (.A(rA_in[48:55]),.B(rB_in[48:55]),.CI(c_in[6]),.CO(c_out[6]),.ADD_SUB(add_sub),.SUM(sum[48:55]));
DW01_addsub #(.width(8)) addsub_7 (.A(rA_in[56:63]),.B(rB_in[56:63]),.CI(c_in[7]),.CO(c_out[7]),.ADD_SUB(add_sub),.SUM(sum[56:63]));

//now instantiating the dw02 module to implement multiply and sqaure instructions
//We are instantiating the dw02_mult module because it has lower latency than remaining pipelined multiplier modules
// Wires to hold multiplication results for different width modes
wire [0:63] byte_product, halfword_product, word_product;//we are not taking "dmode"

//temporary registers to store inputs for multiplication and square operation
reg [0:31] multiplier_square_input_A;
reg [0:31] multiplier_square_input_B;

// now selecting which bits to multiply based on the ww bits 
always @(*)
begin
	multiplier_square_input_A = 32'bx;
	multiplier_square_input_B = 32'bx;
	
	case(function_code)
		VMULEU :
			case(ww_field) 
				b_mode : 
				begin
					multiplier_square_input_A = {rA_in[0:7], rA_in[16:23], rA_in[32:39], rA_in[48:55]};
					multiplier_square_input_B = {rB_in[0:7], rB_in[16:23], rB_in[32:39], rB_in[48:55]};
				end
				h_mode :
				begin
					multiplier_square_input_A = {rA_in[0:15], rA_in[32:47]};
					multiplier_square_input_B = {rB_in[0:15], rB_in[32:47]};
				end
				w_mode :
				begin
					multiplier_square_input_A = rA_in[0:31];
					multiplier_square_input_B = rB_in[0:31];
				end
			endcase

		VMULOU :
			case(ww_field) 
				b_mode : 
				begin
					multiplier_square_input_A = {rA_in[8:15], rA_in[24:31], rA_in[40:47], rA_in[56:63]};
					multiplier_square_input_B = {rB_in[8:15], rB_in[24:31], rB_in[40:47], rB_in[56:63]};
				end
				h_mode :
				begin
					multiplier_square_input_A = {rA_in[16:31], rA_in[48:63]};
					multiplier_square_input_B = {rB_in[16:31], rB_in[48:63]};
				end
				w_mode :
				begin
					multiplier_square_input_A = rA_in[32:63];
					multiplier_square_input_B = rB_in[32:63];
				end
			endcase

		VSQEU :
			case(ww_field) 
				b_mode : 
				begin
					multiplier_square_input_A = {rA_in[0:7], rA_in[16:23], rA_in[32:39], rA_in[48:55]};
					multiplier_square_input_B = {rA_in[0:7], rA_in[16:23], rA_in[32:39], rA_in[48:55]};
				end
				h_mode : 
				begin
					multiplier_square_input_A = {rA_in[0:15], rA_in[32:47]};
					multiplier_square_input_B = {rA_in[0:15], rA_in[32:47]};
				end
				w_mode : 
				begin
					multiplier_square_input_A = rA_in[0:31];
					multiplier_square_input_B = rA_in[0:31];
				end
			endcase

		VSQOU :
			case(ww_field) 
				b_mode : 
				begin
					multiplier_square_input_A = {rA_in[8:15], rA_in[24:31], rA_in[40:47], rA_in[56:63]};
					multiplier_square_input_B = {rA_in[8:15], rA_in[24:31], rA_in[40:47], rA_in[56:63]};
				end
				h_mode : 
				begin
					multiplier_square_input_A = {rA_in[16:31], rA_in[48:63]};
					multiplier_square_input_B = {rA_in[16:31], rA_in[48:63]};
				end
				w_mode : 
				begin
					multiplier_square_input_A = rA_in[32:63];
					multiplier_square_input_B = rA_in[32:63];
				end
			endcase
	endcase
end

//here when instantiating the multiplication module always assigning the TC to 1'b0 as we are doing only unsigned multiplication and square operation

// Instantiate DW02_mult for byte (8-bit) mode
DW02_mult #(.A_width(8), .B_width(8)) mult_square_b_0 (.A(multiplier_square_input_A[0:7]), .B(multiplier_square_input_B[0:7]), .TC(1'b0), .PRODUCT(byte_product[0:15]));
DW02_mult #(.A_width(8), .B_width(8)) mult_square_b_1 (.A(multiplier_square_input_A[8:15]), .B(multiplier_square_input_B[8:15]), .TC(1'b0), .PRODUCT(byte_product[16:31]));
DW02_mult #(.A_width(8), .B_width(8)) mult_square_b_2 (.A(multiplier_square_input_A[16:23]), .B(multiplier_square_input_B[16:23]), .TC(1'b0), .PRODUCT(byte_product[32:47]));
DW02_mult #(.A_width(8), .B_width(8)) mult_square_b_3 (.A(multiplier_square_input_A[24:31]), .B(multiplier_square_input_B[24:31]), .TC(1'b0), .PRODUCT(byte_product[48:63]));

// Instantiate DW02_mult for half-word (16-bit) mode
DW02_mult #(.A_width(16), .B_width(16)) mult_h_0 (.A(multiplier_square_input_A[0:15]), .B(multiplier_square_input_B[0:15]), .TC(1'b0), .PRODUCT(halfword_product[0:31]));
DW02_mult #(.A_width(16), .B_width(16)) mult_h_1 (.A(multiplier_square_input_A[16:31]), .B(multiplier_square_input_B[16:31]), .TC(1'b0), .PRODUCT(halfword_product[32:63]));

// Instantiate DW02_mult for word (32-bit) mode
DW02_mult #(.A_width(32), .B_width(32)) mult_w_0 (.A(multiplier_square_input_A[0:31]), .B(multiplier_square_input_B[0:31]), .TC(1'b0), .PRODUCT(word_product[0:63]));


// Implementation of the VDIV and VMOD procedures using the 8, 16, 32, and 64 bit DW div modules.

wire [0:63] div_input_rA, div_input_rB;//inputs for division module
wire [0:63] quotient_b, quotient_h, quotient_w, quotient_d, //quotients and remainders based on modes
			remainder_b, remainder_h, remainder_w, remainder_d;
			
localparam TC = 1'b0; // this is used for unsigned operations

assign div_input_rA[0:63] = rA_in[0:63];
assign div_input_rB[0:63] = ((function_code == VDIV) || (function_code == VMOD)) ? rB_in[0:63] : {64{1'b1}}; 

//since the VDIV operation only gives the quotient as the result and VMOD caluculates the mod value for unsigned division operation we are make rem_mode to "0" always

// division and mod operation for byte mode
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_0 (.a(rA_in[0:7]),.b(rB_in[0:7]),.quotient(quotient_b[0:7]),.remainder(remainder_b[0:7]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_1 (.a(rA_in[8:15]),.b(rB_in[8:15]),.quotient(quotient_b[8:15]),.remainder(remainder_b[8:15]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_2 (.a(rA_in[16:23]),.b(rB_in[16:23]),.quotient(quotient_b[16:23]),.remainder(remainder_b[16:23]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_3 (.a(rA_in[24:31]),.b(rB_in[24:31]),.quotient(quotient_b[24:31]),.remainder(remainder_b[24:31]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_4 (.a(rA_in[32:39]),.b(rB_in[32:39]),.quotient(quotient_b[32:39]),.remainder(remainder_b[32:39]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_5 (.a(rA_in[40:47]),.b(rB_in[40:47]),.quotient(quotient_b[40:47]),.remainder(remainder_b[40:47]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_6 (.a(rA_in[48:55]),.b(rB_in[48:55]),.quotient(quotient_b[48:55]),.remainder(remainder_b[48:55]),.divide_by_0());
DW_div #(.a_width(8),.b_width(8),.tc_mode(TC),.rem_mode(0)) DW_div_b_7 (.a(rA_in[56:63]),.b(rB_in[56:63]),.quotient(quotient_b[56:63]),.remainder(remainder_b[56:63]),.divide_by_0());

// division and mode operations for half word mode
DW_div #(.a_width(16),.b_width(16),.tc_mode(TC),.rem_mode(0)) DW_div_h_0 (.a(rA_in[0:15]),.b(rB_in[0:15]),.quotient(quotient_h[0:15]),.remainder(remainder_h[0:15]),.divide_by_0());
DW_div #(.a_width(16),.b_width(16),.tc_mode(TC),.rem_mode(0)) DW_div_h_1 (.a(rA_in[16:31]),.b(rB_in[16:31]),.quotient(quotient_h[16:31]),.remainder(remainder_h[16:31]),.divide_by_0());
DW_div #(.a_width(16),.b_width(16),.tc_mode(TC),.rem_mode(0)) DW_div_h_2 (.a(rA_in[32:47]),.b(rB_in[32:47]),.quotient(quotient_h[32:47]),.remainder(remainder_h[32:47]),.divide_by_0());
DW_div #(.a_width(16),.b_width(16),.tc_mode(TC),.rem_mode(0)) DW_div_h_3 (.a(rA_in[48:63]),.b(rB_in[48:63]),.quotient(quotient_h[48:63]),.remainder(remainder_h[48:63]),.divide_by_0());

// division and mod operatin for word mode
DW_div #(.a_width(32),.b_width(32),.tc_mode(TC),.rem_mode(0)) DW_div_w_0 (.a(rA_in[0:31]),.b(rB_in[0:31]),.quotient(quotient_w[0:31]),.remainder(remainder_w[0:31]),.divide_by_0());
DW_div #(.a_width(32),.b_width(32),.tc_mode(TC),.rem_mode(0)) DW_div_w_1 (.a(rA_in[32:63]),.b(rB_in[32:63]),.quotient(quotient_w[32:63]),.remainder(remainder_w[32:63]),.divide_by_0());

// divisiona and mod operation for double word mode
DW_div #(.a_width(64),.b_width(64),.tc_mode(TC),.rem_mode(0)) DW_div_d_0 (.a(rA_in[0:63]),.b(rB_in[0:63]),.quotient(quotient_d[0:63]),.remainder(remainder_d[0:63]),.divide_by_0());

//now implementing the square root module
// Wires to hold square root results for each mode
wire [0:31] sqrt_byte, sqrt_halfword, sqrt_word,sqrt_doubleword;

// Instantiate DW_sqrt modules for byte mode (8-bit) with tc_mode set to 0
DW_sqrt #(8, 0) sqrt_b_0 (.a(rA_in[0:7]), .root(sqrt_byte[0:3]));
DW_sqrt #(8, 0) sqrt_b_1 (.a(rA_in[8:15]), .root(sqrt_byte[4:7]));
DW_sqrt #(8, 0) sqrt_b_2 (.a(rA_in[16:23]), .root(sqrt_byte[8:11]));
DW_sqrt #(8, 0) sqrt_b_3 (.a(rA_in[24:31]), .root(sqrt_byte[12:15]));
DW_sqrt #(8, 0) sqrt_b_4 (.a(rA_in[32:39]), .root(sqrt_byte[16:19]));
DW_sqrt #(8, 0) sqrt_b_5 (.a(rA_in[40:47]), .root(sqrt_byte[20:23]));
DW_sqrt #(8, 0) sqrt_b_6 (.a(rA_in[48:55]), .root(sqrt_byte[24:27]));
DW_sqrt #(8, 0) sqrt_b_7 (.a(rA_in[56:63]), .root(sqrt_byte[28:31]));

// Instantiate DW_sqrt modules for half-word mode (16-bit) with tc_mode set to 0
DW_sqrt #(16, 0) sqrt_h_0 (.a(rA_in[0:15]), .root(sqrt_halfword[0:7]));
DW_sqrt #(16, 0) sqrt_h_1 (.a(rA_in[16:31]), .root(sqrt_halfword[8:15]));
DW_sqrt #(16, 0) sqrt_h_2 (.a(rA_in[32:47]), .root(sqrt_halfword[16:23]));
DW_sqrt #(16, 0) sqrt_h_3 (.a(rA_in[48:63]), .root(sqrt_halfword[24:31]));

// Instantiate DW_sqrt modules for word mode (32-bit) with tc_mode set to 0
DW_sqrt #(32, 0) sqrt_w_0 (.a(rA_in[0:31]), .root(sqrt_word[0:15]));
DW_sqrt #(32, 0) sqrt_w_1 (.a(rA_in[32:63]), .root(sqrt_word[16:31]));

// Instantiate DW_sqrt module for double-word mode (64-bit) with tc_mode set to 0
DW_sqrt #(64, 0) sqrt_d_0 (.a(rA_in[0:63]), .root(sqrt_doubleword[0:31]));

//shifter modules
//initially generating how many bits we have to shift in each mode(depends on ww-field)
// Shifter configuration based on `ww_field` and function code
// Creating shift values(how many bits,do we need to shift) for different modes
reg [0:3] shiftvalue_byte0, shiftvalue_byte1, shiftvalue_byte2, shiftvalue_byte3,
           shiftvalue_byte4, shiftvalue_byte5, shiftvalue_byte6, shiftvalue_byte7;
reg [0:4] shiftvalue_hw0, shiftvalue_hw1, shiftvalue_hw2, shiftvalue_hw3;
reg [0:5] shiftvalue_word0, shiftvalue_word1;
reg [0:6] shiftvalue_dw0;

// Generate shift values for each mode based on ww_field and the instruction
always @(*) begin
    // Set shift values for each subfield
    shiftvalue_byte0 = 4'bx;
    shiftvalue_byte1 = 4'bx;
    shiftvalue_byte2 = 4'bx;
    shiftvalue_byte3 = 4'bx;
    shiftvalue_byte4 = 4'bx;
    shiftvalue_byte5 = 4'bx;
    shiftvalue_byte6 = 4'bx;
    shiftvalue_byte7 = 4'bx;
    shiftvalue_hw0 = 5'bx;
    shiftvalue_hw1 = 5'bx;
    shiftvalue_hw2 = 5'bx;
    shiftvalue_hw3 = 5'bx;
    shiftvalue_word0 = 6'bx;
    shiftvalue_word1 = 6'bx;
    shiftvalue_dw0 = 7'bx;

    case (ww_field)
        b_mode: begin
            if (function_code == VSLL) begin
                shiftvalue_byte0 = {1'b0, rB_in[5:7]};
                shiftvalue_byte1 = {1'b0, rB_in[13:15]};
                shiftvalue_byte2 = {1'b0, rB_in[21:23]};
                shiftvalue_byte3 = {1'b0, rB_in[29:31]};
                shiftvalue_byte4 = {1'b0, rB_in[37:39]};
                shiftvalue_byte5 = {1'b0, rB_in[45:47]};
                shiftvalue_byte6 = {1'b0, rB_in[53:55]};
                shiftvalue_byte7 = {1'b0, rB_in[61:63]};
            end else begin
                shiftvalue_byte0 = ({1'b0, rB_in[5:7]} ^ 4'b1111) + 1;
                shiftvalue_byte1 = ({1'b0, rB_in[13:15]} ^ 4'b1111) + 1;
                shiftvalue_byte2 = ({1'b0, rB_in[21:23]} ^ 4'b1111) + 1;
                shiftvalue_byte3 = ({1'b0, rB_in[29:31]} ^ 4'b1111) + 1;
                shiftvalue_byte4 = ({1'b0, rB_in[37:39]} ^ 4'b1111) + 1;
                shiftvalue_byte5 = ({1'b0, rB_in[45:47]} ^ 4'b1111) + 1;
                shiftvalue_byte6 = ({1'b0, rB_in[53:55]} ^ 4'b1111) + 1;
                shiftvalue_byte7 = ({1'b0, rB_in[61:63]} ^ 4'b1111) + 1;
            end
        end
        h_mode: begin
            if (function_code == VSLL) begin
                shiftvalue_hw0 = {1'b0, rB_in[12:15]};
                shiftvalue_hw1 = {1'b0, rB_in[28:31]};
                shiftvalue_hw2 = {1'b0, rB_in[44:47]};
                shiftvalue_hw3 = {1'b0, rB_in[60:63]};
            end else begin
                shiftvalue_hw0 = ({1'b0, rB_in[12:15]} ^ 5'b11111) + 1;
                shiftvalue_hw1 = ({1'b0, rB_in[28:31]} ^ 5'b11111) + 1;
                shiftvalue_hw2 = ({1'b0, rB_in[44:47]} ^ 5'b11111) + 1;
                shiftvalue_hw3 = ({1'b0, rB_in[60:63]} ^ 5'b11111) + 1;
            end
        end
        w_mode: begin
            if (function_code == VSLL) begin
                shiftvalue_word0 = {1'b0, rB_in[27:31]};
                shiftvalue_word1 = {1'b0, rB_in[59:63]};
            end else begin
                shiftvalue_word0 = ({1'b0, rB_in[27:31]} ^ 6'b111111) + 1;
                shiftvalue_word1 = ({1'b0, rB_in[59:63]} ^ 6'b111111) + 1;
            end
        end
        d_mode: begin
            if (function_code == VSLL)
                shiftvalue_dw0 = {1'b0, rB_in[58:63]};
            else
                shiftvalue_dw0 = ({1'b0, rB_in[58:63]} ^ 7'b1111111) + 1;
        end
    endcase
end

// Shift Type (signed or unsigned) for Right Arithmetic Shift
wire data_tc;//if data_tc is "1" treat data as signed number
assign data_tc = (function_code == VSRA) ? 1'b1 : 1'b0;

//output wires of each shifter operations
wire [0:63] sh_byte_out, sh_hw_out, sh_word_out, sh_dw_out; 

// Instantiating DW_shifter modules for each data width
// For byte mode:
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte0 (.data_in(rA_in[0:7]), .data_tc(data_tc), .sh(shiftvalue_byte0), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[0:7]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte1 (.data_in(rA_in[8:15]), .data_tc(data_tc), .sh(shiftvalue_byte1), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[8:15]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte2 (.data_in(rA_in[16:23]), .data_tc(data_tc), .sh(shiftvalue_byte2), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[16:23]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte3 (.data_in(rA_in[24:31]), .data_tc(data_tc), .sh(shiftvalue_byte3), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[24:31]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte4 (.data_in(rA_in[32:39]), .data_tc(data_tc), .sh(shiftvalue_byte4), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[32:39]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte5 (.data_in(rA_in[40:47]), .data_tc(data_tc), .sh(shiftvalue_byte5), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[40:47]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte6 (.data_in(rA_in[48:55]), .data_tc(data_tc), .sh(shiftvalue_byte6), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[48:55]));
DW_shifter #(.data_width(8), .sh_width(4), .inv_mode(0)) shifter_byte7 (.data_in(rA_in[56:63]), .data_tc(data_tc), .sh(shiftvalue_byte7), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_byte_out[56:63]));


// half-word mode:
DW_shifter #(.data_width(16), .sh_width(5), .inv_mode(0)) shifter_hw0 (.data_in(rA_in[0:15]), .data_tc(data_tc), .sh(shiftvalue_hw0), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_hw_out[0:15]));
DW_shifter #(.data_width(16), .sh_width(5), .inv_mode(0)) shifter_hw1 (.data_in(rA_in[16:31]), .data_tc(data_tc), .sh(shiftvalue_hw1), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_hw_out[16:31]));
DW_shifter #(.data_width(16), .sh_width(5), .inv_mode(0)) shifter_hw2 (.data_in(rA_in[32:47]), .data_tc(data_tc), .sh(shiftvalue_hw2), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_hw_out[32:47]));
DW_shifter #(.data_width(16), .sh_width(5), .inv_mode(0)) shifter_hw3 (.data_in(rA_in[48:63]), .data_tc(data_tc), .sh(shiftvalue_hw3), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_hw_out[48:63]));

// word mode:
DW_shifter #(.data_width(32), .sh_width(6), .inv_mode(0)) shifter_word0 (.data_in(rA_in[0:31]), .data_tc(data_tc), .sh(shiftvalue_word0), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_word_out[0:31]));
DW_shifter #(.data_width(32), .sh_width(6), .inv_mode(0)) shifter_word1 (.data_in(rA_in[32:63]), .data_tc(data_tc), .sh(shiftvalue_word1), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_word_out[32:63]));

//double-word mode:
DW_shifter #(.data_width(64), .sh_width(7), .inv_mode(0)) shifter_dw_0 (.data_in(rA_in[0:63]), .data_tc(data_tc), .sh(shiftvalue_dw0), .sh_tc(1'b1), .sh_mode(1'b1), .data_out(sh_dw_out[0:63]));

//output combinational logic 
always @(*)
    begin
        //initial value to avoid redundant logic
        rD_out = {64{1'bx}};
        
        case(function_code)

            //variable width AND operation
            VAND : rD_out = rA_in & rB_in;
			
			//variable width OR operation
            VOR : rD_out = rA_in | rB_in;
			
			//variable width XOR operation
            VXOR :rD_out = rA_in ^ rB_in;
			
			//variable width NOT operation
            VNOT : rD_out = ~ rA_in;

            // variable width move operation
            VMOV : rD_out = rA_in;
            
            // R_type operations:
			//variable width ADD operation
            VADD :rD_out [0:63] = sum[0:63];

            // variable width SUB operation
            VSUB :rD_out[0:63] = sum[0:63];
			
			// variable width MULTIPLY even unsigned
            VMULEU : 
                case(ww_field)
                    b_mode : rD_out[0:63] = byte_product[0:63];
                    h_mode : rD_out[0:63] = halfword_product[0:63];
                    w_mode : rD_out[0:63] = word_product[0:63];
                endcase
				
			//variable width MULTIPLY odd unsigned
            VMULOU : 
                case(ww_field)
                    b_mode : rD_out[0:63] = byte_product[0:63];
                    h_mode : rD_out[0:63] = halfword_product[0:63];
                    w_mode : rD_out[0:63] = word_product[0:63];
                endcase
				
            //variable width square even unsigned
            VSQEU : // square operation of even unit
                case(ww_field)
                    b_mode : rD_out[0:63] = byte_product[0:63];
                    h_mode : rD_out[0:63] = halfword_product[0:63];
                    w_mode : rD_out[0:63] = word_product[0:63];
                endcase
            //variable width square odd unsigned
            VSQOU : 
                case(ww_field)
                    b_mode : rD_out[0:63] = byte_product[0:63];
                    h_mode : rD_out[0:63] = halfword_product[0:63];
                    w_mode : rD_out[0:63] = word_product[0:63];
                endcase
			
			//variable width division integer unsigned

            VDIV : 
                case(ww_field)
                    b_mode : rD_out[0:63] = quotient_b[0:63];
                    h_mode : rD_out[0:63] = quotient_h[0:63];
                    w_mode : rD_out[0:63] = quotient_w[0:63];
                    d_mode : rD_out[0:63] = quotient_d[0:63];
                endcase
			
			//variable width modular operation unsigned

            VMOD : // modular operation
                case(ww_field)
                    b_mode : rD_out[0:63] = remainder_b[0:63];
                    h_mode : rD_out[0:63] = remainder_h[0:63];
                    w_mode : rD_out[0:63] = remainder_w[0:63];
                    d_mode : rD_out[0:63] = remainder_d[0:63];
                endcase
				
            //variable width squareroot operation unsigned
            VSQRT : 
                case(ww_field)
                    b_mode : 
					begin
					rD_out[0:7] = {4'b0,sqrt_byte[0:3]};
					rD_out[8:15] = {4'b0,sqrt_byte[4:7]};
					rD_out[16:23] = {4'b0,sqrt_byte[8:11]};
					rD_out[24:31] = {4'b0,sqrt_byte[12:15]};
					rD_out[32:39] = {4'b0,sqrt_byte[16:19]};
					rD_out[40:47] = {4'b0,sqrt_byte[20:23]};
					rD_out[48:55] = {4'b0,sqrt_byte[24:27]};
					rD_out[56:63] = {4'b0,sqrt_byte[28:31]};
					end									
                    h_mode : 
					begin
					rD_out[0:15] = {8'b0,sqrt_halfword[0:7]};
					rD_out[16:31] = {8'b0,sqrt_halfword[8:15]};
					rD_out[32:47] = {8'b0,sqrt_halfword[16:23]};
					rD_out[48:63] = {8'b0,sqrt_halfword[24:31]};
					end
                    w_mode : 
					begin
					rD_out[0:31] = {16'b0,sqrt_word[0:15]};
					rD_out[32:63] = {16'b0,sqrt_word[16:31]};
					end
					d_mode : 
					begin
					rD_out[0:63] = {32'b0,sqrt_doubleword[0:31]};
					end
                endcase

            // shift operations:
			//variable width shift left operation
            VSLL : 
                case(ww_field)
                    b_mode : rD_out[0:63] = sh_byte_out[0:63];
                    h_mode : rD_out[0:63] = sh_hw_out[0:63];
                    w_mode : rD_out[0:63] = sh_word_out[0:63];
                    d_mode : rD_out[0:63] = sh_dw_out[0:63];
                endcase
			
			//variable width shift right operation
            VSRL : 
                case(ww_field)
                    b_mode : rD_out[0:63] = sh_byte_out[0:63];
                    h_mode : rD_out[0:63] = sh_hw_out[0:63];
                    w_mode : rD_out[0:63] = sh_word_out[0:63];
                    d_mode : rD_out[0:63] = sh_dw_out[0:63];
                endcase
			
			//variable width shift right arithmetic operation
            
            VSRA : // arithmetic right shift
                case(ww_field)
                    b_mode : rD_out[0:63] = sh_byte_out[0:63];
                    h_mode : rD_out[0:63] = sh_hw_out[0:63];
                    w_mode : rD_out[0:63] = sh_word_out[0:63];
                    d_mode : rD_out[0:63] = sh_dw_out[0:63];
                endcase
			
			//variable width rotate operation

            VRTTH : // rotate operation
                case(ww_field)
                    b_mode :
                    begin
                        rD_out[0:7] = {rA_in[4:7], rA_in[0:3]};
                        rD_out[8:15] = {rA_in[12:15], rA_in[8:11]};
                        rD_out[16:23] = {rA_in[20:23], rA_in[16:19]};
                        rD_out[24:31] = {rA_in[28:31], rA_in[24:27]};
                        rD_out[32:39] = {rA_in[36:39], rA_in[32:35]};
                        rD_out[40:47] = {rA_in[44:47], rA_in[40:43]};
                        rD_out[48:55] = {rA_in[52:55], rA_in[48:51]};
                        rD_out[56:63] = {rA_in[60:63], rA_in[56:59]};
                    end
                    h_mode :
                    begin
                        rD_out[0:15] = {rA_in[8:15], rA_in[0:7]};
                        rD_out[16:31] = {rA_in[24:31], rA_in[16:23]};
                        rD_out[32:47] = {rA_in[40:47], rA_in[32:39]};
                        rD_out[48:63] = {rA_in[56:63], rA_in[48:55]};
                    end
                    w_mode :
                    begin
                        rD_out[0:31] = {rA_in[16:31], rA_in[0:15]};
                        rD_out[32:63] = {rA_in[48:63], rA_in[32:47]};
                    end
                    d_mode :
                        rD_out[0:63] = {rA_in[32:63], rA_in[0:31]};
                endcase
        endcase
    end

endmodule
