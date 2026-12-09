`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.11.2026 21:51:07
// Design Name: 
// Module Name: secdtlv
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


module secdtlv(
     input  logic clk,
     input  logic reset
    );

    // wires for control
      logic c_r_en[1:0];
      logic c_w_en[1:0];
      logic [31:0] c_addr;
      logic [31:0] c_r_dat[1:0];
      logic [31:0] c_w_dat[1:0];

      logic e_r_en[1:0];
      logic e_w_en[1:0];
      logic [31:0] e_addr;
      logic [31:0] e_r_dat[1:0];
      logic [31:0] e_w_dat[1:0];

      logic d_r_en[4:0];
      logic [31:0] d_addr;
      logic [31:0] d_r_dat[4:0];
      logic [31:0] d_w_dat[4:0];

      logic s_r_en[4:0];
      logic [31:0] s_addr;
      logic [31:0] s_r_dat[4:0];
      logic [31:0] s_w_dat[4:0];

      logic mem_busy;
      logic [2:0] num_words;
      logic r_en, w_en;
      logic [31:0] addr;
      logic [35:0] r_data [5:0];
      logic [35:0] w_data [5:0];

      logic s_push, s_pop;
      logic e_push, e_pop;
      logic c_push, c_pop;
      logic d_push, d_pop;

      regs #(
         .NUMREGS(2),
         .DATWIDTH(32)
      ) C (
         .clk(clk),
         .reset(reset),
         .addr(c_addr),
         .r_en(c_r_en),
         .w_dat(c_w_dat),
         .r_dat(c_r_dat),
         .push(c_push),
         .pop(c_pop),
         .mem_busy(mem_busy),
         .num_words(num_words),
         .r_en_mem(r_en_mem),
         .w_en_mem(w_en_mem),
         .addr_mem(addr_mem),
         .r_data_mem-(r_data_mem),
         .w_data_mem(w_data_mem)
      );

      regs #(
         .NUMREGS(2),
         .DATWIDTH(36)
      ) E (
         .clk(clk),
         .reset(reset),
         .addr(e_addr),
         .r_en(e_r_en),
         .w_dat(e_w_dat),
         .r_dat(e_r_dat),
         .push(e_push),
         .pop(e_pop),
         .mem_busy(mem_busy),
         .num_words(num_words),
         .r_en_mem(r_en_mem),
         .w_en_mem(w_en_mem),
         .addr_mem(addr_mem),
         .r_data_mem(r_data_mem),
         .w_data_mem(w_data_mem)
      );

      regs #(
         .NUMREGS(2),
         .DATWIDTH(36)
      ) D (
         .clk(clk),
         .reset(reset),
         .addr(d_addr),
         .r_en(d_r_en),
         .w_dat(d_w_dat),
         .r_dat(d_r_dat),
         .push(d_push),
         .pop(d_pop),
         .mem_busy(mem_busy),
         .num_words(num_words),
         .r_en_mem(r_en_mem),
         .w_en_mem(w_en_mem),
         .addr_mem(addr_mem),
         .r_data_mem(r_data_mem),
         .w_data_mem(w_data_mem)
      );

      regs #(
         .NUMREGS(2),
         .DATWIDTH(36)
      ) S (
         .clk(clk),
         .reset(reset),
         .addr(s_addr),
         .r_en(s_r_en),
         .w_dat(s_w_dat),
         .r_dat(s_r_dat),
         .push(s_push),
         .pop(s_pop),
         .mem_busy(mem_busy),
         .num_words(num_words),
         .r_en_mem(r_en_mem),
         .w_en_mem(w_en_mem),
         .addr_mem(addr_mem),
         .r_data_mem(r_data_mem),
         .w_data_mem(w_data_mem)
      );

   mycontrol control(
      .c_r_en(c_r_en),
      .c_w_en(c_w_en),
      .c_addr(c_addr),
      .c_r_dat(c_r_dat),
      .c_w_dat(c_w_dat),

      .e_r_en(e_r_en),
      .e_w_en(e_w_en),
      .e_addr(e_addr),
      .e_r_dat(e_r_dat),
      .e_w_dat(e_w_dat),

      .d_r_en(d_r_en),
      .d_addr(d_addr),
      .d_r_dat(d_r_dat),
      .d_w_dat(d_w_dat),

      .s_r_en(s_r_en),
      .s_addr(s_addr),
      .s_r_dat(s_r_dat),
      .s_w_dat(s_w_dat),

      .clk(clk),
      .reset(reset)
   );

memcontl my_mem (
    .mem_busy(mem_busy),
    .clk(clk),
    .num_words(num_words),
    .r_en(r_en),
    .w_en(w_en),
    .addr(addr),
    .r_data(r_data),
    .w_data(w_data),
    .reset(reset)
);

endmodule
