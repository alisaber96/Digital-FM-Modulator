`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    22:38:01 03/12/2018 
// Design Name: 
// Module Name:    usart_hardwere 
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
module usart_hardwere											//	serial communication is lsb first
	(																	//	tx is ok !
		input 			[0:0]		clk 				,			//	rx is ok	!	
		input				[0:0]		reset				,
		input				[0:0]		rx					,
		output	reg	[7:0]		resived_data	,
		output			[0:0]		tx					,
		input				[7:0]		for_send_data	,
		input				[0:0]		send				,
		output	reg	[0:0]		sent_flag		,
		output	reg	[0:0]		resived_flag	,
		input				[19:0]	div_val
		
	);
reg	[9:0]		send_reg		;
reg	[9:0]		resive_reg	;
reg	[19:0]	send_clk_counter	;
reg	[19:0]	resive_clk_counter	;
reg	[3:0]		send_counter ;
reg	[3:0]		resive_counter ;
wire	[0:0]		send_time	;
wire	[0:0]		resive_time	;
reg	[0:0]		send_statuse	;
reg	[0:0]		resive_status	;
reg	[0:0]		tmp	;

assign tx = send_reg[0];
assign send_time	=	(	send_clk_counter	==	20'd0	)	?	1'b1	:	1'b0	;
assign resive_time=	(	resive_clk_counter==	20'd0	)	?	1'b1	:	1'b0	;

parameter	[0:0]	start_bit = 1'b0 ;
parameter	[0:0]	stop_bit	 = 1'b1 ;
parameter	[0:0]	stop		 = 1'b0 ;
parameter	[0:0]	start		 = 1'b1 ;

initial
	begin
	resived_data = 8'd0 ;
	sent_flag = 1'b1 ;
	resived_flag = 1'b0 ;
	send_reg	=	10'hfff;
	resive_reg = 10'b0 ;
	send_clk_counter	=	20'd0	;
	resive_clk_counter	=	20'd0	;
	send_counter = 4'h0 ;
	resive_counter = 4'h0 ;
	send_statuse	=	stop;
	resive_status	=	stop;
	tmp	=	1'b0	;
	end


always	@	(	posedge	clk	)
	begin
	if (reset)
		begin
		resived_data <= 8'd0 ;
		sent_flag <= 1'b0 ;
		resived_flag <= 1'b0 ;
		send_reg	<=	10'hfff;
		resive_reg <= 10'd0 ;
		send_clk_counter	<=	div_val	;
		resive_clk_counter	<=	div_val	;
		send_counter <= 4'h0 ;
		resive_counter <= 4'h0 ;
		send_statuse	<=	stop;
		resive_status	<=	stop;
		tmp	<=	1'b0	;
		end
	else
		begin
		
		if (	resive_counter	!=	4'h0	)
			begin
			tmp	<=	1'b1	;
			end

		
		if (	send_counter 	==	4'h0	)
			begin
			sent_flag	<= 1'b1 ;
			if (	send	)
				begin
				if (	send_time == 1'b1 )
					begin
					send_counter <= 4'ha	;
					sent_flag	<= 1'b0 ;
					send_statuse <= start ;
					end
				end
			else
				begin
				sent_flag	<= 1'b1 ;
				send_statuse <= stop ;
				end
			end
		else
			begin
			if (	send_time )
				begin
				if (send_counter	==	4'ha)
					begin
					send_reg	<=	{stop_bit,for_send_data,start_bit}	;
					send_counter <= send_counter - 1'b1 ;
					end
				else
					begin
					send_counter <= send_counter - 1'b1 ;
					send_reg	<=	{	stop_bit	,	send_reg[9:1]	}	;
					end
				end
			end
		
		



		if (	resive_counter	==	4'h0	)
			begin
			resived_data <= resive_reg	[8:1]	;
			if (	tmp	)
				begin
				resived_flag <= 1'b1	;
				end
			if (	rx	==	start_bit	)
				begin
				resive_counter			<=	4'h9		;
				resived_flag			<= 1'b0		;
				resive_status			<=	start		;
				end
			else
				begin
				resive_status	<=	stop	;
				end
			end
		else
			begin
			
			if (	resive_time	)
				begin
				resive_reg	<=	{	rx	,	resive_reg[9:1]	}	;
				resive_counter	<=	resive_counter	-	1'b1	;
				end
			end


		if	(	send_clk_counter	==	20'd0	)
			begin
			if	(	send_statuse == start	)
				begin
				send_clk_counter	<=	div_val	;
				end
			else
				begin
				send_clk_counter	<=	20'd0	;
				end
			end
		else
			begin
			send_clk_counter	<=	send_clk_counter	-	1'b1	;
			end
		




		if (	resive_counter	==	4'h0	)
			begin
			resive_clk_counter	<=	div_val	;
			end
		else
			begin
			if	(	resive_clk_counter	==	20'd0	)
				begin
				resive_clk_counter	<=	div_val	;
				end
			else
				begin
				resive_clk_counter	<=	resive_clk_counter	-	1'b1	;
				end
			end

		end
	end

endmodule




////		if (	resive_status == start	)
////			begin
////			if (	resive_counter	==	4'h0	)
////				begin
////				resive_status	<= stop	;
////				resived_data	<= resive_reg	[8:1]	;
////				resived_flag	<= 1'b1	;
////				end
////			else
////				begin
////				if (	resive_time	)
////					begin
////					resive_reg		<=	{	rx	,	resive_reg[9:1]	}	;
////					resive_counter	<=	resive_counter	-	1'b1			;
////					end
////				end
////			end
////		else
////			begin
////			resived_flag	<= 1'b0	;
////			if (	rx == start_bit	)
////				begin
////				resive_status	<= start	;
////				resive_counter	<=	4'ha	;
////				end
////			else
////				begin
////				resive_status	<= stop	;
////				end
////			end
////***********************************************////
////		if	(	resive_clk_counter	==	20'd0	)
////			begin
////			if	(	resive_status == start	)
////				begin
////				resive_clk_counter	<=	div_val	;
////				end
////			else
////				begin
////				resive_clk_counter	<=	20'd0	;
////				end
////			end
////		else
////			begin
////			resive_clk_counter	<=	resive_clk_counter	-	1'b1	;
////			end