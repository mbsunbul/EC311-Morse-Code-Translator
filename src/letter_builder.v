`timescale 1ns / 1ps

module letter_builder(
    input clk,
    input rst,
    input dot,
    input dash,
    input clr,
    output [4:0] pattern,
    output [2:0] length
    );

    wire sym, full5, nfull5, add, nclr;
    wire nL1, nL0, i0, i1, i2, c10;
    wire [4:0] pm;
    wire [2:0] lm;
    wire [4:0] pd;
    wire [2:0] ld;

    or  G1(sym, dot, dash);

    not G2(nL1, length[1]);
    and G3(full5, length[2], nL1, length[0]);
    not G4(nfull5, full5);

    and G5(add, sym, nfull5);

    not G6(nclr, clr);

    mux2 MP0(pattern[0], dash,       add, pm[0]);
    mux2 MP1(pattern[1], pattern[0], add, pm[1]);
    mux2 MP2(pattern[2], pattern[1], add, pm[2]);
    mux2 MP3(pattern[3], pattern[2], add, pm[3]);
    mux2 MP4(pattern[4], pattern[3], add, pm[4]);

    and GP0(pd[0], pm[0], nclr);
    and GP1(pd[1], pm[1], nclr);
    and GP2(pd[2], pm[2], nclr);
    and GP3(pd[3], pm[3], nclr);
    and GP4(pd[4], pm[4], nclr);

    dff FP0(clk, rst, pd[0], pattern[0]);
    dff FP1(clk, rst, pd[1], pattern[1]);
    dff FP2(clk, rst, pd[2], pattern[2]);
    dff FP3(clk, rst, pd[3], pattern[3]);
    dff FP4(clk, rst, pd[4], pattern[4]);

    not G7(nL0, length[0]);
    assign i0 = nL0;
    xor G8(i1, length[1], length[0]);
    and G9(c10, length[1], length[0]);
    xor G10(i2, length[2], c10);

    mux2 ML0(length[0], i0, add, lm[0]);
    mux2 ML1(length[1], i1, add, lm[1]);
    mux2 ML2(length[2], i2, add, lm[2]);

    and GL0(ld[0], lm[0], nclr);
    and GL1(ld[1], lm[1], nclr);
    and GL2(ld[2], lm[2], nclr);

    dff FL0(clk, rst, ld[0], length[0]);
    dff FL1(clk, rst, ld[1], length[1]);
    dff FL2(clk, rst, ld[2], length[2]);

endmodule
