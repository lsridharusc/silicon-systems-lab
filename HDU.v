module HDU(
    input clk,
    input reset,
    input [0:4] rs1_id,        
    input [0:4] rs2_id,      
    input [0:4] rd_ex,       
    input regWrite_ex,
    input mul,div,mod,sqrt,
    //input regWrite_mem,
    //input regWrite_wb,  // will need to change regwrite_ex in control unit      
    output reg stall         
);
parameter mul_cyc = 1,
		  div_cyc = 1,
		  mod_cyc = 1,
		  sqrt_cyc = 3,
          op_stall=1'b0;
reg [2:0]stall_counter;
always @(*) 
begin
                        if(reset)
                            begin
                            stall<=1'b0;
                            stall_counter<=3'b000;
                            end
                        else 
                            begin
                                if((regWrite_ex) && (rd_ex != 0) && ((rd_ex == rs1_id) || (rd_ex == rs2_id)))
                                    begin
                                    stall<=1'b1;
                                    //stall_counter<=stall_counter-1;
                                    end        
                                else begin
                                        stall<=1'b0;
                                        end
                            end

end
/* use below code , when time period is less and need to stall for complex operation
always @(posedge clk) 
begin
                        if(reset)
                            begin
                            stall<=1'b0;
                            stall_counter<=3'b000;
                            end
                        else 
                        begin
                                    if(mul && stall_counter==3'b000)
                                        begin
                                        stall<=op_stall;
                                        stall_counter<=mul_cyc;
                                        end
                                        else 
                                        begin
                                            if((div || mod)&& stall_counter==3'b000)
                                                begin
                                                stall<=op_stall;
                                                stall_counter<=mul_cyc;
                                                end        
                                
                                                    else 
                                                    begin
                                                        if(sqrt&& stall_counter==3'b000)
                                                            begin
                                                            stall<=op_stall;
                                                            stall_counter<=sqrt_cyc;
                                                            end        
                                
                                                        else 
                                                        begin
                                                                if(stall_counter>3'b000)
                                                                    begin
                                                                    stall<=op_stall;
                                                                    stall_counter<=stall_counter-1;
                                                                    end        
                                        
                                                                else 
                                                                begin
                                                                    if((regWrite_ex) && (rd_ex != 0) && ((rd_ex == rs1_id) || (rd_ex == rs2_id)))
                                                                        begin
                                                                        stall<=1'b1;
                                                                        //stall_counter<=stall_counter-1;
                                                                        end        
                                                    
                                                                    else begin
                                                                            stall<=1'b0;
                                                                            end
                                                                end
                                                        end
                                                    end
                                        end
                              


                        end
                        //stall = 1'b0;
end
*/
endmodule