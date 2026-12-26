`timescale 1ns/1ps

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
