function [] = vis_DT_load_over_time(TM, mot, n_load, T_load, eff_map, side, operation)
% first run single calc. with nr. 2413, 40 kW, 20kW 2 gears, 2.5 gear step,
% IM
eff_best_eff=split_r_f.*eff_DT_r+(1-split_r_f).*eff_DT_f
% now run single calc. with nr. 397, 60 kW, 30kW 2 gears, 1.7 gear step,
% PSM
eff_best_energy=split_r_f.*eff_DT_r+(1-split_r_f).*eff_DT_f
figure;

% Plot efficiency for both configurations
yyaxis left;
plot(eff_best_eff, 'b-', 'LineWidth', 1.5); % Blue solid line
hold on;
plot(eff_best_energy, 'r--', 'LineWidth', 1.5); % Red dashed line
ylabel('Efficiency');
ylim([0 1]);

% Add power plot
yyaxis right;
plot(cycle.power, 'k:', 'LineWidth', 1.5); % Black dotted line
ylabel('Cycle Power (kW)');
ylim([0 50]);

yyaxis left;
hold on;

% Add title, grid, and legend
title('Comparison of Efficiency for the two "best" Configurations with Cycle Power');
legend({'Efficiency of Best Average Efficiency Configuration', 'Efficiency of Best Energy Configuration', 'Cycle Power'}, 'Location', 'Best');
grid on;

% Enhance plot appearance
set(gca, 'FontSize', 12);
xlabel('Time (s)');

end

