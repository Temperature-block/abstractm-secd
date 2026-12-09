`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.11.2026 14:00:42
// Design Name: 
// Module Name: regs
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module regs #(
    parameter NUMREGS  = 8,
    parameter PORTS    = 2,
    parameter DATWIDTH = 36
) (
    input  logic w_en  [PORTS-1:0],
    input  logic [$clog2(NUMREGS)-1:0] addr  [PORTS-1:0],
    input  logic r_en  [PORTS-1:0],
    input  logic push,pop,
    input  logic [DATWIDTH-1:0] w_dat [PORTS-1:0],
    output logic [DATWIDTH-1:0] r_dat [PORTS-1:0],
    output logic reg_busy,
    input  logic clk,
    input  logic reset,
    input  logic mem_busy,
    output logic [2:0] num_words,
    output logic r_en_mem, w_en_mem,
    output logic [31:0] addr_mem,
    input  logic [35:0] r_data_mem [7:0],
    output logic [35:0] w_data_mem [7:0],
    output logic [DATWIDTH-1:0] p_out [7:0]  
  );

 typedef enum logic [2:0] {
    BGN,
    ACT,
    SPILL,
    HANDLEUF,
    PUSHQ
 } state_t;


    logic dir,en;
    logic [2:0] localcnt,waitcyc,fetchq;
    state_t state,wait_next; 
    logic [DATWIDTH-1:0] pdat; 


      shift_register# (
      .WIDTH(DATWIDTH),
      .DEPTH(8)
      ) shftw(
      .clk(clk),
      .reset(reset),
      .en(en),
      .s_in(pdat),
      .dir (dir),
      .p_out(p_out) //yes contantly out it no worries
      );

    logic [DATWIDTH-1:0] registers [NUMREGS-1:0];

    always_ff @(posedge clk or negedge reset) begin
        if (!reset) begin
            for (int i = 0; i < NUMREGS; i++) registers[i] <= '0;
            for (int p = 0; p < PORTS; p++)   r_dat[p]     <= '0;

        end else begin

            case(state)

            BGN: begin 
                reg_busy <= '0;
                en <= '0;
                w_en_mem <= '0;
                r_en_mem <= '0;
                num_words <= '0;
                addr_mem <= '0;
                if (|w_en || |r_en || push || pop) begin
                    reg_busy   <= 1'b1;
                    state <= ACT;
                end
            end

            ACT: begin
                // regular register read write
                for (int p = 0; p < PORTS; p++) begin
                    if (w_en[p])
                        registers[addr[p]] <= w_dat[p];
                    else if (r_en[p])
                        r_dat[p] <= registers[addr[p]];
                end

                if(push) begin

                   if(localcnt < 3'd7) begin
                      localcnt <= localcnt + 1;
                      en <= 1'b1;
                      dir <= '0; //"push onto stack"
                      pdat <= w_dat[0]; //multi porpoise ;)
                      state <= BGN;
                   end

                   else begin
                    //we need to spill last slot to do a push
                    // to do that initiate mem write with
                    // last port of shftw
                    // wait 1 cycle
                    // wait till mem_busy goes away
                    // localcnt will remain 7
                    // global cnt+1
                    // registers[0] = registers[0] + 1 (yes grow up wards no reason)
                    registers[0] <= registers[0] + 1;
                    state <= SPILL;
                    localcnt <= localcnt - 1; //dosent matter we will spill then push
                   end

                end

               else if(pop) begin
                    if(localcnt != '0) begin
                      localcnt <= localcnt - 1;
                      en <= 1'b1;
                      dir <= 1'b1; //"pop from stack"
                      state <= BGN;
                   end
                   else begin
                    //underflow condition 2 things
                    //1) if global count is 0 ignore and go bgn
                    if (registers[1] == 0) state <= BGN;
                    else begin
                    //either fetch 7 things or whatever is minimum
                    fetchq <= registers[1] < 3'd7 ? registers[1] : 3'd7 ;
                    state <= HANDLEUF;
                    end
                   end

               end
                   
            end
            SPILL: begin
                if(!mem_busy) begin 
                    w_en_mem <= 1'b1;
                    num_words <= 3'd1;
                    addr_mem <= registers[0];
                    waitcyc <= 3'd1;
                    state <= WAITCYC;
                    wait_next <= ACT;
                    w_data_mem[0] <= p_out[7];
                end
            end

            HANDLEUF: begin
                if(|fetchq) begin 
                    num_words <= fetchq;
                    state <= WAITCYC;
                    waitcyc <= 3'd1;
                    r_en_mem <= 1'd1;
                    addr_mem <= registers[0] - fetchq;
                    wait_next <= PUSHQ;
                end
            end

            PUSHQ : begin 

                if(|fetchq) begin
                    fetchq <= fetchq -1;
                      localcnt <= localcnt + 1;
                      en <= 1'b1;
                      dir <= '0; //"push onto stack"
                      pdat <= r_data_mem[fetchq]; //need to check ordering

                end
                else begin
                    fetchq <= '0;
                    registers[0]  <= registers[0] - fetchq;
                    state <= BGN;
                end

            end
            WAITCYC: begin
            if(|waitcyc) waitcyc <= waitcyc - 1;

            else if (!mem_busy) begin
                state <= wait_next; 
                w_en_mem <= '0;
                r_en_mem <= '0;
                num_words <= '0;
                addr_mem <= '0;
                end
            end
            endcase

        end
    end
endmodule
