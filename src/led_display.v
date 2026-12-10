`timescale 1ns / 1ps

module led_display(
    input [4:0] pattern,
    input [2:0] length,
    input busy,
    output [15:0] led
    );

    wire u0, u1, u2, u3, u4, c10;

    or  G1(u0, length[2], length[1], length[0]);
    or  G2(u1, length[2], length[1]);
    and G3(c10, length[1], length[0]);
    or  G4(u2, length[2], c10);
    assign u3 = length[2];
    and G5(u4, length[2], length[0]);

    assign led[0] = u0;
    assign led[1] = u1;
    assign led[2] = u2;
    assign led[3] = u3;
    assign led[4] = u4;

    and G6(led[8],  pattern[0], u0);
    and G7(led[9],  pattern[1], u1);
    and G8(led[10], pattern[2], u2);
    and G9(led[11], pattern[3], u3);
    and G10(led[12], pattern[4], u4);

    assign led[7:5]   = 3'b000;
    assign led[14:13] = 2'b00;
    assign led[15]    = busy;

endmodule
