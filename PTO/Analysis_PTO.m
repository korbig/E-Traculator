res_PTO_index = [];
clear res_PTO_mot_type 
res_PTO_pwr = [];
res_PTO_i = [];
res_PTO_i2 = [];
res_eff = [];
res_C = [];
res_m = [];
res_eff_DT_max = [];
res_PTO_E = [];
m_PTO = [];
C_PTO = [];
marker_PTO_DT_full = [];
all_PTO_eff = [];

operation = ["Mower", "PowerHarrow", "Seeder"];
n_PTO_sim = length(DB_PTO_operation);
n_ops = length(operation);
count_DT = 0;

for i = 1 : n_PTO_sim  % for the length of databases
    if DB_PTO_DT_num(i) > count_DT
        j = i;
        while DB_PTO_DT_num(i) == DB_PTO_DT_num(j) % as long as the drivetrain number is the same
            op = find(operation == DB_PTO_operation(j));  % define row in "all_PTO_eff"
            all_PTO_eff(op,DB_PTO_DT_num(i)) = DB_PTO_eff(j);
            res_PTO_E(op,DB_PTO_DT_num(i)) = DB_PTO_E(j);
            if j < n_PTO_sim 
                j = j + 1;
            else
                break
            end
        end
        count_DT = count_DT + 1;
        
        % Calculate mean efficiency of all operations
        all_PTO_eff(n_ops+1,DB_PTO_DT_num(i)) = mean(all_PTO_eff((all_PTO_eff(:,DB_PTO_DT_num(i))>0) ,DB_PTO_DT_num(i)));
        
        %% Order Drivetrains in matrices
        % Assign cost for components
        C_PTO(DB_PTO_DT_num(i)) = DB_PTO_C(i);
        
        % Assign mass values for components
        m_PTO(DB_PTO_DT_num(i)) = DB_PTO_m(i);
        
        % Drivetrain properties
        res_PTO_mot_type(DB_PTO_DT_num(i)) = DB_PTO_mot_type(i);
        res_PTO_pwr(DB_PTO_DT_num(i)) = DB_PTO_pwr(i);
        res_PTO_i(DB_PTO_DT_num(i)) = DB_PTO_i(i);
        res_PTO_i2(DB_PTO_DT_num(i)) = DB_PTO_i2(i);
        res_PTO_index(DB_PTO_DT_num(i)) = DB_PTO_DT_num(i);
        
    end
end
% Mark all drivetrains where all cycles are possible
marker_PTO_DT_full = all(all_PTO_eff(1:n_ops, :) >0);

% Farm type efficiency 
% operation = ["Mower", "PowerHarrow", "Seeder"];
res_PTO_eff_grain = 0.294*all_PTO_eff(2,:) + 0.0 * all_PTO_eff(1,:) + 0.707* all_PTO_eff(3,:);
res_PTO_eff_vineyard = 0.091*all_PTO_eff(2,:) + 0.727 * all_PTO_eff(1,:) + 0.182* all_PTO_eff(3,:);
all_PTO_eff(5,:) = res_PTO_eff_grain;
all_PTO_eff(6,:) = res_PTO_eff_vineyard;

%% Plot feasibility of drivetrains 1
symbols = ["o", "*"];
plot_mot_type = res_PTO_mot_type == "PSM";
z = [1 0];
figure
for i = 1:2
    scatter(res_PTO_i(plot_mot_type == z(i)), res_PTO_pwr(plot_mot_type == z(i)), [], marker_PTO_DT_full(plot_mot_type == z(i)), symbols(i))
    hold on
end
grid on
ylim([20 100])
xlabel('PTO gear ratio')
ylabel('PTO Drivetrain power in kW')
lgd = legend('PSM', 'IM');
title(lgd,'EM type')
lgd.Location='Northeastoutside';
grid on
colormap(jet)
c = colorbar('Ticks', [0, 1], 'TickLabels', {'Not feasible', 'Feasible'});
c.Label.String = 'Drivetrain feasibility with cycles'; 


%% Plot feasibility of drivetrains 2
symbols = ["o", "*"];
plot_mot_type = DB_PTO_mot_type == "PSM";
scat = zeros(1,3);
figure
% operation = ["Mower", "PowerHarrow", "Seeder"];
c = jet(256);
color = [c(1,:)' c(round(11/14*length(c)),:)' c(end,:)'];
for i = [3 1 2]
    [~,marker] = find(DB_PTO_operation == operation(i) & plot_mot_type);
    scat(i) = scatter(DB_PTO_i(marker), DB_PTO_pwr(marker), [], color(:,i)' , symbols(1));
    hold on
    [~,marker] = find(DB_PTO_operation == operation(i) & plot_mot_type == 0);
%     scatter(DB_PTO_i(marker), DB_PTO_pwr(marker), [], i * ones(1,length(marker)), symbols(2))
    scatter(DB_PTO_i(marker), DB_PTO_pwr(marker), [], color(:,i)', symbols(2))
    hold on
end
grid on
ylim([20 100])
xlabel('PTO gear ratio')
ylabel('PTO Drivetrain power in kW')
%%% Legend 1
% lgd = legend('PSM', 'IM');
% title(lgd,'EM type')
% lgd.Location='Northeastoutside';
%%% Legend 2
lgd = legend(scat([2 1 3]), 'All cycles possible', 'Mower and seeder', 'Only seeder possible');
title(lgd,'PTO Drivetrain feasibility with cycles')
lgd.Location='Southeastoutside';


%% Plot efficiency of all full drivetrains
symbols = ["o", "*"];
plot_mot_type = res_PTO_mot_type == "PSM";
z = [1 0];
figure
for i = 1:2
    %%% Plot all drivetrains possible for all implements
    scatter(res_PTO_i(plot_mot_type == z(i) & marker_PTO_DT_full), all_PTO_eff(4,plot_mot_type == z(i) & marker_PTO_DT_full)*100, [], res_PTO_pwr(plot_mot_type == z(i) & marker_PTO_DT_full), symbols(i))
    hold on
    %%% Plot all drivetrains possible for any implements
%     scatter(res_PTO_i(plot_mot_type == z(i)), all_PTO_eff(4,plot_mot_type == z(i))*100, [], res_PTO_pwr(plot_mot_type == z(i)), symbols(i))
%     hold on
end
grid on
ylim([20 80])
xlabel('PTO gear ratio')
ylabel('PTO cycle efficiency in %')
lgd = legend('PSM', 'IM');
title(lgd,'EM type')
lgd.Location='Southwest';
grid on
colormap(jet)
c = colorbar; %('Ticks', [0, 1], 'TickLabels', {'IM', 'PSM'});
c.Label.String = 'PTO Power in kW'; 


%% Efficiency vs. Cost Different power
symbols = ["o", "*"];
plot_mot_type = res_PTO_mot_type == "PSM";
z = [1 0];
figure
for i = 1:2
    scatter(C_PTO(plot_mot_type == z(i) & marker_PTO_DT_full), all_PTO_eff(4,plot_mot_type == z(i) & marker_PTO_DT_full)*100, [], res_PTO_pwr(plot_mot_type == z(i) & marker_PTO_DT_full), symbols(i))
    hold on
end
grid on
lgd = legend('PSM', 'IM');
title(lgd,'EM type')
lgd.Location='Southwest';
xlabel('Drivetrain cost in €');
ylabel('PTO cycle efficiency in %');
colormap(jet)
c = colorbar;
c.Label.String = 'PTO power in kW';

%% Efficiency vs. Cost Gear ratio stage 2
symbols = ["o", "*"];
plot_mot_type = res_PTO_mot_type == "PSM";
z = [1 0];
figure
for i = 1:2
    scatter(C_PTO(plot_mot_type == z(i) & marker_PTO_DT_full), all_PTO_eff(4,plot_mot_type == z(i) & marker_PTO_DT_full)*100, [], res_PTO_i2(plot_mot_type == z(i) & marker_PTO_DT_full), symbols(i))
    hold on
end
grid on
lgd = legend('PSM', 'IM');
title(lgd,'EM type')
lgd.Location='Southwest';
xlabel('Drivetrain cost in €');
ylabel('PTO cycle efficiency in %');
colormap(jet)
c = colorbar;
c.Label.String = 'Gear ratio stage 2';

%% Correlation cost & mass Power
symbols = ["o", "*"];
plot_mot_type = res_PTO_mot_type == "PSM";
z = [1 0];
figure;
for i=1:2
    scatter(m_PTO(plot_mot_type == z(i) & marker_PTO_DT_full), C_PTO(plot_mot_type == z(i) & marker_PTO_DT_full), [], res_PTO_pwr(plot_mot_type == z(i) & marker_PTO_DT_full), symbols(i))
    hold on
end
xlabel('PTO drivetrain mass in kg')
ylabel('PTO drivetrain cost in €')
grid on
colormap(jet)
c = colorbar;
c.Label.String = 'PTO power in kW';
lgd = legend('PSM', 'IM');
title(lgd,'EM type')
lgd.Location='Southeast';

%% Plot maximum efficiency for different operations and power levels
figure;
array_gear_ratio = [0 48, 68, 88, 103];
for i=1:4
    plot_value = max(all_PTO_eff(:,marker_PTO_DT_full & res_PTO_pwr < array_gear_ratio(i+1) & res_PTO_pwr >= array_gear_ratio(i)), [], 2)*100;
    scatter(1:6, plot_value, 60, 'filled')
    hold on
end
xline(3.5)
xlim([0.5 6.5])
xticks(1:6)
%ylim([65 90])
operation = ["Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('30 - 45', '50 - 65', '70 - 85', '90 - 100');
lgd.Location = 'North';
title(lgd,'PTO power in kW')

%% Plot maximum efficiency for different operations and gear ratios
figure;
array_gear_ratio = [0 3.2, 5.2, 7.2, 12.2];
for i=1:4
    plot_value = max(all_PTO_eff(:,marker_PTO_DT_full & res_PTO_i < array_gear_ratio(i+1) & res_PTO_i >= array_gear_ratio(i)), [], 2)*100;
    scatter(1:6, plot_value, 60, 'filled')
    hold on
end
xline(3.5)
xlim([0.5 6.5])
xticks(1:6)
%ylim([65 90])
operation = ["Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('1.5 - 3', '3.5 - 5', '5.5 - 7', '7.5 - 12');
lgd.Location = 'North';
title(lgd,'Gear ratio')

%% Plot maximum efficiency for different operations and EM types
figure;
array_mot_type = ["PSM", "IM"];
for i=1:2
    plot_value = max(all_PTO_eff(:,marker_PTO_DT_full & res_PTO_mot_type == array_mot_type(i)), [], 2)*100;
    scatter(1:6, plot_value, 60, 'filled')
    hold on
end
xline(3.5)
xlim([0.5 6.5])
xticks(1:6)
%ylim([65 90])
operation = ["Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend(array_mot_type);
lgd.Location = 'North';
title(lgd,'EM type')

