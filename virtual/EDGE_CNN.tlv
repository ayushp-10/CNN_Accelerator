\m5_TLV_version 1d: tl-x.org
\m5
   use(m5-1.0)
\SV
   // Virtual FPGA Lab
   //
   // MIT License
   //
   // Copyright (c) 2021 Bala Dhinesh
   //
   // Permission is hereby granted, free of charge, to any person obtaining a copy
   // of this software and associated documentation files (the "Software"), to deal
   // in the Software without restriction, including without limitation the rights
   // to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
   // copies of the Software, and to permit persons to whom the Software is
   // furnished to do so, subject to the following conditions:
   //
   // The above copyright notice and this permission notice shall be included in all
   // copies or substantial portions of the Software.
   //
   // THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
   // IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
   // FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
   // AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
   // LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
   // OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
   // SOFTWARE.
   m4_include_lib(['https://raw.githubusercontent.com/os-fpga/Virtual-FPGA-Lab/2d5d6c2daca94465a2d31f4acc32a825f9f1c42c/tlv_lib/fpga_includes.tlv'])
   m5_lab()

   localparam [3:0] DEMO_SLOT = 4'd0;
   reg started;
   reg [8:0] elapsed;
   wire [3:0] active_digits_n;
   always @(posedge clk) begin
      if (reset) begin
         started <= 0;
         elapsed <= 0;
      end else begin
         started <= 1;
         if (elapsed < 9'd300) elapsed <= elapsed + 1'b1;
      end
   end
   assign slideswitch = {12'd0,DEMO_SLOT};
   assign push = {reset,3'd0,!reset && !started};
   assign sseg_digit_n = {4'hf,active_digits_n};
   assign sseg_decimal_point_n = 1'b1;
   cnn_board uut(.clk(clk),.rst(reset),.start(push[0]),
      .sample_id(slideswitch[3:0]),.external_mode(1'b0),.external_pixel(5'd0),
      .led(led),.seg_n(sseg_segment_n),.digit_n(active_digits_n),
      .pixel_index(),.phase(),.win_valid(),.conv_valid(),.pool_valid(),
      .window_data(),.conv_data(),.relu_data(),.pool_data(),
      .feature_index(),.class_index(),.scores());
   assign passed = !reset && (elapsed >= 9'd168) && led[15];
   assign failed = !reset && (elapsed >= 9'd180) && !led[15];

\TLV cnn_status(/_fpga)
   $running = *led[14];
   $complete = *led[15];
   $prediction[3:0] = *led[3:0];
\TLV
   /board
      m5+board(/board, /fpga, 2, *, ['top: 0, left: 0, width: 3108, height: 2640'], cnn_status)
\SV
   endmodule


module cnn_parameters (
    output wire [575:0] kernels,
    output wire [159:0] offsets,
    output wire [319:0] fc_bias
);
    assign kernels = 576'hf5b0db0babcf6a555c2d2d011257bb523eecb4ebe2df65f75e134732f31abb602188581e2f613ada1575ef8105fbf8104a1a511d234a7028fda281babfe03dc91a67235df64af4ce;
    assign offsets = 160'h001e6ffe0c00046ffe81fffd3ffdaa0042ffffb7;
    assign fc_bias = 320'h000001d70000003effffff2c00000193fffffedffffffe56fffffeeeffffffc100000267fffffff3;
endmodule

module cnn_fc_rom (
    input  wire [ 6:0] addr,
    output wire [79:0] data
);
    function [79:0] lookup;
        input [6:0] address;
        begin
            case (address)
                7'd0: lookup = 80'h10fef9f1fcfd160ee81a;
                7'd1: lookup = 80'hceeef734c20d15e72b14;
                7'd2: lookup = 80'h17e00eeefce00e160a05;
                7'd3: lookup = 80'h1b33d8fed41c120aca00;
                7'd4: lookup = 80'h1916d7e5f12bf60ac5ea;
                7'd5: lookup = 80'hf1042e0a08e8220ac216;
                7'd6: lookup = 80'h1911ff0d1af0e7eef508;
                7'd7: lookup = 80'h0e1118f309d01ffceaee;
                7'd8: lookup = 80'hedfcf014fd13f8e90a06;
                7'd9: lookup = 80'hc8e0f93d14151acf28d6;
                7'd10: lookup = 80'h07fb15ed12de060b080f;
                7'd11: lookup = 80'hf819f7082403a4df29f5;
                7'd12: lookup = 80'h0eddf512dd19f3feea1f;
                7'd13: lookup = 80'hef0ff7dc25e11c041f13;
                7'd14: lookup = 80'hffe9fbf300ee0d092ffc;
                7'd15: lookup = 80'hdbec30d20e87201dd72a;
                7'd16: lookup = 80'h1a10e8d9e20e0ffa1bd1;
                7'd17: lookup = 80'ha7e00112284508f2febe;
                7'd18: lookup = 80'hf9ef11dc01f10f0418f2;
                7'd19: lookup = 80'h0e1a04e6c8f20a04fd38;
                7'd20: lookup = 80'h28fb01d4e2ff03f4080a;
                7'd21: lookup = 80'h0b0a10e120d8fee5e70b;
                7'd22: lookup = 80'h261100ddf1e9f0e9ff13;
                7'd23: lookup = 80'hc9e2081e60c317e4b8e6;
                7'd24: lookup = 80'he8f215e9ff12fce32612;
                7'd25: lookup = 80'hd32322e0e9cd0628f1c1;
                7'd26: lookup = 80'h18fce3121e05f6df1afa;
                7'd27: lookup = 80'h02dc15ed280de70fe414;
                7'd28: lookup = 80'h1e0be6ee1a43bde4be22;
                7'd29: lookup = 80'he9e418e91918defa110b;
                7'd30: lookup = 80'h0304fc001006d9c4250f;
                7'd31: lookup = 80'h1520f7e905f2e4ff12e5;
                7'd32: lookup = 80'hfb1d1012e4041c18f8be;
                7'd33: lookup = 80'hacc0f816d316f135fa12;
                7'd34: lookup = 80'h09faf41726f4e4e618e3;
                7'd35: lookup = 80'h302cdf23ff11efc5d8f3;
                7'd36: lookup = 80'hda28f9fdf11917d9fe0b;
                7'd37: lookup = 80'h3026f4fbf7e2f1e8e8e1;
                7'd38: lookup = 80'h011614ebe30116052acd;
                7'd39: lookup = 80'h1ddce2f51decdc08f107;
                7'd40: lookup = 80'hf11f07f5e921f2ffe0fa;
                7'd41: lookup = 80'hf42ee3e8c6ff2d24ccc8;
                7'd42: lookup = 80'h09dd11eeeb0b01ff0afa;
                7'd43: lookup = 80'he5ed0a271eec1fee09f4;
                7'd44: lookup = 80'h07050bfce11efce511eb;
                7'd45: lookup = 80'h16e31eebdbffe4050af6;
                7'd46: lookup = 80'h17f81af5fc17bdfbea21;
                7'd47: lookup = 80'h3f170e21b7f3ef11a4e8;
                7'd48: lookup = 80'hcc120115f119e024fdf4;
                7'd49: lookup = 80'h3ad80a9421083a08ced2;
                7'd50: lookup = 80'hd9dc1301f438e62e0cf5;
                7'd51: lookup = 80'h43c9d1c72c303220b1fe;
                7'd52: lookup = 80'h0c3eca13ea15f1afb428;
                7'd53: lookup = 80'he226fa16e902ea07ea00;
                7'd54: lookup = 80'hdc01ff2e0e08d2210014;
                7'd55: lookup = 80'h2be20114040cf0f4f303;
                7'd56: lookup = 80'h03f10edf1b050d0af40e;
                7'd57: lookup = 80'hfdd924de30cfd11fd32b;
                7'd58: lookup = 80'hd712fc03e513d0191307;
                7'd59: lookup = 80'hfae7cf10f3e30a01000f;
                7'd60: lookup = 80'hd51bfc0cd4ebfc20050c;
                7'd61: lookup = 80'hd5141cf50037cb05edfc;
                7'd62: lookup = 80'hd1f00007ff170c123be3;
                7'd63: lookup = 80'h27effbf4f91d44ccefc4;
                7'd64: lookup = 80'hf614c7160ad12721d309;
                7'd65: lookup = 80'h22a43baefd38a2481607;
                7'd66: lookup = 80'hf3fcfb0101130ef92501;
                7'd67: lookup = 80'h0c089a1bd8c4254222e8;
                7'd68: lookup = 80'hf809d614fff6160213f8;
                7'd69: lookup = 80'hf129191e13ff19d5ad11;
                7'd70: lookup = 80'hed18e92dfde91ceae61b;
                7'd71: lookup = 80'h05b14c051c3de3c48a07;
                default: lookup = 80'd0;
            endcase
        end
    endfunction
    assign data = lookup(addr);
endmodule

module cnn_image_rom (
    input  wire [  3:0] addr,
    output wire [319:0] data
);
    function [319:0] lookup;
        input [3:0] address;
        begin
            case (address)
                4'd0:
                lookup = 320'h00000228000000039800004827988000190724400002d10000000ea01c20011e4238000b98d81800;
                4'd1:
                lookup = 320'h00d0b7b840042108342001caa8100000008780000000a58c20000086a9a0000067c140000017c060;
                4'd2:
                lookup = 320'h0000a69000001107b800001c202880010e00248001480018a00192002c40001cc7a8000009081000;
                4'd3:
                lookup = 320'h0000a00000001060000000da10000001d6139800016108406000dab83840029097140001dc908000;
                4'd4:
                lookup = 320'h00110000000018800000005e50000001e10841200290763840038426900002008500000000a00000;
                4'd5:
                lookup = 320'h00009688000000182800000008400000001840000000a834000000c8300000010828000002c80c00;
                4'd6:
                lookup = 320'h0002d78c000008d1b8000002f1b0a00000c6bc4000950804000110a814000008e820000002d68800;
                4'd7:
                lookup = 320'h0009072000005e20b8c001560000200210001000011ec740800002414000000602b00000d8e62000;
                4'd8:
                lookup = 320'h015d0824000398109c00035840000000d5058000000b058000001ad010a0001ec4bda0000f082400;
                4'd9:
                lookup = 320'h011d060400031885b420025641408000170840e000002440600000034000000006a8000000a68800;
                4'd10:
                lookup = 320'h000ac7b80001a1084000025636300000005810000000e500000009010c40000907c1800004f82c40;
                4'd11:
                lookup = 320'h004866bc4002e108300000908810000000b600000003038420000902ad600000f6c0e0000026bc40;
                4'd12:
                lookup = 320'h0260e180000394579c000396582800015b07b40000000628000000279c000000b704000006d30000;
                4'd13:
                lookup = 320'h00006840400000c68c00000104800000010500000000882000000016c0a0004886410013e1083440;
                4'd14:
                lookup = 320'h000287ac000017030400019c20900001e0c84060001b06c0c00000034040001086b8000021072000;
                4'd15:
                lookup = 320'h0000d580000000c700000000d7000001190838800260f541800098b6c0c00000a814000000d60000;
                default: lookup = 320'd0;
            endcase
        end
    endfunction
    assign data = lookup(addr);
endmodule


module window3x3 (
    input wire clk, rst, clear, accept,
    input wire [4:0] pixel,
    input wire [5:0] index,
    output reg valid,
    output reg [44:0] taps
);
    wire [2:0] col = index[2:0];
    wire [2:0] row = index[5:3];
    reg [4:0] line1[0:7];
    reg [4:0] line2[0:7];
    reg [4:0] a0, a1, b0, b1, c0, c1;
    always @(posedge clk) begin
        if (rst || clear) begin
            valid <= 1'b0;
        end else begin
            valid <= accept && (col >= 2) && (row >= 2);
            if (accept) begin
                line1[col] <= pixel;
                line2[col] <= line1[col];
                a0 <= a1;
                a1 <= line2[col];
                b0 <= b1;
                b1 <= line1[col];
                c0 <= c1;
                c1 <= pixel;

                taps <= {pixel, c1, c0, line1[col], b1, b0, line2[col], a1, a0};
            end
        end
    end
endmodule


module mac9 (
    input wire clk,
    input wire [44:0] taps,
    input wire [71:0] weights,
    input wire signed [19:0] bias,
    output reg signed [19:0] result
);
    reg signed [13:0] product [0:8];
    reg signed [19:0] pair_sum[0:4];
    reg signed [19:0] quarter [0:2];
    reg signed [19:0] half_sum, tail;
    function signed [19:0] extend14;
        input signed [13:0] x;
        begin
            extend14 = {{6{x[13]}}, x};
        end
    endfunction
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : mult
            wire signed [5:0] x = {1'b0, taps[5*i+:5]};
            wire signed [7:0] k = weights[8*i+:8];
            always @(posedge clk) product[i] <= x * k;
        end
        for (i = 0; i < 4; i = i + 1) begin : pairs
            always @(posedge clk) pair_sum[i] <= extend14(product[2*i]) + extend14(product[2*i+1]);
        end
    endgenerate
    always @(posedge clk) begin
        pair_sum[4] <= extend14(product[8]) + bias;
        quarter[0] <= pair_sum[0] + pair_sum[1];
        quarter[1] <= pair_sum[2] + pair_sum[3];
        quarter[2] <= pair_sum[4];
        half_sum <= quarter[0] + quarter[1];
        tail <= quarter[2];
        result <= half_sum + tail;
    end
endmodule

module conv_bank8 (
    input wire clk, rst, clear, valid_in,
    input wire [44:0] taps,
    input wire [575:0] kernels,
    input wire [159:0] offsets,
    output wire valid_out,
    output wire [159:0] sums
);
    reg [4:0] tag;
    always @(posedge clk)
        if (rst || clear) tag <= 0;
        else tag <= {tag[3:0], valid_in};
    assign valid_out = tag[4];
    genvar f;
    generate
        for (f = 0; f < 8; f = f + 1) begin : filter
            mac9 mac (
                clk,
                taps,
                kernels[72*f+:72],
                offsets[20*f+:20],
                sums[20*f+:20]
            );
        end
    endgenerate
endmodule


module relu8 (
    input  wire [159:0] sums,
    output wire [ 63:0] activations
);
    genvar f;
    generate
        for (f = 0; f < 8; f = f + 1) begin : channel
            wire signed [19:0] x = sums[f*20+:20];
            wire [19:0] rounded = x + 20'd8;
            assign activations[f*8+:8] = x[19] ? 8'd0 : (|rounded[19:12]) ? 8'd255 : rounded[11:4];
        end
    endgenerate
endmodule

module vmax8 (
    input  wire [63:0] x, y,
    output wire [63:0] z
);
    genvar k;
    generate
        for (k = 0; k < 8; k = k + 1) begin : channel
            wire [7:0] a = x[k*8+:8];
            wire [7:0] b = y[k*8+:8];
            assign z[k*8+:8] = (a > b) ? a : b;
        end
    endgenerate
endmodule

module maxpool2x2 (
    input wire clk, rst, clear, valid_in,
    input wire [63:0] features,
    output reg valid_out,
    output reg [63:0] pooled
);
    reg [2:0] col;
    reg odd_row;
    reg [63:0] left;
    reg [63:0] previous[0:2];
    wire [63:0] pair_max, block_max;
    vmax8 horizontal (
        left,
        features,
        pair_max
    );
    vmax8 vertical (
        previous[col[2:1]],
        pair_max,
        block_max
    );
    always @(posedge clk) begin
        if (rst || clear) begin
            col <= 0;
            odd_row <= 0;
            valid_out <= 0;
        end else begin
            valid_out <= valid_in && odd_row && col[0];
            if (valid_in) begin
                if (!col[0]) left <= features;
                else if (!odd_row) previous[col[2:1]] <= pair_max;
                else pooled <= block_max;
                if (col == 5) begin
                    col <= 0;
                    odd_row <= !odd_row;
                end else col <= col + 1'b1;
            end
        end
    end
endmodule


module feature_store (
    input wire clk, wr_en,
    input wire [3:0] wr_index,
    input wire [63:0] wr_data,
    input wire [6:0] rd_index,
    output wire [7:0] value
);
    reg [63:0] cells[0:8];
    always @(posedge clk) if (wr_en) cells[wr_index] <= wr_data;
    wire [63:0] group_data = cells[rd_index[6:3]];
    assign value = group_data[rd_index[2:0]*8+:8];
endmodule

module dense10 (
    input wire clk, rst, clear, enable,
    input wire [7:0] feature,
    input wire [79:0] weights,
    input wire [319:0] biases,
    output wire [319:0] scores
);
    reg product_valid;
    always @(posedge clk)
        if (rst || clear) product_valid <= 0;
        else product_valid <= enable;
    genvar c;
    generate
        for (c = 0; c < 10; c = c + 1) begin : lane
            wire signed [ 8:0] x = {1'b0, feature};
            wire signed [ 7:0] w = weights[c*8+:8];
            reg signed  [16:0] product;
            reg signed  [31:0] total;
            always @(posedge clk) begin
                if (enable) product <= x * w;
                if (rst || clear) total <= biases[c*32+:32];
                else if (product_valid) total <= total + $signed({{15{product[16]}}, product});
            end
            assign scores[c*32+:32] = total;
        end
    endgenerate
endmodule

module argmax10 (
    input wire clk, rst, clear, enable,
    input wire [3:0] class_index,
    input wire [319:0] scores,
    output reg [3:0] prediction
);
    wire signed [31:0] candidate = scores[class_index*32+:32];
    reg signed  [31:0] best;
    always @(posedge clk) begin
        if (rst || clear) begin
            prediction <= 0;
            best <= 0;
        end else if (enable && (class_index == 0 || candidate > best)) begin
            best <= candidate;
            prediction <= class_index;
        end
    end
endmodule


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
