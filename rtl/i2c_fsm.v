`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2026 09:39:59 PM
// Design Name: 
// Module Name: i2c_fsm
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



module i2c_fsm(

    input wire clk,
    input wire rst,

    
    input wire sda_sync, // Synchronized I2C signals

   
    input wire scl_rising,  // Edge detector outputs
    input wire scl_falling,

    
    input wire start_detected, // START and STOP detector outputs
    input wire stop_detected,

    // Slave configuration and transmit data
    input wire [6:0] slave_addr,
    input wire [7:0] tx_data,

    // Received data outputs
    output reg [7:0] rx_data,
    output reg rx_valid,

    // Open-drain control for SDA
    output reg sda_drive_low
);

// FSM STATE 
    localparam IDLE            = 4'd0,
               RECEIVE_ADDRESS = 4'd1,
               CHECK_ADDRESS   = 4'd2,
               ADDRESS_ACK     = 4'd3,
               ADDRESS_NACK    = 4'd4,
               RECEIVE_DATA    = 4'd5,
               DATA_ACK        = 4'd6,
               TRANSMIT_DATA   = 4'd7,
               TX_RELEASE      = 4'd8,
               MASTER_ACK      = 4'd9,
               TX_START        = 4'd10,
               WAIT_STOP       = 4'd11;

    
    reg [3:0] state;

//internal register for storing 
    reg [7:0] address_shift;
    reg [7:0] data_shift;
    reg [7:0] tx_shift;

  
    reg [3:0] bit_count;    // Counts the number of received or transmitted bits

   
    reg rw_bit;  // Stores the R/W bit from the received address 

    
    reg ack_phase;  // Controls the two phases of slave ACK
    
    always @(posedge clk) begin

        if (!rst) begin

            state          <= IDLE;
            address_shift  <= 8'd0;
            data_shift     <= 8'd0;
            tx_shift       <= 8'd0;
            bit_count      <= 4'd0;
            rw_bit         <= 1'b0;
            ack_phase      <= 1'b0;

            rx_data        <= 8'd0;
            rx_valid       <= 1'b0;
            sda_drive_low  <= 1'b0;

        end

        else begin

            // rx_valid normally low .It becomes high  when a byte is received.
           
            rx_valid <= 1'b0;

            // STOP the current communication
            if (stop_detected) begin

                state         <= IDLE;
                sda_drive_low <= 1'b0;
                bit_count     <= 4'd0;
                ack_phase     <= 1'b0;

            end

            // START begins 
            else if (start_detected) begin

                state         <= RECEIVE_ADDRESS;
                address_shift <= 8'd0;
                bit_count     <= 4'd0;
                ack_phase     <= 1'b0;
                sda_drive_low <= 1'b0;

            end

            else begin

                case (state)

                    IDLE: begin

                        // Wait for the master to generate START.
                        sda_drive_low <= 1'b0;

                    end

                    RECEIVE_ADDRESS: begin

                        if (scl_rising) begin  // I2C data is sampled on SCL rising edges.
                            // Receive 7 address bits and 1 r/w bit
                            address_shift <= {
                                address_shift[6:0],
                                sda_sync
                            };

                            // Count the received bits
                            if (bit_count == 4'd7) begin

                                bit_count <= 4'd0;
                                state <= CHECK_ADDRESS;

                            end
                            else begin
                                bit_count <= bit_count + 1'b1;

                            end
                             end
                    end
                    
                    CHECK_ADDRESS: begin

                        // Compare the received 7-bit address
                        if (address_shift[7:1] == slave_addr) begin

                            // Store the r/w bit
                            // 0 = Master writes
                            // 1 = Master reads
                            rw_bit <= address_shift[0];

                           
                            state <= ADDRESS_ACK;  // Address matched, so sending ack
                            ack_phase <= 1'b0;

                        end
                        else begin

                            // Address did not match so Releasing sda  to send nack
                            state <= ADDRESS_NACK;
                            sda_drive_low <= 1'b0;

                        end

                    end

                    ADDRESS_ACK: begin

                        // First falling edge: Pull sda low to acknowledge the address
                       
                        if (scl_falling && !ack_phase) begin

                            sda_drive_low <= 1'b1;
                            ack_phase <= 1'b1;

                        end

                        // Second falling edge:Release ack after the master samples it
                        
                        else if (scl_falling && ack_phase) begin

                            ack_phase <= 1'b0;

                            if (rw_bit == 1'b0) begin

                                // Master wants to write
                                sda_drive_low <= 1'b0;
                                state <= RECEIVE_DATA;

                            end
                            else begin

                                // Master wants to read.
                                tx_shift <= {
                                    tx_data[6:0],
                                    1'b0
                                };

                                sda_drive_low <= ~tx_data[7];

                                bit_count <= 4'd0;
                                state <= TRANSMIT_DATA;
                            end
                        end
                    end


                    ADDRESS_NACK: begin

                        // Release SDA because the address did not match.
                        sda_drive_low <= 1'b0;
                        // as we decalred in global above, so that handle start and stop condition

                    end

                    RECEIVE_DATA: begin
                        // Receive data from the master on SCL rising edges.
                        if (scl_rising) begin

                            data_shift <= {
                                data_shift[6:0],
                                sda_sync
                            };

                            if (bit_count == 4'd7) begin
                                rx_data <= {
                                    data_shift[6:0],
                                    sda_sync
                                };

                                bit_count <= 4'd0;
                                rx_valid <= 1'b1;

                                // after receiving bits,slave must acknowledge.
                                state <= DATA_ACK;
                                ack_phase <= 1'b0;

                            end
                            else begin

                                bit_count <= bit_count + 1'b1;

                            end
                        end
                    end

                    DATA_ACK: begin

                        // First falling edge: Slave pulls Sda low  to acknowledge received data.
                        if (scl_falling && !ack_phase) begin
                            sda_drive_low <= 1'b1;
                            ack_phase <= 1'b1;

                        end

                        // Second falling edge:  Release Sda and prepare for the next byte.
                            else 
                            if (scl_falling && ack_phase) begin
                            sda_drive_low <= 1'b0;
                            ack_phase <= 1'b0;
                            state <= RECEIVE_DATA;

                        end
                    end

                    TRANSMIT_DATA: begin
                        // samples it on the SCL rising edge.
                        if (scl_rising) begin

                            if (bit_count == 4'd7) begin
                                bit_count <= 4'd0;
                                state <= TX_RELEASE;

                            end
                            else begin
                                bit_count <= bit_count + 1'b1;

                            end
                        end

                        else if (scl_falling) begin

                            sda_drive_low <= ~tx_shift[7];

                            tx_shift <= {
                                tx_shift[6:0],
                                1'b0
                            };

                        end
                    end

                    TX_RELEASE: begin

                        // Release Sda after the eighth data bit
                        // The master now controls SDA for ack/nack
                        if (scl_falling) begin

                            sda_drive_low <= 1'b0;
                            state <= MASTER_ACK;

                        end

                    end

                    MASTER_ACK: begin

                        // Master sends ack = LOW or nack = HIGH
                        // Slave samples the response on SCL rising edge
                        if (scl_rising) begin

                            if (sda_sync == 1'b0) begin

                                // Master ACK: Master wants another data byte.
                                state <= TX_START;

                            end
                            else begin

                                // Master nack
                                state <= WAIT_STOP;

                            end

                        end

                    end

                    TX_START: begin

                        if (scl_falling) begin

                            tx_shift <= {
                                tx_data[6:0],
                                1'b0
                            };

                            sda_drive_low <= ~tx_data[7];

                            bit_count <= 4'd0;
                            state <= TRANSMIT_DATA;

                        end

                    end

                    WAIT_STOP: begin
                        // Slave releases Sda and waits for Stop
                                   sda_drive_low <= 1'b0;
                    end
                    default: begin

                        state <= IDLE;
                        sda_drive_low <= 1'b0;
                        bit_count <= 4'd0;

                    end
                endcase
            end
        end
    end
endmodule

