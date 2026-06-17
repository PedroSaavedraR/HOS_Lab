module AES_Round_Sim();
    reg[63:0] round_in;
    reg [3:0] i;
    wire[63:0] round_out;
    reg [63:0] key5;
    
    AESRound rnd ( .round_in(round_in), .round_key(key5), .round_n(i), .round_out(round_out));

    initial begin
        i = 4'h5;
        round_in = 64'h123456789ABCDEF0;
        key5 = 64'hEDCC123312337455;
        #500;
        $finish;
    end

   
endmodule
