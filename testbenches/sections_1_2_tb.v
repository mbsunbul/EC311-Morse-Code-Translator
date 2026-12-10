`timescale 1ns / 1ps

module sections_1_2_tb(

    );
    reg clk, rst;
    reg btnl, btnr, btnu, btnc, btnd, send_done;
    reg [4:0] rd_addr;
    integer i, sends, clears;

    wire [4:0] pattern;
    wire [2:0] length;
    wire letter_done, space_out, send_msg, clear_msg, busy;
    wire [15:0] led;

    wire [7:0] letter, rd_char;
    wire [5:0] msg_len;
    wire full;

    section1_input #(20) S1(clk, rst, btnl, btnr, btnu, btnc, btnd, send_done,
                            pattern, length, letter_done, space_out,
                            send_msg, clear_msg, busy, led);

    decoder_storage S2(clk, rst, pattern, length, letter_done, space_out, clear_msg,
                       rd_addr, letter, rd_char, msg_len, full);

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (send_msg)  sends  = sends + 1;
        if (clear_msg) clears = clears + 1;
    end

    task bounce_press_l; begin for (i=0;i<4;i=i+1) begin btnl=~btnl; #30; end btnl=1; #400; btnl=0; #400; end endtask
    task bounce_press_r; begin for (i=0;i<4;i=i+1) begin btnr=~btnr; #30; end btnr=1; #400; btnr=0; #400; end endtask
    task press_u; begin btnu=1; #400; btnu=0; #400; end endtask
    task press_c; begin btnc=1; #400; btnc=0; #400; end endtask
    task press_d; begin btnd=1; #400; btnd=0; #400; end endtask

    task show_message;
    begin
        $write("msg_len=%0d message=\"", msg_len);
        for (i = 0; i < msg_len; i = i + 1) begin
            rd_addr = i;
            #1 $write("%c", rd_char);
        end
        $display("\"");
    end
    endtask

    initial
    begin
        clk = 0; rst = 1; send_done = 0; rd_addr = 0; sends = 0; clears = 0;
        btnl = 0; btnr = 0; btnu = 0; btnc = 0; btnd = 0;
        #20 rst = 0;

        bounce_press_l; bounce_press_l; bounce_press_l;
        $display("While typing S: pattern=%b length=%0d letter=%c LEDs=%b", pattern, length, letter, led);
        press_u;

        bounce_press_r; bounce_press_r; bounce_press_r; press_u;

        bounce_press_l; bounce_press_l; bounce_press_l; press_u;

        press_d;

        bounce_press_l; bounce_press_l; bounce_press_l; bounce_press_l; press_u;

        bounce_press_l; bounce_press_l; press_u;

        $display("Before Enter (expect SOS HI):");
        show_message;

        press_c;
        $display("After Enter: sends=%0d busy=%b (expect 1 and 1)", sends, busy);

        bounce_press_l; press_u;
        $display("Pressed buttons while busy (expect still SOS HI):");
        show_message;

        #10 send_done = 1;
        #10 send_done = 0;
        #40 $display("After send_done: clears=%0d busy=%b (expect 1 and 0)", clears, busy);
        show_message;

        #20 $finish;
    end

endmodule
