
% Load dataset
data = load('D:\FSAEMain\LTS 25.0\Powertrain\Test Run 12 Clean.mat');

% Prepare inputs directly from telemetry structs
Torque    = data.Motor_Torque__Updated_.Value;
Speed     = data.Corr_Speed.Value;
Throttle  = data.Throttle_Pedal.Value;
dist      = 1:length(Speed);
LapseTime = data.Power.Time; % <--- USE ACTUAL TIME VECTOR IN SECONDS

% Run prediction
[kWh_Usage, power_map] = predictEnergyUsageV2(Torque, Speed, Throttle, dist, LapseTime);

% Calculate Actual kWh from measured telemetry
actual_power = data.Power.Value(:);
actual_time  = data.Power.Time(:);
dt = [0; diff(actual_time)] / 3600;

actual_kWh = sum(((actual_power(1:end-1) + actual_power(2:end)) / 2) .* dt(2:end));

% Calculate Error
error_percent = abs(kWh_Usage - actual_kWh) / actual_kWh * 100;

% Display results in Command Window
fprintf('\n================ RESULTS ================\n');
fprintf('Actual Energy:    %.4f kWh\n', actual_kWh);
fprintf('Simulated Energy: %.4f kWh\n', kWh_Usage);
fprintf('Full Lap Error:   %.2f%%\n', error_percent);
fprintf('=========================================\n\n');

% Plot Simulated vs. Measured Power Over Time
figure;
plot(actual_time, actual_power, 'b-', 'LineWidth', 1.2, 'DisplayName', 'Actual Telemetry');
hold on;
plot(actual_time, power_map, 'r--', 'LineWidth', 1.0, 'DisplayName', 'Simulated Model');
xlabel('Time (s)');
ylabel('Power (kW)');
title(['Model Validation (Error: ', num2str(error_percent, '%.2f'), '%)']);
legend('Location', 'northeast');
grid on;