`timescale 1ns/1ps

module cnn_core (
    input wire clk, rst, start,
    input wire pixel_valid,
    input wire [4:0] pixel,
    output wire pixel_ready,
    output reg [5:0] pixel_index,
    output wire busy, done,
    output wire [3:0] prediction,
    output wire [319:0] scores,
    output reg [2:0] phase,
    output wire win_valid,
    output wire [44:0] window_data,
    output wire conv_valid,
    output wire [159:0] conv_data,
    output wire [63:0] relu_data,
    output wire pool_valid,
    output wire [63:0] pool_data,
    output reg [6:0] feature_index,
    output reg [3:0] class_index
);
    localparam IDLE=3'd0, STREAM=3'd1, DRAIN=3'd2, DENSE=3'd3,
               FLUSH=3'd4, PICK=3'd5, RESULT=3'd6;
    assign pixel_ready = (phase == STREAM);
    assign busy = (phase != IDLE) && (phase != RESULT);
    assign done = (phase == RESULT);
    wire accept = pixel_ready && pixel_valid;
    wire kick = start && !busy;
    wire [575:0] kernels;
    wire [159:0] offsets;
    wire [319:0] fc_bias;
    wire [79:0] weights;
    wire [7:0] feature;
    reg [3:0] pool_index;
    cnn_parameters params (
        kernels,
        offsets,
        fc_bias
    );
    window3x3 window_unit (
        clk,
        rst,
        kick,
        accept,
        pixel,
        pixel_index,
        win_valid,
        window_data
    );
    conv_bank8 bank (
        clk,
        rst,
        kick,
        win_valid,
        window_data,
        kernels,
        offsets,
        conv_valid,
        conv_data
    );
    relu8 activation (
        conv_data,
        relu_data
    );
    maxpool2x2 pool (
        clk,
        rst,
        kick,
        conv_valid,
        relu_data,
        pool_valid,
        pool_data
    );
    feature_store flatten (
        clk,
        pool_valid,
        pool_index,
        pool_data,
        feature_index,
        feature
    );
    cnn_fc_rom weight_rom (
        feature_index,
        weights
    );
    dense10 fc (
        clk,
        rst,
        kick,
        phase == DENSE,
        feature,
        weights,
        fc_bias,
        scores
    );
    argmax10 pick (
        clk,
        rst,
        kick,
        phase == PICK,
        class_index,
        scores,
        prediction
    );

    always @(posedge clk) begin
        if (rst || kick) begin
            phase <= rst ? IDLE : STREAM;
            pixel_index <= 0;
            pool_index <= 0;
            feature_index <= 0;
            class_index <= 0;
        end else begin
            if (pool_valid && pool_index != 8) pool_index <= pool_index + 1'b1;
            case (phase)
                IDLE, RESULT: phase <= phase;
                STREAM:
                if (accept) begin
                    if (pixel_index == 63) phase <= DRAIN;
                    else pixel_index <= pixel_index + 1'b1;
                end
                DRAIN: if (pool_valid && pool_index == 8) phase <= DENSE;
                DENSE:
                if (feature_index == 71) phase <= FLUSH;
                else feature_index <= feature_index + 1'b1;
                FLUSH: phase <= PICK;
                PICK:
                if (class_index == 9) phase <= RESULT;
                else class_index <= class_index + 1'b1;
                default: phase <= IDLE;
            endcase
        end
    end
endmodule
