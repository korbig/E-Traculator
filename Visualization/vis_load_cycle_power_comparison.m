function []=vis_load_cycle_power_comparison(cycle, operation, T_r_load, T_f_load, n_r_load, n_f_load)

% Calculated power at wheel hub based on tractor variables (Tire torque and
% speed)
P_calc = 2*(T_r_load .* n_r_load)*2*pi/(60*1000) + 2*(T_f_load .* n_f_load)*2*pi/(60*1000);

figure 
plot(cycle.traction_power)
hold on
plot(P_calc)
grid on
xlabel('Time in s');
ylabel('Power in kW');
title('Comparison traction power cycle vs. tractor of ' + string(operation))
legend('Cycle variables', 'Tractor variables')
grid on

figure
plot(abs(cycle.traction_power - P_calc))
grid on
xlabel('Time in s');
ylabel('Power in kW');
title('Difference traction power cycle and tractor of ' + string(operation))

end