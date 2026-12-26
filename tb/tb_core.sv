`timescale 1ns/1ps
module tb_core;
    localparam NTEST = 360, N = 380;
    reg clk = 0, rst = 1, start = 0, pixel_valid = 0;
    reg [4:0] pixel = 0;
    wire pixel_ready, busy, done, win_valid, conv_valid, pool_valid;
    wire [5:0] pixel_index;
    wire [3:0] prediction, class_index;
    wire [  2:0] phase;
    wire [319:0] scores;
    wire [ 44:0] window_data;
    wire [159:0] conv_data;
    wire [63:0] relu_data, pool_data;
    wire [6:0] feature_index;
    cnn_core dut (.*);
    always #10 clk = ~clk;
    reg [319:0] frame[0:N-1], gold_score[0:N-1];
    reg [ 44:0] gold_win [0:N*36-1];
    reg [159:0] gold_conv[0:N*36-1];
    reg [63:0] gold_relu[0:N*36-1], gold_pool[0:N*9-1];
    reg [3:0] gold_pred[0:N-1], label[0:NTEST-1];
    integer n, w, c, p, ticks, accepted, hits = 0, gaps, j;
    reg [15:0] lfsr = 16'h9af2;
    task run_frame(input integer id, input integer stalls);
        begin
            w = 0;
            c = 0;
            p = 0;
            ticks = 0;
            accepted = 0;
            gaps = 0;
            start = 1;
            pixel_valid = 0;
            @(negedge clk);
            if (busy !== 1 || done !== 0) $fatal(1, "start failed frame %d", id);
            start = 0;
            while (done !== 1'b1) begin
                if (ticks > 400) $fatal(1, "timeout at frame %d", id);
                lfsr = {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
                pixel_valid = pixel_ready && (!stalls || lfsr[1:0] != 0);
                pixel = 5'bx;
                if (pixel_ready) begin
                    if (pixel_index !== accepted[5:0]) $fatal(1, "input index mismatch");
                    if (pixel_valid) begin
                        pixel = frame[id][accepted*5+:5];
                        accepted = accepted + 1;
                    end else gaps = gaps + 1;
                end

                start = (ticks == 19 || ticks == 115);
                @(negedge clk);
                start = 0;
                ticks = ticks + 1;
                if (win_valid) begin
                    if (w >= 36 || window_data !== gold_win[36*id+w])
                        $fatal(1, "frame %0d window %0d", id, w);
                    w = w + 1;
                end
                if (conv_valid) begin
                    if (c >= 36 || conv_data !== gold_conv[36*id+c])
                        $fatal(1, "frame %0d conv %0d", id, c);
                    if (relu_data !== gold_relu[36*id+c]) $fatal(1, "frame %0d ReLU %0d", id, c);
                    c = c + 1;
                end
                if (pool_valid) begin
                    if (p >= 9 || pool_data !== gold_pool[9*id+p])
                        $fatal(1, "frame %0d pool %0d", id, p);
                    p = p + 1;
                end
            end
            if (accepted != 64 || w != 36 || c != 36 || p != 9 || busy !== 0)
                $fatal(1, "event count mismatch at %d", id);
            if (ticks != 154 + gaps) $fatal(1, "latency %d, gaps %d", ticks, gaps);
            if (scores !== gold_score[id] || prediction !== gold_pred[id])
                $fatal(1, "frame %d classification mismatch", id);
            if (id < NTEST && prediction == label[id]) hits = hits + 1;
            repeat (2) begin
                @(negedge clk);
                if (done !== 1 || scores !== gold_score[id] || prediction !== gold_pred[id])
                    $fatal(1, "result changed while idle");
            end
        end
    endtask
    initial begin
        if ($test$plusargs("trace")) begin
            $dumpfile("build/core.vcd");
            $dumpvars(1, tb_core);
        end
        $readmemh("build/frames.hex", frame);
        $readmemh("build/window.hex", gold_win);
        $readmemh("build/conv.hex", gold_conv);
        $readmemh("build/relu.hex", gold_relu);
        $readmemh("build/pool.hex", gold_pool);
        $readmemh("build/scores.hex", gold_score);
        $readmemh("build/pred.hex", gold_pred);
        $readmemh("build/labels.hex", label);
        repeat (3) @(negedge clk);

        for (j = 0; j < 3; j = j + 1) begin
            rst   = 0;
            start = 1;
            @(negedge clk);
            start = 0;
            pixel_valid = 1;
            pixel = 16;
            repeat (j == 0 ? 40 : (j == 1 ? 105 : 150)) @(negedge clk);
            rst = 1;
            @(negedge clk);
            if (busy !== 0 || done !== 0 || pixel_ready !== 0) $fatal(1, "reset failed");
        end
        rst = 0;
        for (n = 0; n < N; n = n + 1) begin
            run_frame(n, n % 3 == 1);
            if (n == 0 && $test$plusargs("trace")) begin
                $display("PASS one traced frame");
                $finish;
            end
        end
        $display("PASS %0d/380 RTL frames, including 20 stress patterns and 127 stalled frames", n);
        $display("PASS every window, conv sum, ReLU, pool, score and prediction vs NumPy");
        $display("PASS 154 clocks from start to done plus input gaps, resets and busy restarts");
        $display("Held-out correct labels %0d/%0d", hits, NTEST);
        $finish;
    end
endmodule
