%%
%% Energy consumption cycles

%%
% The two scripts Analysis_all_DT.m and Analysis_PTO.m have to be runned
% before this script can be used.
%%

% operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];

% Calculate maximum and minimum time dependent energy consumption of traction
res_E_t = [];
for i = 1:6
    res_E_t(i,:) = res_E(i,:) ./ (times(i)/3600);
    res_max_E_t(i) = max(res_E_t(i,marker_DT_full));
    res_min_E_t(i) = min(res_E_t(i,marker_DT_full));
end

% Calculate maximum and minimum time dependent energy consumption of PTO
res_PTO_E_t = [];
for i = 1:3
    res_PTO_E_t(i,:) = res_PTO_E(i,:) ./ (times(3+i)/3600);
    res_max_PTO_E_t(i) = max(res_PTO_E_t(i,marker_PTO_DT_full));
    res_min_PTO_E_t(i) = min(res_PTO_E_t(i,marker_PTO_DT_full));
end

% Calculate overall maximum and minimum time dependent energy consumption
plot_max_E_t = res_max_E_t;
plot_min_E_t = res_min_E_t;
plot_max_E_t(4:6) = res_max_E_t(4:6) + res_max_PTO_E_t;
plot_min_E_t(4:6) = res_min_E_t(4:6) + res_min_PTO_E_t;

% Calulate area output 
A_t = width .* speed/10;  % determine here ha/h
A_t(3) = 3.06 / (times(3)/3600); % Calculate here km/h with distance determined from speed integration

% Calculate overall maximum and minimum area dependent energy consumption
for i = 1:6 
    plot_max_E_a(i) = plot_max_E_t(i) / A_t(i);
    plot_min_E_a(i) = plot_min_E_t(i) / A_t(i);
end

% Plot time dependent energy consumption
figure;
scatter(1:6, plot_max_E_t, 60, 'filled')
hold on
scatter(1:6, plot_min_E_t, 60, 'filled')
xlim([0.5 6.5])
xticks(1:6)
ylim([0 65])
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder"];
xticklabels(operation)
grid on
ylabel('Energy consumption in kWh/h')
lgd = legend('Highest consumption', 'Lowest consumption');
lgd.Location = 'North';

% Plot area dependent energy consumption
figure
scatter(1:6, plot_max_E_a, 60, 'filled')
hold on
scatter(1:6, plot_min_E_a, 60, 'filled')
%xline(6.5)
xlim([0.5 6.5])
xticks(1:6)
%ylim([0 45])
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder"];
xticklabels(operation)
grid on
ylabel('Energy consumption in kWh/ha')
lgd = legend('Highest consumption', 'Lowest consumption');
lgd.Location = 'North';

% Necessary energy depending on time
t(1) = 0.1;
t(2:11) = 1:10;
figure
for i = 1:6
    p = plot(t,plot_min_E_t(i).*t);
    p.LineWidth = 2;
    hold on
end
grid on 
xlabel('Time in h')
ylabel('Energy demand in kWh')
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power harrow", "Seeder"];
lgd = legend(operation);
title(lgd,'Implement')
lgd.Location='Northwest';