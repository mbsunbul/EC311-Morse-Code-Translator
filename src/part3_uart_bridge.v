`timescale 1ns / 1ps

module uart_byte_tx #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire reset,
    input wire start,
    input wire [7:0] data_in,
    output reg tx,
    output reg busy,
    output reg done
);
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg [1:0] state;
    reg [31:0] count;
    reg [2:0] bit_number;
    reg [7:0] saved_data;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            tx <= 1;
            busy <= 0;
            done <= 0;
            count <= 0;
            bit_number <= 0;
            saved_data <= 0;
        end
        else begin
            done <= 0;
            case (state)
                IDLE: begin
                    tx <= 1;
                    busy <= 0;
                    count <= 0;
                    if (start) begin
                        saved_data <= data_in;
                        busy <= 1;
                        tx <= 0;
                        state <= START;
                    end
                end
                START: begin
                    if (count == CLKS_PER_BIT - 1) begin
                        count <= 0;
                        bit_number <= 0;
                        tx <= saved_data[0];
                        state <= DATA;
                    end
                    else
                        count <= count + 1;
                end
                DATA: begin
                    if (count == CLKS_PER_BIT - 1) begin
                        count <= 0;
                        if (bit_number == 7) begin
                            tx <= 1;
                            state <= STOP;
                        end
                        else begin
                            bit_number <= bit_number + 1;
                            tx <= saved_data[bit_number + 1];
                        end
                    end
                    else
                        count <= count + 1;
                end
                STOP: begin
                    if (count == CLKS_PER_BIT - 1) begin
                        count <= 0;
                        busy <= 0;
                        done <= 1;
                        state <= IDLE;
                    end
                    else
                        count <= count + 1;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

module uart_byte_rx #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire reset,
    input wire rx,
    output reg [7:0] data_out,
    output reg valid
);
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg rx_meta;
    reg rx_sync;
    reg [1:0] state;
    reg [31:0] count;
    reg [2:0] bit_number;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            rx_meta <= 1;
            rx_sync <= 1;
        end
        else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            data_out <= 0;
            valid <= 0;
            count <= 0;
            bit_number <= 0;
        end
        else begin
            valid <= 0;
            case (state)
                IDLE: begin
                    count <= 0;
                    if (!rx_sync)
                        state <= START;
                end
                START: begin
                    if (count == (CLKS_PER_BIT / 2) - 1) begin
                        count <= 0;
                        if (!rx_sync) begin
                            bit_number <= 0;
                            state <= DATA;
                        end
                        else
                            state <= IDLE;
                    end
                    else
                        count <= count + 1;
                end
                DATA: begin
                    if (count == CLKS_PER_BIT - 1) begin
                        count <= 0;
                        data_out[bit_number] <= rx_sync;
                        if (bit_number == 7)
                            state <= STOP;
                        else
                            bit_number <= bit_number + 1;
                    end
                    else
                        count <= count + 1;
                end
                STOP: begin
                    if (count == CLKS_PER_BIT - 1) begin
                        count <= 0;
                        if (rx_sync)
                            valid <= 1;
                        state <= IDLE;
                    end
                    else
                        count <= count + 1;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

module part3_uart_bridge #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600,
    parameter MAX_CHARS = 32
)(
    input clk,
    input reset,
    input uart_rx_pin,
    output uart_tx_pin,
    input send,
    input [8*MAX_CHARS-1:0] message,
    input [7:0] message_length,
    output reg [7:0] encoder_ascii,
    output reg encoder_start,
    input [4:0] encoder_pattern,
    input [2:0] encoder_length,
    input encoder_valid,
    output busy
);
    localparam IDLE = 4'd0,
               ASCII_START = 4'd1,
               ASCII_NEXT = 4'd2,
               ASCII_END = 4'd3,
               MORSE_START = 4'd4,
               MORSE_NEXT = 4'd5,
               MORSE_PATTERN = 4'd6,
               MORSE_LENGTH = 4'd7,
               MORSE_END = 4'd8,
               WAIT_TX = 4'd9,
               ASCII_FINISH = 4'd10,
               MORSE_FINISH = 4'd11;

    reg [3:0] state, next_state;
    reg [7:0] tx_data;
    reg tx_start;
    wire tx_busy, tx_done;
    wire [7:0] rx_data;
    wire rx_valid;

    reg send_previous;
    reg ascii_pending;
    reg [8*MAX_CHARS-1:0] ascii_message;
    reg [7:0] ascii_length;
    reg [7:0] ascii_index;

    reg pc_in_frame, pc_pending;
    reg [7:0] pc_message [0:MAX_CHARS-1];
    reg [7:0] pc_length;
    reg [7:0] morse_index;
    reg [7:0] length_byte;

    assign busy = (state != IDLE) || ascii_pending || pc_pending;

    uart_byte_tx #(CLK_FREQ, BAUD_RATE) transmitter (
        clk, reset, tx_start, tx_data, uart_tx_pin, tx_busy, tx_done
    );

    uart_byte_rx #(CLK_FREQ, BAUD_RATE) receiver (
        clk, reset, uart_rx_pin, rx_data, rx_valid
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            next_state <= IDLE;
            tx_data <= 0;
            tx_start <= 0;
            send_previous <= 0;
            ascii_pending <= 0;
            ascii_message <= 0;
            ascii_length <= 0;
            ascii_index <= 0;
            pc_in_frame <= 0;
            pc_pending <= 0;
            pc_length <= 0;
            morse_index <= 0;
            encoder_ascii <= 0;
            encoder_start <= 0;
            length_byte <= 0;
        end else begin
            tx_start <= 0;
            encoder_start <= 0;
            send_previous <= send;

            if (send && !send_previous && !ascii_pending) begin
                ascii_message <= message;
                if (message_length > MAX_CHARS)
                    ascii_length <= MAX_CHARS;
                else
                    ascii_length <= message_length;
                ascii_pending <= 1;
            end

            if (rx_valid && !pc_pending) begin
                if (rx_data == 8'h02) begin
                    pc_in_frame <= 1;
                    pc_length <= 0;
                end else if (pc_in_frame && rx_data == 8'h03) begin
                    pc_in_frame <= 0;
                    pc_pending <= 1;
                end else if (pc_in_frame && pc_length < MAX_CHARS) begin
                    if ((rx_data >= "A" && rx_data <= "Z") || rx_data == " ") begin
                        pc_message[pc_length] <= rx_data;
                        pc_length <= pc_length + 1'b1;
                    end
                end
            end

            case (state)
                IDLE: begin
                    if (ascii_pending) begin
                        ascii_index <= 0;
                        state <= ASCII_START;
                    end else if (pc_pending) begin
                        morse_index <= 0;
                        state <= MORSE_START;
                    end
                end

                ASCII_START: begin
                    tx_data <= 8'hB1;
                    tx_start <= 1;
                    next_state <= ASCII_NEXT;
                    state <= WAIT_TX;
                end

                ASCII_NEXT: begin
                    if (ascii_index < ascii_length) begin
                        tx_data <= ascii_message[8*ascii_index +: 8];
                        tx_start <= 1;
                        ascii_index <= ascii_index + 1'b1;
                        next_state <= ASCII_NEXT;
                        state <= WAIT_TX;
                    end else begin
                        state <= ASCII_END;
                    end
                end

                ASCII_END: begin
                    tx_data <= 8'hB2;
                    tx_start <= 1;
                    next_state <= ASCII_FINISH;
                    state <= WAIT_TX;
                end

                ASCII_FINISH: begin
                    ascii_pending <= 0;
                    state <= IDLE;
                end

                MORSE_START: begin
                    tx_data <= 8'hA1;
                    tx_start <= 1;
                    next_state <= MORSE_NEXT;
                    state <= WAIT_TX;
                end

                MORSE_NEXT: begin
                    if (morse_index < pc_length) begin
                        encoder_ascii <= pc_message[morse_index];
                        encoder_start <= 1;
                        state <= MORSE_PATTERN;
                    end else begin
                        state <= MORSE_END;
                    end
                end

                MORSE_PATTERN: begin
                    if (encoder_valid) begin
                        tx_data <= {3'b000, encoder_pattern};
                        length_byte <= {5'b00000, encoder_length};
                    end else begin
                        tx_data <= 0;
                        length_byte <= 7;
                    end
                    tx_start <= 1;
                    next_state <= MORSE_LENGTH;
                    state <= WAIT_TX;
                end

                MORSE_LENGTH: begin
                    tx_data <= length_byte;
                    tx_start <= 1;
                    morse_index <= morse_index + 1'b1;
                    next_state <= MORSE_NEXT;
                    state <= WAIT_TX;
                end

                MORSE_END: begin
                    tx_data <= 8'hA2;
                    tx_start <= 1;
                    next_state <= MORSE_FINISH;
                    state <= WAIT_TX;
                end

                MORSE_FINISH: begin
                    pc_pending <= 0;
                    state <= IDLE;
                end

                WAIT_TX: begin
                    if (tx_done)
                        state <= next_state;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
