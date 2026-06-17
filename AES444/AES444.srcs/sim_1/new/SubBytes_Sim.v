module SubBytes_Sim();
    reg [3:0] text_in;
    wire [3:0] text_out;
    
    SubBytes SubBytes(.a(text_in), .y(text_out));
    
    initial begin
        text_in = 4'hF;
        #100;
        //text_in = 4'hE;
        //#100
        $finish;
    end
    
endmodule