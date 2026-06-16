clear
close all
clc
mem_size = 12;
int_pol = 2 ;
wave_form_part = 1/8 ;
tot_size = mem_size + int_pol ;
f_sys = 2.5e6 ;
% f_center = 2e6;
data_in =0:255;

data_temp = data_in + 1 ;
tot_address =((2^tot_size)/wave_form_part) ;
clk_counter = tot_address./data_temp;

output_signal_frequency = f_sys ./ clk_counter ;
f=output_signal_frequency;
temp = [output_signal_frequency,0]-[0,output_signal_frequency];

figure ;
plot(data_in,output_signal_frequency);
figure ;
plot(data_in,temp(1:256));