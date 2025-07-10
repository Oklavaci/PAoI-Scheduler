% estimate_battery_lifetime.m
% MATLAB conversion of the provided Python battery‐lifetime script

%% 1) Parameters
EXPLORATION_MODE = "WITH_PERIOD";       % "WITH_PERIOD" or "WITHOUT_PERIOD"
EXPLORATION_MODE_RECEIVE_CURRENT = 8.5/1000;  % A
EXPLORATION_FORWARDING_TOTAL_CHARGE = 0.063;  % C per message
EXPLORATION_FORWARDING_TIME = 4.22;           % s per message
RELAY_OPERATION_VOLTAGE = 3.6;                % V (unused below)
TOTAL_CHARGE_OPERATION_CYCLE = 0.134;         % C per cycle
OPERATION_CYCLE_TIME = 13;                    % s per cycle
RELAY_SLEEP_CURRENT = 1.8/1e6;                % A
NUMBER_OF_CONNECTED_DEVICES = 10;
END_DEVICE_PERIOD = 0.16;                       % hours
NUMBER_OF_BATTERIES = 2;
BATTERY_CAPACITY_MAH = 2600;

%% 2) Total battery charge (C)
batteryCapacity_C = BATTERY_CAPACITY_MAH * NUMBER_OF_BATTERIES * 3.6;

%% 3) Exploration mode calculation
totalExplorationTime = END_DEVICE_PERIOD * 3600;  % s
totalForwardingTime = NUMBER_OF_CONNECTED_DEVICES * EXPLORATION_FORWARDING_TIME;
totalReceptionTime = totalExplorationTime - totalForwardingTime;
totalReceptionCharge = EXPLORATION_MODE_RECEIVE_CURRENT * totalReceptionTime;
totalForwardingCharge = EXPLORATION_FORWARDING_TOTAL_CHARGE * NUMBER_OF_CONNECTED_DEVICES;
totalExplorationCharge = totalReceptionCharge + totalForwardingCharge;
fprintf('Exploration mode consumption: %.2f%%\n', 100 * totalExplorationCharge / batteryCapacity_C);

%% 4) Operational mode calculation
operationalModeCycleTime = END_DEVICE_PERIOD * 3600;  % s
totalOperationTime = OPERATION_CYCLE_TIME * NUMBER_OF_CONNECTED_DEVICES;
totalSleepTime = operationalModeCycleTime - totalOperationTime;
totalOperationCharge = TOTAL_CHARGE_OPERATION_CYCLE * NUMBER_OF_CONNECTED_DEVICES;
totalSleepCharge = RELAY_SLEEP_CURRENT * totalSleepTime;
operationalCycleCharge = totalOperationCharge + totalSleepCharge;
fprintf('Operational mode consumption: %.4f%%\n', 100 * operationalCycleCharge / batteryCapacity_C);

%% 5) Lifetime calculation
explorationTimeHours = END_DEVICE_PERIOD;
totalOperationCycles = (batteryCapacity_C - totalExplorationCharge) / operationalCycleCharge;
operationalTimeHours = totalOperationCycles * END_DEVICE_PERIOD;
lifetimeHours = explorationTimeHours + operationalTimeHours;
lifetimeDays = lifetimeHours / 24;
lifetimeYears = lifetimeDays / 365;
fprintf('Estimated lifetime: %.2f hours (%.2f days, %.2f years)\n', lifetimeHours, lifetimeDays, lifetimeYears);
