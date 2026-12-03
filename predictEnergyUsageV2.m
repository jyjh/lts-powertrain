function [kWh_Usage, power_map] = predictEnergyUsageV2(Torque, Speed, Throttle, dist, LapseTime)
    % 1. Load Model Parameters (Persistent in memory)
    persistent modelParams
    if isempty(modelParams)
        modelParams = load('EnergyModel.mat');
    end

    % 2. Shape Inputs into Vector Form
    Torque    = Torque(:);
    Speed     = Speed(:);
    Throttle  = Throttle(:);
    LapseTime = LapseTime(:);

    % Normalize throttle scaling if input is on [0, 100] vs [0, 1]
    if max(Throttle) <= 1.0
        Throttle = Throttle * 100;
    end

    % 3. Min-Max Normalization Using Saved Training Bounds across ALL points
    norm_Torque   = (Torque - modelParams.min_torque) / ...
                    (modelParams.max_torque - modelParams.min_torque);
                
    norm_Throttle = (Throttle - modelParams.min_throttle) / ...
                    (modelParams.max_throttle - modelParams.min_throttle);
                
    norm_Speed    = (Speed - modelParams.min_speed) / ...
                    (modelParams.max_speed - modelParams.min_speed);

    X_test = [norm_Torque, norm_Throttle, norm_Speed];

    % 4. Predict Power Draw (kW) Continuously (No zero-clipping)
    power_map = polyvaln(modelParams.best_fit.Model, X_test);
    power_map = power_map(:);

    % 5. Integrate Power Over Time to Get Energy (kWh)
    % Convert time increments (LapseTime in seconds) to hours
    dt = [0; diff(LapseTime)] / 3600;
    
    % Trapezoidal integration
    power_avg = (power_map(1:end-1) + power_map(2:end)) / 2;
    dt_intervals = dt(2:end);
    
    kWh_Usage = sum(power_avg .* dt_intervals);
end