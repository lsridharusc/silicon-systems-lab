module buffer_64(
input clk,
input reset,
input write_en,
input read_en,
input [0:63] data_in,
output reg [0:63] data_out,
output reg full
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
        end
    else if (write_en && !full)
            begin
            buffer_reg<=data_in;
            full<=1;
            end
        else if (read_en && full)
                full<=0;
end

always@(*)
begin
data_out=buffer_reg;
end
//reading operation, data_out is on LHS
/*
always@(posedge clk)
begin
    if (reset)
        data_out<=64'd0;
    else if (read_en && full)
        begin
            data_out<=buffer_reg;
            full<=0;
        end
end

// status update
always@(posedge clk)
begin
    if (reset)
        status<=1'b0;
    else
        status<=full;
end*/
endmodule