clear
clc
memory_size = 12 ;
int_pol = 2 ;
step_size = 1/(2^(memory_size+int_pol)) ;
mem  = @(x) sin(2*pi/step_size*x);
f_sys = 2.5e6 ;
t_test = 1e-4 ;
inc_s1 = 1:256 ;
inc_s2 = 1:256 ;
t = 1 : t_test*f_sys;
a = (-1).^t ;
% load result.mat
% % % t_s1 = inc_s1'*t ;
% % % t_s2 = inc_s2'*t ;
% % % s1 = logical(ceil(0.5*mem(t_s1)));
% % % s2 = logical(ceil(0.5*mem(t_s2)));
% % % for i=1:256
% % %     for j=1:256
% % %         temp3 = xor(s1(i,:),s2(j,:));
% % %         temp2= temp3.*a ;
% % %         temp = temp2 + [0,temp2(1:end-1)];
% % %         temp2= size(find(temp==0));
% % %         counter(i,j)=(2500-temp(1,2))/2;
% % %     end
% % % end
% % % save ('result.mat' , 's1', 's2' , 't_s1', 't_s2', 'counter');



