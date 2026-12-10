`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2026 10:12:25 PM
// Design Name: 
// Module Name: i2c_fsm_tb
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

module i2c_fsm_tb;

    reg clk;
    reg rst;
    reg sda_sync;
    reg scl_rising;
    reg scl_falling;
    reg start_detected;
    reg stop_detected;

    reg [6:0] slave_addr;
    reg [7:0] tx_data;

    wire [7:0] rx_data;
    wire rx_valid;
    wire sda_drive_low;

    integer errors;
    integer i;

    i2c_fsm uut (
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

    always #10 clk = ~clk;

    always @(posedge clk) begin
        if (rx_valid)
            $display("RX DATA RECEIVED: %h", rx_data);
    end

    task rising_edge;
        input data_bit;
        begin
            @(negedge clk);
            sda_sync = data_bit;
            scl_rising = 1;

            @(negedge clk);
            scl_rising = 0;
        end
    endtask

    task falling_edge;
        begin
            @(negedge clk);
            scl_falling = 1;

            @(negedge clk);
            scl_falling = 0;
        end
    endtask

    task send_byte;
        input [7:0] data;
        integer j;
        begin
            for (j = 7; j >= 0; j = j - 1) begin
                rising_edge(data[j]);
                falling_edge();
            end
        end
    endtask

    task start_condition;
        begin
            @(negedge clk);
            start_detected = 1;

            @(negedge clk);
            start_detected = 0;

            $display("START CONDITION DETECTED");
        end
    endtask

    task stop_condition;
        begin
            @(negedge clk);
            stop_detected = 1;

            @(negedge clk);
            stop_detected = 0;

            $display("STOP CONDITION DETECTED");
        end
    endtask

    task check_slave_ack;
        begin
            rising_edge(1'b1);

            if (sda_drive_low == 1'b1)
                $display("ACK PASSED: Slave pulled SDA LOW");
            else begin
                $display("ACK FAILED: Slave did not pull SDA LOW");
                errors = errors + 1;
            end

            falling_edge();
        end
    endtask

    initial begin

        clk = 0;
        rst = 0;
        sda_sync = 1;
        scl_rising = 0;
        scl_falling = 0;
        start_detected = 0;
        stop_detected = 0;

        slave_addr = 7'h42;
        tx_data = 8'hA5;

        errors = 0;

        $display("--------------------------------");
        $display("       I2C FSM TEST START");
        $display("--------------------------------");

        #40;
        rst = 1;
        #40;

        $display("TEST 1: RESET");
        $display("Reset released");

        // Write operation

        $display("");
        $display("TEST 2: WRITE OPERATION");

        start_condition();

        $display("Sending address: 0x84");
        send_byte(8'h84);

        check_slave_ack();

        $display("Sending data: 0x53");
        send_byte(8'h53);

        check_slave_ack();

        #20;

        if (rx_data == 8'h53) begin
            $display("WRITE DATA PASSED: rx_data = %h", rx_data);
        end
        else begin
            $display("WRITE DATA FAILED: rx_data = %h", rx_data);
            errors = errors + 1;
        end

        stop_condition();

        #40;

        // Read operation

        $display("");
        $display("TEST 3: READ OPERATION");

        start_condition();

        $display("Sending address: 0x85");
        send_byte(8'h85);

        check_slave_ack();

        $display("Checking transmitted data: 0xA5");

        for (i = 7; i >= 0; i = i - 1) begin
            rising_edge(1'b1);

            if (sda_drive_low == ~tx_data[i])
                $display("Bit %0d PASSED", i);
            else begin
                $display("Bit %0d FAILED", i);
                errors = errors + 1;
            end

            falling_edge();
        end

        $display("Master sends ACK");

        rising_edge(1'b0);
        falling_edge();

        $display("Master sends NACK");

        rising_edge(1'b1);

        if (sda_drive_low == 0)
            $display("NACK RELEASE PASSED");
        else begin
            $display("NACK RELEASE FAILED");
            errors = errors + 1;
        end

        stop_condition();

        #40;

        // Wrong address

        $display("");
        $display("TEST 4: WRONG ADDRESS");

        start_condition();

        $display("Sending wrong address: 0x86");
        send_byte(8'h86);

        rising_edge(1'b1);

        if (sda_drive_low == 0)
            $display("ADDRESS NACK PASSED");
        else begin
            $display("ADDRESS NACK FAILED");
            errors = errors + 1;
        end

        stop_condition();

        #40;


        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d errors", errors);

        #100;
        $finish;

    end

endmodule

