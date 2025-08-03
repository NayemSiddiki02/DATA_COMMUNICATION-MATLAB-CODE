clc
clear
fs=8000;
t=0:1/fs:1-1/fs;
signal=1.5*sin(2*pi*2*t)+0.9*cos(2*pi*10*t)+1.1*sin(2*pi*20*t);
s=0.4;
n=s*randn(size(signal));
disp('snr in dB:')
snr_dB=snr(signal,n) % return snr in dB using built in function
disp('bandwidth of the signal:')
bw=obw(signal,fs) % bandwdith of the signal 
snr_lin=10^(snr_dB/10) % snr in linear scale 
c=bw*log2(1+snr_lin) % shanon limit for channel capacity (b/s)
% to calculate optimal number of voltage level L
disp('numebr of voltage level:')
L=ceil(2^(c/(2*bw)))
br=2*bw*log2(L) % Nyquist bit rate 

% snr calculation method-1
sigpow=(1.5^2)+(0.9^2)+(1.1^2);
npow=s^2;
snr_lin2=sigpow/npow;
snr_dB2=10*log10(snr_lin2)

%snr calculation method-2
sp=rms(signal.^2);
np=rms(n.^2);
snr_dB3=10*log10(sp/np)







