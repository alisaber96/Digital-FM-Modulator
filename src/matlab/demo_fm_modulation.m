clear;
close all;
clc;

scriptDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(fileparts(scriptDir));
outDir = fullfile(repoRoot, 'generated', 'audio');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

tr = 5;
Fs = 9600;
Fc = 4000;
Fdev = 5e3;

voiceFile = fullfile(scriptDir, 'voice.mat');
if isfile(voiceFile)
    voiceData = load(voiceFile);
    if isfield(voiceData, 'd')
        d = voiceData.d;
    else
        names = fieldnames(voiceData);
        d = voiceData.(names{1});
    end
else
    t = (0:1/Fs:(tr - 1/Fs)).';
    d = 0.4*sin(2*pi*440*t) + 0.2*sin(2*pi*660*t);
end

d = d(:);
if isempty(d)
    error('Input audio is empty.');
end

audiowrite(fullfile(outDir, 'MyOrigVoice.wav'), d, Fs);
figure;
pwelch(d,[],[],[],Fs);

fms = fmmod(d, Fc, Fs, Fdev, 0);
figure;
pwelch(fms,[],[],[],Fs);
audiowrite(fullfile(outDir, 'MyFmVoice.wav'), fms, Fs);

sdemod = fmdemod(fms, Fc, Fs, Fdev, 0);
figure;
sampleCount = min(500, numel(d));
plot(d(1:sampleCount));
hold on
plot(sdemod(1:sampleCount));
audiowrite(fullfile(outDir, 'MyVoice.wav'), sdemod, Fs);
hold off
