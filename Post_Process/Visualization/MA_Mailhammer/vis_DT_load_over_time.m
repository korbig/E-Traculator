function [] = vis_DT_load_over_time(TM, mot, n_load, T_load, eff_map, side, operation)
% Calculate efficiency for both configurations
eff = split_r_f .* eff_DT_r + (1 - split_r_f) .* eff_DT_f;

% Plot efficiency for the configuration
yyaxis left;
plot(eff, 'b-', 'LineWidth', 1.5); % Blue solid line for efficiency
hold on;
ylabel('Efficiency', 'FontSize', 11);
ylim([0 1]);

% Set left y-axis color to black
set(gca, 'YColor', 'k');

% Add cycle power plot on the right axis
yyaxis right;
plot(cycle.power, 'r', 'LineWidth', 1); % Red line for power
ylabel('Cycle Power (kW)', 'FontSize', 11);
ylim([0 50]);

% Set right y-axis color to black
set(gca, 'YColor', 'k');

% Powertrain description 
motor_type = mot_type; % Motor type
num_gears = length(TM_r.i); % Number of gears
gear_step = TM_r.i(1) / TM_r.i(end); % Gear step (ratio of highest to lowest gear)
motor_power_front = mot_pwr_f; % Front motor power
motor_power_rear = mot_pwr_r; % Rear motor power

% Add powertrain info to the title
title_str = sprintf('Power and Efficiency for %s cycle\n%s, %d Gears, Gear Step: %.2f, Front Motor: %d kW, Rear Motor: %d kW', ...
    operation, motor_type, num_gears, gear_step, motor_power_front, motor_power_rear);
% Add title, grid, and legend
title(title_str, 'FontSize', 11);
legend({'Efficiency of Configuration', 'Cycle Power (kW)'}, 'Location', 'Best', 'FontSize', 11);
grid on;

% Enhance plot appearance
set(gca, 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 11);

% Limit x axis to only points with data
xlim([0 600]);

hold off;


end

