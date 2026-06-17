
module keySchedule_Sim();
    reg[63:0] key_in;
    reg [3:0] i;
    wire[63:0] key_out;
    
    keySchedule sced( .lastRoundKey(key_in), .i(i), .newRoundKey(key_out));
    
    initial begin
        i = 4'h5;
        key_in = 64'h0D45202CF053A66E;
        #500
        $finish;
    end
    
endmodule
