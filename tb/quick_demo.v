`timescale 1ns/1ps

module quick_demo;
    reg clk = 0, rst = 1, start = 0;
    reg  [ 3:0] sample_id = 0;
    wire [15:0] led;
    wire [ 6:0] seg_n;
    wire [ 3:0] digit_n;
    wire [ 2:0] phase;
    wire win_valid, conv_valid, pool_valid;
    wire [63:0] relu_data, pool_data;
    wire [319:0] scores;
    always #10 clk = ~clk;
    cnn_board dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sample_id(sample_id),
        .external_mode(1'b0),
        .external_pixel(5'd0),
        .led(led),
        .seg_n(seg_n),
        .digit_n(digit_n),
        .phase(phase),
        .win_valid(win_valid),
        .conv_valid(conv_valid),
        .pool_valid(pool_valid),
        .relu_data(relu_data),
        .pool_data(pool_data),
        .scores(scores),
        .pixel_index(),
        .window_data(),
        .conv_data(),
        .feature_index(),
        .class_index()
    );
    task test_image;
        input [3:0] slot;
        input [15:0] expected;
        begin
            sample_id = slot;
            start = 1;
            @(negedge clk);
            start = 0;
            repeat (154) @(negedge clk);
            if (led !== expected) begin
                $display("FAIL slot %0d expected %h observed %h", slot, expected, led);
                $finish;
            end
            $display("PASS slot %0d predicted %0d LED 0x%04h", slot, led[3:0], led);
        end
    endtask
    initial begin
        if ($test$plusargs("trace")) begin
            $dumpfile("quick_demo.vcd");
            $dumpvars(1, quick_demo);
        end
        repeat (3) @(negedge clk);
        rst = 0;
        test_image(0, 16'h8807);
        test_image(1, 16'h8042);
        test_image(2, 16'h8010);
        $display("PASS quick demo");
        $finish;
    end
endmodule
