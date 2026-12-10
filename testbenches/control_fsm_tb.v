`timescale 1ns / 1ps

module control_fsm_tb(

    );
    reg clk, rst, enter, send_done;
    wire typing, send_msg, busy, clear_msg;
    wire [1:0] state;

    control_fsm uut(clk, rst, enter, send_done,
                    typing, send_msg, busy, clear_msg, state);

    always #5 clk = ~clk;

    initial
    begin
        $monitor("t=%0t state=%b enter=%b send_done=%b | typing=%b send_msg=%b busy=%b clear_msg=%b",
                 $time, state, enter, send_done, typing, send_msg, busy, clear_msg);
        clk = 0; rst = 1; enter = 0; send_done = 0;
        #20 rst = 0;

        #20 enter = 1;
        #10 enter = 0;
        #50 ;
        send_done = 1;
        #10 send_done = 0;
        #40 ;

        enter = 1; #10 enter = 0;
        #20 rst = 1;
        #10 rst = 0;
        #20 $finish;
    end

endmodule
