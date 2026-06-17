////////////////////////////////////////////////////////////////////////////////////////////////////
// Company				: ITI - Universität Stuttgart
// Engineer				: Maël Gay
// 
// Create Date			: 06/04/2018 
// Module Name			: Array_to_Char
// Target Device		: 
// Description			: Converts a 64 bits array to an ASCII array
//
// Version				: 1.0
// Additional Comments	: 
////////////////////////////////////////////////////////////////////////////////////////////////////

module Array_to_Char (
	input     [063:0]	array_in,
	output    [127:0]	char_out
);

	assign char_out[ 007:000 ] = char( array_in[ 003:000 ] );
	assign char_out[ 015:008 ] = char( array_in[ 007:004 ] );
	assign char_out[ 023:016 ] = char( array_in[ 011:008 ] );
	assign char_out[ 031:024 ] = char( array_in[ 015:012 ] );
	assign char_out[ 039:032 ] = char( array_in[ 019:016 ] );
	assign char_out[ 047:040 ] = char( array_in[ 023:020 ] );
	assign char_out[ 055:048 ] = char( array_in[ 027:024 ] );
	assign char_out[ 063:056 ] = char( array_in[ 031:028 ] );
	assign char_out[ 071:064 ] = char( array_in[ 035:032 ] );
	assign char_out[ 079:072 ] = char( array_in[ 039:036 ] );
	assign char_out[ 087:080 ] = char( array_in[ 043:040 ] );
	assign char_out[ 095:088 ] = char( array_in[ 047:044 ] );
	assign char_out[ 103:096 ] = char( array_in[ 051:048 ] );
	assign char_out[ 111:104 ] = char( array_in[ 055:052 ] );
	assign char_out[ 119:112 ] = char( array_in[ 059:056 ] );
	assign char_out[ 127:120 ] = char( array_in[ 063:060 ] );
	
	function [7:0] char;
		input    [3:0] a;
		reg      [7:0] c[0:15];
	begin
		{	c[ 0],c[ 1],c[ 2],c[ 3],c[ 4],c[ 5],c[ 6],c[ 7],
			c[ 8],c[ 9],c[10],c[11],c[12],c[13],c[14],c[15]
		} =

		{	8'h30, 8'h31, 8'h32, 8'h33, 8'h34, 8'h35, 8'h36, 8'h37,
			8'h38, 8'h39, 8'h41, 8'h42, 8'h43, 8'h44, 8'h45, 8'h46
		};

		char = c[a];
	end
	endfunction

endmodule