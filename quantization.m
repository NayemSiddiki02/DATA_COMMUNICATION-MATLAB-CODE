fs=1000;
t=0:1/fs:1-1/fs;
f1=3;
f2=6;
x1=15*sin(2*pi*f1*t);
x2=10*sin(2*pi*f2*t);
x=x1+x2; % Composite signal
n=8.*randn(size(x));
nx=x+n; % noisy composite signal
nx1=x1+n;
bw=obw(x,fs)

f=linspace(-1,1,fs)*(fs/2);
fx1=fft(x1);
fx1=fftshift(fx1)/(fs/2);

fx2=fft(x2);
fx2=fftshift(fx2)/(fs/2);

fx=fft(x);
fx=fftshift(fx)/(fs/2);

fnx=fft(nx);
fnx=fftshift(fnx)/(fs/2);

fnx1=fft(nx1);
fnx1=fftshift(fnx1)/(fs/2);

subplot(5,2,1)
plot(t,x1)
xlabel('Time (sec)')
ylabel('x1')
title ('x1 in time domain')

subplot(5,2,2)
stem(f,abs(fx1))
xlabel('frequency (Hz)')
ylabel('Amplitude (volts)')
title ('x1 in frequency domain')
axis([-10 10 0 20])

subplot(5,2,3)
plot(t,nx1)
xlabel('Time (sec)')
ylabel('x1')
title ('x1 in time domain')

subplot(5,2,4)
stem(f,abs(fnx1))
xlabel('frequency (Hz)')
ylabel('Amplitude (volts)')
title ('x1 in frequency domain')
axis([-10 10 0 20])


subplot(5,2,5)
plot(t,x2)
xlabel('Time (sec)')
ylabel('x2')
title ('x2 in time domain')

subplot(5,2,6)
stem(f,abs(fx2))
xlabel('frequency (Hz)')
ylabel('Amplitude (volts)')
title ('x2 in frequency domain')
axis([-10 10 0 20])


subplot(5,2,7)
plot(t,x)
xlabel('Time (sec)')
ylabel('x')
title ('Composite x in time domain')

subplot(5,2,8)
stem(f,abs(fx))
xlabel('frequency (Hz)')
ylabel('Amplitude (volts)')
title ('Composite x in frequency domain')
axis([-10 10 0 20])

subplot(5,2,9)
plot(t,nx)
xlabel('Time (sec)')
ylabel('nx')
title ('Composite noisy nx in time domain')

subplot(5,2,10)
stem(f,abs(fnx))
xlabel('frequency (Hz)')
ylabel('Amplitude (volts)')
title ('Noisy nx in frequency domain')
axis([-10 10 0 20])