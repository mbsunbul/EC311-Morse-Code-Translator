`timescale 1ns / 1ps

module morse_project_top #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600,
    parameter DEBOUNCE_LIMIT = 1000000
)(
    input wire clk,
    input wire rst,
    input wire btnl, btnr, btnu, btnc, btnd,
    input wire uart_rx_pin,
    output wire uart_tx_pin,
    output wire [15:0] led
);
    wire [4:0] pattern;
    wire [2:0] length;
    wire letter_done, space_out, send_msg, clear_msg;
    wire button_busy, send_done;
    wire [7:0] decoded_letter, rd_char;
    wire [5:0] msg_len;
    wire full;
    wire [4:0] rd_addr;

    section1_input #(.LIMIT(DEBOUNCE_LIMIT)) buttons (
        .clk(clk), .rst(rst),
        .btnl(btnl), .btnr(btnr), .btnu(btnu), .btnc(btnc), .btnd(btnd),
        .send_done(send_done), .pattern(pattern), .length(length),
        .letter_done(letter_done), .space_out(space_out),
        .send_msg(send_msg), .clear_msg(clear_msg),
        .busy(button_busy), .led(led)
    );

    decoder_storage storage (
        .clk(clk), .rst(rst), .pattern(pattern), .length(length),
        .letter_done(letter_done), .space_out(space_out),
        .clear_msg(clear_msg), .rd_addr(rd_addr),
        .letter(decoded_letter), .rd_char(rd_char),
        .msg_len(msg_len), .full(full)
    );

    wire [7:0] encoder_ascii;
    wire encoder_start;
    wire [4:0] encoder_pattern;
    wire [2:0] encoder_length;
    wire encoder_valid;

    morse_encoder encoder (
        .ascii_char(encoder_ascii),
        .morse_pattern(encoder_pattern),
        .morse_length(encoder_length),
        .valid(encoder_valid)
    );

    localparam CAP_IDLE = 3'd0, CAP_READ = 3'd1,
               CAP_SEND = 3'd2, CAP_WAIT_BUSY = 3'd3,
               CAP_WAIT_DONE = 3'd4, CAP_FINISH = 3'd5;
    reg [2:0] cap_state;
    reg [5:0] cap_index;
    reg [5:0] captured_length;
    reg [255:0] packed_message;
    reg bridge_send;
    reg done_pulse;
    wire bridge_busy;

    assign rd_addr = cap_index[4:0];
    assign send_done = done_pulse;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cap_state <= CAP_IDLE;
            cap_index <= 0;
            captured_length <= 0;
            packed_message <= 0;
            bridge_send <= 0;
            done_pulse <= 0;
        end else begin
            bridge_send <= 0;
            done_pulse <= 0;
            case (cap_state)
                CAP_IDLE: if (send_msg) begin
                    captured_length <= (msg_len > 32) ? 6'd32 : msg_len;
                    packed_message <= 0;
                    cap_index <= 0;
                    cap_state <= CAP_READ;
                end
                CAP_READ: begin
                    if (cap_index < captured_length) begin
                        packed_message[8*cap_index +: 8] <= rd_char;
                        cap_index <= cap_index + 1'b1;
                    end else begin
                        cap_state <= CAP_SEND;
                    end
                end
                CAP_SEND: begin
                    bridge_send <= 1;
                    cap_state <= CAP_WAIT_BUSY;
                end
                CAP_WAIT_BUSY: if (bridge_busy) cap_state <= CAP_WAIT_DONE;
                CAP_WAIT_DONE: if (!bridge_busy) cap_state <= CAP_FINISH;
                CAP_FINISH: begin
                    done_pulse <= 1;
                    cap_state <= CAP_IDLE;
                end
                default: cap_state <= CAP_IDLE;
            endcase
        end
    end

    part3_uart_bridge #(
        .CLK_FREQ(CLK_FREQ), .BAUD_RATE(BAUD_RATE), .MAX_CHARS(32)
    ) uart_bridge (
        .clk(clk), .reset(rst),
        .uart_rx_pin(uart_rx_pin), .uart_tx_pin(uart_tx_pin),
        .send(bridge_send), .message(packed_message),
        .message_length({2'b00, captured_length}),
        .encoder_ascii(encoder_ascii), .encoder_start(encoder_start),
        .encoder_pattern(encoder_pattern),
        .encoder_length(encoder_length), .encoder_valid(encoder_valid),
        .busy(bridge_busy)
    );
endmodule
