`include "./design/buffer_2_64.v"
module meshrouter_inputport
 (
    input clk, reset, polarity, 
    input north_si, south_si, east_si, west_si, pesi, 
    output reg north_ri,south_ri,east_ri,west_ri,peri,
    input [63:0] north_di, south_di, east_di, west_di,pedi,


    // request signsls - from north 
    output reg north_r_east,
    output reg north_r_south,
    output reg north_r_west,
    output reg north_r_pe,

    // request signsls - from south 
    output reg south_r_east,
    output reg south_r_north,
    output reg south_r_west,
    output reg south_r_pe,


    // request signsls - from east
    output reg east_r_south,
    output reg east_r_north,
    output reg east_r_west,
    output reg east_r_pe,

    // request signsls - from west
    output reg west_r_south,
    output reg west_r_north,
    output reg west_r_east,
    output reg west_r_pe,

    // request signsls - from pe
    output reg pe_r_south,
    output reg pe_r_north,
    output reg pe_r_east,
    output reg pe_r_west,


////////////////////GRANT signals/////////////////////////////////
   // grant signals - from north 
    input north_g_east,
    input north_g_south,
    input north_g_west,
    input north_g_pe,

    // grant signals - from south 
    input south_g_east,
    input south_g_north,
    input south_g_west,
    input south_g_pe,


    // grant signals - from east
    input east_g_south,
    input east_g_north,
    input east_g_west,
    input east_g_pe,

    // grant signals - from west
    input west_g_south,
    input west_g_north,
    input west_g_east,
    input west_g_pe,

    // grant signals - from pe
    input pe_g_south,
    input pe_g_north,
    input pe_g_east,
    input pe_g_west,


// DATA out from each input port
    output reg [63:0]north_buff_out,
    output reg [63:0]south_buff_out,
    output reg [63:0]east_buff_out,
    output reg [63:0]west_buff_out,
    output reg [63:0]pe_buff_out

);

reg in_write_en,in_read_en;
wire in_stat_north, in_stat_south, in_stat_west, in_stat_east, in_stat_pe;
wire [0:63]in_data;

reg xdir_wo,xdir_we,ydir_wo,ydir_we; //(diff variables for even && odd)
reg xdir_no,xdir_ne,ydir_no,ydir_ne; //(diff variables for even && odd)
reg xdir_eo,xdir_ee,ydir_eo,ydir_ee; //(diff variables for even && odd)
reg xdir_so,xdir_se,ydir_so,ydir_se; //(diff variables for even && odd)
reg xdir_peo,xdir_pee,ydir_peo,ydir_pee; //(diff variables for even && odd)


reg [3:0]hopx_wo,hopy_wo,hopx_n_wo,hopy_n_wo, hopx_we,hopy_we,hopx_n_we,hopy_n_we; //(diff variables for even && odd)
reg [3:0]hopx_no,hopy_no,hopx_n_no,hopy_n_no, hopx_ne,hopy_ne,hopx_n_ne,hopy_n_ne; //(diff variables for even && odd)
reg [3:0]hopx_eo,hopy_eo,hopx_n_eo,hopy_n_eo, hopx_ee,hopy_ee,hopx_n_ee,hopy_n_ee; //(diff variables for even && odd)
reg [3:0]hopx_so,hopy_so,hopx_n_so,hopy_n_so, hopx_se,hopy_se,hopx_n_se,hopy_n_se; //(diff variables for even && odd)
reg [3:0]hopx_peo,hopy_peo,hopx_n_peo,hopy_n_peo, hopx_pee,hopy_pee,hopx_n_pee,hopy_n_pee; //(diff variables for even && odd)

reg write_en_east_even;
reg write_en_east_odd;
reg write_en_west_even;
reg write_en_west_odd;
reg write_en_north_even;
reg write_en_north_odd;
reg write_en_south_even;
reg write_en_south_odd;
reg write_en_pe_even;
reg write_en_pe_odd;

wire south_full_e;
wire south_full_o;
wire north_full_e;
wire north_full_o;
wire east_full_e;
wire east_full_o;
wire west_full_e;
wire west_full_o;
wire pe_full_e;
wire pe_full_o;



reg read_en_east_even;
reg read_en_east_odd;
reg read_en_west_even;
reg read_en_west_odd;
reg read_en_north_even;
reg read_en_north_odd;
reg read_en_south_even;
reg read_en_south_odd;
reg read_en_pe_even;
reg read_en_pe_odd;

wire [63:0] west_data_out_e;
wire [63:0] west_data_out_o;
wire [63:0] east_data_out_e;
wire [63:0] east_data_out_o;
wire [63:0] north_data_out_e;
wire [63:0] north_data_out_o;
wire [63:0] south_data_out_e;
wire [63:0] south_data_out_o;
wire [63:0] pe_data_out_e;
wire [63:0] pe_data_out_o;
// west port start //////////////////////////////////////////////////////////////////////////////////

    // Instantiate buffers for West direction
    buffer_64 west_buffer_even (
        .clk(clk), .reset(reset), 
        .write_en(write_en_west_even), //west
        .read_en(read_en_west_even),  // west
        .data_in(west_di), 
        .data_out(west_data_out_e), 
        .full(west_full_e)
    );

    buffer_64 west_buffer_odd (
        .clk(clk), .reset(reset), 
        .write_en(write_en_west_odd), 
        .read_en(read_en_west_odd), 
        .data_in(west_di), 
        .data_out(west_data_out_o), 
        .full(west_full_o)
    );

    always@(*) //(for putting dir values)
    begin
        if (polarity==0) //Even
            begin
            west_ri<=!west_full_e;
                if (west_ri ==1 && west_si==1)  //west_so? (changed to si)
                    write_en_west_even<=1; //why east?
                else
                    write_en_west_even<=0; //Time multiplexing
            write_en_west_odd<=0; // if write_en_west_odd == 1;
            xdir_we<=west_data_out_o[62];
            ydir_we<=west_data_out_o[61];
            hopx_we<=west_data_out_o[55:52];
            hopy_we<=west_data_out_o[51:48];
            end
        else    //Odd
        begin
            west_ri<=!west_full_o;
            if (west_ri ==1 && west_si==1)
                write_en_west_odd<=1;
            else
                write_en_west_odd<=0;
            write_en_west_even<=0;
            xdir_we<=west_data_out_e[62];
            ydir_we<=west_data_out_e[61];
            hopx_we<=west_data_out_e[55:52];
            hopy_we<=west_data_out_e[51:48];
        end
    end

    always @(*)   // (for transferring to respective node)
    begin
                    west_r_south=0;
                west_r_north=0;
                west_r_east=0;
                west_r_pe=0;
        if ((polarity==0 && west_full_o==1)||(polarity==1 && west_full_e==1))
        begin

            if (hopx_we==0 && hopy_we==0)
                begin
                west_r_south=0;
                west_r_north=0;
                west_r_east=0;
                west_r_pe=1;
                hopx_n_we=hopx_we;
                hopy_n_we=hopy_we;
                end
            else if (hopx_we!=0)
            begin
                if (xdir_we==1)
                begin
                    west_r_south=0;
                    west_r_north=0;
                    west_r_east=1;
                    west_r_pe=0;   
                    hopx_n_we=hopx_we-1;
                    hopy_n_we=hopy_we;   
                end
                /*
                else
                begin
                    west_r_south=0;
                    west_r_north=0;
                    west_r_east=0;
                    west_r_pe=1;
                    hopx_n=hopx-1;
                    hopy_n=hopy; 
                end */ //illegal case for west port
            end
            else if (hopy_we!=0)
                begin
                    if (ydir_we==1)
                    begin
                        west_r_south=0;
                        west_r_north=1;
                        west_r_east=0;
                        west_r_pe=0;    
                    hopx_n_we=hopx_we;
                    hopy_n_we=hopy_we-1;    
                    end
                    else
                    begin
                        west_r_south=1;
                        west_r_north=0;
                        west_r_east=0;
                        west_r_pe=0;
                    hopx_n_we=hopx_we;
                    hopy_n_we=hopy_we-1;  
                    end
                end
            //end
            else
            begin
                west_r_south=0;
                west_r_north=0;
                west_r_east=0;
                west_r_pe=0;
            end// end for else
        end
    end// for always

always@(*) // internal trasfer from input to output
begin
if (polarity==0)
    begin
        read_en_west_even<=0; // write_en?
        read_en_west_odd<=((west_r_north & north_g_west) | (west_r_east & east_g_west) | (west_r_south & south_g_west) |(west_r_pe & pe_g_west)) & west_full_o;
        west_buff_out<={west_data_out_o[63:56],hopx_n_we,hopy_n_we,west_data_out_o[47:0]};
    end
else
    begin
        read_en_west_even<=((west_r_north & north_g_west) | (west_r_east & east_g_west) | (west_r_south & south_g_west) |(west_r_pe & pe_g_west)) & west_full_e;
        read_en_west_odd<=0;
        west_buff_out<= {west_data_out_e[63:56],hopx_n_we,hopy_n_we,west_data_out_e[47:0]};
    end


end
//west port end //////////////////////////////////////////////////////////////////////////////////




//east port start //////////////////////////////////////////////////////////////////////////////////
// Instantiate buffers for East direction

    buffer_64 east_buffer_even (
        .clk(clk), .reset(reset), 
        .write_en(write_en_east_even), 
        .read_en(read_en_east_even), 
        .data_in(east_di), 
        .data_out(east_data_out_e), 
        .full(east_full_e)
    );

    buffer_64 east_buffer_odd (
        .clk(clk), .reset(reset), 
        .write_en(write_en_east_odd), 
        .read_en(read_en_east_odd), 
        .data_in(east_di), 
        .data_out(east_data_out_o), 
        .full(east_full_o)
    );

    always@(*) //(for putting dir values)
    begin
        if (polarity==0) //Even
            begin
            east_ri<=!east_full_e;
                if (east_ri ==1 && east_si==1)
                    write_en_east_even<=1; 
                else
                    write_en_east_even<=0; //Time multiplexing
            write_en_east_odd<=0; 
            xdir_ee<=east_data_out_o[62];
            ydir_ee<=east_data_out_o[61];
            hopx_ee<=east_data_out_o[55:52];
            hopy_ee<=east_data_out_o[51:48];
            end
        else    //Odd
        begin
            east_ri<=!east_full_o;
            if (east_ri ==1 && east_si==1)
                write_en_east_odd<=1;
            else
                write_en_east_odd<=0;
            write_en_east_even<=0;
            xdir_ee<=east_data_out_e[62];
            ydir_ee<=east_data_out_e[61];
            hopx_ee<=east_data_out_e[55:52];
            hopy_ee<=east_data_out_e[51:48];
        end
    end

    always @(*)   // (for transferring to respective node)
    begin
                    east_r_south=0;
                east_r_north=0;
                east_r_west=0;
                east_r_pe=0;
        if ((polarity==0 && east_full_o==1) || (polarity==1 && east_full_e==1))
        begin

            if (hopx_ee==0 && hopy_ee==0)
                begin
                east_r_south=0;
                east_r_north=0;
                east_r_west=0;
                east_r_pe=1;
                hopx_n_ee=hopx_ee;
                hopy_n_ee=hopy_ee;
                end
            else if (hopx_ee!=0)
            begin
            /*
                if (xdir_ee==1)
                begin
                    east_r_south=0;
                    east_r_north=0;
                    east_r_west=1;
                    east_r_pe=0;   
                    hopx_n_ee=hopx_ee-1;
                    hopy_n_ee=hopy_ee;   
                end*/  //illegal case for east port
                
                if (xdir_ee==0)
                begin
                    east_r_south=0;
                    east_r_north=0;
                    east_r_west=1;
                    east_r_pe=0;
                    hopx_n_ee=hopx_ee-1;
                    hopy_n_ee=hopy_ee; 
                end 
            end
            else if (hopy_ee!=0)
                begin
                    if (ydir_ee==1)
                    begin
                        east_r_south=0;
                        east_r_north=1;
                        east_r_west=0;
                        east_r_pe=0;    
                    hopx_n_ee=hopx_ee;
                    hopy_n_ee=hopy_ee-1;    
                    end
                    else
                    begin
                        east_r_south=1;
                        east_r_north=0;
                        east_r_west=0;
                        east_r_pe=0;
                    hopx_n_ee=hopx_ee;
                    hopy_n_ee=hopy_ee-1;  
                    end
                end
            end
            else
            begin
                east_r_south=0;
                east_r_north=0;
                east_r_west=0;
                east_r_pe=0;
        end// end for else
    
    end// for always

always@(*) // internal trasfer from input to output
begin
if (polarity==0)
    begin
        read_en_east_even<=0; // write_en?
        read_en_east_odd<=((east_r_north & north_g_east) | (east_r_west & west_g_east) | (east_r_south & south_g_east) |(east_r_pe & pe_g_east)) & east_full_o;
        east_buff_out<={east_data_out_o[63:56],hopx_n_ee,hopy_n_ee,east_data_out_o[47:0]};
    end
else
    begin
        read_en_east_even<=((east_r_north & north_g_east) | (east_r_west & west_g_east) | (east_r_south & south_g_east) |(east_r_pe & pe_g_east)) & east_full_e;
        read_en_east_odd<=0;
        east_buff_out<= {east_data_out_e[63:56],hopx_n_ee,hopy_n_ee,east_data_out_e[47:0]};
    end
end

//east port end //////////////////////////////////////////////////////////////////////////////////



// north port start //////////////////////////////////////////////////////////////////////////////////

// Instantiate buffers for North direction
buffer_64 north_buffer_even (
    .clk(clk), .reset(reset), 
    .write_en(write_en_north_even), 
    .read_en(read_en_north_even), 
    .data_in(north_di), 
    .data_out(north_data_out_e), 
    .full(north_full_e)
);

buffer_64 north_buffer_odd (
    .clk(clk), .reset(reset), 
    .write_en(write_en_north_odd), 
    .read_en(read_en_north_odd), 
    .data_in(north_di), 
    .data_out(north_data_out_o), 
    .full(north_full_o)
);

always @(*) // Logic for putting directional values in north port
begin
    if (polarity == 0) // Even cycle
    begin
        north_ri <= !north_full_e;
        if (north_ri == 1 && north_si == 1)
            write_en_north_even <= 1;
        else
            write_en_north_even <= 0; // Time multiplexing
        write_en_north_odd <= 0;
        
        xdir_ne <= north_data_out_o[62];
        ydir_ne <= north_data_out_o[61];
        hopx_ne <= north_data_out_o[55:52];
        hopy_ne <= north_data_out_o[51:48];
    end
    else // Odd cycle
    begin
        north_ri <= !north_full_o;
        if (north_ri == 1 && north_si == 1)
            write_en_north_odd <= 1;
        else
            write_en_north_odd <= 0;
        write_en_north_even <= 0;

        xdir_ne <= north_data_out_e[62];
        ydir_ne <= north_data_out_e[61];
        hopx_ne <= north_data_out_e[55:52];
        hopy_ne <= north_data_out_e[51:48];
    end
end

// Transfer logic for north port
always @(*)
begin
                    north_r_south = 0;
            north_r_east = 0;
            north_r_west = 0;
            north_r_pe = 0;
    if ((polarity == 0 && north_full_o == 1) || (polarity == 1 && north_full_e == 1))
    begin

        if (hopx_ne == 0 && hopy_ne == 0)
        begin
            north_r_south = 0;
            north_r_east = 0;
            north_r_west = 0;
            north_r_pe = 1;
            hopx_n_ne = hopx_ne;
            hopy_n_ne = hopy_ne;
        end
        else if (hopx_ne != 0)
        begin
            if (xdir_ne == 1)
            begin
                north_r_south = 0;
                north_r_east = 1;
                north_r_west = 0;
                north_r_pe = 0;
                hopx_n_ne = hopx_ne - 1;
                hopy_n_ne = hopy_ne;
            end
            else
            begin
                north_r_south = 0;
                north_r_east = 0;
                north_r_west = 1;
                north_r_pe = 0;
                hopx_n_ne = hopx_ne - 1;
                hopy_n_ne = hopy_ne;
            end
        end
        else if (hopy_ne != 0)
        begin
        /*
            if (ydir_ne == 1)
            begin
                north_r_south = 1;
                north_r_east = 0;
                north_r_west = 0;
                north_r_pe = 0;
                hopx_n_ne = hopx_ne;
                hopy_n_ne = hopy_ne - 1;
            end
            */ //illegal case
            if (ydir_ne == 0)
            begin
                north_r_south = 1;
                north_r_east = 0;
                north_r_west = 0;
                north_r_pe = 0;
                hopx_n_ne = hopx_ne;
                hopy_n_ne = hopy_ne-1;
            end
        end
    end
end

// Internal transfer from input to output for north port
always @(*)
begin
    if (polarity == 0)
    begin
        read_en_north_even <= 0;
        read_en_north_odd <= ((north_r_south & south_g_north) | (north_r_east & east_g_north) | (north_r_west & west_g_north) | (north_r_pe & pe_g_north)) & north_full_o;
        north_buff_out <= {north_data_out_o[63:56], hopx_n_ne, hopy_n_ne, north_data_out_o[47:0]};
    end
    else
    begin
        read_en_north_even <= ((north_r_south & south_g_north) | (north_r_east & east_g_north) | (north_r_west & west_g_north) | (north_r_pe & pe_g_north)) & north_full_e;
        read_en_north_odd <= 0;
        north_buff_out <= {north_data_out_e[63:56], hopx_n_ne, hopy_n_ne, north_data_out_e[47:0]};
    end
end

// north port end //////////////////////////////////////////////////////////////////////////////////


// south port start //////////////////////////////////////////////////////////////////////////////////

// Instantiate buffers for South direction
buffer_64 south_buffer_even (
    .clk(clk), .reset(reset), 
    .write_en(write_en_south_even), 
    .read_en(read_en_south_even), 
    .data_in(south_di), 
    .data_out(south_data_out_e), 
    .full(south_full_e)
);

buffer_64 south_buffer_odd (
    .clk(clk), .reset(reset), 
    .write_en(write_en_south_odd), 
    .read_en(read_en_south_odd), 
    .data_in(south_di), 
    .data_out(south_data_out_o), 
    .full(south_full_o)
);

always @(*) // Logic for putting directional values in south port
begin
    if (polarity == 0) // Even cycle
    begin
        south_ri <= !south_full_e;
        if (south_ri == 1 && south_si == 1)
            write_en_south_even <= 1;
        else
            write_en_south_even <= 0; // Time multiplexing
        write_en_south_odd <= 0;
        
        xdir_se <= south_data_out_o[62];
        ydir_se <= south_data_out_o[61];
        hopx_se <= south_data_out_o[55:52];
        hopy_se <= south_data_out_o[51:48];
    end
    else // Odd cycle
    begin
        south_ri <= !south_full_o;
        if (south_ri == 1 && south_si == 1)
            write_en_south_odd <= 1;
        else
            write_en_south_odd <= 0;
        write_en_south_even <= 0;

        xdir_se <= south_data_out_e[62];
        ydir_se <= south_data_out_e[61];
        hopx_se <= south_data_out_e[55:52];
        hopy_se <= south_data_out_e[51:48];
    end
end

// Transfer logic for south port
always @(*)
begin
            south_r_north = 0;
            south_r_east = 0;
            south_r_west = 0;
            south_r_pe = 0;
    if ((polarity == 0 && south_full_o == 1) || (polarity == 1 && south_full_e == 1))
    begin
        if (hopx_se == 0 && hopy_se == 0)
        begin
            south_r_north = 0;
            south_r_east = 0;
            south_r_west = 0;
            south_r_pe = 1;
            hopx_n_se = hopx_se;
            hopy_n_se = hopy_se;
        end
        else if (hopx_se != 0)
        begin
            if (xdir_se == 1)
            begin
                south_r_north = 0;
                south_r_east = 1;
                south_r_west = 0;
                south_r_pe = 0;
                hopx_n_se = hopx_se - 1;
                hopy_n_se = hopy_se;
            end
            else
            begin
                south_r_north = 0;
                south_r_east = 0;
                south_r_west = 1;
                south_r_pe = 0;
                hopx_n_se = hopx_se - 1;
                hopy_n_se = hopy_se;
            end
        end
        else if (hopy_se != 0)
        begin
            if (ydir_se == 1)
            begin
                south_r_north = 1;
                south_r_east = 0;
                south_r_west = 0;
                south_r_pe = 0;
                hopx_n_se = hopx_se;
                hopy_n_se = hopy_se - 1;
            end
            /* illegal case
            else
            begin
                south_r_north = 0;
                south_r_east = 0;
                south_r_west = 0;
                south_r_pe = 0;
                hopx_n_se = hopx_se;
                hopy_n_se = hopy_se;
            end
            */
        end
    end
end

// Internal transfer from input to output for south port
always @(*)
begin
    if (polarity == 0)
    begin
        read_en_south_even <= 0;
        read_en_south_odd <= ((south_r_north & north_g_south) | (south_r_east & east_g_south) | (south_r_west & west_g_south) | (south_r_pe & pe_g_south)) & south_full_o;
        south_buff_out <= {south_data_out_o[63:56], hopx_n_se, hopy_n_se, south_data_out_o[47:0]};
    end
    else
    begin
        read_en_south_even <= ((south_r_north & north_g_south) | (south_r_east & east_g_south) | (south_r_west & west_g_south) | (south_r_pe & pe_g_south)) & south_full_e;
        read_en_south_odd <= 0;
        south_buff_out <= {south_data_out_e[63:56], hopx_n_se, hopy_n_se, south_data_out_e[47:0]};
    end
end

// south port end //////////////////////////////////////////////////////////////////////////////////



// PE port start //////////////////////////////////////////////////////////////////////////////////

// Instantiate buffers for South direction
buffer_64 pe_buffer_even (
    .clk(clk), .reset(reset), 
    .write_en(write_en_pe_even), 
    .read_en(read_en_pe_even), 
    .data_in(pedi), 
    .data_out(pe_data_out_e), 
    .full(pe_full_e)
);

buffer_64 pe_buffer_odd (
    .clk(clk), .reset(reset), 
    .write_en(write_en_pe_odd), 
    .read_en(read_en_pe_odd), 
    .data_in(pedi), 
    .data_out(pe_data_out_o), 
    .full(pe_full_o)
);

always @(*) // Logic for putting directional values in south port
begin
    if (polarity == 0) // Even cycle
    begin
        peri <= !pe_full_e;
        if (peri == 1 && pesi == 1)
            write_en_pe_even <= 1;
        else
            write_en_pe_even <= 0; // Time multiplexing
        write_en_pe_odd <= 0;
        
        xdir_pee <= pe_data_out_o[62];
        ydir_pee <= pe_data_out_o[61];
        hopx_pee <= pe_data_out_o[55:52];
        hopy_pee <= pe_data_out_o[51:48];
    end
    else // Odd cycle
    begin
        peri <= !pe_full_o;
        if (peri == 1 && pesi == 1)
            write_en_pe_odd <= 1;
        else
            write_en_pe_odd <= 0;
        write_en_pe_even <= 0;

        xdir_pee <= pe_data_out_e[62];
        ydir_pee <= pe_data_out_e[61];
        hopx_pee <= pe_data_out_e[55:52];
        hopy_pee <= pe_data_out_e[51:48];
    end
end

// Transfer logic for south port
always @(*)
begin
                pe_r_north = 0;
                pe_r_east = 0;
                pe_r_west = 0;
                pe_r_south = 0;
    if ((polarity == 0 && pe_full_o == 1) || (polarity == 1 && pe_full_e == 1))
    begin

	/*illegal case
        if (hopx_pee == 0 && hopy_pee == 0)
        begin
            pe_r_north = 1;
            south_r_east = 0;
            south_r_west = 0;
            south_r_pe = 0;
            hopx_n_se = hopx_se;
            hopy_n_se = hopy_se;
        end
        else */
	if (hopx_pee != 0)
        begin
            if (xdir_pee == 1)
            begin
                pe_r_north = 0;
                pe_r_east = 1;
                pe_r_west = 0;
                pe_r_south = 0;
                hopx_n_pee = hopx_pee - 1;
                hopy_n_pee = hopy_pee;
            end
		else
            begin
                pe_r_north = 0;
                pe_r_east = 0;
                pe_r_west = 1;
                pe_r_south = 0;
                hopx_n_pee = hopx_pee - 1;
                hopy_n_pee = hopy_pee;
            end
        end
        else if (hopy_pee != 0)
        begin
            if (ydir_pee == 1)
            begin
                pe_r_north = 1;
                pe_r_east = 0;
                pe_r_west = 0;
                pe_r_south = 0;
                hopx_n_pee = hopx_pee;
                hopy_n_pee = hopy_pee - 1;
            end
            else
            begin
                pe_r_north = 0;
                pe_r_east = 0;
                pe_r_west = 0;
                pe_r_south = 1;
                hopx_n_pee = hopx_pee;
                hopy_n_pee = hopy_pee-1;
            end
        end
    end
end

// Internal transfer from input to output for south port
always @(*)
begin
    if (polarity == 0)
    begin
        read_en_pe_even <= 0;
        read_en_pe_odd <= ((pe_r_north & north_g_pe) | (pe_r_east & east_g_pe) | (pe_r_west & west_g_pe) | (pe_r_south & south_g_pe)) & pe_full_o;
        pe_buff_out <= {pe_data_out_o[63:56], hopx_n_pee, hopy_n_pee, pe_data_out_o[47:0]};
    end
    else
    begin
        read_en_pe_even <= ((pe_r_north & north_g_pe) | (pe_r_east & east_g_pe) | (pe_r_west & west_g_pe) | (pe_r_south & south_g_pe)) & pe_full_e;
        read_en_pe_odd <= 0;
        pe_buff_out <= {pe_data_out_e[63:56], hopx_n_pee, hopy_n_pee, pe_data_out_e[47:0]};
    end
end

// pe port end //////////////////////////////////////////////////////////////////////////////////


endmodule  