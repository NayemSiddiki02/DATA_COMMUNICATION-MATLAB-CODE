% =========================
% (a) Generate and plot x1, x2, x3
% =========================

A1 = 2;                         % Amplitude of first signal (G*D = 1*2)
A2 = 12;                        % Amplitude of second signal (A*F = 2*6)
t = 0:pi/100:2*pi;              % Time vector from 0 to 2pi in steps of pi/100

x1 = A1 * cos(2*pi*(5*100)*t);  % x1 = A1 * cos(2pi * 500 * t)
x2 = A2 * cos(2*pi*(6*100)*t);  % x2 = A2 * cos(2pi* 600 * t)
x3 = x1 + x2;                   % Composite signal: sum of x1 and x2

plot(t, x1, 'b', 'linewidth', 2);    % Plot x1 in blue
hold on;
plot(t, x2, 'g', 'linewidth', 2);    % Plot x2 in green
hold on;
plot(t, x3, 'r', 'linewidth', 2);    % Plot x3 in red (sum)
xlabel('time in seconds')            % X-axis label
ylabel('Amplitude in volts')         % Y-axis label
title('Signals of Different Frequencies')  % Plot title

% =========================
% (b) Plot x3 over two cycles
% =========================

A1 = 2;                     % Re-declare amplitude A1
A2 = 12;                    % Re-declare amplitude A2
f1 = 500;                   % Frequency of x1
f2 = 600;                   % Frequency of x2
fs = 20000;                 % Sampling frequency (>= 20 * max(f1,f2))
Tf = 1 / gcd(f1, f2);       % Fundamental period using GCD (Tf = 1/100)

t = -2*Tf : 1/fs : 2*Tf;    % Time vector to capture ~2 cycles

x1 = A1 * cos(2*pi*f1*t);   % Generate x1 with frequency f1
x2 = A2 * cos(2*pi*f2*t);   % Generate x2 with frequency f2
x3 = x1 + x2;               % Composite signal x3

plot(t, x3, 'r', 'linewidth', 2);   % Plot x3 in red
xlabel('Time (seconds)');          % X-axis label
ylabel('Amplitude (volts)');       % Y-axis label
title('Sum of Two Signals Over Two Cycles'); % Plot title
grid on;                           % Show grid
xlim([-2*Tf, 2*Tf]);               % Set X-axis limits to full cycle

% =========================
% (c) Frequency domain plot and bandwidth
% =========================

fs = 1000;                       % Sampling frequency for FFT
t = 0:1/fs:1-1/fs;               % 1 second time vector (1000 samples)
f1 = 500;                        % Frequency for x1
f2 = 600;                        % Frequency for x2
A1 = 2;                          % Amplitude A1
A2 = 12;                         % Amplitude A2

x1 = A1 * cos(2*pi*f1*t);        % Generate signal x1
x2 = A2 * cos(2*pi*f2*t);        % Generate signal x2
x3 = x1 + x2;                    % Sum of the signals

fx3 = fft(x3);                   % Compute FFT of x3
fx3 = fftshift(fx3)/(fs/2);      % Center FFT and scale
f = fs/2 * linspace(-1,1,fs);    % Frequency axis from -fs/2 to fs/2

figure;
plot(f, abs(fx3), 'LineWidth', 1.5);   % Plot magnitude spectrum
title('Magnitude FFT of x₃');         % Title of plot
axis([-700 700 0 15])                 % Set visible frequency range
xlabel('Frequency (Hz)');             % X-axis label
ylabel('Magnitude');                  % Y-axis label

bandwidth = obw(x3, fs)               % Calculate occupied bandwidth

% =========================
% (d) Add noise and plot noisy signal FFT
% =========================

fs = 1000;                            % Sampling frequency
t = 0:1/fs:1-1/fs;                    % 1 second time vector

x1 = A1 * cos(2*pi*f1*t);             % Re-create x1
x2 = A2 * cos(2*pi*f2*t);             % Re-create x2
x3 = x1 + x2;                         % Re-create x3

fftSignal = fft(x3);                  % FFT of x3
fftSignal = fftshift(fftSignal)/(fs/2); % Centered and scaled FFT
f = fs/2 * linspace(-1,1,fs);         % Frequency axis

noise = 2 * randn(size(x3));          % Generate Gaussian noise

figure;
plot(t, noise)                        % Plot time-domain noise
xlabel('Time (s)');
ylabel('Amplitude');
title('Time-Domain Noise');

fftNoise = fft(noise);                % FFT of noise
fftNoise = fftshift(fftNoise)/(fs/2); % Center and scale

figure;
plot(f, abs(fftNoise))               % Plot FFT of noise
title('Magnitude FFT of Noise');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

noisySignal = x3 + noise;            % Add noise to signal x3

figure;
plot(t, noisySignal)                 % Time-domain noisy signal
xlabel('Time (s)');
ylabel('Amplitude');
title('Time-Domain Noisy Signal');

fftNoisySignal = fft(noisySignal);              % FFT of noisy signal
fftNoisySignal = fftshift(fftNoisySignal)/(fs/2); % Center and scale

figure;
plot(f, abs(fftNoisySignal))         % Plot FFT of noisy signal
title('Magnitude FFT of Noisy Signal');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

band = obw(noisySignal, fs)          % Calculate bandwidth of noisy signal
