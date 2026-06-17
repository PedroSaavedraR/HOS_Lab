module AES_Sim();
    reg[63:0] plaintext;
    wire[63:0] ciphertext;
    reg [63:0] key;
    
    AES aes ( .plaintext(plaintext), .key(key), .ciphertext(ciphertext));
    

    initial begin
        plaintext = 64'h0;
        key = 64'hFEDCBA9876543210;
        #100;
        $finish;
    end

   
endmodule
