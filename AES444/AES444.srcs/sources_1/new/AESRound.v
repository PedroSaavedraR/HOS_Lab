module AESRound(
    input [63:0] round_in,
    input [63:0] round_key,
    input [3:0] round_n,
    output[63:0] round_out
);

    // 1. subBytes
    wire [63:0] tmp1;
    SubBytes sub1  ( .a(round_in[63:60]), .y(tmp1[63:60]) );
    SubBytes sub2  ( .a(round_in[59:56]), .y(tmp1[59:56]) );
    SubBytes sub3  ( .a(round_in[55:52]), .y(tmp1[55:52]) );
    SubBytes sub4  ( .a(round_in[51:48]), .y(tmp1[51:48]) );
    SubBytes sub5  ( .a(round_in[47:44]), .y(tmp1[47:44]) );
    SubBytes sub6  ( .a(round_in[43:40]), .y(tmp1[43:40]) );
    SubBytes sub7  ( .a(round_in[39:36]), .y(tmp1[39:36]) );
    SubBytes sub8  ( .a(round_in[35:32]), .y(tmp1[35:32]) );
    SubBytes sub9  ( .a(round_in[31:28]), .y(tmp1[31:28]) );
    SubBytes sub10 ( .a(round_in[27:24]), .y(tmp1[27:24]) );
    SubBytes sub11 ( .a(round_in[23:20]), .y(tmp1[23:20]) );
    SubBytes sub12 ( .a(round_in[19:16]), .y(tmp1[19:16]) );
    SubBytes sub13 ( .a(round_in[15:12]), .y(tmp1[15:12]) );
    SubBytes sub14 ( .a(round_in[11:08]), .y(tmp1[11:08]) );
    SubBytes sub15 ( .a(round_in[07:04]), .y(tmp1[07:04]) );
    SubBytes sub16 ( .a(round_in[03:00]), .y(tmp1[03:00]) );
    
    // 2. shiftRows
    wire [63:0] tmp2;
    
    //Row 0
    assign tmp2[63:60] = tmp1[63:60];
    assign tmp2[47:44] = tmp1[47:44];
    assign tmp2[31:28] = tmp1[31:28];
    assign tmp2[15:12] = tmp1[15:12];
    
    //Row 1
    assign tmp2[59:56] = tmp1[43:40];
    assign tmp2[43:40] = tmp1[27:24];
    assign tmp2[27:24] = tmp1[11:8];
    assign tmp2[11:8] = tmp1[59:56];
    
    //Row 2
    assign tmp2[55:52] = tmp1[23:20];
    assign tmp2[39:36] = tmp1[7:4];
    assign tmp2[23:20] = tmp1[55:52];
    assign tmp2[7:4] = tmp1[39:36];
    
    //Row 3
    assign tmp2[51:48] = tmp1[3:0];
    assign tmp2[35:32] = tmp1[51:48];
    assign tmp2[19:16] = tmp1[35:32];
    assign tmp2[3:0] = tmp1[19:16];
    
    
    wire [63:0] tmp3;
    MixColumns mix1 ( .col(tmp2[63:48]), .y(tmp3[63:48]) );
    MixColumns mix2 ( .col(tmp2[47:32]), .y(tmp3[47:32]) );
    MixColumns mix3 ( .col(tmp2[31:16]), .y(tmp3[31:16]) );
    MixColumns mix4 ( .col(tmp2[15:0]), .y(tmp3[15:0]) );
    
    
    assign round_out = (round_n == 4'hA) ? tmp2 ^ round_key : tmp3  ^ round_key;
    
endmodule
