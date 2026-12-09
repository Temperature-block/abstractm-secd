`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.11.2026 16:02:43
// Design Name: 
// Module Name: control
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


module control (
      //code regs
      output logic c_r_en[1:0],
      output logic c_w_en[1:0],
      output logic [31:0] c_addr,
      input  logic [31:0] c_r_dat[1:0],
      output logic [31:0] c_w_dat[1:0],
            
      //environment regs
      output logic e_r_en[1:0],
      output logic e_w_en[1:0],
      output logic [31:0] e_addr,
      input  logic [31:0] e_r_dat[1:0],
      output logic [31:0] e_w_dat[1:0],
      
      //dump regs
      output logic d_r_en[4:0],
      output logic d_r_en[4:0],
      output logic [31:0] d_addr,
      input  logic [31:0] d_r_dat[4:0],
      output logic [31:0] d_w_dat[4:0],

      //stack regs
      output logic s_r_en[4:0],
      output logic s_r_en[4:0],
      output logic [31:0] s_addr,
      input  logic [31:0] s_r_dat[4:0],
      output logic [31:0] s_w_dat[4:0],

      input clk,
      input reset
);
     typedef enum logic [2:0]{} state_t;
     state_t state,next_state;
     
     /* 
     */


     always_ff @(posedge clk or negedge reset) begin

           if (!reset) begin
           end

           else begin

           state <= next_state;
           case (state) 
                
           endcase

           end
     end
     
     always_comb begin
     next_state = state;

     case (state)
     endcase

     end
     
endmodule
