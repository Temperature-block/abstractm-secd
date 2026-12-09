`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.11.2026 11:50:39
// Design Name: 
// Module Name: ruletrigger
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


module ruletrigger(

    );
    //c_len,d_len,s_len
    typedef enum {Lit = 1,Var,Lam,App,If,Apply } c_type; //control types

    typedef enum {Int=1,Closure,Var} s_type;

    localparam top = 0;

    always_ff @(posedge clk or negedge reset) begin
        if(s_len !=0 && c_len == 0 && d_len == 0) rule = '0; 
        else if(s_len !=0 && c_len == 0 && d_len == 0) rule = 1; 
        else if(c[top][3:0] == Lit) rule = 2;
        else if(c[top][3:0] == Var) rule = 3;
        else if(c[top][3:0] == Lam) rule = 4;
        else if(c[top][3:0] == App) rule = 5;
        else if(c[top][3:0] == If) rule = 6;
        else if(c[top][3:0] == Apply && s[top][3:0] == Closure && s_len == 2) rule = 7;
        else if(c[top][3:0] == Apply && s[top] == {,Var} && s_len == 2) rule = 8;
    end
endmodule
