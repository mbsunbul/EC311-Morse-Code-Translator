`timescale 1ns / 1ps

module debouncer #(parameter LIMIT = 32'd1_000_000)(
    input clk,
    input rst,
    input button,
    output reg debounced_button
);
    reg button_meta, button_sync;
    reg [31:0] counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            button_meta <= 0;
            button_sync <= 0;
            counter <= 0;
            debounced_button <= 0;
        end else begin
            button_meta <= button;
            button_sync <= button_meta;

            if (button_sync == debounced_button) begin
                counter <= 0;
            end else if (counter >= LIMIT - 1) begin
                debounced_button <= button_sync;
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end
    end
endmodule
