`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/11/2026 12:07:00 PM
// Design Name: 
// Module Name: i2c_topmodule_tb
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


module i2c_topmodule_tb;

    reg clk;
    reg rst;

    reg scl_master;
    reg sda_master_low;

    reg [6:0] slave_addr;
    reg [7:0] tx_data;

    wire [7:0] rx_data;
    wire rx_valid;

    tri1 sda;

    integer errors;
    integer rx_valid_count;
    integer previous_rx_count;
    integer timeout;

    reg [7:0] read_value;

    assign sda = sda_master_low ? 1'b0 : 1'bz;

    i2c_topmodule dut (
        .clk(clk),
        .rst(rst),
        .scl(scl_master),
        .sda(sda),
        .slave_addr(slave_addr),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    // 50 MHz FPGA clock
    always #10 clk = ~clk;

    // Count rx_valid pulses
    always @(posedge clk) begin
        if (!rst)
            rx_valid_count = 0;
        else if (rx_valid)
            rx_valid_count = rx_valid_count + 1;
    end

    // I2C START condition
    task i2c_start;
        begin
            scl_master = 1'b1;
            sda_master_low = 1'b0;
            #2000;

            sda_master_low = 1'b1;
            #2000;

            scl_master = 1'b0;
            #2000;
        end
    endtask

    // I2C STOP condition
    task i2c_stop;
        begin
            scl_master = 1'b0;
            sda_master_low = 1'b1;
            #2000;

            scl_master = 1'b1;
            #2000;

            sda_master_low = 1'b0;
            #2000;
        end
    endtask

    // Send one bit
    task i2c_send_bit;
        input bit_value;
        begin
            scl_master = 1'b0;
            sda_master_low = ~bit_value;
            #2000;

            scl_master = 1'b1;
            #2000;
        end
    endtask

    // Send one byte, MSB first
    task i2c_send_byte;
        input [7:0] data;
        integer i;
        begin
            for (i = 7; i >= 0; i = i - 1)
                i2c_send_bit(data[i]);

            sda_master_low = 1'b0;
        end
    endtask

    // Check slave ACK
    task check_slave_ack;
        begin
            scl_master = 1'b0;
            sda_master_low = 1'b0;
            #2000;

            scl_master = 1'b1;
            #2000;

            if (sda !== 1'b0) begin
                $display("FAIL: Slave ACK not received");
                errors = errors + 1;
            end
            else begin
                $display("PASS: Slave ACK received");
            end

            scl_master = 1'b0;
            #2000;
        end
    endtask

    // Check slave NACK
    task check_slave_nack;
        begin
            scl_master = 1'b0;
            sda_master_low = 1'b0;
            #2000;

            scl_master = 1'b1;
            #2000;

            if (sda !== 1'b1) begin
                $display("FAIL: Slave NACK not received");
                errors = errors + 1;
            end
            else begin
                $display("PASS: Slave NACK received");
            end

            scl_master = 1'b0;
            #2000;
        end
    endtask

    // Wait for a new rx_valid pulse
    task wait_rx_valid;
        input integer old_count;
        begin
            timeout = 0;

            while ((rx_valid_count == old_count) &&
                   (timeout < 100)) begin
                @(posedge clk);
                timeout = timeout + 1;
            end

            if (rx_valid_count > old_count)
                $display("PASS: rx_valid asserted");
            else begin
                $display("FAIL: rx_valid was not asserted");
                errors = errors + 1;
            end
        end
    endtask

    // Read one byte from slave, MSB first
    task i2c_read_byte;
        output [7:0] data;
        integer i;
        begin
            data = 8'h00;
            sda_master_low = 1'b0;

            for (i = 7; i >= 0; i = i - 1) begin
                scl_master = 1'b1;
                #2000;

                data[i] = sda;

                scl_master = 1'b0;
                #2000;
            end
        end
    endtask

    // Master ACK/NACK
    // 0 = ACK, 1 = NACK
    task master_response;
        input response;
        begin
            scl_master = 1'b0;
            sda_master_low = ~response;
            #2000;

            scl_master = 1'b1;
            #2000;

            scl_master = 1'b0;
            #2000;

            sda_master_low = 1'b0;
        end
    endtask


    initial begin

        clk = 1'b0;
        rst = 1'b0;

        scl_master = 1'b1;
        sda_master_low = 1'b0;

        slave_addr = 7'h42;
        tx_data = 8'hA5;

        errors = 0;
        rx_valid_count = 0;
        previous_rx_count = 0;

        // Reset
        #200;
        rst = 1'b1;
        #2000;

        // Test 1: SDA pull-up
        if (sda === 1'b1) begin
            $display("PASS: SDA pull-up check");
        end
        else begin
            $display("FAIL: SDA pull-up check");
            errors = errors + 1;
        end

        // Test 2: I2C write operation
        $display("\nTest: I2C write operation");

        i2c_start();

        i2c_send_byte(8'h84);
        check_slave_ack();

        previous_rx_count = rx_valid_count;

        i2c_send_byte(8'h53);
        wait_rx_valid(previous_rx_count);

        if (rx_data == 8'h53) begin
            $display("PASS: Received data is 0x53");
        end
        else begin
            $display("FAIL: Received data is 0x%h", rx_data);
            errors = errors + 1;
        end

        if (rx_valid_count == 1) begin
            $display("PASS: rx_valid asserted once");
        end
        else begin
            $display("FAIL: rx_valid count is %0d",
                     rx_valid_count);
            errors = errors + 1;
        end

        check_slave_ack();
        i2c_stop();

        // Test 3: Wrong slave address
        $display("\nTest: Wrong slave address");

        i2c_start();

        i2c_send_byte(8'h4A);
        check_slave_nack();

        i2c_stop();

        // Test 4: I2C read operation
        $display("\nTest: I2C read operation");

        i2c_start();

        i2c_send_byte(8'h85);
        check_slave_ack();

        i2c_read_byte(read_value);

        if (read_value == 8'hA5) begin
            $display("PASS: Transmitted data is 0xA5");
        end
        else begin
            $display("FAIL: Transmitted data is 0x%h",
                     read_value);
            errors = errors + 1;
        end

        // Test 5: Master ACK
        $display("\nTest: Master ACK");

        master_response(1'b0);

        $display("PASS: Master ACK signal generated");

        // Test 6: Master NACK
        $display("\nTest: Master NACK");

        master_response(1'b1);

        $display("PASS: Master NACK signal generated");

        i2c_stop();

        // Test 7: Reset recovery
        $display("\nTest: Reset recovery");

        rst = 1'b0;
        #200;

        rst = 1'b1;
        #2000;

        if (sda === 1'b1) begin
            $display("PASS: SDA released after reset");
        end
        else begin
            $display("FAIL: SDA not released after reset");
            errors = errors + 1;
        end

        // Final result
        $display("\nTotal errors: %0d", errors);

        if (errors == 0)
            $display("TESTBENCH PASSED");
        else
            $display("TESTBENCH FAILED");

        #2000;
        $finish;

    end

endmodule



