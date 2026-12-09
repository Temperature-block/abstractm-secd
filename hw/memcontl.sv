`timescale 1ns / 1ps

module memcontl #(
    parameter int MEM_WORDS  = 932067,
    parameter int DATA_WIDTH = 36,
    parameter int BURST_MAX  = 8
) (
    input  logic                    clk,
    input  logic                    reset,     
    output logic                    mem_busy,
    input  logic [2:0]              num_words,  // expected 1..BURST_MAX
    input  logic                    r_en,
    input  logic                    w_en,
    input  logic [31:0]             addr,
    output logic [DATA_WIDTH-1:0]   r_data [BURST_MAX-1:0],
    input  logic [DATA_WIDTH-1:0]   w_data [BURST_MAX-1:0]
);

    typedef enum logic [1:0] {
        BGN,
        ACT,
        ED
    } state_t;

    // Comically large backing memory for spill/refill testing
    logic [DATA_WIDTH-1:0] mem [0:MEM_WORDS-1];
    logic [2:0] count;
    state_t state;

    always_ff @(posedge clk or negedge reset) begin
        if (!reset) begin
            mem_busy <= 1'b0;
            count    <= 3'd0;
            state    <= BGN;
            for (int i = 0; i < BURST_MAX; i++) begin
                r_data[i] <= '0;
            end
        end else begin
            case (state)
                BGN: begin
                    mem_busy <= 1'b0;
                    count    <= 3'd0;
                    if (r_en || w_en) begin
                        if (num_words != 3'd0) begin
                            mem_busy <= 1'b1;
                            state    <= ACT;
                        end
                    end
                end

                ACT: begin
                    if (r_en) begin
                        r_data[count] <= mem[addr + count];
                    end else if (w_en) begin
                        mem[addr + count] <= w_data[count];
                    end
                    state <= ED;
                end

                ED: begin
                    if (count >= (num_words - 3'd1)) begin
                        state    <= BGN;
                        mem_busy <= 1'b0;
                        count    <= 3'd0;
                    end else begin
                        state <= ACT;
                        count <= count + 3'd1;
                    end
                end

                default: begin
                    state    <= BGN;
                    mem_busy <= 1'b0;
                    count    <= 3'd0;
                end
            endcase
        end
    end

endmodule