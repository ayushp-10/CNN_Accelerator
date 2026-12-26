`timescale 1ns/1ps

module edge_top #(
    parameter DEBOUNCE_BITS = 19
) (
    input wire clk,
    input wire [3:0] sw,
    input wire btn_start, btn_reset,
    output wire [15:0] led,
    output wire [6:0] seg_n,
    output wire [3:0] digit,
    output wire dp_n
);
    (* ASYNC_REG = "TRUE" *)reg [1:0] reset_sync = 2'b11;
    (* ASYNC_REG = "TRUE" *)reg [1:0] start_sync = 0;
    (* ASYNC_REG = "TRUE" *) reg [3:0] sw_meta = 0, sw_sync = 0;
    reg [DEBOUNCE_BITS-1:0] count;
    reg stable, pulse;
    wire [3:0] digit_n;
    always @(posedge clk) begin
        reset_sync <= {reset_sync[0], btn_reset};
        start_sync <= {start_sync[0], btn_start};
        sw_meta <= sw;
        sw_sync <= sw_meta;
        pulse <= 0;
        if (reset_sync[1]) begin
            count  <= 0;
            stable <= 0;
        end else if (stable == start_sync[1]) begin
            count <= 0;
        end else if (&count) begin
            count  <= 0;
            stable <= start_sync[1];
            pulse  <= start_sync[1];
        end else count <= count + 1'b1;
    end
    cnn_board demo (
        .clk(clk),
        .rst(reset_sync[1]),
        .start(pulse),
        .sample_id(sw_sync),
        .external_mode(1'b0),
        .external_pixel(5'd0),
        .led(led),
        .seg_n(seg_n),
        .digit_n(digit_n),
        .pixel_index(),
        .phase(),
        .win_valid(),
        .conv_valid(),
        .pool_valid(),
        .window_data(),
        .conv_data(),
        .relu_data(),
        .pool_data(),
        .feature_index(),
        .class_index(),
        .scores()
    );
    assign digit = ~digit_n;
    assign dp_n  = 1'b1;
endmodule
