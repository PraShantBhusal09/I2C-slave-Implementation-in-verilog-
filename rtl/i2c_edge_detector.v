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
  input wire sda_sync ,// output from i2c_sunc module
  
  output wire scl_rising ,
  output wire scl_falling ,
  
   output wire sda_rising ,
  output wire sda_falling
    );
    
    reg scl_previous ; // one d flipflop to store the last scl stage
    reg sda_previous ; // to store last sda stage
    
    always @(posedge clk) begin
      if (!rst) begin
           scl_previous <= 1'b1 ;
           sda_previous <= 1'b1 ; // as in i2c scl and sda are 1 as in idle state
           
          end
       else 
       begin
           scl_previous <= scl_sync ;
           sda_previous <= sda_sync ;
     end
     end
     
     assign scl_rising = scl_sync & ~scl_previous ;
     assign scl_falling = ~scl_sync & scl_previous ;     
     
     assign sda_rising = sda_sync & ~sda_previous ;
     assign sda_falling = ~sda_sync & sda_previous ;   
    
    
    
endmodule
