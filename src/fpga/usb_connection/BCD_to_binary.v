`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:38:13 04/14/2018 
// Design Name: 
// Module Name:    BCD_to_binary 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module BCD_to_binary(
	input				[0:0]		clk			,
	input				[0:0]		reset			,			//	active	high
	input				[3:0]		data_in		,
	input				[0:0]		clear			,			//	active	high
	input				[0:0]		run			,			//	active	high
	input				[0:0]		get_new_num	,			//	active	high
	output	reg	[19:0]	data_out		,
	output	reg	[0:0]		ready			,			//	active	high
	output	reg	[0:0]		data_ready				//	active	high
    );

integer i	= 0 ;

reg	[19:0]	data_out_temp	;
reg	[3:0]		mem	[0:6]	;
reg	[19:0]	result	;
reg	[3:0]		data_counter	;
reg	[3:0]		add		;
reg	[1:0]		res_save	;
reg	[1:0]		run_save	;
reg	[0:0]		run2		;
reg	[0:0]		reseting	;								//	active	high
reg	[0:0]		processing	;							//	active	high
wire	[19:0]	spo	;
initial
	begin
	data_counter	=	4'd0	;
	res_save	=	2'd0	;
	run_save	=	2'd0	;
	add		=	4'd0	;
	result	=	20'd0	;
	reseting	=	1'b0	;
	data_out	=	20'd0 ;
	data_out_temp	=	20'd0 ;
	ready		=	1'd0	;
	data_ready	=	1'd0	;
	processing	=	1'd0	;
	for (i=0;i<7;i=i+1)
		begin
		mem[i]=4'h0	;
		end
	end

always	@	(	posedge	clk	)
	begin
	res_save	<=	{res_save[0],reset||reseting||clear}	;
	if	(	res_save	==	2'b10	)
		begin
		ready <= 1'b1	;
		end
	run_save	<=	{run_save[0],run}	;
	if	(	run_save	==	2'b10	)
		begin
		run2	<= 1'b1	;
		end
	else
		begin
		run2	<=	1'd0	;
		end
	if	(	reset||reseting||clear	)
		begin
		result	<=	20'd0	;
		ready		<=	1'd0 ;
		data_ready	<=	1'd0 ;
		processing	<=	1'd0 ;
		add			<=	4'd0	;
		mem	[data_counter]	<=	4'd0	;
		if (	data_counter	!=	4'd0	)
			begin
			data_counter	<=	data_counter	-	1'b1	;
			reseting	<=	1'b1	;
			end
		else
			begin
			data_counter	<=	4'd0	;
			reseting			<=	1'b0	;
			end
		end
	else
		begin
		if (	ready	)
			begin
			result	<=	20'd0	;
			if (	get_new_num	)
				begin
				mem[data_counter]	<=	data_in	;
				data_counter		<=	data_counter	+	1'b1	;
				end
			else	if	(	run2	)
				begin
				ready			<=	1'b0	;
				processing	<=	1'b1	;
				add			<=	4'd0	;
				data_counter<=	data_counter	-	2'b10	;
				end
			end
		else if (	processing	)
			begin
			if (	data_counter	==	4'hf	)
				begin
				data_out		<=	result ;
				reseting		<=	1'b1	;
				data_counter<=	4'hf	;
				add			<=	4'd0	;
				data_ready	<=	1'b1	;
				end
			else
				begin
				data_out_temp	<=	result	;
				add	<=	add	+	1'b	1	;
				result	<=	result	+	mem[data_counter]	*	spo	;
				data_counter	<=	data_counter	-	1'b1	;
				end
			end
		end
	end

coefficient coe (
  .a(add), // input [3 : 0] a
  .spo(spo) // output [19 : 0] spo
);
endmodule
