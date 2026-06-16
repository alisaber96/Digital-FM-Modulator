close all;
clc;
clear;

scriptDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(scriptDir));
outDir = fullfile(repoRoot, 'src', 'fpga', 'fm_modulator');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

NumSamp = 2^10;
m = (0:NumSamp-1);
sa = sin(2*pi*(1/NumSamp)*m);
WordLenght = 10;
level = 2^(WordLenght-1);
sa = sa .* (level - 0.01); % -0.01 => no +level (+512)
sa = fix(sa);
plot(sa);

f = fopen(fullfile(outDir, 'SineMem.coe'), 'w');
for i = 1:NumSamp-1
    fprintf(f, '%d,\r\n', sa(i));
end

fprintf(f, '%d;\r\n', sa(NumSamp));
fclose(f);
