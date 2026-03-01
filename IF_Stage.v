module IF_stage (
    input clk,
    input reset,
    input Br_taken,
    input [0:31] Br_Add,
    input en,
    input [0:31] imem_instruct, // Instruction fetched externally from testbench memory
    output [0:31] instr_addr,   // Program counter for instruction address
    output [0:31] ID_instruct   // Instruction passed to the ID stage
);

// Program Counter (PC)
reg [0:31] pc;
assign instr_addr = pc; // Output the current PC value

// IF/ID Stage Register
reg [0:31] IF_ID_reg; // Used to pass instructions to the ID stage
assign ID_instruct = IF_ID_reg;

// Program Counter (PC) Update Logic
always @(posedge clk) begin
    if (reset) begin
        pc <= 0; // Reset PC to 0
    end else if (!en) begin
        pc <= pc; // Hold PC during stall
    end else if (Br_taken) begin
        pc <= Br_Add; // Branch to target address on branch taken
    end else begin
        pc <= pc + 4; // Increment PC by 4 otherwise
    end
end

// IF/ID Register Update Logic
always @(posedge clk) begin
    if (reset) begin
        IF_ID_reg <= 32'b0; // Clear IF/ID register on reset
    end else if (!en) begin
        IF_ID_reg <= IF_ID_reg; // Hold current instruction during stall
    end else if (Br_taken) begin
        IF_ID_reg <= {6'b111100, 26'b0}; // Insert NOP on branch taken
    end else begin
        IF_ID_reg <= imem_instruct; // Load instruction from memory
    end
end

endmodule
