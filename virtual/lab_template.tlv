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
