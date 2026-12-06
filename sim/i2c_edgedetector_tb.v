`timescale 1ns / 1ps

module i2c_edgedetector_tb;

    reg clk;
    reg rst;
    reg scl_sync;

    wire scl_rising;
    wire scl_falling;

    // DUT instantiation
    i2c_edge_detector DUT (
        .clk(clk),
        .rst(rst),
        .scl_sync(scl_sync),
        .scl_rising(scl_rising),
        .scl_falling(scl_falling)
    );

    // Clock generation: 20 ns period
    always #10 clk = ~clk;

    initial begin

        clk = 0;
        rst = 0;
        scl_sync = 1;

        
        $display(" I2C EDGE DETECTOR TEST STARTED");
       
        // TEST 1: Reset
        $display("\nTEST 1: Reset operation");

        #10;
        rst = 1;

        #10;
        if (scl_rising == 0 && scl_falling == 0)
            $display("PASS: No edge detected after reset");
        else
            $display("FAIL: Unexpected edge after reset");

        // TEST 2: SCL HIGH to LOW
        $display("\nTEST 2: SCL HIGH to LOW");

        @(negedge clk);
        scl_sync = 0;

        #1;

        if (scl_falling == 1 && scl_rising == 0)
            $display("PASS: Falling edge detected");
        else
            $display("FAIL: Falling edge detection");

        @(posedge clk);

        // TEST 3: No transition
        $display("\nTEST 3: SCL remains LOW");

        #1;

        if (scl_rising == 0 && scl_falling == 0)
            $display("PASS: No edge detected");
        else
            $display("FAIL: Unexpected edge detected");

        // TEST 4: SCL LOW to HIGH
        $display("\nTEST 4: SCL LOW to HIGH");

        @(negedge clk);
        scl_sync = 1;

        #1;

        if (scl_rising == 1 && scl_falling == 0)
            $display("PASS: Rising edge detected");
        else
            $display("FAIL: Rising edge detection");

        @(posedge clk);

        // TEST 5: No transition
        $display("\nTEST 5: SCL remains HIGH");

        #1;

        if (scl_rising == 0 && scl_falling == 0)
            $display("PASS: No edge detected");
        else
            $display("FAIL: Unexpected edge detected");

        // TEST 6: Multiple transitions
        $display("\nTEST 6: Multiple SCL transitions");

        @(negedge clk);
        scl_sync = 0;

        #1;

        if (scl_falling == 1 && scl_rising == 0)
            $display("PASS: Falling edge detected");
        else
            $display("FAIL: Falling edge detection");

        @(posedge clk);

        @(negedge clk);
        scl_sync = 1;

        #1;

        if (scl_rising == 1 && scl_falling == 0)
            $display("PASS: Rising edge detected");
        else
            $display("FAIL: Rising edge detection");

        @(posedge clk);

        #10;

        
        $display(" I2C EDGE DETECTOR TEST COMPLETED");
       

        $finish;

    end

endmodule