% This script allows the optimization of the single Parameter gear step.
% It uses the function calculate_Energy_based_on_gearstep, and finds the
% best gear step for the powertrain configuration defined in this function

% Define the function to minimize (energy to minimize)
energy_fn = @(gearstep) calculate_Energy_based_on_gearstep(gearstep);

% Define the range of gear steps (e.g., from 1 to 3)
gearstep_min = 1.4;
gearstep_max = 2.9;

% Set the optimization options with custom output function
options = optimset('OutputFcn', @output_function, 'Display', 'iter');

% Initialize the global variable to store iteration data
global iteration_data;
iteration_data.gear_steps = [];
iteration_data.energies = [];

% Use fminbnd to find the gear step that minimizes the energy
[best_gearstep, min_energy] = fminbnd(energy_fn, gearstep_min, gearstep_max, options);

fprintf('The best gear step is %.2f with a minimum energy of %.2f\n', best_gearstep, min_energy);

% Evaluate energy over a range of gear steps
gear_steps = linspace(gearstep_min, gearstep_max, 100);  % 100 points for smooth plot
energies = arrayfun(@calculate_Energy_based_on_gearstep, gear_steps);

% Filter out the infeasible energies
feasible_mask = energies > 0 & energies<100;  % Positive energy values are feasible and below 100 kWh is feasible
feasible_gear_steps = gear_steps(feasible_mask);
feasible_energies = energies(feasible_mask);

% Plot Energy vs. Gear Step
figure;
plot(feasible_gear_steps, feasible_energies, 'b-', 'LineWidth', 2);  % Blue line for energy
hold on;

% Mark the optimal gear step
plot(best_gearstep, min_energy, 'ro', 'MarkerSize', 8, 'LineWidth', 2);  % Red circle for the optimal point

% Labels and title
xlabel('Gear Step');
ylabel('Energy (kWh)');
title('Energy vs. Gear Step');
legend('Energy Curve', 'Optimal Gear Step');
grid on;

% Adjust the y-axis limits to focus on the range of feasible energies
ylim([min(feasible_energies) - 0.01, max(feasible_energies) + 0.01]);

hold off;

% Plot the Iterative Steps of the Algorithm
figure;
plot(iteration_data.gear_steps, iteration_data.energies, 'ko-', 'LineWidth', 2, 'MarkerSize', 6);
hold on;
plot(best_gearstep, min_energy, 'ro', 'MarkerSize', 8, 'LineWidth', 2);  % Highlight the optimal point

% Labels and title
xlabel('Gear Step');
ylabel('Energy (kWh)');
title('fminbnd Iterative Steps');
legend('Iterative Steps', 'Optimal Gear Step');
grid on;

% Adjust the y-axis limits to focus on the range of feasible energies
ylim([min(feasible_energies) - 0.01, max(feasible_energies) + 0.01]);

hold off;



%% Visualisation of the progress
% Plot the Iterative Steps of the Algorithm with a color gradient
figure;
hold on;

% Use a colormap 
num_colors = 256;  % Increase the number of colors in the colormap
cmap = colormap(jet(num_colors));  

% Normalize the iteration steps to fit the colormap size
normalized_iterations = linspace(1, num_colors, length(iteration_data.gear_steps));

% Plot each iteration as a point with a color from the colormap
for i = 1:length(iteration_data.gear_steps)
    % Map the iteration number to a color from the colormap
    color_index = round(normalized_iterations(i));
    scatter(iteration_data.gear_steps(i), iteration_data.energies(i), 60, cmap(color_index, :), 'filled');
end

% Plot the optimal point (red circle)
%plot(best_gearstep, min_energy, 'ro', 'MarkerSize', 8, 'LineWidth', 2);

% Labels and title
xlabel('Gear Step');
ylabel('Energy (kWh)');
title('Progress of the Optimization Method');
%legend('Optimal Gear Step');
grid on;

% Adjust the y-axis limits to focus on the range of feasible energies
ylim([min(feasible_energies) - 0.01, max(feasible_energies) + 0.01]);

hold off;

% Adjust the colorbar to reflect the number of iterations
colorbar;
caxis([1, length(iteration_data.gear_steps)]);
ylabel(colorbar, 'Iteration Number');

% Set the colormap for the figure
colormap(cmap);


% % Plot influence of EM type on ideal gear step
% 
% % Calculate the percentage increase in energy consumption for IM and PSM
% minimum_value = min(min(feasible_energies_IM, feasible_energies_PSM));
% percentage_increase_IM = (feasible_energies_IM - minimum_value) / feasible_energies_IM(1) * 100;
% percentage_increase_PSM = (feasible_energies_PSM - minimum_value) / feasible_energies_PSM(1) * 100;
% 
% % Find the ideal gear step for IM and PSM (where energy consumption is minimized)
% [~, idx_ideal_IM] = min(feasible_energies_IM); % Index of minimum energy for IM
% [~, idx_ideal_PSM] = min(feasible_energies_PSM); % Index of minimum energy for PSM
% ideal_gear_step_IM = feasible_gear_steps_IM(idx_ideal_IM); % Ideal gear step for IM
% ideal_gear_step_PSM = feasible_gear_steps_PSM(idx_ideal_PSM); % Ideal gear step for PSM
% 
% % Create the plot
% figure;
% hold on;
% plot(feasible_gear_steps_IM, percentage_increase_IM,  'DisplayName', 'IM');
% plot(feasible_gear_steps_PSM, percentage_increase_PSM,  'DisplayName', 'PSM');
% 
% % Add markers for the ideal gear steps
% plot(ideal_gear_step_IM, percentage_increase_IM(idx_ideal_IM), 'kx', 'MarkerSize', 5, 'DisplayName', 'Ideal Gear Step (IM)');
% plot(ideal_gear_step_PSM, percentage_increase_PSM(idx_ideal_PSM), 'ko', 'MarkerSize', 5, 'DisplayName', 'Ideal Gear Step (PSM)');
% 
% % Add labels and title
% xlabel('Gear Step');
% ylabel('Increased Energy Consumption (%)');
% legend('show');
% grid on;
% hold off;



% Custom Output Function to track the progress of fminbnd
function stop = output_function(gearstep, optimValues, state)
    stop = false;  % Continue the optimization process
    
    % Access and update the global variable to store iteration data
    global iteration_data;
    if isempty(iteration_data.gear_steps)
        iteration_data.gear_steps = [];
        iteration_data.energies = [];
    end
    
    % Ensure gearstep and energy are scalars before storing
    if isscalar(gearstep) && isscalar(optimValues.fval)
        % Store current iteration's gear step and energy
        iteration_data.gear_steps(end+1) = gearstep;
        iteration_data.energies(end+1) = optimValues.fval;
    end
    
    % Print current iteration details
    fprintf('Iteration %d: Gear Step = %.4f, Energy = %.4f\n', ...
        optimValues.iteration, gearstep, optimValues.fval);
    
   
end








