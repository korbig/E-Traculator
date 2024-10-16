
% Calculate overall necessary energy
E = DB_E_f(:) + DB_E_r(:);

% Calculate overall tractor drivetrain power
for i = 1: length(DB_topo)
    P(i) = (DB_mot_pwr_f(i) + DB_mot_pwr_r(i)) * DB_topo(i)/2;
end

% Calculate overall efficiency according to load distribution
eff_mean = (1-DB_split_r_f) .* DB_eff_f + DB_split_r_f .* DB_eff_r;

% Define possible operations
operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];

%% Define empty result arrays
res_index = 0;
res_topo = 0;
clear res_mot_type 
res_mot_pwr_r = 0;
res_mot_pwr_f = 0;
res_num_gears = 0;
res_phi = 0;
res_eff = zeros(6,1);
res_eff_mean = 0;
res_C = 0;
res_m = 0;
res_eff_DT_max = 0;
    
i_same_config = zeros(1,6);

%operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
weights = [1/6, 1/6, 1/6, 1/6, 1/6, 1/6];
%weights = [0.4, 0.3, 0.05, 0.05, 0.1, 0.1]; % Grain farm
%weights = [0.05, 0.1, 0.5, 0.2, 0.1, 0.05]; % Vineyard


%% 1. Create matrix with ones for location of operation
% Create matrix with zeros with size "operations x drivetrain configurations" 
n_ops = length(operation);
n_sim = length(DB_operation);
ops_marker = zeros(n_ops,n_sim); 

% For every operation mark the according drivtrain column
for cyc = 1 : n_ops
    for i = 1 : n_sim
        if operation(cyc) == DB_operation(i)
            ops_marker(cyc,i) = 1;
        end
    end
end

% Example for function call: DB_operation(ops_marker(3,:) == 1)

%% Create matrix with efficiencies with agricultural operations for each drivetrain

% Create empty matrix where all efficiencies are ordered to the drivetrain
% number and the agricultural operation
n_DT = max(DB_DT_num);
all_eff = zeros(n_ops+1, n_DT);
res_num_shifts_r = NaN(n_ops+1, n_DT+1); 
res_num_shifts_f = NaN(n_ops+1, n_DT+1);
count_DT = 0;

        %res_num_shifts_r(DB_DT_num(i)) = DB_num_shifts_r(i);
        %res_num_shifts_f(DB_DT_num(i)) = DB_num_shifts_f(i);

for i = 1 : n_sim  % for the length of databases
    if DB_DT_num(i) > count_DT
        j = i;
        while DB_DT_num(i) == DB_DT_num(j) % as long as the drivetrain number is the same
            op = find(operation == DB_operation(j));
            all_eff(op,DB_DT_num(i)) = eff_mean(j);
            res_num_shifts_r(op,DB_DT_num(i)) = DB_num_shifts_r(j); 
            res_num_shifts_f(op,DB_DT_num(i)) = DB_num_shifts_f(j); 
            res_E(op,DB_DT_num(i)) = E(j);
            if j < n_sim 
                j = j + 1;
            else
                break
            end
        end
        count_DT = count_DT + 1;
        
        % Calculate mean efficiency of all operations
        all_eff(n_ops+1,DB_DT_num(i)) = mean(all_eff((all_eff(:,DB_DT_num(i))>0) ,DB_DT_num(i)));
        res_num_shifts_r(n_ops+1,DB_DT_num(i)) = mean(res_num_shifts_r((res_num_shifts_r(:,DB_DT_num(i))>0) ,DB_DT_num(i)), "omitnan");
        res_num_shifts_f(n_ops+1,DB_DT_num(i)) = mean(res_num_shifts_f((res_num_shifts_f(:,DB_DT_num(i))>0) ,DB_DT_num(i)), "omitnan");
%         res_num_shifts_r(isnan(res_num_shifts_r)) = 0;
%         res_num_shifts_f(isnan(res_num_shifts_f)) = 0;
        
        %% Order Drivetrains in matrices
        % Assign cost for components
        C_motor_r(DB_DT_num(i)) = DB_mot_prop_r(6,i) .*DB_topo(i)/2;
        C_motor_f(DB_DT_num(i)) = DB_mot_prop_f(6,i) .*DB_topo(i)/2;
        C_motor = C_motor_r + C_motor_f;
        C_inv_r(DB_DT_num(i)) = DB_inv_prop_r(2,i) .*DB_topo(i)/2;
        C_inv_f(DB_DT_num(i)) = DB_inv_prop_f(2,i) .*DB_topo(i)/2;
        C_inv = C_inv_r + C_inv_f;
        C_TM_r(DB_DT_num(i)) = DB_TM_prop_r(8,i) .*DB_topo(i)/2;
        C_TM_f(DB_DT_num(i)) = DB_TM_prop_f(8,i) .*DB_topo(i)/2;
        C_TM = C_TM_r + C_TM_f;
        C_FD_r(DB_DT_num(i)) = DB_FD_prop_r(3,i);
        C_FD_f(DB_DT_num(i)) = DB_FD_prop_f(3,i);
        C_FD = C_FD_r + C_FD_f;
        C = C_motor + C_inv + C_TM + C_FD;
        
        % Assign mass values for components
        m_motor(DB_DT_num(i)) = (DB_mot_prop_r(2,i) + DB_mot_prop_f(2,i)).*DB_topo(i)/2;
        m_inv(DB_DT_num(i)) = (DB_inv_prop_r(1,i) + DB_inv_prop_f(1,i)).*DB_topo(i)/2;
        m_TM(DB_DT_num(i)) = (DB_TM_prop_r(2,i)+DB_TM_prop_f(2,i)).*DB_topo(i)/2;
        m_FD_f(DB_DT_num(i)) = DB_FD_prop_f(2,i);
        m_FD_r(DB_DT_num(i)) = DB_FD_prop_r(2,i);
        m_FD = m_FD_r + m_FD_f;
        m = m_motor + m_inv + m_TM + m_FD;
        
        % Drivetrain properties
        res_topo(DB_DT_num(i)) = DB_topo(i);
        res_mot_type(DB_DT_num(i)) = DB_mot_type(i);
        res_mot_pwr_r(DB_DT_num(i)) = DB_mot_pwr_r(i) *DB_topo(i)/2;
        res_mot_pwr_f(DB_DT_num(i)) = DB_mot_pwr_f(i) *DB_topo(i)/2;
        res_mot_pwr = res_mot_pwr_r + res_mot_pwr_f;
        res_num_gears(DB_DT_num(i)) = DB_numb_gears(i);
        res_phi(DB_DT_num(i)) = DB_phi(i);
        res_index(DB_DT_num(i)) = DB_DT_num(i);
        res_i2_r(DB_DT_num(i)) = DB_TM_prop_r(1,i);
        res_i_max_r(DB_DT_num(i)) = DB_gear_ratio_r(1,i);
        res_i2_f(DB_DT_num(i)) = DB_TM_prop_f(1,i);
        res_i_max_f(DB_DT_num(i)) = DB_gear_ratio_f(1,i);
        %res_eff_DT_max(DB_DT_num(i)) = DB_eff_DT_max(i);
        

    end
end

%operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
times = [1617, 1207, 1201, 1201, 968, 1181];
width = [0.75, 3.2, 0, 3.4, 1.6, 1.6];
speed = [8.0, 8.1, 19.0, 7.1, 8.0, 5.9];  

res_eff_mean = all_eff(7,:);
res_eff_grain = 0.264*all_eff(1,:) + 0.226*all_eff(2,:) + 0.094*all_eff(5,:) + 0.226*all_eff(6,:) + 0.0 * all_eff(4,:) + 0.189* all_eff(3,:);
res_eff_vineyard = 0.05*all_eff(1,:) + 0.1*all_eff(2,:) + 0.05*all_eff(5,:) + 0.1*all_eff(6,:) + 0.4*all_eff(4,:) + 0.3*all_eff(3,:);

res_E(7,:) = mean(res_E(1:6,:));
res_E(8,:) = 0.264*res_E(1,:) + 0.226*res_E(2,:) + 0.094*res_E(5,:) + 0.226*res_E(6,:) + 0.0 * res_E(4,:) + 0.189* res_E(3,:);
res_E(9,:) = 0.05*res_E(1,:) + 0.1*res_E(2,:) + 0.05*res_E(5,:) + 0.1*res_E(6,:) + 0.4*res_E(4,:) + 0.3*res_E(3,:);

% Calculate average number of shifts for every operation
res_num_shifts_r(:,end+1) = mean(res_num_shifts_r(:,:),2, "omitnan");
res_num_shifts_f(:,end+1) = mean(res_num_shifts_f(:,:),2, "omitnan");

%% Select specific data

% Create marker for drivetrains that are possible with all cycles
marker_DT_full = all(all_eff(1:n_ops, :) >0);

%% Analyze share of configuration characteristics
% Topology
share_topo = zeros(n_ops+1,2);
for i = 1: n_ops
    share_topo(i,1) = length(DB_topo(ops_marker(i,:) == 1 & DB_topo == 2))/length(DB_topo(ops_marker(i,:) ==1));
end
share_topo(end,1) = length(res_topo(marker_DT_full & res_topo == 2))/length(res_topo(marker_DT_full));
share_topo(:,2) = 1-share_topo(:,1);

% Motor type
share_mot_type = zeros(n_ops+1,2);
for i = 1: n_ops
    share_mot_type(i,1) = length(DB_mot_type(ops_marker(i,:) == 1 & DB_mot_type == "PSM"))/length(DB_mot_type(ops_marker(i,:) ==1));
end
share_mot_type(end,1) = length(res_mot_type(marker_DT_full & res_mot_type == "PSM"))/length(res_mot_type(marker_DT_full));
share_mot_type(:,2) = 1-share_mot_type(:,1);

% Number of gears
share_num_gears = zeros(n_ops+1,3);
for i = 1: n_ops
    share_num_gears(i,1) = length(DB_numb_gears(ops_marker(i,:) == 1 & DB_numb_gears == 1))/length(DB_numb_gears(ops_marker(i,:) ==1));
    share_num_gears(i,2) = length(DB_numb_gears(ops_marker(i,:) == 1 & DB_numb_gears == 2))/length(DB_numb_gears(ops_marker(i,:) ==1));
end
share_num_gears(end,1) = length(res_num_gears(marker_DT_full & res_num_gears == 1))/length(res_num_gears(marker_DT_full));
share_num_gears(end,2) = length(res_num_gears(marker_DT_full & res_num_gears == 2))/length(res_num_gears(marker_DT_full));
share_num_gears(:,3) = 1-share_num_gears(:,1)-share_num_gears(:,2);

% 2WD
share_2WD = zeros(n_ops+1,2);
for i = 1: n_ops
    share_2WD(i,1) = length(DB_mot_pwr_f(ops_marker(i,:) == 1 & DB_mot_pwr_f == 0))/length(DB_mot_pwr_f(ops_marker(i,:) ==1));
end
share_2WD(end,1) = length(res_mot_pwr_f(marker_DT_full & res_mot_pwr_f == 0))/length(res_mot_pwr_f(marker_DT_full));
share_2WD(:,2) = 1-share_2WD(:,1);

%% Plot plain maximum efficiency of drivetrains without cycle influence

% % Cost vs. Efficiency
% figure
% scatter(C, res_eff_DT_max)
% xlabel('Drivetrain cost in €')
% ylabel('Drivetrain efficiency')
% title('Drivetrain maximum efficiency without cycle influence')
% 
% % Topology vs. Efficiency with power as color and number of gears as symbol 
% symbols = ["o", "*", "square"];
% figure
% for i = 1: length(unique(res_num_gears))
%     scatter(res_topo(res_num_gears == i), res_eff_DT_max(res_num_gears == i), [], res_mot_pwr(res_num_gears == i), symbols(i))
%     hold on
% end
% xticks([2 4])
% xticklabels({'axle near', 'wheel near'}) 
% xlabel('Drivetrain architecture')
% ylabel('Drivetrain efficiency')
% title('Drivetrain maximum efficiency without cycle influence')
% lgd = legend('one', 'two', 'three');
% title(lgd,'Number of gears')
% %lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar;
% c.Label.String = 'Drivetrain power in kW'; 
% 
% % Power vs. Efficiency with number of gears as color and topology as symbol 
% symbols = ["o", "*"];
% z = unique(res_topo);
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_mot_pwr(res_topo == z(i)), res_eff_DT_max(res_topo == z(i)), [], res_num_gears(res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([30 160])
% ylim([0.82 0.92])
% xlabel('Drivetrain power in kW')
% ylabel('Drivetrain efficiency')
% title('Drivetrain maximum efficiency without cycle influence')
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar('Ticks', [1, 2, 3], 'TickLabels', {'1', '2', '3'});
% c.Label.String = 'Number of gears'; 
%  

% Number of gears vs. Efficiency with motor type as color and topology as symbol 
% symbols = ["o", "*"];
% z = unique(res_topo);
% gears_offset = [-0.05, 0.05];
% plot_mot_type = res_mot_type == "PSM";
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_num_gears(res_topo == z(i))+gears_offset(i), res_eff_DT_max(res_topo == z(i)), [], plot_mot_type(res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([0.5 3.5])
% ylim([0.82 0.92])
% xticks([1 2 3])
% xticklabels({'1', '2', '3'})
% xlabel('Number of gears')
% ylabel('Drivetrain efficiency')
% %title('Drivetrain maximum efficiency without cycle influence')
% lgd = legend('axle near (left)', 'wheel near (right)');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar('Ticks', [0, 1], 'TickLabels', {'IM', 'PSM'});
% c.Label.String = 'Electric machine type'; 
% grid on
% 
% % Number of gears vs. Efficiency with gear step as color and topology as symbol 
% symbols = ["o", "*"];
% z = unique(res_topo);
% gears_offset = [-0.05, 0.05];
% plot_mot_type = res_mot_type == "PSM";
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_num_gears(res_topo == z(i))+gears_offset(i), res_eff_DT_max(res_topo == z(i)), [], res_phi(res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([0.5 3.5])
% ylim([0.82 0.92])
% xticks([1 2 3])
% xticklabels({'1', '2', '3'})
% xlabel('Number of gears')
% ylabel('Drivetrain efficiency')
% %title('Drivetrain maximum efficiency without cycle influence')
% lgd = legend('axle near (left)', 'wheel near (right)');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar('Ticks', [1.3, 1.7, 2.1, 2.5], 'TickLabels', {'1.3', '1.7', '2.1', '2.5'});
% c.Label.String = 'Gear step'; 
% grid on


%% Analyze efficiency and No. of shifts depending on operation
eff_analysis = zeros(n_ops+1,3);
shift_analysis = zeros(n_ops+1,1);
for i = 1:n_ops+1
   eff_analysis(i,1) = mean(all_eff(i,marker_DT_full));
   eff_analysis(i,2) = max(all_eff(i,marker_DT_full));
   eff_analysis(i,3) = min(all_eff(i,marker_DT_full));
   shift_analysis(i) = mean([mean(res_num_shifts_r(i,marker_DT_full)) mean(res_num_shifts_f(i,marker_DT_full))]);
end
shift_analysis(end) = mean(shift_analysis(1:n_ops));

%%
%% Select data here
%%

% Select different parts of the data set
select_full_DT = "all cycles"; % "all", "all cycles"   %% full_DT means that this drivetrain works for all cycles 
select_WD = "all";          % "all", "2WD", "4WD"
select_gears = "all";    % "all", "1 gear", "2 gears", "3 gears"
select_topo = "all";  % "all", "axle-near", "wheel-near"
select_mot_type = "all";    % "all", "PSM", "IM"

%%
%% End of data selection
%%

% Define empty matrices for selection process
x_WD = false(7,n_DT);
x_gears = false(7,n_DT);
x_topo = false(7,n_DT);
x_mot_type = false(7,n_DT);
x_full_DT = false(7,n_DT);

% Data selection all cycles or only some possible with drivetrain
if select_full_DT == "all"
    x_full_DT(7,:) = 1;
elseif select_full_DT == "all cycles"
    x_full_DT(7,:) = marker_DT_full;
end

% Data selection Wheel-Drive
if select_WD == "all"
    x_WD(7,:) = 1;
elseif select_WD == "2WD"
    x_WD(7,:) = res_mot_pwr_f == 0;
elseif select_WD == "4WD"
    x_WD(7,:) = res_mot_pwr_f > 0;
end

% Data selection number of gears
if select_WD == "all"
    x_gears(7,:) = 1;
elseif select_gears == "1 gear"
    x_gears(7,:) = res_num_gears == 1 ;
elseif select_gears == "2 gears"
    x_gears(7,:) = res_num_gears == 2 ;
elseif select_gears == "3 gears"
    x_gears(7,:) = res_num_gears == 3 ;
end

% Data selection topology
if select_topo == "all"
    x_topo(7,:) = 1;
elseif select_topo == "axle-near"
    x_topo(7,:) = res_topo == 2 ;
elseif select_topo == "wheel-near"
    x_topo(7,:) = res_topo == 4 ;
end

% Data selection motor type
if select_mot_type == "all"
    x_mot_type(7,:) = 1;
elseif select_mot_type == "PSM"
    x_mot_type(7,:) = res_mot_type == "PSM";
elseif select_mot_type == "IM"
    x_mot_type(7,:) = res_mot_type == "IM"; 
end

x = x_WD & x_gears & x_topo & x_mot_type & x_full_DT;

% Select agricultural operation (if y = x, all operations are selected)
%operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
impl_num = 3;  % Select here the desired implement number
%y = x; y(impl_num,:) = x(7,:); y(7,:) = x(1,:);
y = x;

%%
%% Plot all cycles
%%
% symbol = ["o", "+", "*", "square", "^", "pentagram"];
% figure
% for i = 1:n_ops
%     scatter(C(marker_DT_full), all_eff(i,marker_DT_full)*100, [], symbol(i))
%     hold on
% end
% %title('Mean efficiency (' + string(select_WD) + ', ' + string(select_topo) + ', ' + string(select_gears) + ', ' + string(select_mot_type) + ', ' + string(select_full_DT) + ')')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain efficiency within cylce in %');
% legend(operation, 'Location', 'southwest')
% %xlim([0 1]);
% %ylim([0 1]);
% grid on     

%% Plot Drivetrain power vs. Number of gears with all drivetrains possible as color and topology as symbol 
% symbols = ["o", "*"];
% z = unique(res_topo);
% gears_offset = [-0.05, 0.05];
% scat_1 = zeros(2,1);
% scat_2 = zeros(2,1);
% figure
% for i = 1:2
%     topo_value = z(i);
%     scat_1(i) = scatter(res_mot_pwr(res_topo == z(i) & marker_DT_full == 0), res_num_gears(res_topo == z(i) & marker_DT_full == 0)+gears_offset(i), [], [0.8500 0.3250 0.0980], symbols(i));
%     hold on
%     scat_2(i) = scatter(res_mot_pwr(res_topo == z(i) & marker_DT_full == 1), res_num_gears(res_topo == z(i) & marker_DT_full == 1)+gears_offset(i), [], [0 0.4470 0.7410], symbols(i));
%     hold on
% end
% xlim([30 160])
% ylim([0.5 3.5])
% yticks([1 2 3])
% yticklabels({'1', '2', '3'})
% xlabel('Drivetrain power in kW')
% ylabel('Number of gears')
% % lgd1 = legend(scat_2, 'axle near', 'wheel near');
% % title(lgd1,'Architecture')
% % lgd1.Location='NorthEastOutside';
% lgd2 = legend([scat_2(1) scat_1(1)], 'All cycles possible', 'Only some cycles possible');
% title(lgd2,'Drivetrain feasibility with cycles')
% lgd2.Location='EastOutside';
% grid on

%% Plot Drivetrain power vs. Number of gears with all drivetrains possible as color and topology as symbol (split up into different cycles)
symbols = ["o", "*"];
z = unique(res_topo);
gears_offset = [-0.05, 0.05];
scat_1 = zeros(2,1);
scat_2 = zeros(2,1);
scat_3 = zeros(2,1);
scat_4 = zeros(2,1);
figure
% Axle near
i = 1;
    topo_value = z(i);
    scat_1(i) = scatter(res_mot_pwr(res_topo == z(i) & marker_DT_full == 0), res_num_gears(res_topo == z(i) & marker_DT_full == 0)+gears_offset(i), [], [0.8500 0.3250 0.0980], symbols(i), 'filled');
    hold on
    scat_2(i) = scatter(res_mot_pwr(res_topo == z(i) & all(all_eff([5 6],:)>0)), res_num_gears(res_topo == z(i) & all(all_eff([5 6],:)>0))+gears_offset(i), [], [0.9290 0.6940 0.1250], symbols(i), 'filled');
    hold on
    scat_3(i) = scatter(res_mot_pwr(res_topo == z(i) & all(all_eff([3 5 6],:)>0)), res_num_gears(res_topo == z(i) & all(all_eff([3 5 6],:)>0))+gears_offset(i), [], [0.4660 0.6740 0.1880], symbols(i), 'filled');
    hold on
    scat_4(i) = scatter(res_mot_pwr(res_topo == z(i) & marker_DT_full == 1), res_num_gears(res_topo == z(i) & marker_DT_full == 1)+gears_offset(i), [], [0 0.4470 0.7410], symbols(i), 'filled');
    hold on
% Wheel near
i = 2;
    topo_value = z(i);
    scat_1(i) = scatter(res_mot_pwr(res_topo == z(i) & marker_DT_full == 0), res_num_gears(res_topo == z(i) & marker_DT_full == 0)+gears_offset(i), [], [0.8500 0.3250 0.0980], symbols(i));
    hold on
    scat_2(i) = scatter(res_mot_pwr(res_topo == z(i) & all(all_eff([5 6],:)>0)), res_num_gears(res_topo == z(i) & all(all_eff([5 6],:)>0))+gears_offset(i), [], [0.9290 0.6940 0.1250], symbols(i));
    hold on
    scat_3(i) = scatter(res_mot_pwr(res_topo == z(i) & all(all_eff([3 5 6],:)>0)), res_num_gears(res_topo == z(i) & all(all_eff([3 5 6],:)>0))+gears_offset(i), [], [0.4660 0.6740 0.1880], symbols(i));
    hold on
    scat_4(i) = scatter(res_mot_pwr(res_topo == z(i) & marker_DT_full == 1), res_num_gears(res_topo == z(i) & marker_DT_full == 1)+gears_offset(i), [], [0 0.4470 0.7410], symbols(i));
    hold on
xlim([30 160])
ylim([0.5 3.5])
yticks([1 2 3])
yticklabels({'1', '2', '3'})
xlabel('Drivetrain power in kW')
ylabel('Number of gears')
lgd1 = legend(scat_4, 'axle near', 'wheel near');
title(lgd1,'Architecture')
lgd1.Location='NorthEastOutside';
% lgd2 = legend([scat_4(1) scat_3(1) scat_2(1) scat_1(1)], 'All cycles possible', 'Only transport, seeder & power harrow', 'Only seeder & power harrow', 'Only power harrow possible');
% title(lgd2,'Drivetrain feasibility with cycles')
% lgd2.Location='SoutheastOutside';
grid on

%% Compare efficiencies of power harrow for all drivetrains and full drivetrains
% figure; 
% scatter(res_mot_pwr(end), all_eff(5,end)*100, [], [0.8500 0.3250 0.0980]);
% hold on
% scatter(res_mot_pwr(marker_DT_full == 1), all_eff(5,marker_DT_full == 1)*100, [], [0 0.4470 0.7410]); 
% grid on; 
% ylim([35 85]); 
% xlim([30 160]); 
% xlabel('Drivetrain power in kW'); 
% ylabel('Cycle efficiency with power harrow in %'); 
% lgd2 = legend('Only power harrow', 'All cycles possible');
% title(lgd2,'Drivetrain feasibility')
% lgd2.Location='Southwest';    
% 
% figure; 
% scatter(res_mot_pwr(marker_DT_full == 0), all_eff(5,marker_DT_full == 0)*100, [], [0.8500 0.3250 0.0980]); 
% grid on; 
% ylim([35 85]); 
% xlim([30 160]); 
% xlabel('Drivetrain power in kW'); 
% ylabel('Cycle efficiency with power harrow in %');

%%
%% Plot efficiency vs. cost for even split of operations
%%
% %% Motor type
% symbols = ["o", "*"];
% z = unique(res_topo);
% figure
% plot_mot_type = res_mot_type == "PSM";
% for i = 1:2
%     scatter(C(marker_DT_full & res_topo == z(i)), all_eff(7,marker_DT_full & res_topo == z(i))*100, [], plot_mot_type(marker_DT_full & res_topo == z(i)), symbols(i))
%     %scatter(C(marker_DT_full & res_topo == z(i)), res_eff_vineyard(marker_DT_full & res_topo == z(i))*100, [], plot_mot_type(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([1000 10000])
% xticks(1000:1000:10000)
% xticklabels({'0', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000', '10000'})
% ylim([62 80])
% yticks([62 65 70 75 80])
% yticklabels({'0', '65', '70', '75', '80'})
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% %lgd.Location='NorthEastOutside';
% grid on
% col = jet(256);
% color = [col(1,:); col(end,:)];
% colormap(color)
% c = colorbar('Ticks', [0.25, 0.75], 'TickLabels', {'IM', 'PSM'});
% c.Label.String = 'EM type';    
% 
% 
% %% Number of gears
% figure
% scat = 0;
% for i = 1:2
%     scat(i) = scatter(C(marker_DT_full & res_topo == z(i)), all_eff(7,marker_DT_full & res_topo == z(i))*100, [], res_num_gears(marker_DT_full & res_topo == z(i)), symbols(i));
%     hold on
% end
% ylim([62 80])
% yticks([62 65 70 75 80])
% yticklabels({'0', '65', '70', '75', '80'})
% xlim([1000 10000])
% xticks(1000:1000:10000)
% xticklabels({'0', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000', '10000'})
% %title('Mean efficiency of drivetrains with different gears')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% grid on
% col = jet(256);
% color = [col(1,:); col(round(1/2*256),:); col(end,:)];
% colormap(color)
% c = colorbar('Ticks', [1+1/6, 2, 2+5/6], 'TickLabels', {'1', '2', '3'});
% c.Label.String = 'Number of gears'; 
% for i = 1:2
%     scatter(C(marker_DT_full & res_topo == z(i) & res_num_gears == 1), all_eff(7,marker_DT_full & res_topo == z(i) & res_num_gears == 1)*100, 90, res_num_gears(marker_DT_full & res_topo == z(i) & res_num_gears == 1), symbols(i))
%     hold on
% end
% lgd = legend(scat, {'axle near', 'wheel near'});
% title(lgd,'Architecture')
% 
% 
% %% Different power
% figure
% for i = 1:2
%     scatter(C(marker_DT_full & res_topo == z(i)), all_eff(7,marker_DT_full & res_topo == z(i))*100, [], res_mot_pwr(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% ylim([62 80])
% yticks([62 65 70 75 80])
% yticklabels({'0', '65', '70', '75', '80'})
% xlim([1000 10000])
% xticks(1000:1000:10000)
% xticklabels({'0', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000', '10000'})
% grid on
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% colormap(jet)
% c = colorbar;
% c.Label.String = 'Tractor power in kW';
% 
% 
% 
% %% Topologies
% figure
% for i=1:2
%     scatter(C(marker_DT_full & res_topo == z(i)), all_eff(7,marker_DT_full & res_topo == z(i))*100, [], res_topo(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% ylim([62 80])
% yticks([62 65 70 75 80])
% yticklabels({'0', '65', '70', '75', '80'})
% xlim([1000 10000])
% xticks(1000:1000:10000)
% xticklabels({'0', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000', '10000'})
% grid on
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% colormap(jet)
% % c = colorbar('Ticks', [2, 4], 'TickLabels', {'axle near', 'wheel near'});
% % c.Label.String = 'Drivetrain architecture';
% 
% %% Gear step
% figure
% for i = 1:2
%     scatter(C(marker_DT_full & res_topo == z(i)), all_eff(7,marker_DT_full & res_topo == z(i))*100, [], res_phi(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% %title('Mean efficiency of drivetrains with different gear step')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% ylim([62 80])
% yticks([62 65 70 75 80])
% yticklabels({'0', '65', '70', '75', '80'})
% xlim([1000 10000])
% xticks(1000:1000:10000)
% xticklabels({'0', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000', '10000'})
% grid on
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% col = jet(256);
% color = [col(1,:); col(round(1/3*256),:); col(round(2/3*256),:); col(end,:)];
% colormap(color)
% c = colorbar('Ticks', [1.45, 1.75, 2.05 2.35], 'TickLabels', {'1.3', '1.7', '2.1', '2.5'});
% c.Label.String = 'Gear step';
% 
% %% 2WD / 4WD
% figure
% mark_4WD = res_mot_pwr_f > 0;
% for i = 1:2
%     scatter(C(marker_DT_full & res_topo == z(i)), all_eff(7,marker_DT_full & res_topo == z(i))*100, [], mark_4WD(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% %title('Mean efficiency of drivetrains with different gear step')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% ylim([62 80])
% yticks([62 65 70 75 80])
% yticklabels({'0', '65', '70', '75', '80'})
% xlim([1000 10000])
% xticks(1000:1000:10000)
% xticklabels({'0', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000', '10000'})
% grid on
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% col = jet(256);
% color = [col(1,:); col(end,:)];
% colormap(color)
% c = colorbar('Ticks', [0.25, 0.75], 'TickLabels', {'2WD', '4WD'}); 
% c.Label.String = 'Driven axles';
% 
% 
% % Power distribution
% figure
% %mark_4WD = res_mot_pwr_f > 0;
% for i = 1:2
%     scatter(C(marker_DT_full & res_topo == z(i) & res_mot_pwr_f > 0), all_eff(7,marker_DT_full & res_topo == z(i)  & res_mot_pwr_f > 0)*100, [], res_mot_pwr_r(marker_DT_full & res_topo == z(i) & res_mot_pwr_f > 0)./res_mot_pwr(marker_DT_full & res_topo == z(i) & res_mot_pwr_f > 0), symbols(i))
%     hold on
% end
% %title('Mean efficiency of drivetrains with different gear step')
% xlabel('Drivetrain cost in €');
% ylabel('Drivetrain cycle efficiency in %');
% %xlim([0 1]);
% %ylim([0.65 0.8]);
% grid on
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% colormap(jet)
% c = colorbar; %('Ticks', [0 1], 'TickLabels', {'2WD', '4WD'});
% c.Label.String = 'Power share rear axle';

%% Number of gears vs. Efficiency with motor type as color and topology as symbol 
% symbols = ["o", "*"];
% gears_offset = [-0.05, 0.05];
% z = unique(res_topo);
% plot_mot_type = res_mot_type == "PSM";
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_num_gears(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], plot_mot_type(res_topo == z(i)), symbols(i))
%     hold on
% end
% %xlim([0.5 3.5])
% %ylim([0.82 0.92])
% xticks([1 2 3])
% xticklabels({'1', '2', '3'})
% xlabel('Number of gears')
% ylabel('Drivetrain efficiency')
% %title('Drivetrain mean efficiency')
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar('Ticks', [0, 1], 'TickLabels', {'IM', 'PSM'});
% c.Label.String = 'Electric machine type';  
% grid on
% 
% %% Drivetrain power vs. Efficiency with motor type as color and topology as symbol 
% symbols = ["o", "*"];
% gears_offset = [0, 0];
% z = unique(res_topo);
% plot_mot_type = res_mot_type == "PSM";
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_mot_pwr(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], plot_mot_type(res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([30 160])
% xlabel('Drivetrain power in kW')
% ylabel('Drivetrain efficiency')
% %title('Drivetrain mean efficiency')
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar('Ticks', [0, 1], 'TickLabels', {'IM', 'PSM'});
% c.Label.String = 'Electric machine type';  
% grid on
% 
% %% Drivetrain power vs. Efficiency with gear step as color and topology as symbol 
% symbols = ["o", "*"];
% gears_offset = [0, 0];
% z = unique(res_topo);
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_mot_pwr(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], res_phi(res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([30 160])
% xlabel('Drivetrain power in kW')
% ylabel('Drivetrain efficiency')
% %title('Drivetrain mean efficiency')
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar('Ticks', [1.3, 1.7, 2.1, 2.5], 'TickLabels', {'1.3', '1.7', '2.1', '2.5'});
% c.Label.String = 'Gear step';  
% grid on
% 
% %% Gear step vs. Efficiency with drivetrain power as color and topology as symbol 
% symbols = ["o", "*"];
% gears_offset = [0, 0];
% z = unique(res_topo);
% figure
% for i = 1:2
%     topo_value = z(i);
%     scatter(res_phi(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], res_mot_pwr(res_topo == z(i)), symbols(i))
%     hold on
% end
% xlim([1.2 2.6])
% xticks([1.3, 1.7, 2.1, 2.5])
% xticklabels({'1.3', '1.7', '2.1', '2.5'})
% xlabel('Gear step')
% ylabel('Drivetrain efficiency')
% %title('Drivetrain mean efficiency')
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='NorthEastOutside';
% colormap(jet)
% c = colorbar; %('Ticks', [1.3, 1.7, 2.1, 2.5], 'TickLabels', {'1.3', '1.7', '2.1', '2.5'});
% c.Label.String = 'Drivetrain power in kW';  
% grid on

%% Number of gear shifts


%% Histogram with number of shifts
% figure 
% histogram(DB_num_shifts_r)% ops_num = 7;
% % operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder", "All"];
% % figure
% % scatter(res_index(x(7,:)), res_num_shifts_r(ops_num, x(7,:)))
% % title('Number of gear shifts for operation: ' + string(operation(ops_num)))
% % grid on
% % xlabel('Drivetrain number');
% % ylabel('Number of shifts');
% 
% hold on
% xline(mean(DB_num_shifts_r), 'Color', 'r', 'LineWidth', 2);
% title('Number of shifts for "' + string(shift_mode) + '" for all drivetrains and cycles')

%%
%% Plot maximum efficiency for different operations and solution space variations
%%
% Add farm types to efficiency matrix
% all_eff(8,:) = res_eff_grain;
% all_eff(9,:) = res_eff_vineyard;
% 
% % Topology
% figure;
% for i=4:-2:2
%     plot_value = max(all_eff(:,marker_DT_full & res_topo == i), [], 2)*100;
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend('wheel near', 'axle near');
% lgd.Location = 'North';
% title(lgd,'Architecture')
% 
% % Number of gears
% figure;
% scat = [];
% for i=1:3
%     plot_value = max(all_eff(:,marker_DT_full & res_num_gears == i), [], 2)*100;
%     scat(i) = scatter(1:9, plot_value, 60, 'filled');
%     hold on
% end
% plot_value = max(all_eff(7,marker_DT_full & res_num_gears == 2), [], 2)*100;
% scatter(7, plot_value, 75, [0.8500 0.3250 0.0980], 'filled');
% hold on
% plot_value = max(all_eff(7,marker_DT_full & res_num_gears == 3), [], 2)*100;
% scatter(7, plot_value, 45, [0.9290 0.6940 0.1250], 'filled');
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend(scat, 'one', 'two', 'three');
% lgd.Location = 'North';
% title(lgd,'Number of gears')
% 
% % Motor type
% figure;
% string_mot_type = ["PSM", "IM"];
% for i=1:2
%     plot_value = max(all_eff(:,marker_DT_full & res_mot_type == string_mot_type(i)), [], 2)*100;
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend(string_mot_type);
% lgd.Location = 'North';
% title(lgd,'EM type')
% 
% % Power
% figure;
% array_power = [0 68, 95, 125, 155];
% for i=1:4
%     plot_value = max(all_eff(:,marker_DT_full & res_mot_pwr < array_power(i+1) & res_mot_pwr >= array_power(i)), [], 2)*100;
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend('55 - 65', '70 - 90', '100 - 120', '130 -150');
% lgd.Location = 'North';
% title(lgd,'Drivetrain power in kW')
% 
% % Gear step (phi)
% figure;
% values_phi = [1.3, 1.7, 2.1, 2.5];
% for i=1:4
%     plot_value = max(all_eff(:,marker_DT_full & abs(res_phi - values_phi(i))<0.001), [], 2)*100;
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend(string(values_phi));
% lgd.Location = 'North';
% title(lgd,'Gears step')
% 
% % 2WD / 4WD
% figure;
% mark_2WD = res_mot_pwr_f == 0;
% mark_4WD = res_mot_pwr_f > 0;
% mark_WD = [mark_2WD; mark_4WD];
% for i=1:2
%     plot_value = max(all_eff(:,marker_DT_full & mark_WD(i,:)), [], 2)*100;
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend('2WD', '4WD');
% lgd.Location = 'North';
% title(lgd,'Driven axles')
% 
% 
% % 2WD / 4WD Energy consumption
% figure;
% all_eff(8,:) = res_eff_grain;
% all_eff(9,:) = res_eff_vineyard;
% mark_2WD = res_mot_pwr_f == 0;
% mark_4WD = res_mot_pwr_f > 0;
% mark_WD = [mark_2WD; mark_4WD];
% for i=1:2
% 
% for j = 1:9
%     [~, I_max] = max(all_eff(j,marker_DT_full & mark_WD(i,:)), [], 2);
%     res_E_all = res_E(j,marker_DT_full & mark_WD(i,:));
%     plot_value(j) = res_E_all(I_max);
% end
% scatter(1:9, plot_value, 60, 'filled')
% hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% %ylim([65 90])
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Energy consumption in cycle in kWh')
% lgd = legend('2WD', '4WD');
% lgd.Location = 'North';
% title(lgd,'Driven axles')
% 
% % Power share rear
% figure;
% vis_pwr_share = res_mot_pwr_r./res_mot_pwr;
% array_pwr_share = [0 0.6, 0.7, 0.8, 0.96];
% for i=1:4
%     plot_value = max(all_eff(:,marker_DT_full & vis_pwr_share < array_pwr_share(i+1) & vis_pwr_share >= array_pwr_share(i)), [], 2)*100;
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend('50 - 59 %', '60 - 69 %', '70 - 79 %', '80 - 95 %');
% lgd.Location = 'North';
% title(lgd,'Power share rear axle')
% 
% % Shift algorithm Efficiency
% data = [85.4	47	85.1	40	84.0	0.6	84.8	29
% 86.0	33	86.4	27	83.7	1.1	85.4	20
% 74.2	11	74.2	6	73.5	1.1	74.0	6
% 78.4	47	79.1	43	72.6	1.4	76.7	30
% 77.7	17	78.9	15	72.8	1.0	76.5	11
% 83.1	25	83.4	23	80.8	0.3	82.4	16
% 78.7	30	79.6	26	76.2	0.9	78.2	19
% 80.10	36	80.60	31	78.0	1	79.6	23
% 76.5	25	77.2	22	74.4	1	76.0	16
% ];
% % Extracting the required columns
% plot_max_eff = data(:, [1, 3, 5, 7]);
% plot_num_shifts = data(:, [2, 4, 6, 8]);
% figure;
% for i=1:3
%     plot_value = plot_max_eff(:,i);
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Maximum cycle efficiency in %')
% lgd = legend('Hysteresis-band', 'Hysteresis-area', 'Minimum shift');
% lgd.Location = 'North';
% title(lgd,'Shift algorithms')
% 
% % Shift algorithm number of shifts
% figure;
% for i=1:3
%     plot_value = plot_num_shifts(:,i);
%     scatter(1:9, plot_value, 60, 'filled')
%     hold on
% end
% xline(6.5)
% xlim([0.5 9.5])
% xticks(1:9)
% ylim([0 50])
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
% xticklabels(operation)
% grid on
% ylabel('Avg. number of shifts within cycle')
% lgd = legend('Hysteresis-band', 'Hysteresis-area', 'Minimum shift');
% %lgd.Location = 'North';
% title(lgd,'Shift algorithms')

% Best drivetrain for each operation
% figure;
% label = ["110 kW, 2 gears, \newline\phi = 2.5, PSM", "80 kW, 2 gears, \newline\phi = 2.5, PSM", "60 kW, 3 gears, \newline\phi = 2.5, IM", "", "", "", ""];
% plot_value = max(all_eff(1:7,marker_DT_full), [], 2)*100;
% scatter(1:7, plot_value, 60, 'filled')
% text((1:7)+0.3, plot_value+0.02, label)
% xlim([0.5 7.5])
% xticks(1:7)
% ylim([60 90])
% yticks([60, 65, 70, 75, 80, 85, 90])
% yticklabels({'0', '65', '70', '75', '80', '85', '90'})
% operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "      All   \newlinecombined"];
% xticklabels(operation)
% grid on
% ylabel('Max. efficiency within cycle in %')


%%
%% Cost & Mass analysis
%%
% Component cost
% figure
% scatter(C(marker_DT_full), C_inv(marker_DT_full));
% hold on
% scatter(C(marker_DT_full), C_motor(marker_DT_full));
% hold on
% scatter(C(marker_DT_full), C_TM(marker_DT_full));
% hold on
% scatter(C(marker_DT_full), C_FD(marker_DT_full));
% xlabel('Drivetrain cost in €');
% ylabel('Component cost in €');
% grid on
% lgd = legend('Inverter', 'Electric machine', 'Transmission', 'Final drive');
% title(lgd,'Components')
% lgd.Location = 'Northwest';

% Component cost share of drivetrain cost
% figure
% scatter(C(marker_DT_full), C_inv(marker_DT_full)./C(marker_DT_full)*100);
% hold on
% scatter(C(marker_DT_full), C_motor(marker_DT_full)./C(marker_DT_full)*100);
% hold on
% scatter(C(marker_DT_full), C_TM(marker_DT_full)./C(marker_DT_full)*100);
% hold on
% scatter(C(marker_DT_full), C_FD(marker_DT_full)./C(marker_DT_full)*100);
% xlabel('Drivetrain cost in €');
% ylabel('Share of drivetrain cost in %');
% grid on
% lgd = legend('Inverter', 'Electric machine', 'Transmission', 'Final drive');
% title(lgd,'Components')
% lgd.Location = 'Northwest';
% 
% % Correlation cost & mass Power
% figure;
% z = unique(res_topo);
% symbols = ["o", "*"];
% for i=1:2
%     scatter(m(marker_DT_full & res_topo == z(i)), C(marker_DT_full & res_topo == z(i)), [], res_mot_pwr(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% xlabel('Drivetrain mass in kg')
% ylabel('Drivetrain cost in €')
% grid on
% colormap(jet)
% c = colorbar;
% c.Label.String = 'Tractor power in kW';
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='Northwest';

% Correlation cost & mass number of gears 
% figure;
% z = unique(res_topo);
% symbols = ["o", "*"];
% for i=1:2
%     scatter(m(marker_DT_full & res_topo == z(i)), C(marker_DT_full & res_topo == z(i)), [], res_num_gears(marker_DT_full & res_topo == z(i)), symbols(i))
%     hold on
% end
% xlabel('Drivetrain mass in kg')
% ylabel('Drivetrain cost in €')
% grid on
% colormap(jet)
% c = colorbar('Ticks', [1, 2, 3], 'TickLabels', {'1', '2', '3'});
% c.Label.String = 'Number of gears'; 
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location='Northwest';

%%
%% Bar plots cost & mass
%%
% Cost Analysis
% C_stack = 0;
% criteria = zeros(1,length(res_topo));
% criteria_all = (res_mot_pwr == 70 & res_mot_type == 'PSM' & res_num_gears == 2 & abs(res_phi-2.5)<0.001);
% z = unique(res_topo);
% z_2WD = [res_mot_pwr_f ==25 ; res_mot_pwr_f == 0; res_mot_pwr_f == 25; res_mot_pwr_f == 0];
% for i = 0.5:0.5:2
%     
%     criteria(1,:) = res_topo == z(round(i)) & z_2WD(2*i,:) & criteria_all;
%     C_stack(2*i, 1) = C_motor(logical(criteria));
%     C_stack(2*i, 2) = C_inv(logical(criteria));
%     C_stack(2*i, 3) = C_TM(logical(criteria));
%     C_stack(2*i, 4) = C_FD_r(logical(criteria));
%     C_stack(2*i, 5) = C_FD_f(logical(criteria));
% end
% 
% X = categorical({'4WD axle near','2WD axle near','4WD wheel near','2WD wheel near'});
% X = reordercats(X,{'4WD axle near','2WD axle near','4WD wheel near','2WD wheel near'});
% % X = reordercats(X,{'4WD ax-n','2WD ax-n','4WD wh-n','2WD wh-n'});
% figure
% bar(X, C_stack,'stacked')
% grid on
% lgd = legend("Motor", "Inverter", "Transmission", "Final drive components rear", "Final drive components front");
% lgd.Location = 'NorthEastOutside';
% %title('Cost balance of 60 kW drivetrain')
% ylabel('Cost in €');
% 
% % Mass Analysis
% m_stack = 0;
% criteria = zeros(1,length(res_topo));
% criteria_all = (res_mot_pwr == 70 & res_mot_type == 'PSM' & res_num_gears == 2 & abs(res_phi-2.5)<0.001);
% z = unique(res_topo);
% z_2WD = [res_mot_pwr_f ==25 ; res_mot_pwr_f == 0; res_mot_pwr_f == 25; res_mot_pwr_f == 0];
% for i = 0.5:0.5:2
%     
%     criteria(1,:) = res_topo == z(round(i)) & z_2WD(2*i,:) & criteria_all;
%     m_stack(2*i, 1) = m_motor(logical(criteria));
%     m_stack(2*i, 2) = m_inv(logical(criteria));
%     m_stack(2*i, 3) = m_TM(logical(criteria));
%     m_stack(2*i, 4) = m_FD_r(logical(criteria));
%     m_stack(2*i, 5) = m_FD_f(logical(criteria));
%     results_i2_r = res_i2_r(logical(criteria));
% end
% 
% X = categorical({'4WD axle near','2WD axle near','4WD wheel near','2WD wheel near'});
% X = reordercats(X,{'4WD axle near','2WD axle near','4WD wheel near','2WD wheel near'});
% % X = reordercats(X,{'4WD ax-n','2WD ax-n','4WD wh-n','2WD wh-n'});
% figure
% bar(X, m_stack,'stacked')
% grid on
% lgd = legend("Motor", "Inverter", "Transmission", "Final drive components rear", "Final drive components front");
% lgd.Location = 'NorthEastOutside';
% %title('Mass balance of 60 kW drivetrain')
% ylabel('Mass in kg');

%%
%% Energy consmuption 2WD
%%
% figure;
% c = colormap(jet);
% scatter(all_eff(7,marker_DT_full & res_mot_pwr_f == 0)*100, res_E(7,marker_DT_full & res_mot_pwr_f == 0), [], c(1,:));
% hold on;
% scatter(all_eff(7,marker_DT_full & res_mot_pwr_f >0)*100, res_E(7,marker_DT_full & res_mot_pwr_f >0), [], c(end,:));
% grid on;
% ylim([6.5 9.5]);
% xlabel('Drivetrain cycle efficiency in %')
% ylabel('Energy consumption in kWh')
% lgd = legend('2WD', '4WD');
% lgd.Location = 'Northwest';
% title(lgd,'Driven axles')


%%
%% Number of gear stages
%%
% figure;
% symbols = ["o", "*"];
% z = unique(res_topo);
% for i = 1:2
%     scatter(res_phi(marker_DT_full & res_topo == z(i)), res_i2_r(marker_DT_full & res_topo == z(i)), 70, res_num_gears(marker_DT_full & res_topo == z(i)), symbols(i));
%     hold on;
% end
% grid on
% colormap(jet)
% c = colorbar('Ticks', [1, 2, 3], 'TickLabels', {'1', '2', '3'});
% c.Label.String = 'Number of gears'; 
% lgd = legend('axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location = 'Northwest';


%%
%% Gear ratios transmissions
%%
% symbols = ["o", "*"];
% z = unique(res_topo); 
% scat = [];
% col = jet(256);
% color = [col(1,:); 0 0.3594 0; col(end,:)];
% figure
% for i = 1:2
% %     scat(i) = scatter(res_phi(marker_DT_full & res_topo == z(i)), res_i_max_r(marker_DT_full & res_topo == z(i)) ./ res_i2_r(marker_DT_full & res_topo == z(i)), 80, res_num_gears(marker_DT_full & res_topo == z(i)), symbols(i));
% %     hold on
%     scat(i) = scatter(res_phi(marker_DT_full & res_topo == z(i)), res_i_max_f(marker_DT_full & res_topo == z(i)) ./ res_i2_f(marker_DT_full & res_topo == z(i)), 80, res_num_gears(marker_DT_full & res_topo == z(i)), symbols(i));
%     hold on
% end
% grid on
% xlim([1 2.6])
% xticks([1.3 1.7 2.1 2.5])
% xticklabels({'1.3', '1.7', '2.1', '2.5'});
% xlabel('Gear step')
% ylim([0 15])
% yticks([0 3 6 9 12])
% yticklabels({'0' '3', '6', '9', '12'});
% ylabel('Gear ratio first stage')
% colormap(color)
% c = colorbar('Ticks', [1, 2, 3], 'TickLabels', {'1', '2', '3'});
% c.Label.String = 'Number of gears'; 
% lgd = legend(scat, 'axle near', 'wheel near');
% title(lgd,'Architecture')
% lgd.Location = 'Northwest';
%% Analysis to find special Drivetrains

results = zeros(1);

% Select here the critrerion to search for
%[max_eff, I] = max(all_eff(1,marker_DT_full));
for i = 1:n_ops+1
%     [all_eff_sort, I_sort]= sort(all_eff(i,marker_DT_full));
%     I_sort = flip(I_sort);
    [max_eff, I] = max(all_eff(i,marker_DT_full));
for i = 1
    %I = I_sort(i);
    pos = find(marker_DT_full == 1, I);
    %Write results
    results(1,i) = all_eff(i,pos(end))*100;
    results(2,i) = res_topo(pos(end));
    results(3,i) = res_mot_pwr_f(pos(end));
    results(5,i) = res_mot_pwr_r(pos(end));
    results(6,i) = res_mot_pwr_f(pos(end));
    results(7,i) = res_num_gears(pos(end));
    results(8,i) = res_phi(pos(end));
    if res_mot_type(pos(end)) == "PSM"
        results(9,i) = 1;
    else
        results(9,i) = 0;
    end
    results(10,i) = C(pos(end));
    results(11,i) = m(pos(end));
end
end
results(4,:) = results(5,:) + results(6,:);
results = results';