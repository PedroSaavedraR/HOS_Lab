module MixColumns(
    input [15:0] col,
    output [15:0] y
);

    // compute y[15:12]
    wire [15:0] a1; // multiplication
    wire [15:0] o1; // handle overflow
    wire [15:0] r1; // end result
    
    // col[15:12] * 2 (0b0010)
    assign a1[15:12] = col[15:12] << 1;
    Overflow ov11 (.a(col[15]),.y(o1[15:12]));
    assign r1[15:12] = a1[15:12] ^ o1[15:12];
    
    // col[11:8] * 3  (0b0011)
    assign a1[11:8] = col[11:8] ^ (col[11:8] << 1);
    Overflow ov12 (.a(col[11]),.y(o1[11:8]));
    assign r1[11:8] = a1[11:8] ^ o1[11:8];
    
    // col[7:0]
    assign r1[7:0] = col[7:0];
    
    assign y[15:12] = r1[15:12] ^ r1[11:8] ^ r1[7:4] ^ r1[3:0];
    
    
    // compute y[11:8]    
    wire [15:0] a2; // multiplication
    wire [15:0] o2; // handle overflow
    wire [15:0] r2; // end result
    
    // col[15:12] * 1
    assign r2[15:12] = col[15:12];
    
    // col[11:8] * 2 
    assign a2[11:8] = col[11:8] << 1;
    Overflow ov22 (.a(col[11]), .y(o2[11:8]));
    assign r2[11:8] = a2[11:8] ^ o2[11:8];
    
    // col[7:4] * 3
    assign a2[7:4] = col[7:4] ^ (col[7:4] << 1);
    Overflow ov23 (.a(col[7]), .y(o2[7:4]));
    assign r2[7:4] = a2[7:4] ^ o2[7:4];
    
    // col[3:0] * 1
    assign r2[3:0] = col[3:0];
    
    assign y[11:8] = r2[15:12] ^ r2[11:8] ^ r2[7:4] ^ r2[3:0];
    

    // compute y[7:4]    
    wire [15:0] a3; // multiplication
    wire [15:0] o3; // handle overflow
    wire [15:0] r3; // end result
    
    // col[15:8] * 1
    assign r3[15:8] = col[15:8];
    
    // col[7:4] * 2 
    assign a3[7:4] = col[7:4] << 1;
    Overflow ov32 (.a(col[7]), .y(o3[7:4]));
    assign r3[7:4] = a3[7:4] ^ o3[7:4];
    
    // col[3:0] * 3
    assign a3[3:0] = col[3:0] ^ (col[3:0] << 1);
    Overflow ov34 (.a(col[3]), .y(o3[3:0]));
    assign r3[3:0] = a3[3:0] ^ o3[3:0];
    
    assign y[7:4] = r3[15:12] ^ r3[11:8] ^ r3[7:4] ^ r3[3:0];
    
    // compute y[3:0]    
    wire [15:0] a4; // multiplication
    wire [15:0] o4; // handle overflow
    wire [15:0] r4; // end result
    
    // col[15:12] * 3
    assign a4[15:12] = col[15:12] ^ (col[15:12] << 1);
    Overflow ov41 (.a(col[15]), .y(o4[15:12]));
    assign r4[15:12] = a4[15:12] ^ o4[15:12];
    
    // col[11:4] * 1
    assign r4[11:4] = col[11:4];
    
    // col[3:0] * 2 
    assign a4[3:0] = col[3:0] << 1;
    Overflow ov44 (.a(col[3]), .y(o4[3:0]));
    assign r4[3:0] = a4[3:0] ^ o4[3:0];
    
    assign y[3:0] = r4[15:12] ^ r4[11:8] ^ r4[7:4] ^ r4[3:0];

endmodule

module Overflow(
    input a,
    output [3:0] y
);

    assign y = a ? 4'b0011 : 4'b0000;

endmodule
