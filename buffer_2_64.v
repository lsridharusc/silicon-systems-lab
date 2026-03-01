module buffer_2_64(
input clk,
input reset,
input write_en,
input read_en,
input [0:63] data_in,
output reg [0:63] data_out,
output reg full,empty //Indicates if buffer is full or empty
);


reg [0:63] buffer_reg;
//reg full;

//writing operation, buffer_reg is on LHS
always@(posedge clk)
begin
    if (reset)
        begin
        buffer_reg<=64'd0;
        full<=1'b0;
		empty<=1'b1;
		
        end
    else if (write_en && !full)
            begin
            buffer_reg<=data_in;
            full<=1'b1;
			empty<=1'b0;    //clear empty signal as there is data
            end
        else if (read_en && full)
        begin
                full<=1'b0;
				empty<=1'b1;
                end
end

always @(*)
begin
data_out=buffer_reg;
end

endmodule