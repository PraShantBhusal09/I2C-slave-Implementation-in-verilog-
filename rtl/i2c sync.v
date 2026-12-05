`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/05/2026 02:21:47 PM
// Design Name: 
// Module Name: i2c sync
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


module i2c_sync(
  input wire clk ,
  input wire rst ,
  
  input wire scl_in ,
  input wire sda_in,
  
  output wire scl_sync ,
  output wire sda_sync
);

(*ASYNC_REG = "True"*)reg scl_sync_stage1 ;
(*ASYNC_REG = "True"*)reg scl_sync_stage2 ;
 
 (*ASYNC_REG = "True"*)reg sda_sync_stage1 ;
 (*ASYNC_REG = "True"*)reg sda_sync_stage2 ;
 
 always @(posedge clk) begin
  if (!rst) 
  begin
    scl_sync_stage1 <= 1'b1 ;
    scl_sync_stage2 <= 1'b1;
    
    sda_sync_stage1 <= 1'b1 ; 
    sda_sync_stage2 <= 1'b1 ;
    
  end
  
  else 
  begin
      scl_sync_stage1 <= scl_in ;
      scl_sync_stage2 <=  scl_sync_stage1;
    
      sda_sync_stage1 <= sda_in ; 
      sda_sync_stage2 <= sda_sync_stage1 ;

end
end

assign scl_sync = scl_sync_stage2 ;
assign sda_sync = sda_sync_stage2 ;



endmodule
