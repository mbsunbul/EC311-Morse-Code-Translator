`timescale 1ns / 1ps

module morse_project_top_tb;
    localparam CLK_FREQ = 960000;
    localparam BAUD_RATE = 9600;
    localparam BIT_TIME = 1000;

    reg clk, rst;
    reg btnl, btnr, btnu, btnc, btnd;
    reg uart_rx_pin;
    wire uart_tx_pin;
    wire [15:0] led;

    reg [7:0] received [0:255];
    reg [7:0] rx_byte;
    integer rx_count, bit_index;
    integer errors, i, j;
    reg [7:0] letters [0:31];
    reg [4:0] expected_pattern [0:25];
    reg [2:0] expected_length [0:25];

    morse_project_top #(CLK_FREQ, BAUD_RATE, 3) dut (
        clk, rst, btnl, btnr, btnu, btnc, btnd,
        uart_rx_pin, uart_tx_pin, led
    );

    always #5 clk = ~clk;

    always @(negedge uart_tx_pin) begin
        if (!rst) begin
            #(BIT_TIME + BIT_TIME/2);
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                rx_byte[bit_index] = uart_tx_pin;
                #BIT_TIME;
            end
            if (uart_tx_pin !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL: Invalid UART stop bit");
            end
            received[rx_count] = rx_byte;
            rx_count = rx_count + 1;
        end
    end

    task send_byte;
        input [7:0] value;
        integer k;
        begin
            @(negedge clk);
            uart_rx_pin = 0;
            #BIT_TIME;
            for (k = 0; k < 8; k = k + 1) begin
                uart_rx_pin = value[k];
                #BIT_TIME;
            end
            uart_rx_pin = 1;
            #BIT_TIME;
        end
    endtask

    task press;
        input [4:0] buttons;
        begin
            @(negedge clk);
            {btnl, btnr, btnu, btnc, btnd} = buttons;
            repeat (12) @(negedge clk);
            {btnl, btnr, btnu, btnc, btnd} = 0;
            repeat (12) @(negedge clk);
        end
    endtask

    task check_byte;
        input integer position;
        input [7:0] expected;
        begin
            if (received[position] !== expected) begin
                errors = errors + 1;
                $display("FAIL: Byte %0d: expected %h, got %h",
                         position, expected, received[position]);
            end
        end
    endtask

    task wait_bytes;
        input integer count;
        integer ticks;
        begin
            ticks = 0;
            while (rx_count < count && ticks < 1000) begin
                #BIT_TIME;
                ticks = ticks + 1;
            end
            if (rx_count != count) begin
                errors = errors + 1;
                $display("FAIL: Expected %0d total bytes, got %0d", count, rx_count);
            end
            #(2*BIT_TIME);
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        {btnl, btnr, btnu, btnc, btnd} = 0;
        uart_rx_pin = 1;
        rx_count = 0;
        errors = 0;

        expected_pattern[0]=1;  expected_length[0]=2;
        expected_pattern[1]=8;  expected_length[1]=4;
        expected_pattern[2]=10; expected_length[2]=4;
        expected_pattern[3]=4;  expected_length[3]=3;
        expected_pattern[4]=0;  expected_length[4]=1;
        expected_pattern[5]=2;  expected_length[5]=4;
        expected_pattern[6]=6;  expected_length[6]=3;
        expected_pattern[7]=0;  expected_length[7]=4;
        expected_pattern[8]=0;  expected_length[8]=2;
        expected_pattern[9]=7;  expected_length[9]=4;
        expected_pattern[10]=5; expected_length[10]=3;
        expected_pattern[11]=4; expected_length[11]=4;
        expected_pattern[12]=3; expected_length[12]=2;
        expected_pattern[13]=2; expected_length[13]=2;
        expected_pattern[14]=7; expected_length[14]=3;
        expected_pattern[15]=6; expected_length[15]=4;
        expected_pattern[16]=13; expected_length[16]=4;
        expected_pattern[17]=2; expected_length[17]=3;
        expected_pattern[18]=0; expected_length[18]=3;
        expected_pattern[19]=1; expected_length[19]=1;
        expected_pattern[20]=1; expected_length[20]=3;
        expected_pattern[21]=1; expected_length[21]=4;
        expected_pattern[22]=3; expected_length[22]=3;
        expected_pattern[23]=9; expected_length[23]=4;
        expected_pattern[24]=11; expected_length[24]=4;
        expected_pattern[25]=12; expected_length[25]=4;

        for (i = 0; i < 26; i = i + 1)
            letters[i] = 8'h41 + i;
        letters[26] = " ";
        for (i = 27; i < 32; i = i + 1)
            letters[i] = 8'h41 + i - 27;

        #40 rst = 0;
        #40;

        send_byte(8'h02);
        for (i = 0; i < 32; i = i + 1)
            send_byte(letters[i]);
        send_byte(8'h03);

        wait_bytes(66);
        check_byte(0, 8'hA1);
        for (i = 0; i < 32; i = i + 1) begin
            if (letters[i] == " ") begin
                check_byte(2*i+1, 0);
                check_byte(2*i+2, 0);
            end else begin
                j = letters[i] - 8'h41;
                check_byte(2*i+1, {3'b000, expected_pattern[j]});
                check_byte(2*i+2, {5'b00000, expected_length[j]});
            end
        end
        check_byte(65, 8'hA2);

        press(5'b10000); press(5'b10000); press(5'b10000); press(5'b00100);
        press(5'b01000); press(5'b01000); press(5'b01000); press(5'b00100);
        press(5'b10000); press(5'b10000); press(5'b10000); press(5'b00001);
        press(5'b10000); press(5'b10000); press(5'b10000); press(5'b10000); press(5'b00100);
        press(5'b10000); press(5'b10000); press(5'b00010);

        wait_bytes(74);
        check_byte(66, 8'hB1);
        check_byte(67, "S");
        check_byte(68, "O");
        check_byte(69, "S");
        check_byte(70, " ");
        check_byte(71, "H");
        check_byte(72, "I");
        check_byte(73, 8'hB2);
        if (dut.msg_len !== 0 || led[15] !== 0) begin
            errors = errors + 1;
            $display("FAIL: Message did not clear after sending");
        end

        send_byte(8'h02);
        send_byte("A");
        send_byte(8'h03);
        wait_bytes(78);
        check_byte(74, 8'hA1);
        check_byte(75, 8'h01);
        check_byte(76, 8'h02);
        check_byte(77, 8'hA2);

        press(5'b01000); press(5'b00010);
        wait_bytes(81);
        check_byte(78, 8'hB1);
        check_byte(79, "T");
        check_byte(80, 8'hB2);

        if (errors == 0)
            $display("PASS: Bidirectional UART, 32 characters, all letters, spaces, and repeated messages");
        else
            $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
