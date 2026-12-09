module shift_register #(
    parameter int WIDTH = 32,
    parameter int DEPTH = 8
) (
    input  logic             clk,
    input  logic             reset,     
    input  logic             en,
    input  logic [WIDTH-1:0] s_in,
    input  logic             dir,       // 0 = push, 1 = pop
    output logic [WIDTH-1:0] p_out [DEPTH-1:0]
);
    logic [WIDTH-1:0] shift_reg [DEPTH-1:0];

    always_ff @(posedge clk) begin
        if (!reset) begin
            for (int i = 0; i < DEPTH; i++) shift_reg[i] <= '0;
        end else if (en) begin
            if (!dir) begin                       
                shift_reg[0] <= s_in;
                for (int i = 1; i < DEPTH; i++) shift_reg[i] <= shift_reg[i-1];
            end else begin                        
                for (int i = 0; i < DEPTH-1; i++) shift_reg[i] <= shift_reg[i+1];
                shift_reg[DEPTH-1] <= '0;
            end
        end
    end

    assign p_out = shift_reg;
endmodule