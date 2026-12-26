`timescale 1ns/1ps

module sevenseg (
    input  wire [3:0] number,
    output reg  [6:0] seg_n
);
    always @* begin
        case (number)
            0: seg_n = 7'b1000000;
            1: seg_n = 7'b1111001;
            2: seg_n = 7'b0100100;
            3: seg_n = 7'b0110000;
            4: seg_n = 7'b0011001;
            5: seg_n = 7'b0010010;
            6: seg_n = 7'b0000010;
            7: seg_n = 7'b1111000;
            8: seg_n = 7'b0000000;
            9: seg_n = 7'b0010000;
            default: seg_n = 7'b1111111;
        endcase
    end
endmodule

module cnn_board (
    input wire clk, rst, start,
    input wire [3:0] sample_id,
    input wire external_mode,
    input wire [4:0] external_pixel,
    output wire [15:0] led,
    output wire [6:0] seg_n,
    output wire [3:0] digit_n,
    output wire [5:0] pixel_index,
    output wire [2:0] phase,
    output wire win_valid, conv_valid, pool_valid,
    output wire [44:0] window_data,
    output wire [159:0] conv_data,
    output wire [63:0] relu_data, pool_data,
    output wire [6:0] feature_index,
    output wire [3:0] class_index,
    output wire [319:0] scores
);
    wire [319:0] image_bits;
    reg [319:0] pixels;
    reg external_active;
    wire busy, done, ready;
    wire [3:0] prediction;
    wire [4:0] pixel = external_active ? external_pixel : pixels[4:0];
    cnn_image_rom images (
        sample_id,
        image_bits
    );
    always @(posedge clk) begin
        if (rst) external_active <= 0;
        else if (start && !busy) begin
            pixels <= image_bits;
            external_active <= external_mode;
        end else if (ready) pixels <= {5'd0, pixels[319:5]};
    end
    cnn_core core (
        .clk(clk),
        .rst(rst),
        .start(start),
        .pixel_valid(1'b1),
        .pixel(pixel),
        .pixel_ready(ready),
        .pixel_index(pixel_index),
        .busy(busy),
        .done(done),
        .prediction(prediction),
        .scores(scores),
        .phase(phase),
        .win_valid(win_valid),
        .window_data(window_data),
        .conv_valid(conv_valid),
        .conv_data(conv_data),
        .relu_data(relu_data),
        .pool_valid(pool_valid),
        .pool_data(pool_data),
        .feature_index(feature_index),
        .class_index(class_index)
    );
    wire [9:0] one_hot = 10'd1 << prediction;
    assign led = {done, busy, done ? one_hot : 10'd0, done ? prediction : 4'd0};
    assign digit_n = done ? 4'b1110 : 4'b1111;
    sevenseg display (
        done ? prediction : 4'hf,
        seg_n
    );
endmodule
