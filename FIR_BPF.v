`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/09/07 16:22:56
// Design Name: 
// Module Name: FIR_BPF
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


module FIR_BPF #
    (
        parameter IN = 12,
        parameter OUT = 12,
        parameter TAP_WIDTH = 16,
        parameter TAP = 31
    )
    (
        input wire clk, rst_n,
        input wire en_250,
        input wire signed [IN-1:0] data_in,
        output reg signed [OUT-1:0] data_out
    );

    reg signed [TAP_WIDTH-1:0] taps [0:TAP-1];
    initial begin
        taps[0] = 16'hFF70; taps[1] = 16'hFF31; taps[2] = 16'hFEBF; taps[3] = 16'hFE18; taps[4] = 16'hFD59; 
        taps[5] = 16'hFCB8; taps[6] = 16'hFC7E; taps[7] = 16'hFCF6; taps[8] = 16'hFE55; taps[9] = 16'h00AC; 
        taps[10] = 16'h03D9;  taps[11] = 16'h0786; taps[12] = 16'h0B38; taps[13] = 16'h0E63; taps[14] = 16'h1087; 
        taps[15] = 16'h1148; taps[16] = 16'h1087; taps[17] = 16'h0E63; taps[18] = 16'h0B38; taps[19] = 16'h0786;
        taps[20] = 16'h03D9; taps[21] = 16'h00AC; taps[22] = 16'hFE55;  taps[23] = 16'hFCF6; taps[24] = 16'hFC7E;  
        taps[25] = 16'hFCB8; taps[26] = 16'hFD59;  taps[27] = 16'hFE18; taps[28] = 16'hFEBF;  taps[29] = 16'hFF31; taps[30] = 16'hFF70;    
    end
    
    integer i;
    reg signed [IN-1:0] delay [0:TAP-1];
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i=0; i<TAP; i=i+1) begin
                delay[i] <= 12'd0;
            end
        end
        else begin
            if (en_250) begin
                for (i=TAP-1; i>0; i=i-1) begin
                    delay[i] <= delay[i-1];
                end
                delay[0] <= data_in;
            end
        end
    end
              
              
    reg signed [31:0] mult_reg [0:TAP-1];
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i=0; i<TAP; i=i+1) begin
                mult_reg[i] <= 32'd0;
            end
        end
        else if (en_250) begin
            for (i=0; i<TAP; i=i+1) begin
                mult_reg[i] <= delay[i] * taps[i]; 
            end
        end
    end

    reg signed [36:0] sum1;
    reg signed [36:0] sum2;
    reg signed [36:0] sum3;
    reg signed [36:0] sum4;
    reg signed [36:0] sum5;
    reg signed [36:0] sum6;
    reg signed [36:0] sum123;
    reg signed [36:0] sum456;
    reg signed [36:0] total_sum;
    
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            sum1 <= 37'd0;
            sum2 <= 37'd0;
            sum3 <= 37'd0;
            sum4 <= 37'd0;
            sum5 <= 37'd0;
            sum6 <= 37'd0;
            sum123 <= 37'd0;
            sum456 <= 37'd0;
            total_sum <= 37'd0;
            data_out <= 12'd0;
        end 
        else if(en_250) begin
            sum1 <= mult_reg[0] + mult_reg[1] + mult_reg[2] + mult_reg[3] + mult_reg[4];
            sum2 <= mult_reg[5] + mult_reg[6] + mult_reg[7] + mult_reg[8] + mult_reg[9] ;
            sum3 <= mult_reg[10] + mult_reg[11] + mult_reg[12] + mult_reg[13] + mult_reg[14]; 
            sum4 <= mult_reg[15] + mult_reg[16] + mult_reg[17] + mult_reg[18] + mult_reg[19];
            sum5 <= mult_reg[20] + mult_reg[21] + mult_reg[22] + mult_reg[23] + mult_reg[24];
            sum6 <= mult_reg[25] + mult_reg[26] + mult_reg[27] + mult_reg[28] + mult_reg[29] + mult_reg[30];
            

            sum123 <= sum1 + sum2 + sum3;
            sum456 <= sum4 + sum5 + sum6;
            
            total_sum <= sum123 + sum456;
            
            data_out <= total_sum >>> 15;
        end
    end
        
endmodule
