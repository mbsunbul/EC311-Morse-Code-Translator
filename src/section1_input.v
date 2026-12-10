`timescale 1ns / 1ps

module section1_input #(parameter LIMIT = 32'd1_000_000)(
    input clk,
    input rst,
    input btnl,
    input btnr,
    input btnu,
    input btnc,
    input btnd,
    input send_done,
    output [4:0] pattern,
    output [2:0] length,
    output letter_done,
    output space_out,
    output send_msg,
    output clear_msg,
    output busy,
    output [15:0] led
    );

    wire dot, dash, next_letter, enter, space;
    wire typing, dot_ok, dash_ok, enter_ok, clr;
    wire [1:0] state;

    button_input #(LIMIT) BI(clk, rst, btnl, btnr, btnu, btnc, btnd,
                             dot, dash, next_letter, enter, space);

    control_fsm FSM(clk, rst, enter_ok, send_done,
                    typing, send_msg, busy, clear_msg, state);

    and G1(dot_ok,      dot,         typing);
    and G2(dash_ok,     dash,        typing);
    assign letter_done = typing && (next_letter || enter || space);
    and G4(space_out,   space,       typing);
    and G5(enter_ok,    enter,       typing);

    or  G6(clr, letter_done, clear_msg);

    letter_builder LB(clk, rst, dot_ok, dash_ok, clr, pattern, length);

    led_display LD(pattern, length, busy, led);

endmodule
