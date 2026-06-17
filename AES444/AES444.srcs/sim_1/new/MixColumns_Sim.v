module MixColumns_Sim();
    reg [15:0] in;
    wire [15:0] out;
    
    MixColumns MixColumns(.col(in), .y(out));
    
    initial begin
        in = 16'hA7E9;
        #100;
        $finish;
    end
    
endmodule
