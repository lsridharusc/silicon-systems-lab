module rotating_arbiter (
    input clk,
    input reset,
    input polarity, // Differentiates between even and odd virtual channels
    input req0, req1, req2, req3, // Input requests
    input full_o,full_e,
    output reg grant0, grant1, grant2, grant3 // Output grant signals
);

    // Parameters for virtual channels
    parameter VIRTUAL_CHANNEL_EVEN = 1'b0;
    parameter VIRTUAL_CHANNEL_ODD  = 1'b1;

    // Parameters for states
    parameter STATE_0 = 2'b00;
    parameter STATE_1 = 2'b01;
    parameter STATE_2 = 2'b10;
    parameter STATE_3 = 2'b11;

    // Registers to track last granted for even and odd virtual channels
    reg [1:0] last_granted_even;     
    reg [1:0] last_granted_odd;     
    reg a2,a3,a4,a5,a6;
    // Reset grant signals at the beginning of each clock cycle
    //always @(req0, req1, req2, req3,reset) begin
    always @(req0, req1, req2, req3,reset,polarity,full_e,full_o) begin
        if (reset) begin
            // Reset grant signals and last granted states
            grant0 <= 1'b0;
            grant1 <= 1'b0;
            grant2 <= 1'b0;
            grant3 <= 1'b0;
            last_granted_even <= STATE_0;  // Start with requester 0 for virtual channel 0 (even)
            last_granted_odd <= STATE_0;   // Start with requester 0 for virtual channel 1 (odd)
        end else begin
            // Clear grant signals
            grant0 <= 1'b0;
            grant1 <= 1'b0;
            grant2 <= 1'b0;
            grant3 <= 1'b0;
            //a1 <= 1'b0;
            a2 <= 1'b0;
            a3 <= 1'b0;
            a4 <= 1'b0;
            a5<=1'b0;
            a6<=0;
            //if (!full)
            //begin
            // Checking polarity to handle requests for the respective virtual channel
            case (polarity)
                //a1<=1;
                VIRTUAL_CHANNEL_EVEN: begin
                    // Round-robin for even virtual channel
                    if (!full_o) begin
                    a2<=1;
                    case (last_granted_even)
                        STATE_0: begin
                            if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_even <= STATE_1;
                            end else if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_even <= STATE_2;
                            end else if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_even <= STATE_3;
                            end else if (req0) begin
                                grant0 <= 1'b1;
                                last_granted_even <= STATE_0;
                            end
                        end
                        STATE_1: begin
                            if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_even <= STATE_2;
                            end else if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_even <= STATE_3;
                            end else if (req0) begin
                                grant0 <= 1'b1;
                                last_granted_even <= STATE_0;
                            end else if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_even <= STATE_1;
                            end
                        end
                        STATE_2: begin
                            if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_even <= STATE_3;
                            end else if (req0) begin
                                grant0 <= 1'b1;
                                last_granted_even <= STATE_0;
                            end else if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_even <= STATE_1;
                            end else if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_even <= STATE_2;
                            end
                        end
                        STATE_3: begin
                        a3<=1;
                            if (req0) begin
                            
                                grant0 <= 1'b1;
                                last_granted_even <= STATE_0;
                            end else if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_even <= STATE_1;
                            end else if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_even <= STATE_2;
                            end else if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_even <= STATE_3;
                            end
                        end
                    endcase
                    end
                end

                VIRTUAL_CHANNEL_ODD: begin
                    // Round-robin for odd virtual channel
                    a4<=1;
                    if(!full_e) begin
                    a5<=1;
                    case (last_granted_odd)
                        STATE_0: begin
                            if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_odd <= STATE_1;
                            end else if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_odd <= STATE_2;
                            end else if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_odd <= STATE_3;
                            end else if (req0) begin
                                grant0 <= 1'b1;
                                last_granted_odd <= STATE_0;
                            end
                        end
                        STATE_1: begin
                            if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_odd <= STATE_2;
                            end else if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_odd <= STATE_3;
                            end else if (req0) begin
                                grant0 <= 1'b1;
                                last_granted_odd <= STATE_0;
                            end else if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_odd <= STATE_1;
                            end
                        end
                        STATE_2: begin
                            if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_odd <= STATE_3;
                            end else if (req0) begin
                                grant0 <= 1'b1;
                                last_granted_odd <= STATE_0;
                            end else if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_odd <= STATE_1;
                            end else if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_odd <= STATE_2;
                            end
                        end
                        STATE_3: begin
                        a6<=1;
                            if (req0) begin
                            
                                grant0 <= 1'b1;
                                last_granted_odd <= STATE_0;
                            end else if (req1) begin
                                grant1 <= 1'b1;
                                last_granted_odd <= STATE_1;
                            end else if (req2) begin
                                grant2 <= 1'b1;
                                last_granted_odd <= STATE_2;
                            end else if (req3) begin
                                grant3 <= 1'b1;
                                last_granted_odd <= STATE_3;
                            end
                        end
                    endcase
                    end
                end
            endcase
            //end
        end
    end
endmodule
