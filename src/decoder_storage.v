`timescale 1ns / 1ps

module decoder_storage (
    input wire clk, rst,
    input wire [4:0] pattern,
    input wire [2:0] length,
    input wire letter_done, space_out, clear_msg,
    input wire [4:0] rd_addr,
    output reg [7:0] letter,
    output wire [7:0] rd_char,
    output reg [5:0] msg_len,
    output wire full
);
    reg [7:0] mem [0:31];
    integer i;
    assign rd_char = mem[rd_addr];
    assign full = (msg_len == 32);
    always @(*) begin
        letter = "?";
        case ({length, pattern})
            {3'd2, 5'b00001}: letter = "A";
            {3'd4, 5'b01000}: letter = "B";
            {3'd4, 5'b01010}: letter = "C";
            {3'd3, 5'b00100}: letter = "D";
            {3'd1, 5'b00000}: letter = "E";
            {3'd4, 5'b00010}: letter = "F";
            {3'd3, 5'b00110}: letter = "G";
            {3'd4, 5'b00000}: letter = "H";
            {3'd2, 5'b00000}: letter = "I";
            {3'd4, 5'b00111}: letter = "J";
            {3'd3, 5'b00101}: letter = "K";
            {3'd4, 5'b00100}: letter = "L";
            {3'd2, 5'b00011}: letter = "M";
            {3'd2, 5'b00010}: letter = "N";
            {3'd3, 5'b00111}: letter = "O";
            {3'd4, 5'b00110}: letter = "P";
            {3'd4, 5'b01101}: letter = "Q";
            {3'd3, 5'b00010}: letter = "R";
            {3'd3, 5'b00000}: letter = "S";
            {3'd1, 5'b00001}: letter = "T";
            {3'd3, 5'b00001}: letter = "U";
            {3'd4, 5'b00001}: letter = "V";
            {3'd3, 5'b00011}: letter = "W";
            {3'd4, 5'b01001}: letter = "X";
            {3'd4, 5'b01011}: letter = "Y";
            {3'd4, 5'b01100}: letter = "Z";
            {3'd5, 5'b11111}: letter = "0";
            {3'd5, 5'b01111}: letter = "1";
            {3'd5, 5'b00111}: letter = "2";
            {3'd5, 5'b00011}: letter = "3";
            {3'd5, 5'b00001}: letter = "4";
            {3'd5, 5'b00000}: letter = "5";
            {3'd5, 5'b10000}: letter = "6";
            {3'd5, 5'b11000}: letter = "7";
            {3'd5, 5'b11100}: letter = "8";
            {3'd5, 5'b11110}: letter = "9";
            default: letter = "?";
        endcase
    end
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            msg_len <= 0;
            for (i = 0; i < 32; i = i + 1) mem[i] <= 0;
        end else if (clear_msg) begin
            msg_len <= 0;
            for (i = 0; i < 32; i = i + 1) mem[i] <= 0;
        end else if (msg_len < 32) begin
            if (letter_done && length != 0) begin
                mem[msg_len] <= letter;
                if (space_out && msg_len < 31) begin
                    mem[msg_len + 1'b1] <= " ";
                    msg_len <= msg_len + 2'd2;
                end else begin
                    msg_len <= msg_len + 1'b1;
                end
            end else if (space_out) begin
                mem[msg_len] <= " ";
                msg_len <= msg_len + 1'b1;
            end
        end
    end
endmodule
