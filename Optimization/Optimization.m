% This script contains multiple approaches for optimization, that is able
% to find the best powertrain configurations within the given constraints

%% Multistart method
% % Define the power levels for the rear and front motors
% rear_power_levels = 30:2.5:60;  % Rear motor power can be 30, 32.5, ..., 60 kW
% front_power_levels = 10:2.5:40; % Front motor power can be 10, 12.5, ..., 40 kW
% 
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% lb = [1, 1, 1, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 3, 3];  % Upper bounds
% 
% % Create a problem structure for fmincon
% problem = createOptimProblem('fmincon', ...
%     'objective', objectiveFunction, ...
%     'x0', rand(1, nvars), ...  % Initial guess
%     'lb', lb, ...
%     'ub', ub, ...
%     'options', optimoptions('fmincon', 'Display', 'iter', 'UseParallel', true));
% 
% % Use MultiStart to search for global minimum
% ms = MultiStart('UseParallel', true, 'Display', 'iter', 'MaxTime', 60);  % Run for max 1 hour
% 
% % Run the optimization with multiple starting points
% [x_ms, fval_ms] = run(ms, problem, 100);  % Run with 100 starting points
% 
% % Decode the optimized values
% optimal_rear_power = rear_power_levels(round(x_ms(1)));
% optimal_front_power = front_power_levels(round(x_ms(2)));
% optimal_number_of_gears = round(x_ms(3));
% optimal_gear_step = x_ms(4);
% 
% % Display the final optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval_ms);


%% Simulated Annealing approach with local search
% % Define the power levels for the rear and front motors
% rear_power_levels = 30:2.5:80;  % Rear motor power can be 30, 32.5, ..., 60 kW
% front_power_levels = 10:2.5:40; % Front motor power can be 10, 12.5, ..., 40 kW
% 
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% lb = [1, 1, 1, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 3, 3];  % Upper bounds
% 
% % Set options for Simulated Annealing
% sa_options = optimoptions('simulannealbnd', ...
%     'MaxIterations', 300, ...           % Increased number of iterations
%     'MaxFunctionEvaluations', 1500, ... % More function evaluations
%     'InitialTemperature', 50, ...       % Reduced initial temperature
%     'TemperatureFcn', @temperatureexp, ... % Exponential decay of temperature
%     'ReannealInterval', 100, ...        % Reanneal every 100 iterations
%     'Display', 'iter');              % Display iteration information           % Enable parallel processing
% 
% % Run Simulated Annealing
% [x_sa, fval_sa] = simulannealbnd(objectiveFunction, rand(1, nvars), lb, ub, sa_options);
% 
% % Use the result from Simulated Annealing as a starting point for local optimization
% local_optimization_function = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Perform local search using fminsearch (Nelder-Mead)
% x_final = fminsearch(local_optimization_function, x_sa);
% 
% % Decode the optimized values from the final hybrid optimization
% optimal_rear_power = rear_power_levels(round(x_final(1)));
% optimal_front_power = front_power_levels(round(x_final(2)));
% optimal_number_of_gears = round(x_final(3));
% optimal_gear_step = x_final(4);
% 
% % Display the final optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval_sa);

%% Simulated Annealing Approach
% % Define the power levels for the rear and front motors
% rear_power_levels = 30:2.5:80;  % Rear motor power can be 30, 32.5, ..., 60 kW
% front_power_levels = 10:2.5:40; % Front motor power can be 10, 12.5, ..., 40 kW
% 
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% lb = [1, 1, 1, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 3, 3];  % Upper bounds
% 
% % Set options for Simulated Annealing
% options = optimoptions('simulannealbnd', ...
%     'MaxIterations', 200, ...           % Maximum number of iterations
%     'MaxFunctionEvaluations', 1000, ... % Maximum number of function evaluations
%     'InitialTemperature', 100, ...      % Initial temperature (controls exploration)
%     'TemperatureFcn', @temperatureexp, ... % Temperature schedule (exponential decay)
%     'ReannealInterval', 100, ...        % Re-anneal after a fixed number of iterations
%     'Display', 'iter');               % Display iteration information
%                  % Use parallel processing if available
% 
% % Run Simulated Annealing
% [x_opt, fval] = simulannealbnd(objectiveFunction, rand(1, nvars), lb, ub, options);
% 
% % Decode the optimized values
% optimal_rear_power = rear_power_levels(round(x_opt(1)));
% optimal_front_power = front_power_levels(round(x_opt(2)));
% optimal_number_of_gears = round(x_opt(3));
% optimal_gear_step = x_opt(4);
% 
% % Display the optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);

%% Particle Swarm Optimization
% % Define the power levels for the rear and front motors
% rear_power_levels = 40:2.5:70;  % Rear motor power can be 30, 32.5, ..., 60 kW
% front_power_levels = 20:2.5:40; % Front motor power can be 10, 12.5, ..., 40 kW
% 
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% % x(1) will index the rear motor power levels
% % x(2) will index the front motor power levels
% % x(3) will be the number of gears (1 to 3)
% % x(4) will be the gear step (1 to 3)
% lb = [1, 1, 1, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 3, 3];  % Upper bounds
% 
% % Set options for the PSO solver
% options = optimoptions('particleswarm', ...
%     'SwarmSize', 100, ...           % Number of particles in the swarm
%     'MaxIterations', 20, ...       % Maximum number of iterations
%     'InertiaRange', [0.7, 1.1], ... % Inertia weight range
%     'SocialAdjustmentWeight', 1.49, ... % Weight for social (global) influence
%     'SelfAdjustmentWeight', 1.49, ...   % Weight for cognitive (local) influence
%     'Display', 'iter', ...          % Display iteration information
%     'UseParallel', true);           % Set to true if you have Parallel Computing Toolbox
% 
% % Run the particle swarm optimization
% [x_opt, fval] = particleswarm(objectiveFunction, nvars, lb, ub, options);
% 
% % Decode the optimized values
% optimal_rear_power = rear_power_levels(round(x_opt(1)));
% optimal_front_power = front_power_levels(round(x_opt(2)));
% optimal_number_of_gears = round(x_opt(3));
% optimal_gear_step = x_opt(4);
% 
% % Display the optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);


%%
%% PSO with Visualisation
% Define topology
topo = 2;

% Define bounds for the number of gears and gear step
num_gears_bounds = [1, 3];  % Lower and upper bounds for number of gears
gear_step_bounds = 1:0.1: 3; % Lower and upper bounds for gear step

% Particle Swarm Optimization
% Define the power levels for the rear and front motors
rear_power_levels = 50:5:150;  % Rear motor power constraints
front_power_levels = 10:5:60; % Front motor power constraints
central_power_levels = 30:2.5:60;  % Central motor power constraints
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
    'MaxIterations', 50, ...       % Maximum number of iterations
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

filename = 'Optimization_Results.xlsx'; 

sheetNames = {'ReferenceCycle', 'ReferenceCycle_Mowing', 'ReferenceCycle_Seeding', ...
    'ReferenceCycle_DiscHarrow', 'ReferenceCycle_Fertilizing', 'ReferenceCycle_Transport'}; % Define sheets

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
            if stagnationCount >= 20  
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








% %% PSO with visualisation
% 
% % Main script starts here
% 
% % Particle Swarm Optimization
% % Define the power levels for the rear and front motors
% rear_power_levels = 30:2.5:60;  % Rear motor power constraints
% front_power_levels = 40:2.5:70; % Front motor power constraints
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% lb = [1, 1, 2, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 2, 3];  % Upper bounds
% 
% % Initialize an array to store the best energy consumption per iteration
% global iterationBestValues;
% iterationBestValues = [];
% 
% % Set options for the PSO solver
% options = optimoptions('particleswarm', ...
%     'SwarmSize', 100, ...           % Number of particles in the swarm
%     'MaxIterations', 1, ...       % Maximum number of iterations
%     'InertiaRange', [0.7, 1.1], ... % Inertia weight range
%     'SocialAdjustmentWeight', 1.49, ... % Weight for social (global) influence
%     'SelfAdjustmentWeight', 0.49, ...   % Weight for cognitive (local) influence
%     'Display', 'iter', ...          % Display iteration information
%     'OutputFcn', @psoOutputFunction, ... % Set the custom output function
%     'UseParallel', true);           % Set to true if you have Parallel Computing Toolbox
% 
% % Run the particle swarm optimization
% [x_opt, fval] = particleswarm(objectiveFunction, nvars, lb, ub, options);
% 
% % Decode the optimized values
% optimal_rear_power = rear_power_levels(round(x_opt(1)));
% optimal_front_power = front_power_levels(round(x_opt(2)));
% optimal_number_of_gears = round(x_opt(3));
% optimal_gear_step = x_opt(4);
% 
% % Display the optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);
% 
% % Plot the optimization progress
% global iterationBestValues;
% figure;
% plot(1:length(iterationBestValues), iterationBestValues, '-o', 'LineWidth', 2);
% xlabel('Iteration');
% ylabel('Energy Consumption (kWh)');
% title('Optimization Progress');
% grid on;
% 
% % Function definitions must be below this point
% function stop = psoOutputFunction(optimValues, state)
%     global iterationBestValues;
%     stop = false; % Continue optimization
%     switch state
%         case 'init'
%             iterationBestValues = []; % Reset the global variable at the start
%         case 'iter'
%             iterationBestValues(end+1) = optimValues.bestfval; % Store the best fitness value
%         case 'done'
%             % Finalize or clean up if needed (optional)
%     end
% end



%% Optimization without visualization via genetic algorithm
% % Discrete power levels for rear and front motors
% rear_power_levels = 30:2.5:60;  % Rear motor power can be 50, 60, ..., 150 kW
% front_power_levels = 10:2.5:40; % Front motor power can be 20, 30, ..., 100 kW
% 
% 
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('IM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% % x(1) will index the rear motor power levels
% % x(2) will index the front motor power levels
% % x(3) will be the number of gears (1 to 3)
% % x(4) will be the gear step (1 to 3)
% lb = [1, 1, 1, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 3, 3];  % Upper bounds
% 
% % Define options for the genetic algorithm
% options = optimoptions('ga', ...
%     'PopulationSize', 200, ...        % Smaller population size for quicker testing
%     'MaxGenerations', 5, ...        % Limit the number of generations for testing
%     'CrossoverFraction', 0.8, ...    % Crossover rate
%     'EliteCount', 2, ...             % Elite count
%     'Display', 'iter', ...           % Display iteration information
%     'UseParallel', true);            % Set to true if you have Parallel Computing Toolbox
% 
% % Run the genetic algorithm
% [x_opt, fval] = ga(objectiveFunction, nvars, [], [], [], [], lb, ub, [], options);
% 
% % Decode the optimized values
% optimal_rear_power = rear_power_levels(round(x_opt(1)));
% optimal_front_power = front_power_levels(round(x_opt(2)));
% optimal_number_of_gears = round(x_opt(3));
% optimal_gear_step = x_opt(4);
% 
% % Display the optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);








%% Optimisation with genetic algorithm with Visualisation of the Progress (minimum kWh and best Configuration for each Generation)
% % Discrete power levels for rear and front motors
% rear_power_levels = 10:10:150;  % Rear motor power can be 10, 20, ..., 150 kW
% front_power_levels = 10:10:100; % Front motor power can be 10, 20, ..., 100 kW
% 
% % Objective function to minimize with discretized motor power
% objectiveFunction = @(x) calculate_Energy('PSM', ...
%     rear_power_levels(round(x(1))), ...
%     front_power_levels(round(x(2))), ...
%     round(x(3)), ...
%     x(4));
% 
% % Define the number of variables to optimize
% nvars = 4;
% 
% % Set lower and upper bounds for the variables
% lb = [1, 1, 1, 1];  % Lower bounds
% ub = [length(rear_power_levels), length(front_power_levels), 3, 3];  % Upper bounds
% 
% % Initialize arrays to store the best fitness value and optimal parameters at each generation
% global bestFitness bestSolutions
% bestFitness = [];
% bestSolutions = [];
% 
% % Define options for the genetic algorithm
% options = optimoptions('ga', ...
%     'PopulationSize', 100, ...        % Population size
%     'MaxGenerations', 50, ...         % Increase the number of generations
%     'CrossoverFraction', 0.8, ...     % Crossover rate
%     'EliteCount', 2, ...              % Elite count
%     'Display', 'iter', ...            % Display iteration information
%     'OutputFcn', @gaOutputFcn, ...    % Add the output function to track progress
%     'UseParallel', true);             % Set to true if you have Parallel Computing Toolbox
% 
% % Run the genetic algorithm
% [x_opt, fval] = ga(objectiveFunction, nvars, [], [], [], [], lb, ub, [], options);
% 
% % Decode the optimized values
% optimal_rear_power = rear_power_levels(round(x_opt(1)));
% optimal_front_power = front_power_levels(round(x_opt(2)));
% optimal_number_of_gears = round(x_opt(3));
% optimal_gear_step = x_opt(4);
% 
% % Display the optimal parameters and the minimum energy consumption
% fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
% fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
% fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
% fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
% fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);
% 
% % Plot the best fitness value (minimum energy consumption) over generations
% figure;
% plot(bestFitness, 'LineWidth', 2);
% title('GA Optimization Progress');
% xlabel('Generation');
% ylabel('Best Fitness Value (Minimum Energy Consumption in kWh)');
% grid on;
% 
% % Annotate the plot with the optimal values at each generation
% for i = 1:length(bestFitness)
%     text(i, bestFitness(i), ...
%         sprintf('Rear: %d, Front: %d, Gears: %d, Step: %.2f', ...
%         rear_power_levels(round(bestSolutions(i, 1))), ...
%         front_power_levels(round(bestSolutions(i, 2))), ...
%         round(bestSolutions(i, 3)), ...
%         bestSolutions(i, 4)), ...
%         'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');
% end
% 
% % Define the output function
% function [state, options, optchanged] = gaOutputFcn(options, state, flag)
%     global bestFitness bestSolutions
%     
%     % Safeguard: ensure state.Best is valid before accessing state.Score
%     if ~isempty(state.Score) && all(state.Best > 0) && all(state.Best <= size(state.Score, 1))
%         % Safeguard: ensure population indices are valid
%         if all(state.Best > 0) && all(state.Best <= size(state.Population, 1))
%             % Store the best fitness value and corresponding solution
%             bestFitness(end+1) = min(state.Score); % Store the minimum score in the population
%             bestSolutions(end+1, :) = state.Population(find(state.Score == min(state.Score), 1), :); % Store the best solution
%         else
%             warning('Invalid index in state.Best, skipping this iteration.');
%         end
%     else
%         warning('Invalid value in state.Score or state.Best, skipping this iteration.');
%     end
%     
%     optchanged = false;
% end



% Output the optimal configuration and energy consumption for each rear motor power value,
% allowing to analyze the impact of varying rear motor power on energy consumption.


% % Define the range of rear motor powers to analyze
% rear_power_values = [60, 70, 80, 90, 100]; % Example: 40 kW and 50 kW
% front_power_levels = 10:10:50; % Front motor power can be 10, 20, ..., 100 kW
% 
% % Results storage
% results = struct();
% 
% % Loop through each rear motor power
% for i = 1:length(rear_power_values)
%     % Set the fixed rear motor power
%     fixed_rear_power = rear_power_values(i);
%     
%     % Adjust the objective function to optimize front motor power, gears, and gear step
%     objectiveFunction = @(x) calculate_Energy('PSM', ...
%         fixed_rear_power, ...
%         front_power_levels(round(x(1))), ...  % Optimize front motor power
%         round(x(2)), ...  % Optimize number of gears
%         x(3));            % Optimize gear step
%     
%     % Define the number of variables to optimize
%     nvars = 3;  % Optimizing front motor power, number of gears, and gear step
%     
%     % Set lower and upper bounds for the variables
%     lb = [1, 1, 1];  % Lower bounds for front power index, gears, and gear step
%     ub = [length(front_power_levels), 3, 3];  % Upper bounds for front power index, gears, and gear step
%     
%     % Define options for the genetic algorithm
%     options = optimoptions('ga', ...
%         'PopulationSize', 200, ...         % Population size
%         'MaxGenerations', 1, ...          % Max generations
%         'CrossoverFraction', 0.8, ...     % Crossover rate
%         'EliteCount', 2, ...              % Elite count
%         'Display', 'iter', ...            % Display iteration information
%         'UseParallel', true);             % Use parallel computing if available
%     
%     % Run the genetic algorithm
%     [x_opt, fval] = ga(objectiveFunction, nvars, [], [], [], [], lb, ub, [], options);
%     
%     % Decode the optimized values
%     optimal_front_power = front_power_levels(round(x_opt(1)));
%     optimal_number_of_gears = round(x_opt(2));
%     optimal_gear_step = x_opt(3);
%     
%     % Store the results
%     results(i).rear_power = fixed_rear_power;
%     results(i).optimal_front_power = optimal_front_power;
%     results(i).optimal_number_of_gears = optimal_number_of_gears;
%     results(i).optimal_gear_step = optimal_gear_step;
%     results(i).energy_consumption = fval;
%     
%     % Display the results for this rear motor power
%     fprintf('Rear Motor Power: %d kW\n', fixed_rear_power);
%     fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
%     fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
%     fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
%     fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);
%     fprintf('\n');
% end
% 
% % Plot the results
% figure;
% hold on;
% for i = 1:length(results)
%     plot(results(i).rear_power, results(i).energy_consumption, 'bo', 'MarkerSize', 10, 'LineWidth', 2);
%     text(results(i).rear_power, results(i).energy_consumption, ...
%         sprintf('Front: %d kW, Gears: %d, Step: %.2f', ...
%         results(i).optimal_front_power, results(i).optimal_number_of_gears, results(i).optimal_gear_step), ...
%         'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right', 'FontSize', 10);
% end
% xlabel('Rear Motor Power (kW)');
% ylabel('Energy Consumption (kWh)');
% title('Energy Consumption vs Rear Motor Power');
% grid on;
% hold off;
