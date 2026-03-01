module register_file(
input clk,rst,we, //inputs clock,reset,write enable
input [0:2] sel_write, //used for selective write mechanism
input [0:4] write_addr, //write address of write port
input [0:63] write_data,//write data input to write port from WB stage
input [0:4] read_addr1,read_addr2, //read addresses of both the read ports
output reg [0:63] read_data1,read_data2);//read data for both the input ports

reg [0:63] reg_file [31:0]; //defining a register file of 32 entries of 64 bits each
// Reg 0 is hardwired to "zero"
initial 
begin
	reg_file[0] = 64'b0; // Initialize register 0 to zero
end

//PPP field (which is sel_write in our module)governs the selective execution
localparam [2:0] 
    a_mode = 3'b000, //all 64 bits participate in committing their results during write back stage
    u_mode = 3'b001, //only upper 32 bits participate
    d_mode = 3'b010,  //only lower 32 bits participate
    e_mode = 3'b011,  //subfields with even index participate
    o_mode = 3'b100;  //subfields with odd index participate

//data write back operation based on the selective write mechanism using ppp bits 
reg [4:0] i;//used for initializing all the contents in register file to "zero" on reset
always @(posedge clk)
begin
    if(rst)
	begin
		reg_file[1]  <= 64'b0;
		reg_file[2]  <= 64'b0;
		reg_file[3]  <= 64'b0;
		reg_file[4]  <= 64'b0;
		reg_file[5]  <= 64'b0;
		reg_file[6]  <= 64'b0;
		reg_file[7]  <= 64'b0;
		reg_file[8]  <= 64'b0;
		reg_file[9]  <= 64'b0;
		reg_file[10] <= 64'b0;
		reg_file[11] <= 64'b0;
		reg_file[12] <= 64'b0;
		reg_file[13] <= 64'b0;
		reg_file[14] <= 64'b0;
		reg_file[15] <= 64'b0;
		reg_file[16] <= 64'b0;
		reg_file[17] <= 64'b0;
		reg_file[18] <= 64'b0;
		reg_file[19] <= 64'b0;
		reg_file[20] <= 64'b0;
		reg_file[21] <= 64'b0;
		reg_file[22] <= 64'b0;
		reg_file[23] <= 64'b0;
		reg_file[24] <= 64'b0;
		reg_file[25] <= 64'b0;
		reg_file[26] <= 64'b0;
		reg_file[27] <= 64'b0;
		reg_file[28] <= 64'b0;
		reg_file[29] <= 64'b0;
		reg_file[30] <= 64'b0;
		reg_file[31] <= 64'b0;
	end

    else
	begin
	if((we == 1) && (write_addr != 0)) //writing back only when write enable is high and write address is not 0
		case(sel_write)
			a_mode : // writing all 64 bits from write back stage
				reg_file[write_addr] <= write_data;
			u_mode : // writing back only upper 32 bits 
				reg_file[write_addr][0:31] <= write_data[0:31];
			d_mode : // write back only lower 32 bits
				reg_file[write_addr][32:63] <= write_data[32:63];
			e_mode : // writing back even bytes
			begin
				reg_file[write_addr][0:7] <= write_data[0:7];
				reg_file[write_addr][16:23] <= write_data[16:23];
				reg_file[write_addr][32:39] <= write_data[32:39];
				reg_file[write_addr][48:55] <= write_data[48:55];
			end
			o_mode : // writing back odd bytes
			begin
				reg_file[write_addr][8:15] <= write_data[8:15];
				reg_file[write_addr][24:31] <= write_data[24:31];
				reg_file[write_addr][40:47] <= write_data[40:47];
				reg_file[write_addr][56:63] <= write_data[56:63];
			end
		endcase
    end
end

//reading operation at read ports (since it is a asynchronous operation ,we are using combinational)
always @(*) 
begin
	if(read_addr1 == 0) //forwarding or writing back to read port 1
		begin
			read_data1 = 0; 
		end
	else 
		begin
			read_data1 = reg_file[read_addr1];
			if((we == 1) && (write_addr == read_addr1)) //forwarding data when read address of junior matches with the write address of the senior
				begin
					case(sel_write)
						a_mode :
							read_data1[0:63] = write_data[0:63];
						u_mode :
							read_data1[0:31] = write_data[0:31];
						d_mode :
							read_data1[32:63] = write_data[32:63];
						e_mode : 
							begin
								read_data1[0:7] = write_data[0:7];
								read_data1[16:23] = write_data[16:23];
								read_data1[32:39] = write_data[32:39];
								read_data1[48:55] = write_data[48:55];
							end
						o_mode : 
							begin
								read_data1[8:15] = write_data[8:15];
								read_data1[24:31] = write_data[24:31];
								read_data1[40:47] = write_data[40:47];
								read_data1[56:63] = write_data[56:63];
							end
					endcase
				end
		end
    //forwarding or writing back to read port 2
	if(read_addr2 == 0) 
		begin
			read_data2 = 0;
		end
	else 
		begin
			read_data2 = reg_file[read_addr2];
			if((we == 1) && (write_addr == read_addr2)) 
				begin
					case(sel_write)
						a_mode :
							read_data2[0:63] = write_data[0:63];
						u_mode :
							read_data2[0:31] = write_data[0:31];
						d_mode :
							read_data2[32:63] = write_data[32:63];
						e_mode : 
							begin
								read_data2[0:7] = write_data[0:7];
								read_data2[16:23] = write_data[16:23];
								read_data2[32:39] = write_data[32:39];
								read_data2[48:55] = write_data[48:55];
							end
						o_mode : 
							begin
								read_data2[8:15] = write_data[8:15];
								read_data2[24:31] = write_data[24:31];
								read_data2[40:47] = write_data[40:47];
								read_data2[56:63] = write_data[56:63];
							end
					endcase
				end 
		end
end

endmodule

