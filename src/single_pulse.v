`timescale 1ns / 1ps

module single_pulse(
    input clk,
    input rst,
    input button_debounced,
    output pulse
    );

    wire button_trigger, n_trigger;

    dff D1(clk, rst, button_debounced, button_trigger);

    not G1(n_trigger, button_trigger);
    and G2(pulse, button_debounced, n_trigger);

endmodule
