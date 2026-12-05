`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/05/2026 02:30:57 PM
// Design Name: 
// Module Name: i2c_sync_tb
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



`timescale 1ns / 1ps

module i2c_sync_tb;

    // Testbench signals
    reg clk;
    reg rst;

    reg scl_in;
    reg sda_in;

    wire scl_sync;
    wire sda_sync;

    // Expected values for scoreboard
    reg exp_scl_stage1;
    reg exp_scl_stage2;

    reg exp_sda_stage1;
    reg exp_sda_stage2;

    integer errors = 0;


    // DUT instantiation
    i2c_sync DUT (

        .clk(clk),
        .rst(rst),

        .scl_in(scl_in),
        .sda_in(sda_in),

        .scl_sync(scl_sync),
        .sda_sync(sda_sync)

    );


    // 50 MHz FPGA clock
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end


    // Reference model / scoreboard
    always @(posedge clk) begin

        if (!rst) begin

            exp_scl_stage1 <= 1'b1;
            exp_scl_stage2 <= 1'b1;

            exp_sda_stage1 <= 1'b1;
            exp_sda_stage2 <= 1'b1;

        end

        else begin

            exp_scl_stage1 <= scl_in;
            exp_scl_stage2 <= exp_scl_stage1;

            exp_sda_stage1 <= sda_in;
            exp_sda_stage2 <= exp_sda_stage1;

        end

        // Compare after non-blocking assignments
        #1;

        if (scl_sync !== exp_scl_stage2) begin
            $display("ERROR: SCL mismatch at time %0t", $time);
            errors = errors + 1;
        end

        if (sda_sync !== exp_sda_stage2) begin
            $display("ERROR: SDA mismatch at time %0t", $time);
            errors = errors + 1;
        end

    end


    // Main stimulus
    initial begin

        $display("-----------------------------------");
        $display("   I2C SYNCHRONIZER TEST STARTED");
        $display("-----------------------------------");

        // Initial conditions
        rst = 1'b0;

        scl_in = 1'b1;
        sda_in = 1'b1;

        exp_scl_stage1 = 1'b1;
        exp_scl_stage2 = 1'b1;

        exp_sda_stage1 = 1'b1;
        exp_sda_stage2 = 1'b1;


        // TEST 1: Reset assertion
        $display("\nTEST 1: Reset assertion");

        repeat(3) @(negedge clk);

        $display("Reset applied");


        // TEST 2: Reset release
        $display("\nTEST 2: Reset release");

        rst = 1'b1;

        repeat(3) @(negedge clk);

        $display("Reset released");


        // TEST 3: SCL HIGH to LOW
        $display("\nTEST 3: SCL HIGH to LOW");

        scl_in = 1'b0;

        repeat(4) @(negedge clk);


        // TEST 4: SCL LOW to HIGH
        $display("\nTEST 4: SCL LOW to HIGH");

        scl_in = 1'b1;

        repeat(4) @(negedge clk);


        // TEST 5: SDA HIGH to LOW
        $display("\nTEST 5: SDA HIGH to LOW");

        sda_in = 1'b0;

        repeat(4) @(negedge clk);


        // TEST 6: SDA LOW to HIGH
        $display("\nTEST 6: SDA LOW to HIGH");

        sda_in = 1'b1;

        repeat(4) @(negedge clk);


        // TEST 7: Both signals LOW
        $display("\nTEST 7: Both SCL and SDA LOW");

        scl_in = 1'b0;
        sda_in = 1'b0;

        repeat(4) @(negedge clk);


        // TEST 8: Both signals HIGH
        $display("\nTEST 8: Both SCL and SDA HIGH");

        scl_in = 1'b1;
        sda_in = 1'b1;

        repeat(4) @(negedge clk);


        // TEST 9: All possible input combinations
        $display("\nTEST 9: All input combinations");

        scl_in = 1'b0;
        sda_in = 1'b1;
        repeat(3) @(negedge clk);

        scl_in = 1'b1;
        sda_in = 1'b0;
        repeat(3) @(negedge clk);

        scl_in = 1'b0;
        sda_in = 1'b0;
        repeat(3) @(negedge clk);

        scl_in = 1'b1;
        sda_in = 1'b1;
        repeat(3) @(negedge clk);


        // TEST 10: Rapid input transitions
        $display("\nTEST 10: Rapid input transitions");

        scl_in = 1'b0;
        sda_in = 1'b1;
        @(negedge clk);

        scl_in = 1'b1;
        sda_in = 1'b0;
        @(negedge clk);

        scl_in = 1'b0;
        sda_in = 1'b0;
        @(negedge clk);

        scl_in = 1'b1;
        sda_in = 1'b1;

        repeat(4) @(negedge clk);


        // TEST 11: Reset during operation
        $display("\nTEST 11: Reset during operation");

        scl_in = 1'b0;
        sda_in = 1'b0;

        repeat(2) @(negedge clk);

        rst = 1'b0;

        repeat(3) @(negedge clk);


        // TEST 12: Recovery after reset
        $display("\nTEST 12: Recovery after reset");

        rst = 1'b1;

        scl_in = 1'b1;
        sda_in = 1'b1;

        repeat(4) @(negedge clk);


        // Final results
        $display("\n-----------------------------------");

        if (errors == 0) begin

            $display("ALL TESTS PASSED!");
            $display("No synchronization errors detected.");

        end

        else begin

            $display("TEST FAILED!");
            $display("Total errors = %0d", errors);

        end

        $display("-----------------------------------");

        $finish;

    end

endmodule

