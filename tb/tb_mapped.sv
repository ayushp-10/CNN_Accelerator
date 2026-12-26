`timescale 1ns/1ps

module tb_mapped;
    reg clk = 0, btn_start = 0, btn_reset = 1;
    reg [3:0] sw = 0;
    wire [15:0] led;
    wire [3:0] digit;
    wire [6:0] seg_n;
    wire dp_n;
    reg [3:0] pred[0:15];
    reg [319:0] gold[0:15];
    integer n;
    edge_top dut (.*);
    always #10 clk = ~clk;
    initial begin
        $readmemh("build/board_pred.hex", pred);
        $readmemh("build/board_scores.hex", gold);
        repeat (8) @(negedge clk);
        btn_reset = 0;
        for (n = 0; n < 16; n = n + 1) begin
            sw = n;
            repeat (16) @(negedge clk);
            btn_start = 1;
            repeat (18) @(negedge clk);
            if (led !== 16'h4000) $fatal(1, "failed to start slot %d", n);
            btn_start = 0;
            repeat (162) @(negedge clk);
            if (led !== {2'b10, 10'd1 << pred[n], pred[n]} || digit !== 1 || dp_n !== 1)
                $fatal(1, "slot %0d bad netlist result %h", n, led);

            if (dut.\demo.scores !== gold[n]) $fatal(1, "score mismatch at slot %0d", n);
            $display("slot %0d matched all 10 scores and LED 0x%04h", n, led);
            $fflush();
        end
        $display("PASS all 16 ROM cases on the mapped xc7 netlist (3-bit simulation debouncer)");
        $finish;
    end
endmodule
