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
    reg data_received;
    reg [7:0] read_data;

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

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    always @(posedge clk) begin
        if (rx_valid) begin
            data_received = 1;

            if (rx_data == 8'h53)
                $display("WRITE DATA PASSED: %h", rx_data);
            else begin
                $display("WRITE DATA FAILED: %h", rx_data);
                errors = errors + 1;
            end
        end
    end

    task i2c_start;
        begin
            scl_master = 1;
            sda_master_low = 0;
            #100;
            sda_master_low = 1;
            #100;
            scl_master = 0;
            #100;
        end
    endtask

    task i2c_stop;
        begin
            scl_master = 0;
            sda_master_low = 1;
            #5000;
            scl_master = 1;
            #5000;
            sda_master_low = 0;
            #5000;
        end
    endtask

    task i2c_send_bit;
        input reg bit_value;
        begin
            scl_master = 0;
            sda_master_low = (bit_value == 1'b0);
            #5000;
            scl_master = 1;
            #5000;
        end
    endtask

    task i2c_send_byte;
        input [7:0] data;
        integer i;
        begin
            for (i = 7; i >= 0; i = i - 1)
                i2c_send_bit(data[i]);
        end
    endtask

    task check_slave_ack;
        begin
            scl_master = 0;
            sda_master_low = 0;
            #5000;

            scl_master = 1;
            #200;

            if (sda === 1'b0)
                $display("SLAVE ACK PASSED");
            else begin
                $display("SLAVE ACK FAILED");
                errors = errors + 1;
            end

            #4800;
            scl_master = 0;
            #5000;
        end
    endtask

    task check_slave_nack;
        begin
            scl_master = 0;
            sda_master_low = 0;
            #5000;

            scl_master = 1;
            #200;

            if (sda === 1'b1)
                $display("SLAVE NACK PASSED");
            else begin
                $display("SLAVE NACK FAILED");
                errors = errors + 1;
            end

            #4800;
            scl_master = 0;
            #5000;
        end
    endtask

    task i2c_read_byte;
        output [7:0] data;
        integer i;
        begin
            data = 8'h00;

            for (i = 7; i >= 0; i = i - 1) begin
                scl_master = 0;
                sda_master_low = 0;
                #5000;

                scl_master = 1;
                #200;
                data[i] = sda;
                #4800;
            end

            scl_master = 0;
            #5000;
        end
    endtask

    task master_response;
        input reg ack_value;
        begin
            scl_master = 0;
            sda_master_low = (ack_value == 1'b0);
            #5000;

            scl_master = 1;
            #5000;

            scl_master = 0;
            sda_master_low = 0;
            #5000;
        end
    endtask

    initial begin
        errors = 0;
        data_received = 0;
        read_data = 0;

        rst = 0;
        scl_master = 1;
        sda_master_low = 0;

        slave_addr = 7'h42;
        tx_data = 8'hA5;

        #200;
        rst = 1;
        #500;

        $display("--------------------------------");
        $display("TEST 1: SDA PULL-UP");

        if (sda === 1'b1)
            $display("SDA PULL-UP PASSED");
        else begin
            $display("SDA PULL-UP FAILED");
            errors = errors + 1;
        end

        #5000;

        $display("--------------------------------");
        $display("TEST 2: WRITE OPERATION");

        i2c_start();

        i2c_send_byte({slave_addr, 1'b0});
        check_slave_ack();

        i2c_send_byte(8'h53);
        check_slave_ack();

        #1000;

        if (data_received)
            $display("WRITE OPERATION PASSED");
        else begin
            $display("WRITE OPERATION FAILED: NO DATA RECEIVED");
            errors = errors + 1;
        end

        i2c_stop();
        #5000;

        $display("--------------------------------");
        $display("TEST 3: WRONG ADDRESS");

        i2c_start();

        i2c_send_byte({7'h25, 1'b0});
        check_slave_nack();

        i2c_stop();
        #5000;

        $display("--------------------------------");
        $display("TEST 4: READ OPERATION");

        i2c_start();

        i2c_send_byte({slave_addr, 1'b1});
        check_slave_ack();

        i2c_read_byte(read_data);

        $display("DATA RECEIVED FROM SLAVE: %h", read_data);

        if (read_data == 8'hA5)
            $display("READ DATA PASSED");
        else begin
            $display("READ DATA FAILED");
            errors = errors + 1;
        end

        $display("--------------------------------");
        $display("TEST 5: MASTER ACK");

        master_response(1'b0);

        $display("MASTER ACK SENT");

        $display("--------------------------------");
        $display("TEST 6: MASTER NACK");

        master_response(1'b1);

        $display("MASTER NACK SENT");

        i2c_stop();

        #10000;

        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FINISHED WITH %0d ERRORS", errors);

        $display("--------------------------------");

        $finish;
    end

endmodule



