`include "./design/rotatingpriority_arbiter.v"
`include "./design/buffer_2_64.v"

module meshrouter_outputport (
    input clk, reset, polarity, 
    input [63:0] di_east,di_north,di_west,di_south,di_pe, // input to the output port of router from the arbiter
    input ro_east,ro_west,ro_north,ro_south,ro_pe, // ready handshake signals from adjacent routers or PE to the output channel
    
    //Taking request signals from the input port as inputs to the output module
    input req_north_east,req_south_east, req_west_east,req_pe_east, 
	input req_north_west,req_south_west,req_east_west,req_pe_west,
	input req_east_north, req_south_north, req_west_north, req_pe_north,
    input req_east_south,req_west_south,req_north_south,req_pe_south,
    input req_east_pe,req_west_pe,req_north_pe,req_south_pe,	
    
    // Output grant signals to be connected to the input port (New outputs added for the arbiter’s grant signals)
    output grant_north_east, grant_south_east, grant_west_east, grant_pe_east,
    output grant_north_west, grant_south_west, grant_east_west, grant_pe_west,
    output grant_north_south, grant_east_south, grant_west_south, grant_pe_south,
    output grant_south_north, grant_west_north, grant_east_north, grant_pe_north,
    output grant_north_pe, grant_south_pe, grant_east_pe, grant_west_pe,
    
    // Sending handshake signals for output ports at respective directions
    output so_east,so_west,so_south,so_north,so_pe,
    output reg [63:0] east_do,west_do,north_do,south_do,pe_do  // Packet data output for each direction
);

// Defining buffer full and empty status signals in both virtual channels
wire [1:0] full_east,full_west,full_north,full_south,full_pe; // '0' for even, '1' for odd in each direction
wire [1:0] empty_east,empty_west,empty_north,empty_south,empty_pe;

// Read enable and write enable signals for the output buffers
wire [1:0] re_east,re_north,re_west,re_south,re_pe;
reg [1:0] we_east,we_south,we_north,we_west,we_pe;

// Intermediate registers for input data to the buffer for each virtual channel (even and odd)
reg [63:0] buf_data_in_north[1:0], buf_data_in_east[1:0], buf_data_in_south[1:0], buf_data_in_west[1:0], buf_data_in_pe[1:0];

// Data outputs from buffer for each direction corresponding to even and odd virtual channels
wire [63:0] buf_data_out_east[1:0];
wire [63:0] buf_data_out_west[1:0];
wire [63:0] buf_data_out_north[1:0];
wire [63:0] buf_data_out_south[1:0];
wire [63:0] buf_data_out_pe[1:0];


// Instantiate buffers for North direction (Even and Odd virtual channels)
buffer_2_64 buf_north_veven (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_north[0]), 
    .read_en(re_north[0]), 
    .data_in(buf_data_in_north[0]), 
    .data_out(buf_data_out_north[0]), 
    .full(full_north[0]), 
    .empty(empty_north[0])
);
buffer_2_64 buf_north_vodd (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_north[1]), 
    .read_en(re_north[1]), 
    .data_in(buf_data_in_north[1]), 
    .data_out(buf_data_out_north[1]), 
    .full(full_north[1]), 
    .empty(empty_north[1])
);

// Instantiate buffers for South direction (Even and Odd virtual channels)
buffer_2_64 buf_south_veven (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_south[0]), 
    .read_en(re_south[0]), 
    .data_in(buf_data_in_south[0]), 
    .data_out(buf_data_out_south[0]), 
    .full(full_south[0]), 
    .empty(empty_south[0])
);
buffer_2_64 buf_south_vodd (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_south[1]), 
    .read_en(re_south[1]), 
    .data_in(buf_data_in_south[1]), 
    .data_out(buf_data_out_south[1]), 
    .full(full_south[1]), 
    .empty(empty_south[1])
);

// Instantiate buffers for East direction (Even and Odd virtual channels)
buffer_2_64 buf_east_veven (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_east[0]), 
    .read_en(re_east[0]), 
    .data_in(buf_data_in_east[0]), 
    .data_out(buf_data_out_east[0]), 
    .full(full_east[0]), 
    .empty(empty_east[0])
);
buffer_2_64 buf_east_vodd (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_east[1]), 
    .read_en(re_east[1]), 
    .data_in(buf_data_in_east[1]), 
    .data_out(buf_data_out_east[1]), 
    .full(full_east[1]), 
    .empty(empty_east[1])
);

//Instantiate buffers for West direction (Even and Odd virtual channels)
buffer_2_64 buf_west_veven (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_west[0]), 
    .read_en(re_west[0]), 
    .data_in(buf_data_in_west[0]), 
    .data_out(buf_data_out_west[0]), 
    .full(full_west[0]), 
    .empty(empty_west[0])
);
buffer_2_64 buf_west_vodd (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_west[1]), 
    .read_en(re_west[1]), 
    .data_in(buf_data_in_west[1]), 
    .data_out(buf_data_out_west[1]), 
    .full(full_west[1]), 
    .empty(empty_west[1])
);

// Instantiate buffers for PE (Even and Odd virtual channels)
buffer_2_64 buf_pe_veven (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_pe[0]), 
    .read_en(re_pe[0]), 
    .data_in(buf_data_in_pe[0]), 
    .data_out(buf_data_out_pe[0]), 
    .full(full_pe[0]), 
    .empty(empty_pe[0])
);
buffer_2_64 buf_pe_vodd (
    .clk(clk), 
    .reset(reset), 
    .write_en(we_pe[1]), 
    .read_en(re_pe[1]), 
    .data_in(buf_data_in_pe[1]), 
    .data_out(buf_data_out_pe[1]), 
    .full(full_pe[1]), 
    .empty(empty_pe[1])
);


// Instantiating arbiters for each direction 
//arbiter for north direction
rotating_arbiter arbiter_north (
    .clk(clk), 
	.full_o(full_north[1]),
	.full_e(full_north[0]),
    .reset(reset), 
    .polarity(polarity),
    .req0(req_east_north), 
    .req1(req_west_north), 
    .req2(req_south_north), 
    .req3(req_pe_north),
    .grant0(grant_east_north), 
    .grant1(grant_west_north), 
    .grant2(grant_south_north), 
    .grant3(grant_pe_north)
);

// Instantiate arbiter for South direction
rotating_arbiter arbiter_south (
    .clk(clk), 
	.full_o(full_south[1]),
	.full_e(full_south[0]),
    .reset(reset), 
    .polarity(polarity),
    .req0(req_east_south), 
    .req1(req_west_south), 
    .req2(req_north_south), 
    .req3(req_pe_south),
    .grant0(grant_east_south), 
    .grant1(grant_west_south), 
    .grant2(grant_north_south), 
    .grant3(grant_pe_south)
);
// Instantiate arbiter for East direction
rotating_arbiter arbiter_east (
    .clk(clk), 
    .reset(reset), 
	.full_o(full_east[1]),
	.full_e(full_east[0]),
    .polarity(polarity),
    .req0(req_north_east), 
    .req1(req_west_east), 
    .req2(req_south_east), 
    .req3(req_pe_east),
    .grant0(grant_north_east), 
    .grant1(grant_west_east), 
    .grant2(grant_south_east), 
    .grant3(grant_pe_east)
);



// Instantiate arbiter for West direction
rotating_arbiter arbiter_west (
    .clk(clk), 
    .reset(reset), 
	.full_o(full_west[1]),
	.full_e(full_west[0]),
    .polarity(polarity),
    .req0(req_north_west), 
    .req1(req_east_west), 
    .req2(req_south_west), 
    .req3(req_pe_west),
    .grant0(grant_north_west), 
    .grant1(grant_east_west), 
    .grant2(grant_south_west), 
    .grant3(grant_pe_west)
);

// Instantiate arbiter for PE direction
rotating_arbiter arbiter_pe (
    .clk(clk), 
	.full_o(full_pe[1]),
	.full_e(full_pe[0]),
    .reset(reset), 
    .polarity(polarity),
    .req0(req_north_pe), 
    .req1(req_east_pe), 
    .req2(req_south_pe), 
    .req3(req_west_pe),
    .grant0(grant_north_pe), 
    .grant1(grant_east_pe), 
    .grant2(grant_south_pe), 
    .grant3(grant_west_pe)
);


	always @(*)
		begin
			//re_north[0] = 0; re_north[1] = 0;
			//re_south[0] = 0; re_south[1] = 0;
			//re_east[0] = 0; re_east[1] = 0;
			//re_west[0] = 0; re_west[1] = 0;
			//re_pe[0] = 0; re_pe[1] = 0;
		
			we_east[0] = 0; we_east[1] = 0;

			
			
			/*buf_data_in_north[0] = 64'bx; 
			buf_data_in_north[1] = 64'bx; 
			buf_data_in_south[0] = 64'bx; 
			buf_data_in_south[1] = 64'bx; 
			buf_data_in_east[0] = 64'bx; 
			buf_data_in_east[1] = 64'bx; 
			buf_data_in_west[0] = 64'bx; 
			buf_data_in_west[1] = 64'bx; 
			buf_data_in_pe[0] = 64'bx; 
			buf_data_in_pe[1] = 64'bx;*/
				
			// Logic for data transfer for east direction 
			if (polarity == 0)
			begin

				//data out transfer logic for even channel
				if (full_east[0] && ro_east) 
				begin
					//so_east = 1;
					east_do = buf_data_out_east[0];
				end
				if (empty_east[1] && grant_north_east) // Grant for north to east
				begin
				    we_east[1] =1;
				    buf_data_in_east[1] = di_north; //internal tranfer from input buffer to the output bufer
				end
				if (empty_east[1] && grant_west_east) // Grant for west to east
				begin
				    we_east[1] =1;
				    buf_data_in_east[1] = di_west;
				end
				if (empty_east[1] && grant_south_east) // Grant for south to east
				begin
				    we_east[1] =1;
				    buf_data_in_east[1] = di_south;
				end
				if (empty_east[1] && grant_pe_east) // Grant for pe to east
				begin
				    we_east[1] =1;
				    buf_data_in_east[1] = di_pe;
				end	
			end
			
			else
			begin

				//data out transfer logic for odd channel
				if (full_east[1] && ro_east) 
				begin
					//so_east = 1;
					east_do = buf_data_out_east[1];
				end
				if (empty_east[0] && grant_north_east) // Grant for north to east
				begin
				    we_east[0] =1;
				    buf_data_in_east[0] = di_north;
				end
				if (empty_east[0] && grant_west_east) // Grant for west to east
				begin
				    we_east[0] =1;
				    buf_data_in_east[0] = di_west;
				end
				if (empty_east[0] && grant_south_east) // Grant for south to east
				begin
				    we_east[0] =1;
				    buf_data_in_east[0] = di_south;
				end
				if (empty_east[0] && grant_pe_east) // Grant for pe to east
				begin
				    we_east[0] =1;
				    buf_data_in_east[0] = di_pe;
				end	
			end
		end
			always @(*)
		begin
			//re_north[0] = 0; re_north[1] = 0;
			//re_south[0] = 0; re_south[1] = 0;
			//re_east[0] = 0; re_east[1] = 0;
			//re_west[0] = 0; re_west[1] = 0;
			//re_pe[0] = 0; re_pe[1] = 0;
		
			we_north[0] = 0; we_north[1] = 0;

		 // Logic for data transfer for north direction 

			if (polarity == 0)
			begin

				//data out transfer logic for even channel
				if (full_north[0] && ro_north) 
				begin
					//so_east = 1;
					north_do = buf_data_out_north[0];
				end
				if (empty_north[1] && grant_east_north) // Grant for east to north
				begin
				    we_north[1] =1;
				    buf_data_in_north[1] = di_east; //internal tranfer from input buffer to the output bufer
				end
				if (empty_north[1] && grant_west_north) // Grant for west to north
				begin
				    we_north[1] =1;
				    buf_data_in_north[1] = di_west;
				end
				if (empty_north[1] && grant_south_north) // Grant for south to north
				begin
				    we_north[1] =1;
				    buf_data_in_north[1] = di_south;
				end
				if (empty_north[1] && grant_pe_north) // Grant for pe to north
				begin
				    we_north[1] =1;
				    buf_data_in_north[1] = di_pe;
				end	
			end
			
			else
			begin
				//data out transfer logic for odd channel
				if (full_north[1] && ro_north) 
				begin
					//so_east = 1;
					north_do = buf_data_out_north[1];
				end
				if (empty_north[0] && grant_east_north) // Grant for east to north
				begin
				    we_north[0] =1;
				    buf_data_in_north[0] = di_east;
				end
				if (empty_north[0] && grant_west_north) // Grant for west to east
				begin
				    we_north[0] =1;
				    buf_data_in_north[0] = di_west;
				end
				if (empty_north[0] && grant_south_north) // Grant for south to east
				begin
				    we_north[0] =1;
				    buf_data_in_north[0] = di_south;
				end
				if (empty_north[0] && grant_pe_north) // Grant for pe to east
				begin
				    we_north[0] =1;
				    buf_data_in_north[0] = di_pe;
				end	
			end
				
		end
			always @(*)
		begin
			//re_north[0] = 0; re_north[1] = 0;
			//re_south[0] = 0; re_south[1] = 0;
			//re_east[0] = 0; re_east[1] = 0;
			//re_west[0] = 0; re_west[1] = 0;
			//re_pe[0] = 0; re_pe[1] = 0;
		

			we_west[0] = 0; we_west[1] = 0;

		        // Logic for data transfer for west direction 
			if (polarity == 0)
			begin
				//data out transfer logic for even channel
				if (full_west[0] && ro_west) 
				begin
					//so_east = 1;
					west_do = buf_data_out_west[0];
				end
				if (empty_west[1] && grant_north_west) // Grant for north to west
				begin
				    we_west[1] =1;
				    buf_data_in_west[1] = di_north; //internal tranfer from input buffer to the output bufer
				end
				if (empty_west[1] && grant_east_west) // Grant for west to east
				begin
				    we_west[1] =1;
				    buf_data_in_west[1] = di_east;
				end
				if (empty_west[1] && grant_south_west) // Grant for south to east
				begin
				    we_west[1] =1;
				    buf_data_in_west[1] = di_south;
				end
				if (empty_west[1] && grant_pe_west) // Grant for pe to east
				begin
				    we_west[1] =1;
				    buf_data_in_west[1] = di_pe;
				end	
			end
			
			else
			begin
				//data out transfer logic for odd channel
				if (full_west[1] && ro_west) 
				begin
					//so_east = 1;
					west_do = buf_data_out_west[1];
				end
				if (empty_west[0] && grant_north_west) // Grant for north to east
				begin
				    we_west[0] =1;
				    buf_data_in_west[0] = di_north;
				end
				if (empty_east[0] && grant_east_west) // Grant for west to east
				begin
				    we_west[0] =1;
				    buf_data_in_west[0] = di_east;
				end
				if (empty_west[0] && grant_south_west) // Grant for south to east
				begin
				    we_west[0] =1;
				    buf_data_in_west[0] = di_south;
				end
				if (empty_west[0] && grant_pe_west) // Grant for pe to east
				begin
				    we_west[0] =1;
				    buf_data_in_west[0] = di_pe;
				end	
			end
			
			end
			always @(*)
		begin
			//re_north[0] = 0; re_north[1] = 0;
			//re_south[0] = 0; re_south[1] = 0;
			//re_east[0] = 0; re_east[1] = 0;
			//re_west[0] = 0; re_west[1] = 0;
			//re_pe[0] = 0; re_pe[1] = 0;
		

			we_south[0] = 0; we_south[1] = 0;

			
		        // Logic for data transfer for south direction 
			if (polarity == 0)
			begin
				//data out transfer logic for even channel
				if (full_south[0] && ro_south) 
				begin
					//so_east = 1;
					south_do = buf_data_out_south[0];
				end
				if (empty_south[1] && grant_north_south) // Grant for north to south
				begin
				    we_south[1] =1;
				    buf_data_in_south[1] = di_north; //internal tranfer from input buffer to the output bufer
				end
				if (empty_south[1] && grant_east_south) // Grant for west to east
				begin
				    we_south[1] =1;
				    buf_data_in_south[1] = di_east;
				end
				if (empty_south[1] && grant_west_south) // Grant for south to east
				begin
				    we_south[1] =1;
				    buf_data_in_south[1] = di_west;
				end
				if (empty_south[1] && grant_pe_south) // Grant for pe to east
				begin
				    we_south[1] =1;
				    buf_data_in_south[1] = di_pe;
				end	
			end
			
			else
			begin
				//data out transfer logic for odd channel
				if (full_south[1] && ro_south) 
				begin
					//so_east = 1;
					south_do = buf_data_out_south[1];
				end
				if (empty_south[0] && grant_north_south) // Grant for north to south
				begin
				    we_south[0] =1;
				    buf_data_in_south[0] = di_north;
				end
				if (empty_south[0] && grant_west_south) // Grant for west to south
				begin
				    we_south[0] =1;
				    buf_data_in_south[0] = di_west;
				end
				if (empty_south[0] && grant_east_south) // Grant for east to south
				begin
				    we_south[0] =1;
				    buf_data_in_south[0] = di_east;
				end
				if (empty_south[0] && grant_pe_south) // Grant for pe to south
				begin
				    we_south[0] =1;
				    buf_data_in_south[0] = di_pe;
				end	
			end
			
			
			end
			always @(*)
		begin
			//re_north[0] = 0; re_north[1] = 0;
			//re_south[0] = 0; re_south[1] = 0;
			//re_east[0] = 0; re_east[1] = 0;
			//re_west[0] = 0; re_west[1] = 0;
			//re_pe[0] = 0; re_pe[1] = 0;
		

			we_pe[0] = 0; we_pe[1] = 0;
			
		    // Logic for data transfer for pe direction 
			if (polarity == 0)
			begin
				//data out transfer logic for even channel
				if (full_pe[0] && ro_pe) 
				begin
					//so_east = 1;
					pe_do = buf_data_out_pe[0];
				end
				if (empty_pe[1] && grant_north_pe) // Grant for north to south
				begin
				    we_pe[1] =1;
				    buf_data_in_pe[1] = di_north; //internal tranfer from input buffer to the output bufer
				end
				if (empty_pe[1] && grant_east_pe) // Grant for west to east
				begin
				    we_pe[1] =1;
				    buf_data_in_pe[1] = di_east;
				end
				if (empty_pe[1] && grant_west_pe) // Grant for south to east
				begin
				    we_pe[1] =1;
				    buf_data_in_pe[1] = di_west;
				end
				if (empty_pe[1] && grant_south_pe) // Grant for pe to east
				begin
				    we_pe[1] =1;
				    buf_data_in_pe[1] = di_south;
				end	
			end
			
			else
			begin
				//data out transfer logic for odd channel
				if (full_pe[1] && ro_pe) 
				begin
					//so_east = 1;
					pe_do = buf_data_out_pe[1];
				end
				if (empty_pe[0] && grant_north_pe) // Grant for north to south
				begin
				    we_pe[0] =1;
				    buf_data_in_pe[0] = di_north;
				end
				if (empty_pe[0] && grant_west_pe) // Grant for west to south
				begin
				    we_pe[0] =1;
				    buf_data_in_pe[0] = di_west;
				end
				if (empty_pe[0] && grant_east_pe) // Grant for east to south
				begin
				    we_pe[0] =1;
				    buf_data_in_pe[0] = di_east;
				end
				if (empty_pe[0] && grant_south_pe) // Grant for pe to south
				begin
				    we_pe[0] =1;
				    buf_data_in_pe[0] = di_south;
				end	
			end 
		end
		
		
	//assigning read enable and write enable signals
	
		assign re_east[0] = (polarity == 0) ? (ro_east && so_east) :0;
		assign re_east[1] = (polarity == 1) ? (ro_east && so_east) :0;
		assign re_south[0] = (polarity == 0) ? (ro_south && so_south) :0;
		assign re_south[1] = (polarity == 1) ? (ro_south && so_south) :0;
		assign re_west[0] = (polarity == 0) ? (ro_west && so_west) :0;
		assign re_west[1] = (polarity == 1) ? (ro_west && so_west) :0;
		assign re_north[0] = (polarity == 0) ? (ro_north && so_north) :0;
		assign re_north[1] = (polarity == 1) ? (ro_north && so_north) :0;
		assign re_pe[0] = (polarity == 0) ? (ro_pe && so_pe) :0;
		assign re_pe[1] = (polarity == 1) ? (ro_pe && so_pe) :0;
	    //we_east[0] = (polarity == 1) ? (empty_east[0]&& (grant_north_east | grant_west_east | grant_pe_east | grant_south_east)) :0;
		//we_east[1] = (polarity == 0) ? (empty_east[1] && (grant_north_east | grant_west_east | grant_pe_east | grant_south_east)) :0;
        
	
       
		// Logic for send enable at output buffer
		// Sending handshake signals for respective directions based on the buffer full status and readiness of adjacent routers
		assign so_north = (polarity == 0) ? (full_north[0] & ro_north) : (full_north[1] & ro_north);
		assign so_south = (polarity == 0) ? (full_south[0] & ro_south) : (full_south[1] & ro_south);
		assign so_east  = (polarity == 0) ? (full_east[0] & ro_east) : (full_east[1] & ro_east);
		assign so_west  = (polarity == 0) ? (full_west[0] & ro_west) : (full_west[1] & ro_west);
		assign so_pe    = (polarity == 0) ? (full_pe[0] & ro_pe) : (full_pe[1] & ro_pe);
    
	    //logic for data output of router 
	    //assign east_do = (polarity == 0) ? buf_data_out_east[0] : buf_data_out_east[1]
	  

endmodule