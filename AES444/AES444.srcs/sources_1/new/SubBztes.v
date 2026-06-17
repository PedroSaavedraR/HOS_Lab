module SubBytes (
    input [3:0] a,
    output [3:0] y
);

    assign y = (a == 4'h0) ? 4'h6 :
               (a == 4'h1) ? 4'hB :
               (a == 4'h2) ? 4'h5 :
               (a == 4'h3) ? 4'h4 :
               (a == 4'h4) ? 4'h2 :
               (a == 4'h5) ? 4'hE :
               (a == 4'h6) ? 4'h7 :
               (a == 4'h7) ? 4'hA :
               (a == 4'h8) ? 4'h9 :
               (a == 4'h9) ? 4'hD :
               (a == 4'hA) ? 4'hF :
               (a == 4'hB) ? 4'hC :
               (a == 4'hC) ? 4'h3 :
               (a == 4'hD) ? 4'h1 :
               (a == 4'hE) ? 4'h0 :
               (a == 4'hF) ? 4'h8 :
               4'h0;

endmodule