
module keySchedule(
    input [63:0] lastRoundKey,
    input [3:0] i,
    output [63:0] newRoundKey
);

    // compute rcon
    wire [3:0] rcon;
    assign rcon = (i == 4'b0001) ? 4'b0001 :
                  (i == 4'b0010) ? 4'b0010 :
                  (i == 4'b0011) ? 4'b0100 :
                  (i == 4'b0100) ? 4'b1000 :
                  (i == 4'b0101) ? 4'b0011 :
                  (i == 4'b0110) ? 4'b0110 :
                  (i == 4'b0111) ? 4'b1100 :
                  (i == 4'b1000) ? 4'b1011 :
                  (i == 4'b1001) ? 4'b0101 :
                  (i == 4'b1010) ? 4'b1010 :
                  4'b0000;
                  
    wire [15:0] rcon_;
    assign rcon_[15:12] = rcon;
    assign rcon_[11:00] = 12'h0;

    // substitution of the last column of lastRoundKey
    wire [15:0] temp;
    SubBytes sub1 ( .a(lastRoundKey[15:12]), .y(temp[03:00]) );
    SubBytes sub2 ( .a(lastRoundKey[11:08]), .y(temp[07:04]) );
    SubBytes sub3 ( .a(lastRoundKey[07:04]), .y(temp[11:08]) );
    SubBytes sub4 ( .a(lastRoundKey[03:00]), .y(temp[15:12]) );
    
    // for c = 0, ..., 3: implement eq. from task 4    
    assign newRoundKey[63:48] = temp ^ rcon_ ^ lastRoundKey[63:48];
    assign newRoundKey[47:32] = temp ^ rcon_ ^ lastRoundKey[63:48] ^ lastRoundKey[47:32];
    assign newRoundKey[31:16] = temp ^ rcon_ ^ lastRoundKey[63:48] ^ lastRoundKey[47:32] ^ lastRoundKey[31:16];
    assign newRoundKey[15:00] = temp ^ rcon_ ^ lastRoundKey[63:48] ^ lastRoundKey[47:32] ^ lastRoundKey[31:16] ^lastRoundKey[15:00];
    
endmodule
