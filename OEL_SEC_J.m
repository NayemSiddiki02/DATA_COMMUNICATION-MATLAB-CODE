clc;
clear all;

% Input digital signals
x1 = [1 0 1 0 1];
x2 = [0 1 0 1 0];
no_bits = length(x1);
bit_rate = 1; % 1 bps
pulse_per_bit = 1;
pulse_duration = 1 / (pulse_per_bit * bit_rate); % = 1 second
no_pulses = no_bits * pulse_per_bit;

samples_per_pulse = 1000;
fs = samples_per_pulse / pulse_duration; % = 1000 Hz
t = 0:1/fs:(no_pulses * pulse_duration - 1/fs);
no_samples = length(t);

max_voltage = 5;
min_voltage = 0;

%----------DIGITAL SIGNAL---------

% Generate digital signal for x1
dig_sig1 = zeros(1, no_samples);
for i = 1:length(x1)
    if x1(i) == 1
        dig_sig1(((i-1)*samples_per_pulse + 1):(i*samples_per_pulse)) = max_voltage;
    else
        dig_sig1(((i-1)*samples_per_pulse + 1):(i*samples_per_pulse)) = min_voltage;
    end
end

% Generate digital signal for x2
dig_sig2 = zeros(1, no_samples);
for j = 1:length(x2)
    if x2(j) == 1
        dig_sig2(((j-1)*samples_per_pulse + 1):(j*samples_per_pulse)) = max_voltage;
    else
        dig_sig2(((j-1)*samples_per_pulse + 1):(j*samples_per_pulse)) = min_voltage;
    end
end

%------PLOTTING UNIPOLAR NRZ-------
figure;
subplot(7,1,1);
plot(t, dig_sig1, 'LineWidth', 1.5)
grid on
xlabel('Time (s)')
ylabel('Voltage (V)')
ylim([min_voltage - 0.2*max_voltage, max_voltage + 0.2*max_voltage])
title(['Unipolar NRZ for x1 = ', num2str(x1)])

subplot(7,1,2);
plot(t, dig_sig2, 'LineWidth', 1.5)
grid on
xlabel('Time (s)')
ylabel('Voltage (V)')
ylim([min_voltage - 0.2*max_voltage, max_voltage + 0.2*max_voltage])
title(['Unipolar NRZ for x2 = ', num2str(x2)])

%------ASK MODULATION------
f1 = 2; % Carrier frequency for x1
f2 = 4; % Carrier frequency for x2
ask1 = zeros(1, no_samples);
ask2 = zeros(1, no_samples);

for i = 1:no_bits
    idx_start = (i-1)*samples_per_pulse + 1;
    idx_end = i*samples_per_pulse;
    t_segment = t(idx_start:idx_end);
    
    % ASK for x1
    if x1(i) == 1
        ask1(idx_start:idx_end) = sin(2*pi*f1*t_segment);
    else
        ask1(idx_start:idx_end) = 0;
    end
    
    % ASK for x2
    if x2(i) == 1
        ask2(idx_start:idx_end) = sin(2*pi*f2*t_segment);
    else
        ask2(idx_start:idx_end) = 0;
    end
end

% Plot ASK for x1
subplot(7,1,3);
plot(t, ask1, 'b', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('ASK Modulated Signal for x1');
axis([0 no_bits -1.5 1.5]);

% Plot ASK for x2
subplot(7,1,4);
plot(t, ask2, 'r', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('ASK Modulated Signal for x2');
axis([0 no_bits -1.5 1.5]);

% Composite signal (FDM)
composite_signal = ask1 + ask2;

% Plot Composite Signal
subplot(7,1,5);
plot(t, composite_signal, 'k', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('Composite Signal (FDM)');
axis([0 no_bits -2 2]);

%% --- Demodulation ---

% Carrier signals for demodulation
carrier1 = sin(2*pi*f1*t);
carrier2 = sin(2*pi*f2*t);

% Multiply with carriers
mixed1 = composite_signal .* carrier1;
mixed2 = composite_signal .* carrier2;

% Low-pass filter design
cutoff_freq = 1.5; % Cutoff frequency slightly higher than bit rate
[b,a] = butter(5, cutoff_freq/(fs/2), 'low');

% Apply low-pass filter
filtered1 = filter(b, a, mixed1);
filtered2 = filter(b, a, mixed2);

% Threshold detection and bit recovery
recovered_x1 = zeros(1, no_bits);
recovered_x2 = zeros(1, no_bits);

for i = 1:no_bits
    % Get samples for current bit
    idx_start = (i-1)*samples_per_pulse + 1;
    idx_end = i*samples_per_pulse;
    
    % Average the filtered signal over the bit duration
    avg1 = mean(filtered1(idx_start:idx_end));
    avg2 = mean(filtered2(idx_start:idx_end));
    
    % Apply threshold (0.25 is half of the expected amplitude)
    recovered_x1(i) = avg1 > 0.25;
    recovered_x2(i) = avg2 > 0.25;
end

% Reconstruct digital signals for plotting
rec_sig1 = zeros(1, no_samples);
rec_sig2 = zeros(1, no_samples);

for i = 1:no_bits
    if recovered_x1(i) == 1
        rec_sig1(((i-1)*samples_per_pulse + 1):(i*samples_per_pulse)) = max_voltage;
    else
        rec_sig1(((i-1)*samples_per_pulse + 1):(i*samples_per_pulse)) = min_voltage;
    end
    
    if recovered_x2(i) == 1
        rec_sig2(((i-1)*samples_per_pulse + 1):(i*samples_per_pulse)) = max_voltage;
    else
        rec_sig2(((i-1)*samples_per_pulse + 1):(i*samples_per_pulse)) = min_voltage;
    end
end

% Plot Recovered Digital Signals
subplot(7,1,6);
plot(t, rec_sig1, 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
ylim([min_voltage - 0.2*max_voltage, max_voltage + 0.2*max_voltage]);
title(['Recovered Unipolar NRZ for x1 = ', num2str(recovered_x1)]);

subplot(7,1,7);
plot(t, rec_sig2, 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
ylim([min_voltage - 0.2*max_voltage, max_voltage + 0.2*max_voltage]);
title(['Recovered Unipolar NRZ for x2 = ', num2str(recovered_x2)]);

