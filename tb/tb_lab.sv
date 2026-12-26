`timescale 1ns/1ps
module tb_lab;
    reg clk = 0, reset = 1;
    always #10 clk = ~clk;
    wire passed, failed;
    wire [15:0] led;
    lab_test_top dut (.*);
    initial begin
        repeat (5) @(negedge clk);
        reset = 0;
        repeat (168) @(negedge clk);
        if (passed!==1 || failed!==0 || led!==16'h8807 || dut.sseg_segment_n!==7'h78 ||
            dut.sseg_digit_n!==8'hfe)
            $fatal(1, "lab bench failed");
        $display("PASS Makerchip SV harness with local port declarations, slot 0 / digit 7");
        $finish;
    end
endmodule
