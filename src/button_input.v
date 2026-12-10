`timescale 1ns / 1ps

module button_input #(parameter LIMIT = 32'd1_000_000)(
    input clk,
    input rst,
    input btnl,
    input btnr,
    input btnu,
    input btnc,
    input btnd,
    output dot,
    output dash,
    output next_letter,
    output enter,
    output space
    );

    wire l_clean, r_clean, u_clean, c_clean, d_clean;

    debouncer #(LIMIT) DBL(clk, rst, btnl, l_clean);
    debouncer #(LIMIT) DBR(clk, rst, btnr, r_clean);
    debouncer #(LIMIT) DBU(clk, rst, btnu, u_clean);
    debouncer #(LIMIT) DBC(clk, rst, btnc, c_clean);
    debouncer #(LIMIT) DBD(clk, rst, btnd, d_clean);

    single_pulse SPL(clk, rst, l_clean, dot);
    single_pulse SPR(clk, rst, r_clean, dash);
    single_pulse SPU(clk, rst, u_clean, next_letter);
    single_pulse SPC(clk, rst, c_clean, enter);
    single_pulse SPD(clk, rst, d_clean, space);

endmodule
