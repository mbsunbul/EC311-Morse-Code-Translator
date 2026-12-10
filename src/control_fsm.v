`timescale 1ns / 1ps

module control_fsm(
    input clk,
    input rst,
    input enter,
    input send_done,
    output typing,
    output send_msg,
    output busy,
    output clear_msg,
    output [1:0] state
    );

    wire S1, S0, nS1, nS0;
    wire N1, N0, a1, a2;

    not G1(nS1, S1);
    not G2(nS0, S0);

    xor G3(N1, S1, S0);
    and G4(a1, nS1, nS0, enter);
    and G5(a2, S1, nS0, send_done);
    or  G6(N0, a1, a2);

    dff F1(clk, rst, N1, S1);
    dff F0(clk, rst, N0, S0);

    and G7(typing,    nS1, nS0);
    and G8(send_msg,  nS1, S0);
    and G9(busy,      S1,  nS0);
    and G10(clear_msg, S1, S0);

    assign state = {S1, S0};

endmodule
