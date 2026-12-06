`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/06/2026 04:31:15 PM
// Design Name: 
// Module Name: i2c_edge_detector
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


module i2c_edge_detector(
  input wire clk , //fpga internal clk 
  input wire rst , // active low reset
  
  input wire scl_sync , // output from the i2c_sync module
  output wire scl_rising ,
  output wire scl_falling
    );
    
    reg scl_previous ; // one d flipflop to store the last scl stage
    
    always @(posedge clk) begin
      if (!rst) 
           scl_previous <= 1'b1 ; // as in i2c scl and sda are 1 as in idle state
       else
           scl_previous <= scl_sync ;
     end
     
     assign scl_rising = scl_sync & ~scl_previous ;
     assign scl_falling = ~scl_sync & scl_previous ;      
    
    
    
endmodule
