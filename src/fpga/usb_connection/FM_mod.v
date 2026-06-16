`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    13:27:40 05/07/2018 
// Design Name: 
// Module Name:    FM_Mod 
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
module FM  #( parameter Word_Size=13 , Bit_Num=8 , MemOutBitNum=10 , SignBitNum=1, InterpolatedBitNum=2 )(

input clock,
input reset, 
input [Bit_Num-1 : 0] Data_In,
output reg [Word_Size-1 : 0] Data_Out,
output reg [Word_Size-1 : 0] Data_Out_Plus
    );



wire [9 : 0] DataOut;
wire [Word_Size-2 : 0] Inc; 


assign Inc=Data_In+1;// Number of increment for sent data
reg [11:0] MemAdd;
reg [1:0] State;
reg [1:0] Substate;
reg [16:0] Cnt;
reg [15:0] CntTmp;
reg sign;
reg [1:0] interpolation00=00;
reg [1:0] interpolation01=01;
reg [1:0] interpolation10=10;
reg [1:0] interpolation11=11;
reg [Word_Size : 0] TwosComplementMaker=13'b1000000000000; 
reg [Word_Size-1 : 0] TwosComplement; 


initial begin
	Data_Out<=0;
	MemAdd<=0;
	State<=0;
	Cnt<=0;
	CntTmp<=0;
	Substate<=0;
	sign<=0;
	TwosComplementMaker<=13'b1000000000000; 
	TwosComplement<=0;
	Data_Out_Plus<=0;
end


always @(posedge clock) begin
	if (~reset) begin
		Data_Out<=0;
		MemAdd<=0;
		State<=0;
		Cnt<=0;
		TwosComplementMaker<=13'b1000000000000;
		TwosComplement<=0;
		Data_Out_Plus<=0;
		CntTmp<=0;
	end
	else begin
		Data_Out_Plus<={~Data_Out[Word_Size-1],Data_Out[Word_Size-2:0]};
		TwosComplement<=TwosComplementMaker-{sign,DataOut};
		CntTmp<=Cnt;
		Cnt<=Cnt+Inc;
		if (State==0)begin
			if (Cnt>16380 | MemAdd>MemAdd+Inc ) begin
				State<=1;
				MemAdd<=MemAdd;
			end
			else begin
				if (Substate==0) begin
					MemAdd<=MemAdd+Inc;
					Data_Out<={sign,DataOut,interpolation00};
					Substate<=1;
				end
				else if (Substate==1) begin
					Data_Out<={sign,DataOut,interpolation01};
					Substate<=2;
				end
				else if (Substate==2) begin
					Data_Out<={sign,DataOut,interpolation10};
					Substate<=3;
				end
				else if (Substate==3) begin
					Data_Out<={sign,DataOut,interpolation11};
					Substate<=0;
				end
			end
		end
		else if(State==1) begin
			if (Cnt>32761 | MemAdd < MemAdd - Inc) begin
				State<=2;
				MemAdd<=MemAdd;
			end
			else begin
				if (Substate==0) begin
					MemAdd<=MemAdd-Inc;
					Data_Out<={sign,DataOut,interpolation11};
					Substate<=1;
				end
				else if (Substate==1) begin
					Data_Out<={sign,DataOut,interpolation10};
					Substate<=2;
				end
				else if (Substate==2) begin
					Data_Out<={sign,DataOut,interpolation01};
					Substate<=3;
				end
				else if (Substate==3) begin
					Data_Out<={sign,DataOut,interpolation00};
					Substate<=0;
				end
			end
		end
		else if(State==2) begin
			if (Cnt>49140 | MemAdd > MemAdd + Inc) begin
				State<=3;
				MemAdd<=MemAdd;
			end
			else begin
				if (Substate==0) begin
					MemAdd<=MemAdd+Inc;
					Data_Out<={TwosComplement,interpolation11};
					Substate<=1;
				end
				else if (Substate==1) begin
					Data_Out<={TwosComplement,interpolation10};
					Substate<=2;
				end
				else if (Substate==2) begin
					Data_Out<={TwosComplement,interpolation01};
					Substate<=3;
				end
				else if (Substate==3) begin
					Data_Out<={TwosComplement,interpolation00};
					Substate<=0;
				end
			end
		end
		else if(State==3) begin
			if (Cnt>65500 | MemAdd < MemAdd - Inc) begin
				State<=0;
				MemAdd<=0;
				Cnt<=0;
			end
			else begin
				if (Substate==0) begin
					MemAdd<=MemAdd-Inc;
					Data_Out<={TwosComplement,interpolation00};
					Substate<=1;
				end
				else if (Substate==1) begin
					Data_Out<={TwosComplement,interpolation01};
					Substate<=2;
				end
				else if (Substate==2) begin
					Data_Out<={TwosComplement,interpolation10};
					Substate<=3;
				end	
				else if (Substate==3) begin
					Data_Out<={TwosComplement ,interpolation11};
					Substate<=0;
				end
			end	
		end
	end
end


Mem Mem (
  .clka(clock), // input clka
  .addra(MemAdd), // input [11 : 0] addra
  .douta(DataOut) // output [9 : 0] douta
);



endmodule
