`timescale 1ns / 1ps

module morse_nexys4_top(
    input clk,
    input resetn,
    input btnl,
    input btnr,
    input btnu,
    input btnc,
    input btnd,
    input uart_rx_pin,
    output uart_tx_pin,
    output [15:0] led
);
    wire rst;

    assign rst = ~resetn;

    morse_project_top translator (
        .clk(clk),
        .rst(rst),
        .btnl(btnl),
        .btnr(btnr),
        .btnu(btnu),
        .btnc(btnc),
        .btnd(btnd),
        .uart_rx_pin(uart_rx_pin),
        .uart_tx_pin(uart_tx_pin),
        .led(led)
    );
endmodule
