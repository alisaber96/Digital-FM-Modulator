`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    12:21:43 04/24/2018 
// Design Name: 
// Module Name:    FM_Modulator 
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

	module FM_Modulator #( parameter Bit_Num=10 ,  Word_Size=10 , Sycle_Num=5 ,Sycle_Bit_Num = 3 ,Inc_Coef =5 , Inc_Bit_Num = Bit_Num+ Inc_Coef )( 

input clock,
input reset, 
input [Bit_Num-1 : 0] Data_In,
input Data_In_En,
output reg [Word_Size-1 : 0] Data_Out 



);


wire [Word_Size-1 : 0] DataOut;
wire [Word_Size-2 : 0] Inc; 
wire [Word_Size-1 : 0] Wire_Data_Out;

assign Inc=Data_In*Inc_Coef;// Number of increment for sent data
reg [Bit_Num-1 : 0] Mem_Add;


initial begin
	Data_Out<=0;
	Mem_Add<=0;
end

always @(posedge clock) begin
	 Data_Out<={~DataOut[9],DataOut[8:0]};
	if(~reset) begin

		Mem_Add<=0;
	end	
	else begin
		Mem_Add<=Mem_Add+Inc;
	end
end


SineMem SineMem (
  .a(Mem_Add), // input [9 : 0] a
  .clk(clock), // input clk
  .spo(DataOut) // output [9 : 0] spo
);



endmodule
