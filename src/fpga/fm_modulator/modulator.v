
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    10:38:40 04/08/2018 
// Design Name: 
// Module Name:    modulator 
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
module modulator #( parameter Bit_Num=10 ,  Word_Size=10 , Sycle_Num=5 ,Sycle_Bit_Num = 3 ,Inc_Coef =5 , Inc_Bit_Num = Bit_Num+ Inc_Coef ,
Sample=1024)( 
input clock,
input reset, 
input [Bit_Num-1 : 0] Data_In,
output reg Data_In_En,
output reg [Word_Size-1 : 0] Data_Out 

    );
reg [Word_Size-1 : 0] Counter;
reg [Sycle_Bit_Num-1 : 0] Sycle_Count ;
reg [Bit_Num-1 : 0] Mem_Add;
reg [Word_Size-2 : 0] Sample_Count;
reg [Word_Size-1 : 0] Shift_Reg0;
reg [Word_Size-1 : 0] Shift_Reg1;
wire  [Word_Size-1 : 0] Wire_Data_Out ;
wire [Word_Size-2 : 0] Inc; 
wire [Word_Size-2 : 0] Sample_Num; 

assign Wire_Data_Out=Data_Out;
assign Inc=Data_In*Inc_Coef;// Number of increment for sent data
//assign Sample_Num=((Div/Inc)+1)*Inc_Coef;


initial begin
	Counter<=0;
	Data_Out<=0;
	Sycle_Count<=0;
	Data_In_En<=0;
	Mem_Add<=0;
	Sample_Count<=0;
	Shift_Reg0<=0;
	Shift_Reg1<=0;

end




always @(posedge clock ) begin
	if(~reset) begin
		Counter<=0;
		Data_Out<=0;
		Sycle_Count<=0;
		Data_In_En<=0;
		Mem_Add<=0;
		Sample_Count<=0;
		Shift_Reg0<=0;
		Shift_Reg1<=0;
	end
	else begin
		if (Shift_Reg0<Shift_Reg1) begin
				Sycle_Count<=Sycle_Count+1;
				Counter<=Counter+Inc;
				Shift_Reg0<=Counter;
				Shift_Reg1<=Shift_Reg0;
				if(Sycle_Count==Sycle_Num) begin
					Data_In_En<=1;
					Shift_Reg0<=0;
					Shift_Reg1<=0;
				end	
		end
		else begin
			Mem_Add<=Mem_Add+Inc;
			Data_In_En<=0;
			Counter<=Counter+Inc;
			Shift_Reg0<=Counter;
			Shift_Reg1<=Shift_Reg0;
		end
	end

	


	




end


SineMem SineMem (
  .a(Mem_Add), // input [9 : 0] a
  .spo(Wire_Data_Out) // output [9 : 0] spo
);



endmodule
