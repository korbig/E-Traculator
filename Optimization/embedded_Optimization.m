% In this script, an embedded optimization is performed. In the outer
% loop, the power of the rear and front motors and the number of gears
% is optimized. In the inner loop, the gear step is optimized. Delivers
% very good results but currently takes too long.
function embedded_Optimization()

    % Discrete power levels for rear and front motors
    rear_power_levels = 50:10:150;  % Rear motor power can be 50, 60, ..., 150 kW
    front_power_levels = 20:10:100; % Front motor power can be 20, 30, ..., 100 kW

    % Inner optimization to minimize energy based on gearstep
    gearstep_min = 1;
    gearstep_max = 3;

    % Outer objective function to minimize using the genetic algorithm
    objectiveFunction = @(x) calculate_total_energy(x);

    % Define the number of variables to optimize
    nvars = 3;  % Now only optimizing power levels and number of gears, gearstep optimized inside

    % Set lower and upper bounds for the variables
    lb = [1, 1, 1];  % Lower bounds (gearstep handled inside)
    ub = [length(rear_power_levels), length(front_power_levels), 3];  % Upper bounds

    % Define options for the genetic algorithm
    options = optimoptions('ga', ...
        'PopulationSize', 100, ...
        'MaxGenerations', 10, ...
        'CrossoverFraction', 0.8, ...
        'EliteCount', 2, ...
        'Display', 'iter', ...
        'UseParallel', true);

    % Run the genetic algorithm
    [x_opt, fval] = ga(objectiveFunction, nvars, [], [], [], [], lb, ub, [], options);

    % Decode the optimized values
    optimal_rear_power = rear_power_levels(round(x_opt(1)));
    optimal_front_power = front_power_levels(round(x_opt(2)));
    optimal_number_of_gears = round(x_opt(3));

    % Optimize gearstep using the final values of the other parameters
    optimal_gear_step = optimize_gearstep(optimal_rear_power, optimal_front_power, optimal_number_of_gears);

    % Display the optimal parameters and the minimum energy consumption
    fprintf('Optimal Rear Motor Power: %d kW\n', optimal_rear_power);
    fprintf('Optimal Front Motor Power: %d kW\n', optimal_front_power);
    fprintf('Optimal Number of Gears: %d\n', optimal_number_of_gears);
    fprintf('Optimal Gear Step: %.2f\n', optimal_gear_step);
    fprintf('Minimum Energy Consumption: %.2f kWh\n', fval);

    % Function to calculate the total energy, where the gearstep is optimized
    function total_energy = calculate_total_energy(x)
        rear_power = rear_power_levels(round(x(1)));   % Select rear power level
        front_power = front_power_levels(round(x(2))); % Select front power level
        num_gears = round(x(3));  % Select number of gears
        
        % Perform inner optimization to find the best gearstep
        best_gearstep = optimize_gearstep(rear_power, front_power, num_gears);
        
        % Calculate the energy for the current set of parameters
        total_energy = calculate_Energy('PSM', rear_power, front_power, num_gears, best_gearstep);
    end

    % Function to perform inner optimization (optimize gearstep given other parameters)
    function best_gearstep = optimize_gearstep(rear_power, front_power, num_gears)
        % Define the energy function to minimize with respect to gearstep
        energy_fn = @(gearstep) calculate_Energy('PSM', rear_power, front_power, num_gears, gearstep);
        
        % Use fminbnd to find the optimal gearstep
        options = optimset('Display', 'off');  % Suppress display for inner optimization
        best_gearstep = fminbnd(energy_fn, gearstep_min, gearstep_max, options);
    end

end

