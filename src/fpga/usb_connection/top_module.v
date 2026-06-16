`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    15:01:19 06/04/2018 
// Design Name: 
// Module Name:    top_module 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
//----------------------------------------------------------------------------
// "Output    Output      Phase     Duty      Pk-to-Pk        Phase"
// "Clock    Freq (MHz) (degrees) Cycle (%) Jitter (ps)  Error (ps)"
//----------------------------------------------------------------------------
// CLK_OUT1____60.000______0.000______50.0______366.667____150.000
// CLK_OUT2_____2.500______0.000______50.0______300.000____150.000
//  
//----------------------------------------------------------------------------
// "Input Clock   Freq (MHz)    Input Jitter (UI)"
//----------------------------------------------------------------------------
// __primary______________50____________0.010
//
//
// 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments:  
//
//////////////////////////////////////////////////////////////////////////////////
module top_module(
	input				hard_clk		,
	input				hard_reset	,
	input				rx				,
	output			tx				,
	output	[12:0]DAC_data_out,
	output			DAC_clk_out	,
	input		[7:0]	ADC_data_in	,
	output			ADC_clk_out ,
	output			fm_pwm_out
    );

wire			setting_clk			;
wire			modulator_clk		;
wire			soft_reset			;
wire	[7:0]	data					;
wire	[12:0]modulator_data_out;
reg			modulator_reset	;
wire			is_data_mode		;
wire			radio_send			;

assign	DAC_clk_out		=	1'b0	;
assign	DAC_data_out	=	{~modulator_data_out[12],modulator_data_out[11:0]}	;
assign	fm_pwm_out = DAC_data_out[12];

initial
	begin
	modulator_reset = 1'b0	;
	end
//assign	setting_clk		= hard_clk ;
//assign	modulator_clk	= hard_clk ;

// Instantiate the module
/*
setting_DCM clock_manager
   (
    .CLK_IN1		(hard_clk),										// ok
    .CLK_OUT1		(setting_clk),									// ok
    .CLK_OUT2		(modulator_clk),								// ok
    .RESET			(hard_reset),									//	ok
    .LOCKED			()													//	ok
	 );
// INST_TAG_END ------ End INSTANTIATION Template ---------
*/
// Instantiate the module
settings setting (
    .clk				(hard_clk),									//	ok
    .Hard_reset	(hard_reset),									//	ok
    .soft_reset	(soft_reset),									//	ok
    .usart_rx		(rx),												//	ok
    .usart_tx		(tx),												//	ok
    .data_out		(data),											//	ok
    .radio_send	(radio_send), 									//	ok
    .adc_data_in	(ADC_data_in),									//	ok
    .adc_clk_out	(ADC_clk_out),									//	ok
    .is_data_mode	(is_data_mode),								//	ok
//    .dac_data_out	(), 
//    .dac_clk_out	(), 
    .data_mode_on	(1'b0) 
//    .radio_data	(), 
//    .v_radio_data	()
    );
// Instantiate the module
FM modulator (
    .clock			(hard_clk), 								//	ok
    .reset			(modulator_reset), 							//	ok
    .Data_In		(data), 											//	ok
    .Data_Out		(modulator_data_out)									//	ok
    );

always	@	(	posedge	hard_clk	)
	begin
	if (	hard_reset|soft_reset	)
		begin
		modulator_reset	<=	1'b0	;
		end
	else
		begin
		if (	is_data_mode	)
			begin
			if (	radio_send	)
				begin
				modulator_reset	<=	1'b1	;
				end
			end
		else
			begin
			modulator_reset	<=	1'b0	;
			end
		end
	end

endmodule
