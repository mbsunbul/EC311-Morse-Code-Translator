`timescale 1ns / 1ps

module letter_builder_tb(

    );
    reg clk, rst, dot, dash, clr;
    wire [4:0] pattern;
    wire [2:0] length;

    letter_builder uut(clk, rst, dot, dash, clr, pattern, length);

    always #5 clk = ~clk;

    task press_dot;  begin #10 dot = 1;  #10 dot = 0;  end endtask
    task press_dash; begin #10 dash = 1; #10 dash = 0; end endtask
    task new_letter; begin #10 clr = 1;  #10 clr = 0;  end endtask

    initial
    begin
        $monitor("t=%0t pattern=%b length=%0d", $time, pattern, length);
        clk = 0; rst = 1; dot = 0; dash = 0; clr = 0;
        #20 rst = 0;

        press_dot;
        press_dash;
        new_letter;

        press_dash;
        press_dot;
        press_dot;
        press_dot;
        new_letter;

        press_dash; press_dash; press_dash; press_dash; press_dash;
        press_dot;
        new_letter;

        press_dash; press_dash;
        #10 rst = 1;
        #10 rst = 0;
        #20 $finish;
    end

endmodule
