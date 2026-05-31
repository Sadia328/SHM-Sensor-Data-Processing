%% SHM Sensor Data Processing — Precast Element Transport Monitoring
% Processes accelerometer and strain gauge data from a portable IoT SHM
% system deployed on precast concrete elements during transportation.
%
% Sensor system: 3-axis accelerometer + 3-channel strain gauge array
% Sampling rate: 100 Hz
% Monitoring duration: ~90 minutes (full transport cycle)
%
% Outputs:
%   1. Tilt angles (Theta_x, Theta_y) — low-pass filtered inclination
%   2. Dynamic acceleration (mg) — shock and vibration events
%   3. Strain evolution (microstrain) — structural response over transport
%
% Related publication:
%   Umer, S. et al. "Monitoring precast structures during transportation
%   using a portable sensing system", Automation in Construction (2022)
%   DOI: 10.1016/j.autcon.2022.104639
%
% Author: Sadia Umer | Chung-Ang University | 2022

clear
clc

%% =========================================================
%  1. DATA LOADING & CONCATENATION
%  =========================================================
% Load 5 consecutive measurement files (~20 min each)
dat1 = load('11121123.txt');
dat2 = load('11121143.txt');
dat3 = load('11121203.txt');
dat4 = load('11121223.txt');
dat5 = load('11121243.txt');

% Concatenate — skip first 100 rows of each file (sensor startup noise)
dat = [dat1(100:end,:); dat2(100:end,:); dat3(100:end,:); ...
       dat4(100:end,:); dat5(100:end,:)];

% Time vector (minutes) — 100 Hz sampling rate
t = (0:length(dat)-1) / 100 / 60;

%% =========================================================
%  2. SENSOR CALIBRATION
%  =========================================================
% Accelerometer offset (zero-g calibration values)
O = [-0.7402  -0.736  -0.7402];

% Sensitivity matrix (1/0.4 scaling per axis)
S = eye(3) * (1/0.4);

% Apply offset correction and sensitivity scaling
acce = bsxfun(@plus, [dat(:,2), dat(:,3), dat(:,4)], -O);
acce = acce * S;

%% =========================================================
%  3. TILT ANGLE ANALYSIS
%  =========================================================
% Calculate 3-axis tilt angles (degrees) from calibrated acceleration
theta1 = atan(acce(:,1) ./ sqrt(acce(:,2).^2 + acce(:,3).^2)) * 180/pi;
theta2 = atan(acce(:,2) ./ sqrt(acce(:,1).^2 + acce(:,3).^2)) * 180/pi;
theta3 = atan(sqrt(acce(:,1).^2 + acce(:,2).^2) ./ acce(:,3))  * 180/pi;

% 5th-order Butterworth low-pass filter (cutoff: 0.001 Hz)
% Extracts quasi-static tilt, removes dynamic vibration components
[b, a] = butter(5, 0.05/50, 'low');
th1 = filtfilt(b, a, theta1);
th2 = filtfilt(b, a, theta2);
th3 = filtfilt(b, a, theta3);

figure;
plot(t, th1, 'b', 'LineWidth', 1.2); hold on;
plot(t, th2, 'r', 'LineWidth', 1.2);
xlabel('Time (min)');
ylabel('Tilt Angle (degrees)');
title('Tilt Angle During Transport — Theta X and Theta Y');
legend('Theta\_x', 'Theta\_y');
xlim([0 90]); ylim([-10 10]);
grid on;

%% =========================================================
%  4. DYNAMIC ACCELERATION ANALYSIS
%  =========================================================
% Remove baseline (mean of first 100 samples) and convert to mg
acc = (acce - mean(acce(1:100,:))) * 1000;

figure;
plot(t, acc, 'LineWidth', 1.0);
xlabel('Time (min)');
ylabel('Acceleration (mg)');
title('Dynamic Acceleration During Transport');
legend('X-axis', 'Y-axis', 'Z-axis');
ylim([-800 800]);
grid on;

%% =========================================================
%  5. STRAIN GAUGE ANALYSIS
%  =========================================================
% Invert channel 1 (sensor orientation correction)
dat(:,5) = -dat(:,5);

% Reference strain to zero-strain window (minutes 6-7, stable condition)
str = (dat(:,[5 6 7]) - mean(dat(60*100*6 : 60*100*7, [5 6 7]))) * 48000;

% Per-channel calibration corrections (microstrain)
str(:,1) = str(:,1) - 36.86;
str(:,2) = str(:,2) + 48.97 - 21.51;
str(:,3) = str(:,3) + 133.1 + 5.68;

figure;
plot(t, str, 'LineWidth', 1.2);
xlim([0 90]); ylim([-300 300]);
legend('Gauge 3', 'Gauge 2', 'Gauge 1');
xlabel('Time (min)');
ylabel('Strain (\mu\epsilon)');
title('Strain Evolution During Transport Cycle');
grid on;
