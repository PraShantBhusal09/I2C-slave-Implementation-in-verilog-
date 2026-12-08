`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 05:07:10 PM
// Design Name: 
// Module Name: start_stop_detector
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


module start_stop_detector(
    input wire sda_rising,
    input wire sda_falling,
    input wire scl_sync ,

   
   output wire  start_detected,
   output wire  stop_detected
    );
    
    assign start_detected = scl_sync && sda_falling;
    assign stop_detected  = scl_sync && sda_rising;

endmodule
