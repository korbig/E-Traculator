%% Particle Swarm Optimization
% PSO with Visualisation
% Define topology
topo = 2;

% Define bounds for the number of gears and gear step
num_gears_bounds = [1, 3];  % Lower and upper bounds for number of gears
gear_step_bounds = 1:0.1: 3; % Lower and upper bounds for gear step

% Particle Swarm Optimization
% Define the power levels for the rear and front motors
rear_power_levels = 50:5:150;  % Rear motor power constraints
front_power_levels = 30:5:100; % Front motor power constraints
central_power_levels = 70:5:220;  % Central motor power constraints
implement_width = 1.5:1:1.5;  % Implement width constraints

% Adjust optimization variables and bounds based on topology
if topo == 1
    % Optimize central motor power
    nvars = 5;
    lb = [1, num_gears_bounds(1), gear_step_bounds(1), 1,1];
    ub = [length(central_power_levels), num_gears_bounds(2), length(gear_step_bounds), 2, length(implement_width)];

    % Objective function for central motor power
    objectiveFunction = @(x) calculate_Energy(topo, machineType(x(4)), ...
        central_power_levels(round(x(1))), ...
        [], ... % No rear or front motor power for central topology
        round(x(2)), ...
        gear_step_bounds(round(x(3))), implement_width(round(x(5))));
else
    % Optimize rear and front motor power
    nvars = 6;
    lb = [1, 1, num_gears_bounds(1), gear_step_bounds(1), 1, 1];
    ub = [length(rear_power_levels), length(front_power_levels), num_gears_bounds(2), length(gear_step_bounds), 2, length(implement_width)];

    % Objective function for rear and front motor power
    objectiveFunction = @(x) calculate_Energy(topo, machineType(x(5)), ...
        rear_power_levels(round(x(1))), ...
        front_power_levels(round(x(2))), ...
        round(x(3)), ...
        gear_step_bounds(round(x(4))), implement_width(round(x(6))));
end

% Initialize an array to store the best energy consumption per iteration
global iterationBestValues;
iterationBestValues = [];

% Set options for the PSO solver
options = optimoptions('particleswarm', ...
    'SwarmSize', 200, ...           % Number of particles in the swarm
    'MaxIterations', 20, ...       % Maximum number of iterations
    'InertiaRange', [0.7, 1.1], ... % Inertia weight range
    'SocialAdjustmentWeight', 0.2, ... % Weight for social (global) influence
    'SelfAdjustmentWeight', 0.5, ...   % Weight for cognitive (local) influence
    'Display', 'iter', ...          % Display iteration information
    'OutputFcn', @psoOutputFunction, ... % Set the custom output function
    'UseParallel', true,...
    'FunctionTolerance', 1e-4);           % Set to true if you have Parallel Computing Toolbox

% Run the particle swarm optimization
[x_opt, fval] = particleswarm(objectiveFunction, nvars, lb, ub, options);

% Decode the optimized values
if topo == 1
    optimal_central_power = central_power_levels(round(x_opt(1)));
    optimal_number_of_gears = round(x_opt(2));
    optimal_gear_step = gear_step_bounds(round(x_opt(3)));
    optimal_machine_type = machineType(x_opt(4));

    % Display the optimal parameters and the minimum energy consumption
    fprintf('Optimal Machine Type: %s\n', optimal_machine_type);
    fprintf('Optimal Central Motor Power: %d kW\n', optimal_central_power);
    fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
    fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
else
    optimal_rear_power = rear_power_levels(round(x_opt(1)));
    optimal_front_power = front_power_levels(round(x_opt(2)));
    optimal_number_of_gears = round(x_opt(3));
    optimal_gear_step = gear_step_bounds(round(x_opt(4)));
    optimal_machine_type = machineType(x_opt(5));
    optimal_implement_width=implement_width(round(x_opt(6)));

    % Display the optimal parameters and the minimum energy consumption
    fprintf('Optimal Machine Type: %s\n', optimal_machine_type);
    fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
    fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
    fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
    fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
    fprintf('Optimal Implement Width: %.2f m\n', optimal_implement_width);
end
fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);
%% Write results in excel sheet
selectedSheetName = 'ReferenceCycle';
timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS'); % current time stamp

results = {timestamp, optimal_machine_type, optimal_rear_power, optimal_front_power, ...
    optimal_number_of_gears, optimal_gear_step, optimal_implement_width, fval,options.SwarmSize,options.MaxIterations}; % results as cell

filename = 'H:\Masterarbeit\2102\Optimization_Results.xlsx'; 

sheetNames = {'Fertilize', 'Harrow', 'OneGear', ...
    'Reference','TwoGear', 'WorstCase','CentralMotor','CentralMotor_1G','CentralMotor_2G'}; % Define sheets

if exist(filename, 'file') == 2
    if ismember(selectedSheetName, sheetnames(filename))
        writetable(cell2table(results), filename, 'Sheet', selectedSheetName, 'WriteMode', 'append', 'WriteRowNames', false);
    else
        header = {'Timestamp', 'Machine Type', 'Rear Motor Power (kW)', 'Front Motor Power (kW)', ...
            'Number of Gears', 'Gear Step', 'Implement Width (m)', 'Energy Consumption (kWh/ha)','SwarmSize','MaxIterations'};
        results_table = cell2table([header; results], 'VariableNames', header);
        writetable(results_table, filename, 'Sheet', selectedSheetName);
    end
else
    header = {'Timestamp', 'Machine Type', 'Rear Motor Power (kW)', 'Front Motor Power (kW)', ...
        'Number of Gears', 'Gear Step', 'Implement Width (m)', 'Energy Consumption (kWh/ha)','SwarmSize','MaxIterations'};
    results_table = cell2table([header; results], 'VariableNames', header);
    writetable(results_table, filename, 'Sheet', selectedSheetName);
end

%% Plot the optimization progress
global iterationBestValues;
figure;
plot(1:length(iterationBestValues), iterationBestValues, '-o', 'LineWidth', 2);
xlabel('Iteration');
ylabel('Energy Consumption (kWh)');
title('Optimization Progress');
grid on;

% Function definitions must be below this point
function stop = psoOutputFunction(optimValues, state)  
    global iterationBestValues stagnationCount;  
    stop = false;  
    improvementThreshold = 0.001; % 0.1% improvement  

    switch state  
        case 'init'  
            iterationBestValues = [];  
            stagnationCount = 0;  
        case 'iter'  
            iterationBestValues(end+1) = optimValues.bestfval;  
            % Check for stagnation  
            if numel(iterationBestValues) > 1  
                improvement = abs(iterationBestValues(end-1) - iterationBestValues(end));  
                if improvement < improvementThreshold * iterationBestValues(end-1)  
                    stagnationCount = stagnationCount + 1;  
                else  
                    stagnationCount = 0;  
                end  
            end  
            % Terminate if stagnation exceeds 20 iterations  
            if stagnationCount >= 10  
                stop = true;  
            end  
        case 'done'  
            % Cleanup (optional)  
    end  
end  

% Helper function to decode machine type
function type = machineType(value)
    if round(value) == 1
        type = 'PSM';
    else
        type = 'IM';
    end
end
