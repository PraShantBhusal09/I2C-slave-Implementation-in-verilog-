`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/11/2026 12:04:34 PM
// Design Name: 
// Module Name: i2c_topmodule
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

module i2c_topmodule(

    input wire clk,
    input wire rst,

    input wire scl,
    inout wire sda,

    input wire [6:0] slave_addr,
    input wire [7:0] tx_data,

    output wire [7:0] rx_data,
    output wire rx_valid

);

    wire scl_sync;
    wire sda_sync;

    wire scl_rising;
    wire scl_falling;

    wire sda_rising;
    wire sda_falling;

    wire start_detected;
    wire stop_detected;

    wire sda_drive_low;


    i2c_sync sync_inst (
        .clk(clk),
        .rst(rst),
        .scl_in(scl),
        .sda_in(sda),
        .scl_sync(scl_sync),
        .sda_sync(sda_sync)
    );


    i2c_edge_detector edge_inst (
        .clk(clk),
        .rst(rst),
        .scl_sync(scl_sync),
        .sda_sync(sda_sync),
        .scl_rising(scl_rising),
        .scl_falling(scl_falling),
        .sda_rising(sda_rising),
        .sda_falling(sda_falling)
    );


    start_stop_detector start_stop_inst (
        .scl_sync(scl_sync),
        .sda_rising(sda_rising),
        .sda_falling(sda_falling),
        .start_detected(start_detected),
        .stop_detected(stop_detected)
    );


    i2c_fsm fsm_inst (
        .clk(clk),
        .rst(rst),
        .sda_sync(sda_sync),
        .scl_rising(scl_rising),
        .scl_falling(scl_falling),
        .start_detected(start_detected),
        .stop_detected(stop_detected),
        .slave_addr(slave_addr),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .sda_drive_low(sda_drive_low)
    );


    assign sda = sda_drive_low ? 1'b0 : 1'bz;

endmodule

