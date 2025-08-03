clc;
clear;

% Time duration for the signal
time_duration = 0.2;

% Amplitudes and frequencies of signal components
a = [0.4 0.6 0.8];
f = [5 12 20];

% Analog signal generation with high resolution
analog_t = 0:0.0001:time_duration;
analog_sig = a(1)*sin(2*pi*f(1)*analog_t) + a(2)*cos(2*pi*f(2)*analog_t) + a(3)*sin(2*pi*f(3)*analog_t + pi/4);

subplot(4,1,1)
plot(analog_t, analog_sig, 'linewidth', 1.5)
grid on
xlabel('Time in seconds')
ylabel('Amplitude in volts')
title('Analog Signal')

% Sampling parameters
fs = 250;            % Sampling frequency in Hz
ts = 1/fs;           % Sampling interval in seconds
samp_t = 0:ts:time_duration;

% Sampled signal
samp_sig = a(1)*sin(2*pi*f(1)*samp_t) + a(2)*cos(2*pi*f(2)*samp_t) + a(3)*sin(2*pi*f(3)*samp_t + pi/4);

subplot(4,1,2)
stem(samp_t, samp_sig, 'o', 'linewidth', 1.5)
grid on
xlabel('Time in seconds')
ylabel('Amplitude in volts')
title('Sampled Signal')

% Quantization parameters
nb = 3;              % Number of bits
L = 2^nb - 1;        % Number of quantization levels
delta = (max(samp_sig) - min(samp_sig)) / L;  % Quantization step size

% Quantization of sampled signal
quant_sig = min(samp_sig) + round((samp_sig - min(samp_sig)) / delta) * delta;

subplot(4,1,3)
stairs(samp_t, quant_sig, 'linewidth', 1.5)
xlabel('Time in seconds')
ylabel('Amplitude in volts')
title('Quantized Signal')
grid on

% Encoding (convert quantized indices to binary)
i = round((samp_sig - min(samp_sig)) / delta);         % Index values
dig_data_matrix = de2bi(i, nb);                        % Binary matrix
dig_data = reshape(dig_data_matrix', 1, []);           % Convert to 1D bitstream

% Display index values and bitstream
disp(['Index values from quantization: ', num2str(i)])
disp(['Encoded bitstream: ', num2str(dig_data)])

% Quantization error
error = abs(samp_sig - quant_sig);

subplot(4,1,4)
plot(samp_t, error, 'linewidth', 1.5)
xlabel('Time in seconds')
ylabel('Error in volts')
title('Quantization Error')
grid on
