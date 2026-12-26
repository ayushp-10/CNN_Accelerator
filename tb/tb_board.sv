`timescale 1ns/1ps
module tb_board;
    reg clk = 0, rst = 1, start = 0, btn_start = 0;
    reg [3:0] sample_id = 0;
    wire [15:0] led, hw_led;
    wire [3:0] digit_n, digit;
    wire [6:0] seg_n, hw_seg;
    wire dp_n;
    wire [319:0] scores;
    reg [3:0] expected[0:15];
    reg [319:0] gold[0:15];
    reg [6:0] glyph[0:9];
    integer i, cycles;
    always #10 clk = ~clk;
    cnn_board virtual_board (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sample_id(sample_id),
        .external_mode(1'b0),
        .external_pixel(5'd0),
        .led(led),
        .digit_n(digit_n),
        .seg_n(seg_n),
        .scores(scores)
    );
    edge_top #(
        .DEBOUNCE_BITS(3)
    ) hw (
        .clk(clk),
        .btn_reset(rst),
        .btn_start(btn_start),
        .sw(sample_id),
        .led(hw_led),
        .seg_n(hw_seg),
        .digit(digit),
        .dp_n(dp_n)
    );
    initial begin
        $readmemh("build/board_pred.hex", expected);
        $readmemh("build/board_scores.hex", gold);
        {glyph[0],glyph[1],glyph[2],glyph[3],glyph[4],glyph[5],glyph[6],glyph[7],glyph[8],glyph[9]}
            = {
            7'h40, 7'h79, 7'h24, 7'h30, 7'h19, 7'h12, 7'h02, 7'h78, 7'h00, 7'h10
        };
        repeat (5) @(negedge clk);
        rst = 0;
        btn_start = 1;
        repeat (3) @(negedge clk);
        btn_start = 0;
        repeat (12) @(negedge clk);
        if (hw_led !== 0) $fatal(1, "button bounce");
        for (i = 0; i < 16; i = i + 1) begin
            sample_id = i;
            repeat (14) @(negedge clk);
            start = 1;
            btn_start = 1;
            @(negedge clk);
            start = 0;
            if (led !== 16'h4000 || digit_n !== 15) $fatal(1, "start/blank");
            for (cycles = 1; cycles <= 154; cycles = cycles + 1) begin
                if (cycles == 24) sample_id = ~sample_id;
                @(negedge clk);
                if (cycles < 154 && led !== 16'h4000) $fatal(1, "early done");
            end
            if (led !== {2'b10, 10'd1 << expected[i], expected[i]} || scores !== gold[i])
                $fatal(1, "slot %0d got %h", i, led);
            if (digit_n !== 4'he || seg_n !== glyph[expected[i]]) $fatal(1, "display");
            repeat (25) @(negedge clk);
            if (hw_led !== led || hw_seg !== seg_n || digit !== 1 || dp_n !== 1)
                $fatal(1, "hardware front end slot %0d", i);
            $display("slot %02d  class %0d  LED 0x%04h", i, led[3:0], led);
            btn_start = 0;
        end
        $display(
            "PASS all 16 ROM slots, scores, LEDs, seven-segment, switch latching and debounce");
        $finish;
    end
endmodule
