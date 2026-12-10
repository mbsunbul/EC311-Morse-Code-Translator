`timescale 1ns / 1ps
module morse_encoder (
    input wire [7:0] ascii_char,
    output reg [4:0] morse_pattern,
    output reg [2:0] morse_length,
    output reg valid
);
always @(*) begin
    morse_pattern = 0; morse_length = 0; valid = 1;
    case (ascii_char)
        "A", "a": begin morse_pattern = 5'b00001; morse_length = 3'd2; end
        "B", "b": begin morse_pattern = 5'b01000; morse_length = 3'd4; end
        "C", "c": begin morse_pattern = 5'b01010; morse_length = 3'd4; end
        "D", "d": begin morse_pattern = 5'b00100; morse_length = 3'd3; end
        "E", "e": begin morse_pattern = 5'b00000; morse_length = 3'd1; end
        "F", "f": begin morse_pattern = 5'b00010; morse_length = 3'd4; end
        "G", "g": begin morse_pattern = 5'b00110; morse_length = 3'd3; end
        "H", "h": begin morse_pattern = 5'b00000; morse_length = 3'd4; end
        "I", "i": begin morse_pattern = 5'b00000; morse_length = 3'd2; end
        "J", "j": begin morse_pattern = 5'b00111; morse_length = 3'd4; end
        "K", "k": begin morse_pattern = 5'b00101; morse_length = 3'd3; end
        "L", "l": begin morse_pattern = 5'b00100; morse_length = 3'd4; end
        "M", "m": begin morse_pattern = 5'b00011; morse_length = 3'd2; end
        "N", "n": begin morse_pattern = 5'b00010; morse_length = 3'd2; end
        "O", "o": begin morse_pattern = 5'b00111; morse_length = 3'd3; end
        "P", "p": begin morse_pattern = 5'b00110; morse_length = 3'd4; end
        "Q", "q": begin morse_pattern = 5'b01101; morse_length = 3'd4; end
        "R", "r": begin morse_pattern = 5'b00010; morse_length = 3'd3; end
        "S", "s": begin morse_pattern = 5'b00000; morse_length = 3'd3; end
        "T", "t": begin morse_pattern = 5'b00001; morse_length = 3'd1; end
        "U", "u": begin morse_pattern = 5'b00001; morse_length = 3'd3; end
        "V", "v": begin morse_pattern = 5'b00001; morse_length = 3'd4; end
        "W", "w": begin morse_pattern = 5'b00011; morse_length = 3'd3; end
        "X", "x": begin morse_pattern = 5'b01001; morse_length = 3'd4; end
        "Y", "y": begin morse_pattern = 5'b01011; morse_length = 3'd4; end
        "Z", "z": begin morse_pattern = 5'b01100; morse_length = 3'd4; end
        "0": begin morse_pattern = 5'b11111; morse_length = 3'd5; end
        "1": begin morse_pattern = 5'b01111; morse_length = 3'd5; end
        "2": begin morse_pattern = 5'b00111; morse_length = 3'd5; end
        "3": begin morse_pattern = 5'b00011; morse_length = 3'd5; end
        "4": begin morse_pattern = 5'b00001; morse_length = 3'd5; end
        "5": begin morse_pattern = 5'b00000; morse_length = 3'd5; end
        "6": begin morse_pattern = 5'b10000; morse_length = 3'd5; end
        "7": begin morse_pattern = 5'b11000; morse_length = 3'd5; end
        "8": begin morse_pattern = 5'b11100; morse_length = 3'd5; end
        "9": begin morse_pattern = 5'b11110; morse_length = 3'd5; end
        " ": begin morse_pattern = 0; morse_length = 0; end
        default: begin morse_pattern = 0; morse_length = 0; valid = 0; end
    endcase
end
endmodule
