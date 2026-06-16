`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:16:01 04/04/2018 
// Design Name: 
// Module Name:    BitMaker 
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
module BitMaker #(parameter Bit_Num=10)(
	input [Bit_Num-1:0] Data_In,
	input [0:0] reset,// active low
	input [0:0] clock,
	input [0:0] En,
	output reg [0:0] Data_Out

    );

	parameter Counter_Bit_Num=5;
	reg [Counter_Bit_Num-1:0]	Counter;
	initial begin
		Data_Out<=0;
		Counter<=0;
	end
	
	
	always @(posedge clock) begin
		if(~reset) begin
			Data_Out<=0;
			Counter<=0;
		end
		else begin
			if (En) begin
				if (Counter==Bit_Num) begin
					Counter<=0;
				end
				else begin
					Counter<=Counter+1;
				end
				Data_Out<=Data_In[Counter];
			end
			else begin
				Data_Out<=Data_In[Counter];
			end			
		end
	end
	
	
	

endmodule
