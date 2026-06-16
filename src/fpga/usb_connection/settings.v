`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    02:35:06 03/28/2018 
// Design Name: 
// Module Name:    settings 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//		for some reasen clk = 60 MHz
//		sefault	baud	 rate	is	128000	bit	 per second
//		sefault	sample rate	is	9600		sample per second
//		serial	com.	data	size is fixed	at	8	
//		if data source is USART com. then send via FM signal will syncronised with baud   rate
//		if data source is ADC input  then send via FM signal will syncronised with sample rate
//
//		commands	:
//			1-	at										:ok
//			2-	at+reset								:ok
//			3-	at+sr=								:ok			sample rate
//			4-	at+br=								:ok			boudrate
//			5- at+ds=												whether send data from adc or usart			
//			6-	at+save								:ok			save all parameters of modulator
//			7-	at+quit								:ok			jump to data mode	
//			8- at+wordsize=
//			9-	+++++									:ok
//		
//		if data_mode_on == high system automatically enter to data mode
// 	and stay till get low .
//		data source at this mode is ADC data .
//
//
//	
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module settings
	(
	//	60	MHz	system	clk	
	input							clk				,
	
	//	global	hard	reset
	input							Hard_reset		,
	
	//	soft	reset
	output	reg				soft_reset		,
	
	//	usart rx	&	tx
	input							usart_rx			,
	output						usart_tx			,
	
	//	data	&	control signal	for	modulator				//	signal to modulator
	output	reg	[7:0]		data_out			,
	output	reg				radio_send		,

	//	ADC data	&	control signals								//	signal from adc 
	input				[7:0]		adc_data_in		,
	output						adc_clk_out		,
	
	//	identifing operation mode 									//	control signal for MOD 
	output						is_data_mode	,

//	//	DAC data	&	control signals								//	final output
//	output	reg	[7:0]		dac_data_out	,
//	output						dac_clk_out		,


	//	data mode / config mode										// input daray owlaviat 
	input							data_mode_on						//	if == 1 => data mode from dac
																			//	if == 0 => usart source 
	// input radio recived data 
//	input				[7:0]		radio_data		,
//	input							v_radio_data
   );

/**	***	***	***	***	parameters	***	***	***	***	**/
integer	i	;
//	mode													2-bit
parameter	[1:0]	command_mode				=	2'b00	;
parameter	[1:0]	process						=	2'b01	;
parameter	[1:0]	data_mode					=	2'b10	;
parameter	[1:0]	error							=	2'b11	;

//	select_to_send									3-bit
parameter	[2:0]	ok								=	3'b000;
parameter	[2:0]	no_error						=	3'b000;
parameter	[2:0]	over_flow					=	3'b001; // if the length of command is more than fifo's length
parameter	[2:0]	syn_error					=	3'b010;
parameter	[2:0]	max_data_digit				=	3'b011; // if the input number is more than 20 bit
parameter	[2:0]	hardwere_error				=	3'b100; 
parameter	[2:0]	un_known_error				=	3'b101; 
parameter	[2:0]	date_mode_start			=	3'b110;
parameter	[2:0]	data_from_resiver			=	3'b111;

//parameter	[3:0]	not_command_yet			=	4'h0	;
//parameter	[3:0]	at_command					=	4'h1	;
//parameter	[3:0]	sample_rate_command		=	4'h2	;
//parameter	[3:0]	input_source_command		=	4'h3	;
//parameter	[3:0]	baud_rate_command			=	4'h4	;
//parameter	[3:0]	reset_command				=	4'h5	;
//parameter	[3:0]	save_change_command		=	4'h6	;
//parameter	[3:0]	HW_check_command			=	4'h7	;
//parameter	[3:0]	freq_min_command			=	4'h8	;
//parameter	[3:0]	freq_max_command			=	4'h9	;
//parameter	[3:0]	word_size_command			=	4'ha	;

// process_state										3-bit
parameter	[2:0]	initialization				=	3'h0	;
parameter	[2:0]	check							=	3'h1	;
parameter	[2:0]	next_letter					=	3'h2	;
parameter	[2:0]	get_val						=	3'h3	;
parameter	[2:0]	apply							=	3'h4	;
parameter	[2:0]	feedback						=	3'h5	;

//	comp_result
parameter	[7:0]	at_command_comp			=	8'h80	;		//	ok						sim	is		OK.
parameter	[7:0]	sample_rate_command_comp=	8'h40	;
parameter	[7:0]	data_source_command_comp=	8'h20	;
parameter	[7:0]	baud_rate_command_comp	=	8'h10	;		//	ok						sim	is		OK.	
parameter	[7:0]	reset_command_comp		=	8'h08	;
parameter	[7:0]	save_all_command_comp	=	8'h04	;	
parameter	[7:0]	quit_command_comp			=	8'h02	;
parameter	[7:0]	word_size_command_comp	=	8'h01	;

//	apply	reports
parameter	[2:0]	sample_rate_do				=	3'h0	;
parameter	[2:0]	data_source_do				=	3'h1	;
parameter	[2:0]	baud_rate_do				=	3'h2	;
parameter	[2:0]	reset_do						=	3'h3	;
parameter	[2:0]	save_all_do					=	3'h4	;
parameter	[2:0]	switch_to_data_mode_do	=	3'h5	;
parameter	[2:0]	word_size_change_do		=	3'h6	;

//	get_data_from_fifo
parameter	[0:0]	get_new						=	1'b1	;
parameter	[0:0]	stop_getting				=	1'b0	;

//	get_val_state
parameter	[2:0]	init							=	3'h0	;	
parameter	[2:0]	check_for_valid			=	3'h1	;
parameter	[2:0]	get_new_num					=	3'h2	;	
parameter	[2:0]	wait_for_b2b				=	3'h3	;
parameter	[2:0]	get_result					=	3'h4	;

// get_result_state
parameter	[1:0]	init_res						=	2'b00	;
parameter	[1:0]	waitting						=	2'b01	;
parameter	[1:0]	result_ready				=	2'b10	;

// run_b2b		&	start_sending
parameter	[0:0]	run							=	1'b1	;
parameter	[0:0]	stop							=	1'b0	;

// data_source_val
parameter	[0:0]	usart_data					=	1'b0	;
parameter	[0:0]	adc_data						=	1'b1	;

//	feed_back_type
parameter	[0:0]	go_to_data_mode			=	1'b0	;
parameter	[0:0]	go_to_command_mode		=	1'b1	;

//	data_mode_state
parameter	[1:0]	init_data					=	2'b00	;
parameter	[1:0]	get_first_digit			=	2'b01	;
parameter	[1:0]	get_second_digit			=	2'b10	;
parameter	[1:0]	get_data_from_adc	 		=	2'b11	;

//	sending_state
parameter	[1:0]	sand_data_off				=	2'b00	;
parameter	[1:0]	put_next_data				=	2'b01	;
parameter	[1:0]	send_next_letter			=	2'b10	;
parameter	[1:0]	send_finished				=	2'b11	;

//	save_all_do_state
parameter	[1:0]	wait_for_divider_baud	=	2'b00	;
parameter	[1:0]	wait_for_data_ready_baud=	2'b01	;
parameter	[1:0]	wait_for_divider_samp	=	2'b10	;
parameter	[1:0]	wait_for_data_ready_samp=	2'b11	;

//	end	character
parameter	[7:0]	end_character				=	8'd43	;

//	error_state	
parameter	[0:0]	init_error					=	1'b0	;
parameter	[0:0]	error_void					=	1'b1	;

// initial rate value
parameter	[19:0]baud_rate_init_val		=	20'd10	;
parameter	[19:0]samp_rate_init_val		=	20'd6_250;
/**	***	***	***	***	get	data	***	***	***	***	**/	
reg	[7:0]		input_temp[1:0]	;
reg	[1:0]		mode	;
reg	[1:0]		resive_flag_edge_detector	;
reg				resived_ok	;
reg				wr_en	;
reg	[2:0]		select_to_send	;
reg	[3:0]		letter_counter	;
reg	[3:0]		process_state	;
reg	[7:0]		comp_result_temp	;
reg	[2:0]		apply_rep	;
reg				get_data_from_fifo	;
reg				times_to_get	;
reg	[2:0]		get_val_data_counter	;
reg	[2:0]		get_val_state	;
reg	[19:0]	result_value_temp	;
reg	[1:0]		get_result_state	;
reg				run_b2b	;
//	value	register :
reg	[19:0]	sample_rate_val	;
reg	[19:0]	baud_rate_val	;
reg	[3:0]		word_size_val	;
reg				data_source_val	;
//	back to nomral	(overal)
reg				feed_back_type	;
reg				start_sending	;
reg	[1:0]		sending_state	;
reg	[1:0]		data_mode_state	;
reg	[1:0]		save_all_do_state	;
reg	[19:0]	divisor	;
reg	[19:0]	usart_div_val	;
reg	[19:0]	sample_rate_cc	;
reg				new_data_save	;
reg	[19:0]	sample_rate_clk_counter	;
reg				adc_enable	;
reg				dac_enable	;
reg	[7:0]		data_mode_end_detector	[0:3]	;
reg				error_state	;
reg	[3:0]		send_letter_counter	;
reg				send_flag_temp	;
reg				time_to_send_via_usart	;
reg				usart_send	;
reg	[7:0]		send_via_usart_data_temp	;
reg				soft_reset_after_feedback	;
reg				claer_fifo	;

wire				resive_flag	;
wire	[7:0]		resived_data	;
wire				full	;
wire	[63:0]	letters	;
wire	[7:0]		comp_result	;
wire	[7:0]		dout	;
wire				rd_en_process	;
wire				empty	;
wire				b2b_data_ready	;
wire	[19:0]	b2b_data_out	;
wire				b2b_clear	;
wire				divider_ce_save	;
wire				divider_ready_for_data	;
wire				divider_data_ready	;
wire	[19:0]	divider_quotient	;
wire	[7:0]		send_letter_from_mem	;
wire				usart_sent_flag	;
wire	[28:0]	divider_data_out	;
wire	[7:0]		fifo_input_data	;

assign	comp_result[7]		=	(dout==letters[63:56])	?	1'b1	:	1'b0	;
assign	comp_result[6] 	=	(dout==letters[55:48])	?	1'b1	:	1'b0	;
assign	comp_result[5] 	=	(dout==letters[47:40])	?	1'b1	:	1'b0	;
assign	comp_result[4] 	=	(dout==letters[39:32])	?	1'b1	:	1'b0	;
assign	comp_result[3] 	=	(dout==letters[31:24])	?	1'b1	:	1'b0	;
assign	comp_result[2] 	=	(dout==letters[23:16])	?	1'b1	:	1'b0	;
assign	comp_result[1] 	=	(dout==letters[15:8]	)	?	1'b1	:	1'b0	;
assign	comp_result[0] 	=	(dout==letters[7:0]	)	?	1'b1	:	1'b0	;

assign	rd_en_process		=	(process_state==next_letter)?1'b1:	1'b0	; 
assign	b2b_clear			=	(mode==command_mode)		?	1'b1	:	1'b0	;
assign	divider_ce_save	=	(apply_rep==save_all_do	&	process_state==apply	&	mode==process)?	1'b1	:	1'b0	;
assign	adc_clk_out			=	(sample_rate_clk_counter==20'd0)	?	1'b1	:	1'b0	;
assign	dac_clk_out			=	(sample_rate_clk_counter==20'd0)	?	1'b1	:	1'b0	;
assign	divider_quotient	=	divider_data_out[19:0]	;
assign	fifo_input_data	=	(resived_data>=8'h41&resived_data<=	8'h5a)?(resived_data+8'h20):resived_data;
assign	is_data_mode		=  (	mode	==	data_mode	|	data_mode_on	==	1'b1	)		?	1'b1	:	1'b0	;	
/**	***	***	***	***	initialization 	***	***	***	**/
initial
	begin
	data_out										=	8'h00	;
	comp_result_temp							=	8'hff	;
	soft_reset									=	1'b0	;
	feed_back_type								=	go_to_command_mode	;
	input_temp[0]								=	8'h00	;
	input_temp[1]								=	8'h00	;
	mode											=	command_mode	;
	resive_flag_edge_detector				=	2'b00	;
	resived_ok									=	1'b0	;
	wr_en											=	1'b0	;
	select_to_send								=	no_error	;
	letter_counter								=	4'd0	;
	process_state								=	initialization	;
	get_data_from_fifo						=	stop_getting	;
	get_val_data_counter						=	3'h0	;
	times_to_get								=	1'b0	;
	word_size_val								=	4'h8	;
	start_sending								=	stop	;
	data_mode_state							=	init_data	;
	new_data_save								=	1'b0	;
	usart_div_val								=	baud_rate_init_val	;
	sample_rate_cc								=	samp_rate_init_val	;
	sample_rate_clk_counter					=	20'd0;
	adc_enable									=	1'b0;
	dac_enable									=	1'b0;
	data_mode_end_detector[0]				=	8'h00	;
	data_mode_end_detector[1]				=	8'h00	;
	data_mode_end_detector[2]				=	8'h00	;
	data_mode_end_detector[3]				=	8'h00	;
	radio_send									=	1'b0	;
	error_state									=	init_error	;
	send_letter_counter						=	4'h0	;
	send_flag_temp								=	1'b0	; 
	time_to_send_via_usart					=	1'b0	;
	usart_send									=	1'b0	;
	send_via_usart_data_temp				=	8'h00	;
	soft_reset_after_feedback				=	1'b0	;
	claer_fifo									=	1'b0	;
	data_source_val							=	usart_data	;
	sending_state								=	sand_data_off	;
	end
/***	***	***	***	***	main	part	***	***	***	***	**/
always	@	(	posedge	clk	)
	begin
	if (	Hard_reset	|	soft_reset	)
		begin
		data_out							<=	8'h00	;
		comp_result_temp				<=	8'hff	;
		soft_reset						<=	1'b0	;
		feed_back_type					<=	go_to_command_mode	;
		input_temp[0]					<=	8'h00	;
		input_temp[1]					<=	8'h00	;
		mode								<=	command_mode ;
		resive_flag_edge_detector	<=	2'b00	;
		resived_ok						<=	1'b0	;
		wr_en								<=	1'b0	;
		select_to_send					<=	no_error	;
		letter_counter					<=	4'd0	;
		process_state					<=	initialization	;
		get_data_from_fifo			<=	stop_getting	;
		get_val_data_counter			<=	3'h0	;
		times_to_get					<=	1'b0	;
		word_size_val					<=	4'h8	;
		start_sending					<=	stop	;
		data_mode_state				<=	init_data	;
		new_data_save					<=	1'b0	;
		sample_rate_clk_counter		<=	20'd0;
		adc_enable						<=	1'b0;
		dac_enable						<=	1'b0;
		data_mode_end_detector[0]	<=	8'h00	;
		data_mode_end_detector[1]	<=	8'h00	;
		data_mode_end_detector[2]	<=	8'h00	;
		data_mode_end_detector[3]	<=	8'h00	;
		radio_send						<=	1'b0	;
		error_state						<=	init_error	;
		send_letter_counter			<=	4'h0	;
		send_flag_temp					<=	1'b0	;
		time_to_send_via_usart		<=	1'b0	;
		usart_send						<=	1'b0	;
		send_via_usart_data_temp	<=	8'h00	;
		soft_reset_after_feedback	<=	1'b0	;
		claer_fifo						<=	1'b0	;
		sending_state					<=	sand_data_off	;
		if	(	Hard_reset	)
			begin
			data_source_val				<=	usart_data	;
			usart_div_val					<=	baud_rate_init_val	;
			sample_rate_cc					<=	samp_rate_init_val	;
			end
		end
	else
		begin
		
		if	(	adc_enable | dac_enable	)
			begin
			if (	sample_rate_clk_counter	==	20'd0	)
				begin
				sample_rate_clk_counter	<=	sample_rate_cc	;
				end
			else
				begin
				sample_rate_clk_counter	<=	sample_rate_clk_counter	-	1'b1	;
				end
			end
		else
			begin
			sample_rate_clk_counter		<=	sample_rate_clk_counter	;
			end
		
		
		
		resive_flag_edge_detector <= {resive_flag_edge_detector[0],resive_flag}	;
		if (	resive_flag_edge_detector == 2'b01	)
			begin
			resived_ok		<=	1'b1	;
			input_temp[0]	<=	resived_data	;
			input_temp[1]	<=	input_temp[0]	;
			end
		else
			begin
			resived_ok	<=	1'b0	;
			end
		
		
		
		
		if (	data_mode_on == 1'b1 )
			begin
			adc_enable <= 1'b1 ;
			data_out	<=	adc_data_in ;
			/*if (	v_radio_data	)
				begin
				dac_data_out <= radio_data ;
				end
			else
				begin
				dac_data_out <= dac_data_out ;
				end*/
			end
		else
			begin
			case	(	mode	)
			command_mode:									//**********************	ok
				begin
				if	(	resived_ok	) // data recieved
					begin
					if	(	~full	) // if fifo is not full
						begin
						if	(	resived_data	==	8'h20	) // delete space char
							begin
							mode				<=	command_mode	;
							wr_en				<=	1'b0	;
							end
						else if (	(input_temp[0]	==	8'd10)	&	(input_temp[1]	==	8'd13)	) //  if enter is sent then jump to process mode
							begin
							mode				<=	process	;
							process_state	<=	initialization	;
							wr_en				<=	1'b0	;
							select_to_send	<=	no_error	;
							end
						else // save the data in fifo
							begin
							mode				<=	command_mode	;
							wr_en				<=	1'b1	;
							end
						end
					else // if fifo is full then send eror
						begin
						mode					<=	error	;
						error_state			<=	init_error	;
						select_to_send		<=	over_flow	;
						wr_en					<=	1'b0	;
						end
					end
				else // if there is new data then go to command mode
					begin
					mode				<=	command_mode	;
					wr_en				<=	1'b0	;
					end
				end
			process		:
				begin
				case	(	process_state	)
				initialization:
					begin
					comp_result_temp	<=	8'hff	; // result of all comparators
					letter_counter		<=	4'hf	; // 
					process_state		<=	next_letter	;
					end
				check			:
					begin
					if (	comp_result	==	8'h00	) // identify the end of commands
						begin
						if (	letter_counter	==	4'h0	)
							begin
							select_to_send	<=	syn_error	;
							process_state	<=	initialization	;
							mode				<=	error	;
							error_state		<=	init_error	;
							end
						else	if	(	letter_counter	==	4'h2	) // identify just at
							begin
							feed_back_type			<=	go_to_command_mode	;
							claer_fifo				<=	1'b1	;
							process_state			<=	feedback	;
							end
						else
							begin
							case	(	comp_result_temp	)
							at_command_comp				: // at
								begin
								feed_back_type			<=	go_to_command_mode	;
								claer_fifo				<=	1'b1	;
								process_state			<=	feedback	;
								end
							sample_rate_command_comp	: // at + sr
								begin
								apply_rep				<=	sample_rate_do	;
								process_state			<=	get_val	;
								get_val_state			<=	init		;
								end
							data_source_command_comp	: // at + ds 
								begin
								apply_rep				<=	data_source_do	;
								process_state			<=	get_val	;
								get_val_state			<=	init		;
								end
							baud_rate_command_comp		: // at + br
								begin
								apply_rep				<=	baud_rate_do	;
								process_state			<=	get_val	;
								get_val_state			<=	init		;
								end
							reset_command_comp			: // at + rs
								begin
								apply_rep				<=	reset_do	;
								process_state			<=	apply	;
								end
							save_all_command_comp		: // at + save
								begin
								apply_rep				<=	save_all_do	;
								save_all_do_state		<=	wait_for_divider_baud	;
								divisor					<=	baud_rate_val	;
								new_data_save			<=	1'b0	;
								process_state			<=	apply	;
								end
							quit_command_comp			: // at + quit
								begin
								apply_rep				<=	switch_to_data_mode_do	;
								process_state			<=	apply	;
								end
							word_size_command_comp		: // at + wordsize
								begin
								apply_rep				<=	word_size_change_do	;
								process_state			<=	get_val	;
								get_val_state			<=	init		;
								end
							default:
								begin
								process_state			<=	initialization	;
								mode						<=	error				;
								error_state				<=	init_error	;
								select_to_send			<=	syn_error		;
								end
							endcase
							end
						end
					else
						begin
						process_state	<=	next_letter	;
						end
					end
				next_letter	:
					begin
					comp_result_temp	<=	comp_result_temp	&	comp_result	; // indentify the mode of command
					letter_counter		<=	letter_counter	+	1'b1	; 
					if (	empty	) // if fifo is empty
						begin
						select_to_send	<=	syn_error	;
						process_state	<=	initialization	;
						mode				<=	error	;
						error_state		<=	init_error	;
						end
					else
						begin
						process_state	<=	check	; // jump to check mode
						end
					end
				get_val		:
					begin
					case	(	get_val_state	)
					init				:
						begin
						result_value_temp		<=	20'd0	;
						get_val_data_counter	<=	3'h1	;
						times_to_get			<=	1'b1	;
						get_val_state			<=	check_for_valid	;
						end
					check_for_valid	:
						begin
						if (	empty	)
							begin
							get_val_state			<=	wait_for_b2b	;
							get_result_state		<=	init_res	;
							times_to_get			<=	1'b0	;
							get_data_from_fifo	<=	1'b0	;
							end
						else
							begin
							if (	get_val_data_counter	>	4'h5	)// if digite is more than 5 erpr 
								begin
								get_val_state			<=	init	;
								select_to_send			<=	max_data_digit	;
								mode						<=	error	;
								error_state				<=	init_error	;
								times_to_get			<=	1'b0	;
								get_data_from_fifo	<=	1'b0	;
								end
							else
								begin // send data to b2b
								times_to_get			<=	1'b0	;
								get_val_state			<=	get_new_num	;
								get_data_from_fifo	<=	1'b1	;
								end
							end
						end
					get_new_num		:
						begin
						get_val_data_counter	<=	get_val_data_counter	+	3'h1	;
						get_data_from_fifo	<=	1'b0	;
						times_to_get			<=	1'b1	;
						get_val_state			<=	check_for_valid	;
						end
					wait_for_b2b	:
						begin
						if (	b2b_ready	)
							begin
							get_val_state	<=	get_result		;
							end
						else
							begin
							get_val_state	<=	wait_for_b2b	;
							end
						end
					get_result		:
						begin
						case	(	get_result_state	)
						init_res				:
							begin
							run_b2b				<=	run		;
							get_result_state	<=	waitting	;
							end
						waitting			:
							begin
							run_b2b	<=	stop	;
							if	(	b2b_data_ready	)
								begin
								get_result_state	<=	result_ready	;
								end
							else
								begin
								get_result_state	<=	waitting	;
								end
							end
						result_ready	:
							begin
							get_result_state	<=	init_res	;
							result_value_temp	<=	b2b_data_out	;
							process_state		<=	apply	;
							end
						endcase
						end
					endcase
					end
				apply			:
					begin
					case	(	apply_rep	)
					sample_rate_do				: // change the sample rate
						begin
						sample_rate_val		<=	result_value_temp	;
						process_state			<=	feedback				;
						claer_fifo				<=	1'b1	;
						feed_back_type			<=	go_to_command_mode	;
						end
					data_source_do				: // whether get data from adc or usart
						begin
						if	(	result_value_temp	==	20'd0	)
							begin
							data_source_val	<=		usart_data	;
							end
						else
							begin
							data_source_val	<=		adc_data	;
							end
						process_state			<=	feedback		;
						claer_fifo				<=	1'b1	;
						feed_back_type			<=	go_to_command_mode	;
						end
					baud_rate_do				: // change the boudrate
						begin
						baud_rate_val			<=	result_value_temp	;
						process_state			<=	feedback		;
						claer_fifo				<=	1'b1	;
						feed_back_type			<=	go_to_command_mode	;
						end
					reset_do						: // 
						begin
						soft_reset_after_feedback	<=	1'b1	;
						process_state					<=	feedback				;
						claer_fifo						<=	1'b1	;
						feed_back_type					<=	go_to_command_mode	;
						end
					save_all_do					:				//	aply bude rate to output
						begin
						case	(save_all_do_state)
						wait_for_divider_baud			:
							begin
							if	(	divider_ready_for_data	)
								begin
								new_data_save			<=	1'b1	;
								save_all_do_state	<=	wait_for_data_ready_baud	;
								end
							else
								begin
								new_data_save			<=	1'b0	;
								save_all_do_state	<=	wait_for_divider_baud	;
								end
							end
						wait_for_data_ready_baud		:
							begin
							new_data_save			<=	1'b0	;
							if	(	divider_data_ready	)
								begin
								usart_div_val		<=	divider_quotient	;
								save_all_do_state	<=	wait_for_divider_samp	;
								divisor				<=	sample_rate_val	;
								new_data_save		<=	1'b0	;
								end
							else
								begin
								save_all_do_state	<=	wait_for_data_ready_baud	;
								end
							end
						wait_for_divider_samp		:
							begin
							if	(	divider_ready_for_data	)
								begin
								new_data_save		<=	1'b1	;
								save_all_do_state	<=	wait_for_data_ready_samp	;
								end
							else
								begin
								new_data_save		<=	1'b0	;
								save_all_do_state	<=	wait_for_divider_samp	;
								end
							end
						wait_for_data_ready_samp	:
							begin
							new_data_save			<=	1'b0	;
							if	(	divider_data_ready	)
								begin
								sample_rate_cc		<=	divider_quotient	;
								save_all_do_state	<=	wait_for_divider_baud	;
								process_state		<=	feedback		;
								claer_fifo			<=	1'b1	;
								feed_back_type		<=	go_to_command_mode	;
								end
							else
								begin
								save_all_do_state	<=	wait_for_data_ready_samp	;
								end
							end
						endcase
						end
					switch_to_data_mode_do	:
						begin
						process_state			<=	feedback		;
						claer_fifo				<=	1'b1	;
						feed_back_type			<=	go_to_data_mode	;
						end
					word_size_change_do		:
						begin
						word_size_val			<=	result_value_temp[3:0]	;
						process_state			<=	feedback		;
						claer_fifo				<=	1'b1	;
						feed_back_type			<=	go_to_command_mode	;
						end
					endcase
					end
				feedback		:
					begin
					claer_fifo	<=	1'b0	;
					case	(	feed_back_type	)
					go_to_command_mode	:
						begin
						select_to_send	<=	ok						;
						start_sending	<=	run					;
						process_state	<=	initialization		;
						mode				<=	command_mode		;
						end
					go_to_data_mode		:
						begin
						select_to_send	<=	date_mode_start	;
						start_sending	<=	run					;
						process_state	<=	initialization		;
						mode				<=	data_mode			;
						data_mode_state<=	init_data			;
						end
					endcase
					end
				default		:
					begin
					mode			<=	error				;
					error_state	<=	init_error		;
					select_to_send	<=	hardwere_error	;
					end
				endcase
				end
			data_mode	:
				begin
				if	(	resived_ok	==	1'b1 )
					begin
					data_mode_end_detector[0]	<=	resived_data	;
					data_mode_end_detector[1]	<=	data_mode_end_detector[0]	;
					data_mode_end_detector[2]	<=	data_mode_end_detector[1]	;
					data_mode_end_detector[3]	<=	data_mode_end_detector[2]	;
					if	(	resived_data	==	end_character	)
						begin
						if	(	data_mode_end_detector[0]	==	end_character	)
							begin
							if	(	data_mode_end_detector[1]	==	end_character	)
								begin
								if	(	data_mode_end_detector[2]	==	end_character	)
									begin
									if	(	data_mode_end_detector[3]	==	end_character	)
										begin
										mode		<=	command_mode	;
										data_out	<=	8'h00	;
										end
									else
										begin
										mode	<=	data_mode	;
										end
									end
								else
									begin
									mode	<=	data_mode	;
									end
								end
							else
								begin
								mode	<=	data_mode	;
								end
							end
						else
							begin
							mode	<=	data_mode	;
							end
						end
					else
						begin
						mode	<=	data_mode	;
						end
					end
				else
					begin
					mode	<=	data_mode	;
					end
				
				case	(	data_mode_state	)	
				init_data			:
					begin
					if (	data_source_val	==	adc_data	)
						begin
						adc_enable			<=	1'b1		;
						data_mode_state	<=	get_data_from_adc	;
						end
					else
						begin
						adc_enable			<=	1'b0	;
						data_mode_state	<=	get_first_digit	;
						end
					end
				get_first_digit	:
					begin
					if	(	resived_ok	==	1'b1	) 
						begin
						radio_send			<=	1'b1	;
						data_out				<=	resived_data	;
						data_mode_state	<=	get_first_digit	;
						end
					else
						begin
						radio_send			<=	1'b0	;
						data_mode_state	<=	get_first_digit	;
						end
					end
				get_data_from_adc	:
					begin
					if (	adc_clk_out	)
						begin
						data_out		<=	adc_data_in	;
						radio_send	<=	1'b1			;
						end
					else
						begin
						data_out		<=	data_out		;
						radio_send	<=	1'b0			;
						end
					end
				endcase
				end
			error			:
				begin
				case	(	error_state	)
				init_error	:
					begin
					select_to_send	<=	select_to_send	;
					start_sending	<=	run			;
					error_state		<=	error_void	;
					end
				error_void	:
					begin
					start_sending	<=	stop			;
					error_state		<=	error_void	;
					end
				endcase
				end
			endcase
			
			end		//	end of not data_mode_on



/**	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	**/
/*	***	***	***	***	***	***	***	***	sending	data		***	***	***	***	***	***	***	*** */
/**	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	***	**/
		send_flag_temp	<=	usart_sent_flag	;
		if	(	send_flag_temp	==	1'b0	)
			begin
			if	(	usart_sent_flag	==	1'b1	)
				begin
				time_to_send_via_usart		<=	1'b1	;
				end
			else
				begin
				time_to_send_via_usart		<=	1'b0	;
				end
			end
		else
			begin
			time_to_send_via_usart			<=	1'b0	;
			end
		
		
		case	(	sending_state	)
		sand_data_off		:
			begin
			if	(	start_sending	==	run	)
				begin
				sending_state					<=	put_next_data	;
				send_letter_counter			<=	4'hf	;
				start_sending					<=	stop	;
				end
			else
				begin
				sending_state					<=	sand_data_off	;
				end
			end
		put_next_data		:
			begin
			send_letter_counter				<=	send_letter_counter	+	1'b1	;
			sending_state						<=	send_next_letter	;
			end
		send_next_letter	:
			begin
			usart_send							<=	1'b1	;
			send_letter_counter				<=	send_letter_counter	;
			if	(	time_to_send_via_usart	)
				begin
				send_via_usart_data_temp	<=	send_letter_from_mem	;
				if	(	send_via_usart_data_temp	==	8'd13	)
					begin
					if	(	send_letter_from_mem		==	8'd10	)
						begin
						sending_state			<=	send_finished	;
						end
					else
						begin
						sending_state			<=	put_next_data	;
						end
					end
				else
					begin
					sending_state				<=	put_next_data	;
					end
				end
			else
				begin
				sending_state					<=	send_next_letter	;
				end
			end
		send_finished		:
			begin
			sending_state						<=	sand_data_off	;
			usart_send							<=	1'b0	;
			if	(	feed_back_type	==	go_to_command_mode	)
				begin
				mode								<=	command_mode	;
				end
			else
				begin
				mode								<=	data_mode		;
				end
			if	(	soft_reset_after_feedback	)
				begin
				soft_reset						<=	1'b1	;
				end
			else
				begin
				soft_reset						<=	1'b0	;
				end
			end
		endcase
		end
	end

//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
resiv_fifo fifo (
  .clk					(clk),// input clk											ok
  .srst					(soft_reset|Hard_reset|claer_fifo),// input srst	ok
  .din					(fifo_input_data),	// input [7 : 0] din				ok
  .wr_en					(wr_en),// input wr_en										ok				if wr_en		=	1	then		fifo	<=	din	;
  .rd_en					(rd_en_process|get_data_from_fifo),// input rd_en	ok				if	rd_en		=	1	then		dout	<=	fifo	;
  .dout					(dout),// output [7 : 0] dout								ok
  .full					(full),				// output full							ok
  .empty					(empty)// output empty										ok
);
// INST_TAG_END ------ End INSTANTIATION Template ---------
//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
usart_hardwere uart (
    .clk					(clk), 														//	ok
    .reset				(soft_reset|Hard_reset), 								//	ok
    .rx					(usart_rx), 												//	ok
    .resived_data		(resived_data),											//	ok
    .tx					(usart_tx), 												//	ok
    .for_send_data	(send_letter_from_mem), 								//	ok
    .send				(usart_send), 												//	ok
    .sent_flag			(usart_sent_flag), 										//	ok
    .resived_flag		(resive_flag),												//	ok
    .div_val			(usart_div_val)											//	ok
    );
// INST_TAG_END ------ End INSTANTIATION Template ---------
//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
BCD_to_binary B2B (
    .clk					(clk),														//	ok 
    .reset				(soft_reset|Hard_reset), 								//	ok
    .data_in			(dout[3:0]),												//	ok 
    .clear				(b2b_clear), 												//	ok
    .run					(run_b2b),													//	ok 
    .get_new_num		(times_to_get), 											//	ok
    .data_out			(b2b_data_out), 											//	ok
    .ready				(b2b_ready),												//	ok
    .data_ready		(b2b_data_ready)											//	ok
    );
// INST_TAG_END ------ End INSTANTIATION Template ---------
//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
command_mem command_letters_mem (
  .a						(letter_counter), // input [3 : 0] a					ok	
  .spo					(letters) // output [63 : 0] spo							ok
);
// INST_TAG_END ------ End INSTANTIATION Template ---------
//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
divider divider1 (
	.clk					(clk), // input clk											ok
	.ce					(divider_ce_save), // input clock enable				ok
	.sclr					(soft_reset|Hard_reset), // input sync. clear		ok
	.nd					(new_data_save), // input new data						ok
	.rdy					(divider_data_ready), // output ready					ok
	.rfd					(divider_ready_for_data), // output ready for data	ok
	.dividend			(29'd60_000_000), // input [28 : 0] dividend			ok
	.divisor				({1'b0,divisor}), // input [20 : 0] divisor			ok
	.quotient			(divider_data_out), // output [28 : 0] quotient		ok
	.fractional			() // output [1 : 0] fractional							ok
);
// INST_TAG_END ------ End INSTANTIATION Template ---------
//----------- Begin Cut here for INSTANTIATION Template ---// INST_TAG
result_mem res_meme (
  .a						({select_to_send,send_letter_counter}), //address	ok
  .spo					(send_letter_from_mem) // output [7 : 0] spo			ok
);
// INST_TAG_END ------ End INSTANTIATION Template ---------
endmodule
