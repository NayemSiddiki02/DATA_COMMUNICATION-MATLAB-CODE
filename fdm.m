clc;
clear all;

x1 = [1 0 1 0 1];
x2 = [0 1 0 1 0];
no_bits = 5;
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

%------PLOTING UNIPOLAR NRZ-------
subplot(5,1,1);
plot(t, dig_sig1, 'LineWidth', 1.5)
grid on
xlabel('Time (s)')
ylabel('Voltage (V)')
ylim([min_voltage - 0.2*max_voltage, max_voltage + 0.2*max_voltage])
title(['Unipolar NRZ for x1 = ', num2str(x1)])

subplot(5,1,2);
plot(t, dig_sig2, 'LineWidth', 1.5)
grid on
xlabel('Time (s)')
ylabel('Voltage (V)')
ylim([min_voltage - 0.2*max_voltage, max_voltage + 0.2*max_voltage])
title(['Unipolar NRZ for x2 = ', num2str(x2)])

%------ASK MODULATION USING UNIVERSAL TIME------
f1 = 2; f2 = 4;
ask = zeros(1, no_samples);
ask1 = zeros(1, no_samples);

for i = 1:no_bits
    idx_start = (i-1)*samples_per_pulse + 1;
    idx_end = i*samples_per_pulse;
    t_segment = t(idx_start:idx_end);

    if x1(i) == 1
        ask(idx_start:idx_end) = sin(2*pi*f1*t_segment);
    else
        ask(idx_start:idx_end) = 0;
    end

    if x2(i) == 1
        ask1(idx_start:idx_end) = sin(2*pi*f2*t_segment);
    else
        ask1(idx_start:idx_end) = 0;
    end
end

% Plot ASK for x1
subplot(5,1,3);
plot(t, ask, 'b', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('ASK Modulated Signal for x1');
axis([0 no_bits -1.5 1.5]);

% Plot ASK for x2
subplot(5,1,4);
plot(t, ask1, 'r', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('ASK Modulated Signal for x2');
axis([0 no_bits -1.5 1.5]);

% Composite signal (sum of ask and ask1)
mod_ask = ask + ask1;

subplot(5,1,5);
plot(t, mod_ask, 'k', 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('Composite ASK Signal (ask + ask1)');
axis([0 no_bits -2 2]);

%-----------------------

%% Time Vector
t = 0:1/fs:(length(x1)*pulse_duration)-1/fs; 
t1 = t; 
t2 = t; 

%% Carrier Signals
Cm1 = 5; 
fc1 = f1; 
carrier1 = Cm1 * sin(2 * pi * fc1 * t);

Cm2 = 5; 
fc2 = f2; 
carrier2 = Cm2 * sin(2 * pi * fc2 * t);

%% Bandpass Filters Design
[num1, den1] = butter(5, [(fc1 - 1)/(fs/2), (fc1 + 1)/(fs/2)]);
[num2, den2] = butter(5, [(fc2 - 1)/(fs/2), (fc2 + 1)/(fs/2)]);

bpf1 = filter(num1, den1, mod_ask);
bpf2 = filter(num2, den2, mod_ask);

%% Mixing
z1 = 2 * bpf1 .* carrier1;
z2 = 2 * bpf2 .* carrier2;

%% Lowpass Filter Design
[num4, den4] = butter(5, (fc1 + 1)/(fs/2)); 
[num5, den5] = butter(5, (fc2 + 1)/(fs/2)); 

rec1 = filter(num4, den4, z1);
rec2 = filter(num5, den5, z2);

%% Threshold Detection
recovered_x1 = [];
recovered_x2 = [];

for i = 1:length(x1)
    segment1 = rec1((i-1)*samples_per_pulse+1:i*samples_per_pulse);
    segment2 = rec2((i-1)*samples_per_pulse+1:i*samples_per_pulse);

    avg1 = sum(segment1) / length(segment1);
    avg2 = sum(segment2) / length(segment2);

    recovered_x1 = [recovered_x1, avg1 > 0.5]; % Adjusted threshold
    recovered_x2 = [recovered_x2, avg2 > 0.5];
end

%% Reconstruct Digital Signals
rec_bit1 = [];
rec_bit2 = [];

for n = 1:length(recovered_x1)
    if recovered_x1(n) == 1
        se = 5 * ones(1, samples_per_pulse);
    else
        se = zeros(1, samples_per_pulse);
    end
    rec_bit1 = [rec_bit1, se];

    if recovered_x2(n) == 1
        se = 5 * ones(1, samples_per_pulse);
    else
        se = zeros(1, samples_per_pulse);
    end
    rec_bit2 = [rec_bit2, se];
end

%% Plot Recovered Signals
subplot(7, 1, 6);
plot(t1, rec_bit1, 'LineWidth', 2.5); grid on;
axis([0 pulse_duration*length(x1) 0 5]);
ylabel('Amplitude (V)');
xlabel('Time (sec)');
title('Recovered Digital Signal for Source 1');

subplot(7, 1, 7);
plot(t2, rec_bit2, 'LineWidth', 2.5); grid on;
axis([0 pulse_duration*length(x2) 0 5]);
ylabel('Amplitude (V)');
xlabel('Time (sec)');
title('Recovered Digital Signal for Source 2');
