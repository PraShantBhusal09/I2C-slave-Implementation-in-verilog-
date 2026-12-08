`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2026 05:12:13 PM
// Design Name: 
// Module Name: start_stop_detector_tb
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


module start_stop_detector_tb;

    reg scl_sync;
    reg sda_rising;
    reg sda_falling;

    wire start_detected;
    wire stop_detected;

    start_stop_detector DUT (
        .scl_sync(scl_sync),
        .sda_rising(sda_rising),
        .sda_falling(sda_falling),
        .start_detected(start_detected),
        .stop_detected(stop_detected)
    );

    initial begin

        scl_sync = 1;
        sda_rising = 0;
        sda_falling = 0;

        $display("START STOP DETECTOR TEST STARTED");

        #10;
        sda_falling = 1;
        #1;
        if (start_detected)
            $display("PASS: START detected");
        else
            $display("FAIL: START detection");

        #9;
        sda_falling = 0;

        #10;
        sda_rising = 1;
        #1;
        if (stop_detected)
            $display("PASS: STOP detected");
        else
            $display("FAIL: STOP detection");

        #9;
        sda_rising = 0;

        #10;
        scl_sync = 0;
        sda_falling = 1;
        #1;
        if (!start_detected)
            $display("PASS: START not detected when SCL is LOW");
        else
            $display("FAIL: Incorrect START detection");

        #9;
        sda_falling = 0;
        sda_rising = 1;
        #1;
        if (!stop_detected)
            $display("PASS: STOP not detected when SCL is LOW");
        else
            $display("FAIL: Incorrect STOP detection");

        #10;
        $display("START STOP DETECTOR TEST COMPLETED");

        $finish;
    end

endmodule
