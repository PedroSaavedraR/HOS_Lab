////////////////////////////////////////////////////////////////////////////////////////////////////
// Company				: ITI - Universität Stuttgart
// Engineer				: Maël Gay
// 
// Create Date			: 04/04/2018 
// Module Name			: RNG64
// Target Device		: 
// Description			: 64 bit Random Number Generator
//
// Create Date			: 10/04/2018 
// Module Name			: RNG4
// Target Device		: 
// Description			: 4 bit Random Number Generator
//
// Version				: 1.0
// Additional Comments	: 
////////////////////////////////////////////////////////////////////////////////////////////////////

module RNG64 (
	input			clk,
	input			rst,
	output [63:0]	rnd
);

	wire fb = rnd_reg[63] ^ rnd_reg[62] ^ rnd_reg[60] ^ rnd_reg[59];

	reg [63:0] rnd_reg, rnd_next, rnd_done;
	reg [8:0]  ctr, ctr_next;

	always @ (posedge clk or posedge rst) begin
		if (rst) begin
			rnd_reg <= 64'hFFFFFFFFFFFFFFFF;
			ctr <= 0;
		end
		else begin
			rnd_reg <= rnd_next;
			ctr <= ctr_next;
		end
	end

	always @ (*) begin
		rnd_next = rnd_reg;
		ctr_next = ctr;

		rnd_next = {rnd_reg[62:0], fb};
		ctr_next = ctr + 1;

		if (ctr_next == 64) begin
			ctr_next = 0;
			rnd_done = rnd_reg;
		end
	end

	assign rnd = rnd_done;

endmodule

////////////////////////////////////////////////////////////////////////////////////////////////////

module RNG4 (
	input			clk,
	input			rst,
	output [3:0]	rnd
);

	wire fb = rnd_reg[3] ^ rnd_reg[2];

	reg [3:0] rnd_reg, rnd_next, rnd_done;
	reg [2:0]  ctr, ctr_next;

	always @ (posedge clk or posedge rst) begin
		if (rst) begin
			rnd_reg <= 4'hF;
			ctr <= 0;
		end
		else begin
			rnd_reg <= rnd_next;
			ctr <= ctr_next;
		end
	end

	always @ (*) begin
		rnd_next = rnd_reg;
		ctr_next = ctr;

		rnd_next = {rnd_reg[2:0], fb};
		ctr_next = ctr + 1;

		if (ctr_next == 4) begin
			ctr_next = 0;
			rnd_done = rnd_reg;
		end
	end

	assign rnd = rnd_done;

endmodule