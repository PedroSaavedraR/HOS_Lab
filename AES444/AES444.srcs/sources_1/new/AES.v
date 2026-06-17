module AES(
    input[63:0] plaintext,
    input[63:0] key,
    output[63:0] ciphertext
);

    wire [63:0] rk1;
    wire [63:0] rk2;
    wire [63:0] rk3;
    wire [63:0] rk4;
    wire [63:0] rk5;
    wire [63:0] rk6;
    wire [63:0] rk7;
    wire [63:0] rk8;
    wire [63:0] rk9;
    wire [63:0] rk10;
    
    keySchedule ks1 ( .lastRoundKey(key), .i(1), .newRoundKey(rk1));
    keySchedule ks2 ( .lastRoundKey(rk1), .i(2), .newRoundKey(rk2));
    keySchedule ks3 ( .lastRoundKey(rk2), .i(3), .newRoundKey(rk3));
    keySchedule ks4 ( .lastRoundKey(rk3), .i(4), .newRoundKey(rk4));
    keySchedule ks5 ( .lastRoundKey(rk4), .i(5), .newRoundKey(rk5));
    keySchedule ks6 ( .lastRoundKey(rk5), .i(6), .newRoundKey(rk6));
    keySchedule ks7 ( .lastRoundKey(rk6), .i(7), .newRoundKey(rk7));
    keySchedule ks8 ( .lastRoundKey(rk7), .i(8), .newRoundKey(rk8));
    keySchedule ks9 ( .lastRoundKey(rk8), .i(9), .newRoundKey(rk9));
    keySchedule ks10 ( .lastRoundKey(rk9), .i(10), .newRoundKey(rk10));
    
    wire [63:0] tmp1;
    wire [63:0] tmp2;
    wire [63:0] tmp3;
    wire [63:0] tmp4;
    wire [63:0] tmp5;
    wire [63:0] tmp6;
    wire [63:0] tmp7;
    wire [63:0] tmp8;
    wire [63:0] tmp9;
    wire [63:0] tmp10;
    
    assign tmp1 = plaintext ^ key;
    
    AESRound rd1 ( .round_in(tmp1), .round_key(rk1), .round_n(1), .round_out(tmp2));
    AESRound rd2 ( .round_in(tmp2), .round_key(rk2), .round_n(2), .round_out(tmp3));
    AESRound rd3 ( .round_in(tmp3), .round_key(rk3), .round_n(3), .round_out(tmp4));
    AESRound rd4 ( .round_in(tmp4), .round_key(rk4), .round_n(4), .round_out(tmp5));
    AESRound rd5 ( .round_in(tmp5), .round_key(rk5), .round_n(5), .round_out(tmp6));
    AESRound rd6 ( .round_in(tmp6), .round_key(rk6), .round_n(6), .round_out(tmp7));
    AESRound rd7 ( .round_in(tmp7), .round_key(rk7), .round_n(7), .round_out(tmp8));
    AESRound rd8 ( .round_in(tmp8), .round_key(rk8), .round_n(8), .round_out(tmp9));
    AESRound rd9 ( .round_in(tmp9), .round_key(rk9), .round_n(9), .round_out(tmp10));
    AESRound rd10 ( .round_in(tmp10), .round_key(rk10), .round_n(10), .round_out(ciphertext));
      
endmodule
