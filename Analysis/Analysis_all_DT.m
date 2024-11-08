close all
% Include the reduced efficiency for 2WD Tractors (Appendix F in
% Mailhammers Thesis), this value is already included in the higher Motor Load,
% but here it needs to be also included in the efficiency.
DB_eff_r(DB_mot_pwr_f == 0) = DB_eff_r(DB_mot_pwr_f == 0) / 1.187;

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

res_phi=round(res_phi,10); % Rounding to avoid floating point errors in this variable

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
% 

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
select_topo = "axle-near";  % "all", "axle-near", "wheel-near"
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
symbol = ["o", "+", "*", "square", "^", "pentagram"];
figure
for i = 1:n_ops
    scatter(C(marker_DT_full), all_eff(i,marker_DT_full)*100, [], symbol(i))
    hold on
end
%title('Mean efficiency (' + string(select_WD) + ', ' + string(select_topo) + ', ' + string(select_gears) + ', ' + string(select_mot_type) + ', ' + string(select_full_DT) + ')')
xlabel('Drivetrain cost in €');
ylabel('Drivetrain efficiency within cylce in %');
legend(operation, 'Location', 'southwest')
%xlim([0 1]);
%ylim([0 1]);
grid on     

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
lgd2 = legend([scat_4(1) scat_3(1) scat_2(1) scat_1(1)], 'All cycles possible', 'Only transport, seeder & power harrow', 'Only seeder & power harrow', 'Only power harrow possible');
title(lgd2,'Drivetrain feasibility with cycles')
lgd2.Location='SoutheastOutside';
grid on

%% Lukas Plot Drivetrain power vs. Number of gears with all drivetrains possible as color for wheel near (split up into different cycles)
symbols = ["o", "o"];
gears_offset = [0, 0];
scat_1 = [];
scat_2 = [];
scat_3 = [];
scat_4 = [];

figure;

% Only include topo == 2
topo_value = 2;

% Axle near
i = 1;
if any(res_topo == topo_value & marker_DT_full == 0)
    scat_1 = scatter(res_mot_pwr(res_topo == topo_value & marker_DT_full == 0), res_num_gears(res_topo == topo_value & marker_DT_full == 0) + gears_offset(i), [], [0.8500 0.3250 0.0980], symbols(i), 'filled');
    hold on;
end
if any(res_topo == topo_value & all(all_eff([5 6], :) > 0))
    scat_2 = scatter(res_mot_pwr(res_topo == topo_value & all(all_eff([5 6], :) > 0)), res_num_gears(res_topo == topo_value & all(all_eff([5 6], :) > 0)) + gears_offset(i), [], [0.9290 0.6940 0.1250], symbols(i), 'filled');
    hold on;
end
if any(res_topo == topo_value & all(all_eff([3 5 6], :) > 0))
    scat_3 = scatter(res_mot_pwr(res_topo == topo_value & all(all_eff([3 5 6], :) > 0)), res_num_gears(res_topo == topo_value & all(all_eff([3 5 6], :) > 0)) + gears_offset(i), [], [0.4660 0.6740 0.1880], symbols(i), 'filled');
    hold on;
end
if any(res_topo == topo_value & marker_DT_full == 1)
    scat_4 = scatter(res_mot_pwr(res_topo == topo_value & marker_DT_full == 1), res_num_gears(res_topo == topo_value & marker_DT_full == 1) + gears_offset(i), [], [0 0.4470 0.7410], symbols(i), 'filled');
    hold on;
end

% Wheel near
i = 2;
if any(res_topo == topo_value & marker_DT_full == 0)
    scat_1 = [scat_1, scatter(res_mot_pwr(res_topo == topo_value & marker_DT_full == 0), res_num_gears(res_topo == topo_value & marker_DT_full == 0) + gears_offset(i), [], [0.8500 0.3250 0.0980], symbols(i))];
    hold on;
end
if any(res_topo == topo_value & all(all_eff([5 6], :) > 0))
    scat_2 = [scat_2, scatter(res_mot_pwr(res_topo == topo_value & all(all_eff([5 6], :) > 0)), res_num_gears(res_topo == topo_value & all(all_eff([5 6], :) > 0)) + gears_offset(i), [], [0.9290 0.6940 0.1250], symbols(i))];
    hold on;
end
if any(res_topo == topo_value & all(all_eff([3 5 6], :) > 0))
    scat_3 = [scat_3, scatter(res_mot_pwr(res_topo == topo_value & all(all_eff([3 5 6], :) > 0)), res_num_gears(res_topo == topo_value & all(all_eff([3 5 6], :) > 0)) + gears_offset(i), [], [0.4660 0.6740 0.1880], symbols(i))];
    hold on;
end
if any(res_topo == topo_value & marker_DT_full == 1)
    scat_4 = [scat_4, scatter(res_mot_pwr(res_topo == topo_value & marker_DT_full == 1), res_num_gears(res_topo == topo_value & marker_DT_full == 1) + gears_offset(i), [], [0 0.4470 0.7410], symbols(i))];
    hold on;
end

% Set axis limits and labels
xlim([30 160]);
ylim([0.5 3.5]);
yticks([1 2 3]);
yticklabels({'1', '2', '3'});
xlabel('Drivetrain power in kW');
ylabel('Number of gears');

% Create the first legend for architecture
if ~isempty(scat_4)
    lgd1 = legend(scat_4, 'Axle near', 'Wheel near');
    title(lgd1, 'Architecture');
    lgd1.Location = 'NorthEastOutside';
end

% Create the second legend for drivetrain feasibility with cycles
valid_scats = [scat_4(1), scat_3(1), scat_2(1), scat_1(1)];
valid_labels = {'All cycles possible', 'Only transport, seeder & power harrow', 'Only seeder & power harrow', 'Only power harrow possible'};

% Check which scatter objects are non-empty (valid)
valid_indices = isvalid(valid_scats);

% Only create the legend if there are valid scatter objects
if any(valid_indices)
    lgd2 = legend(valid_scats(valid_indices), valid_labels(valid_indices));
    title(lgd2, 'Drivetrain feasibility with cycles');
    lgd2.Location = 'SoutheastOutside';
end

% Enable grid
grid on;

title 'Feasible Cycles with different Number of Gears'



%% Lukas Plot Drivetrain power vs. Number of gears with all drivetrains possible as color for wheel near (split up into different cycles)


% Create a figure
figure; 

% Define colors, labels, and line styles for each configuration
configurations = {'Plow', 'Cultivator', 'Transport', 'Mower', 'Power Harrow', 'Seeder'};
colors = {'b', 'g', 'r', 'm', 'c', 'y'}; % Different colors for each
lineStyles = {'-', '--', ':', '-.', '-', '--'}; % Different line styles for better distinction

% Loop through each configuration
for i = 1:length(configurations)
    % Step 1: Find the valid configurations
    valid_config = all_eff(i,:) > 0;
    valid_motor_power = res_mot_pwr(valid_config);
    valid_num_gears = res_num_gears(valid_config);
    
    % Step 2: Create a polygon around the points using the convex hull
    k = convhull(valid_motor_power, valid_num_gears);
    
    % Step 3: Plot the edges of the polygon with transparency and different styles
    plot(valid_motor_power(k), valid_num_gears(k), ...
        'Color', colors{i}, 'LineWidth', 2, 'LineStyle', lineStyles{i});
    hold on; % Keep the current plot
end

% Step 4: Finalize the plot
xlabel('Motor Power');
ylabel('Number of Gears');
xlim ([min(valid_motor_power)-10 max(valid_motor_power)+10])
ylim([0.8 3.2])
yticks([1 2 3]);
title('Possible Configurations of Motor Power vs Number of Gears');
grid on;

% Create a legend with configuration names
legend(configurations, 'Location', 'Best');
hold off; % Release the plot hold


%% Lukas Plot Drivetrain power vs. Number of gears with all drivetrains possible as color for wheel near (split up into different cycles)
% Hatchfill2 function is used to create hatched lines
% Create a figure
figure;

% Define colors, labels, and line styles for each configuration
configurations = {'Plow', 'Cultivator', 'Transport', 'Mower', 'Power Harrow', 'Seeder'};
colors = {'b', 'g', 'r', 'm', 'c', 'y'}; % Different colors for each
lineStyles = {'-', '--', ':', ':', '--', '-.'}; % Different line styles for better distinction
hatchStyles = {'single', 'single', 'single', 'single', 'single', 'single'}; % Hatching styles
hatchAngle = {45,-45,15,-15,60,-60};
hatchDensity = 5; % Lower value -> more spacing 

% Initialize an array to store the dummy handles for the legend
legendHandles = gobjects(1, length(configurations));

% Loop through each configuration
for i = 1:length(configurations)
    % Step 1: Find the valid configurations
    valid_config = all_eff(i,:) > 0;
    valid_motor_power = res_mot_pwr(valid_config);
    valid_num_gears = res_num_gears(valid_config);
    
    % Step 2: Create a polygon around the points using the convex hull
    k = convhull(valid_motor_power, valid_num_gears);
    
    % Step 3: Create a patch for the polygon
    patchHandle = patch(valid_motor_power(k), valid_num_gears(k), colors{i}, ...
        'FaceAlpha', 0.0, 'EdgeColor', colors{i}, 'LineStyle', lineStyles{i}, 'LineWidth', 2);
    hold on; % Keep the current plot
    
    % Step 4: Apply the hatchfill2 function to the patch
    hatchfill2(patchHandle, hatchStyles{i}, 'HatchAngle', hatchAngle{i}, 'HatchDensity', hatchDensity, 'HatchLineWidth', 1);
    
    % Step 5: Create a dummy plot handle for the legend (an invisible line)
    legendHandles(i) = plot(NaN, NaN, 'Color', colors{i}, 'LineWidth', 2, 'LineStyle', lineStyles{i});
end

% Step 6: Finalize the plot
xlabel('Motor Power');
ylabel('Number of Gears');
xlim([min(valid_motor_power)-10 max(valid_motor_power)+10]);
ylim([0.8 3.2]);
yticks([1 2 3]);
title('Possible Configurations of Motor Power vs Number of Gears');
grid on;

% Create a legend with configuration names using the dummy handles
legend(legendHandles, configurations, 'Location', 'Best');
hold off; % Release the plot hold

%% Improved plot for paper

figure;


configurations = {'Transport', 'Mower', 'Power Harrow', 'Seeder'}; 
colors = {[0, 101/255, 189/255], [227/255,114/255,34/255], [162/255,173/255,0], [0.5, 0, 0.5]};  % Update colors to blue, green, orange, and a purple color for visibility
lineStyles = {'-', '--', ':', '-.'};  % Update line styles for remaining configurations
hatchStyles = {'single', 'single', 'single', 'single'};  % Hatching styles for remaining configurations
hatchAngle = {30, -30, 45, -45};  % Hatch angles for remaining configurations
hatchDensity = 10;  % Lower value -> more spacing 

% Initialize an array to store the dummy handles for the legend
legendHandles = gobjects(1, length(configurations));

% Indices corresponding to the remaining configurations
remaining_indices = [3, 4, 5, 6];  

% Loop through each remaining configuration
for idx = 1:length(remaining_indices)
    i = remaining_indices(idx);  % Get the corresponding index from the full data
    
    % Step 1: Find the valid configurations
    valid_config = all_eff(i, :) > 0;
    valid_motor_power = res_mot_pwr(valid_config);
    valid_num_gears = res_num_gears(valid_config);
    
    % Step 2: Create a polygon around the points using the convex hull
    k = convhull(valid_motor_power, valid_num_gears);
    
    % Step 3: Create a patch for the polygon
    patchHandle = patch(valid_motor_power(k), valid_num_gears(k), colors{idx}, ...
        'FaceAlpha', 0.0, 'EdgeColor', colors{idx}, 'LineStyle', lineStyles{idx}, 'LineWidth', 2);
    hold on;  % Keep the current plot
    
    % Step 4: Apply the hatchfill2 function to the patch
    hatchfill2(patchHandle, hatchStyles{idx}, 'HatchAngle', hatchAngle{idx}, 'HatchDensity', hatchDensity, 'HatchLineWidth', 1);
    
    % Step 5: Create a dummy plot handle for the legend (an invisible line)
    legendHandles(idx) = plot(NaN, NaN, 'Color', colors{idx}, 'LineWidth', 2, 'LineStyle', lineStyles{idx});
end

% Step 6: Finalize the plot
xlabel('Motor Power', 'FontSize', 11);  % Set font size for x-axis label
ylabel('Number of Gears', 'FontSize', 11);  % Set font size for y-axis label
xlim([min(valid_motor_power)-10, max(valid_motor_power)+10]);
ylim([0.8, 3.2]);
yticks([1, 2, 3]);
title('Possible Configurations of Motor Power vs Number of Gears', 'FontSize', 11);  % Set font size for title
grid on;

% Create a legend with configuration names using the dummy handles
legend(legendHandles, configurations, 'Location', 'Best', 'FontSize', 11);  % Set font size for legend
hold off;  % Release the plot hold


%% Simplified plot with only lines, for paper
figure;

configurations = {'Transport', 'Mower', 'Power Harrow', 'Seeder'}; 
colors = {[0, 101/255, 189/255], [227/255,114/255,34/255], [162/255,173/255,0], [0.5, 0, 0.5]};  % Colors for each configuration
lineStyles = {'-', '-', '-', '-'};  % Line styles for configurations
hatchStyles = {'single', 'single', 'single', 'single'};  % Hatching styles for configurations
hatchAngle = {30, -30, 45, -45};  % Hatch angles for configurations
hatchDensity = 10;  % Hatch density for patterns (lower value -> more spacing)

% Small vertical offset to avoid overlapping (adjust to fine-tune the spacing)
vertical_offset = 0.05;

% Initialize an array to store the dummy handles for the legend
legendHandles = gobjects(1, length(configurations));

% Indices corresponding to the remaining configurations
remaining_indices = [3, 4, 5, 6];  

% Loop through each remaining configuration
for idx = 1:length(remaining_indices)
    i = remaining_indices(idx);  % Get the corresponding index from the full data
    
    % Step 1: Find the valid configurations
    valid_config = all_eff(i, :) > 0;
    valid_motor_power = res_mot_pwr(valid_config);
    valid_num_gears = res_num_gears(valid_config);
    
    % Step 2: Calculate the min and max motor power for each number of gears
    gears_unique = unique(valid_num_gears);
    min_motor_power = arrayfun(@(g) min(valid_motor_power(valid_num_gears == g)), gears_unique);
    max_motor_power = arrayfun(@(g) max(valid_motor_power(valid_num_gears == g)), gears_unique);
    
    % Step 3: Apply the vertical offset to the number of gears
    gears_with_offset = gears_unique +0.075 - (idx - 1) * vertical_offset;  % Adjust the gear values to add offset
    
    % Step 4: Create horizontal lines connecting min and max motor power for each gear
    for j = 1:length(gears_unique)
        num_gears = gears_with_offset(j);  % Use the adjusted gear value with offset
        
        % Create a patch for the horizontal lines
        patchHandle = patch([min_motor_power(j), max_motor_power(j)], [num_gears, num_gears], colors{idx}, ...
            'FaceAlpha', 0.0, 'EdgeColor', colors{idx}, 'LineStyle', lineStyles{idx}, 'LineWidth', 2);
        hold on;  % Keep the current plot
        
        % Apply the hatchfill2 function to the patch (adds hatching)
        hatchfill2(patchHandle, hatchStyles{idx}, 'HatchAngle', hatchAngle{idx}, 'HatchDensity', hatchDensity, 'HatchLineWidth', 1);
    end
    
    % Step 5: Create a dummy plot handle for the legend (an invisible line)
    legendHandles(idx) = plot(NaN, NaN, 'Color', colors{idx}, 'LineWidth', 2, 'LineStyle', lineStyles{idx});
end

% Step 6: Finalize the plot
xlabel('Motor Power', 'FontSize', 11);  % Set font size for x-axis label
ylabel('Number of Gears', 'FontSize', 11);  % Set font size for y-axis label
xlim([min(valid_motor_power)-10, max(valid_motor_power)+10]);  % Adjust limits for x-axis
ylim([0.8, 3.2]);  % Adjust limits for y-axis (based on the number of gears)
yticks([1, 2, 3]);  % Set y-ticks for the number of gears
title('Possible Configurations of Motor Power vs Number of Gears', 'FontSize', 11);  % Set title
grid on;

% Create a legend with configuration names using the dummy handles
legend(legendHandles, configurations, 'Location', 'Best', 'FontSize', 11);  % Set font size for legend
hold off;  % Release the plot hold



%% Compare efficiencies of power harrow for all drivetrains and full drivetrains
figure; 
scatter(res_mot_pwr(end), all_eff(5,end)*100, [], [0.8500 0.3250 0.0980]);
hold on
scatter(res_mot_pwr(marker_DT_full == 1), all_eff(5,marker_DT_full == 1)*100, [], [0 0.4470 0.7410]); 
grid on; 
ylim([35 85]); 
xlim([30 160]); 
xlabel('Drivetrain power in kW'); 
ylabel('Cycle efficiency with power harrow in %'); 
lgd2 = legend('Only power harrow', 'All cycles possible');
title(lgd2,'Drivetrain feasibility')
lgd2.Location='Southwest';    

figure; 
scatter(res_mot_pwr(marker_DT_full == 0), all_eff(5,marker_DT_full == 0)*100, [], [0.8500 0.3250 0.0980]); 
grid on; 
ylim([35 85]); 
xlim([30 160]); 
xlabel('Drivetrain power in kW'); 
ylabel('Cycle efficiency with power harrow in %');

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
symbols = ["o", "*"];
gears_offset = [-0.05, 0.05];
z = unique(res_topo);
plot_mot_type = res_mot_type == "PSM";
figure
for i = 1:2
    topo_value = z(i);
    scatter(res_num_gears(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], plot_mot_type(res_topo == z(i)), symbols(i))
    hold on
end
%xlim([0.5 3.5])
%ylim([0.82 0.92])
xticks([1 2 3])
xticklabels({'1', '2', '3'})
xlabel('Number of gears')
ylabel('Drivetrain efficiency')
%title('Drivetrain mean efficiency')
lgd = legend('axle near', 'wheel near');
title(lgd,'Architecture')
lgd.Location='NorthEastOutside';
colormap(jet)
c = colorbar('Ticks', [0, 1], 'TickLabels', {'IM', 'PSM'});
c.Label.String = 'Electric machine type';  
grid on

%% Drivetrain power vs. Efficiency with motor type as color and topology as symbol 
symbols = ["o", "*"];
gears_offset = [0, 0];
z = unique(res_topo);
plot_mot_type = res_mot_type == "PSM";
figure
for i = 1:2
    topo_value = z(i);
    scatter(res_mot_pwr(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], plot_mot_type(res_topo == z(i)), symbols(i))
    hold on
end
xlim([30 160])
xlabel('Drivetrain power in kW')
ylabel('Drivetrain efficiency')
%title('Drivetrain mean efficiency')
lgd = legend('axle near', 'wheel near');
title(lgd,'Architecture')
lgd.Location='NorthEastOutside';
colormap(jet)
c = colorbar('Ticks', [0, 1], 'TickLabels', {'IM', 'PSM'});
c.Label.String = 'Electric machine type';  
grid on

%% Drivetrain power vs. Efficiency with gear step as color and topology as symbol 
symbols = ["o", "*"];
gears_offset = [0, 0];
z = unique(res_topo);
figure
for i = 1:2
    topo_value = z(i);
    scatter(res_mot_pwr(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], res_phi(res_topo == z(i)), symbols(i))
    hold on
end
xlim([30 160])
xlabel('Drivetrain power in kW')
ylabel('Drivetrain efficiency')
%title('Drivetrain mean efficiency')
lgd = legend('axle near', 'wheel near');
title(lgd,'Architecture')
lgd.Location='NorthEastOutside';
colormap(jet)
c = colorbar('Ticks', [1.3, 1.7, 2.1, 2.5], 'TickLabels', {'1.3', '1.7', '2.1', '2.5'});
c.Label.String = 'Gear step';  
grid on

%% Gear step vs. Efficiency with drivetrain power as color and topology as symbol 
symbols = ["o", "*"];
gears_offset = [0, 0];
z = unique(res_topo);
figure
for i = 1:2
    topo_value = z(i);
    scatter(res_phi(res_topo == z(i))+gears_offset(i), res_eff_mean(res_topo == z(i)), [], res_mot_pwr(res_topo == z(i)), symbols(i))
    hold on
end
xlim([1.2 2.6])
xticks([1.3, 1.7, 2.1, 2.5])
xticklabels({'1.3', '1.7', '2.1', '2.5'})
xlabel('Gear step')
ylabel('Drivetrain efficiency')
%title('Drivetrain mean efficiency')
lgd = legend('axle near', 'wheel near');
title(lgd,'Architecture')
lgd.Location='NorthEastOutside';
colormap(jet)
c = colorbar; %('Ticks', [1.3, 1.7, 2.1, 2.5], 'TickLabels', {'1.3', '1.7', '2.1', '2.5'});
c.Label.String = 'Drivetrain power in kW';  
grid on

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
all_eff(8,:) = res_eff_grain;
all_eff(9,:) = res_eff_vineyard;

% Topology
figure;
for i=4:-2:2
    plot_value = max(all_eff(:,marker_DT_full & res_topo == i), [], 2)*100;
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('wheel near', 'axle near');
lgd.Location = 'North';
title(lgd,'Architecture')

% Number of gears
figure;
scat = [];
for i=1:3
    plot_value = max(all_eff(:,marker_DT_full & res_num_gears == i), [], 2)*100;
    scat(i) = scatter(1:9, plot_value, 60, 'filled');
    hold on
end
plot_value = max(all_eff(7,marker_DT_full & res_num_gears == 2), [], 2)*100;
scatter(7, plot_value, 75, [0.8500 0.3250 0.0980], 'filled');
hold on
plot_value = max(all_eff(7,marker_DT_full & res_num_gears == 3), [], 2)*100;
scatter(7, plot_value, 45, [0.9290 0.6940 0.1250], 'filled');
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend(scat, 'one', 'two', 'three');
lgd.Location = 'North';
title(lgd,'Number of gears')

% Motor type
figure;
string_mot_type = ["PSM", "IM"];
for i=1:2
    plot_value = max(all_eff(:,marker_DT_full & res_mot_type == string_mot_type(i)), [], 2)*100;
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend(string_mot_type);
lgd.Location = 'North';
title(lgd,'EM type')

% Power
figure;
array_power = [0 68, 95, 125, 155];
for i=1:4
    plot_value = max(all_eff(:,marker_DT_full & res_mot_pwr < array_power(i+1) & res_mot_pwr >= array_power(i)), [], 2)*100;
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('55 - 65', '70 - 90', '100 - 120', '130 -150');
lgd.Location = 'North';
title(lgd,'Drivetrain power in kW')

% Gear step (phi)
figure;
values_phi = [1.3, 1.7, 2.1, 2.5];
for i=1:4
    plot_value = max(all_eff(:,marker_DT_full & abs(res_phi - values_phi(i))<0.001), [], 2)*100;
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend(string(values_phi));
lgd.Location = 'North';
title(lgd,'Gears step')

% 2WD / 4WD
figure;
mark_2WD = res_mot_pwr_f == 0;
mark_4WD = res_mot_pwr_f > 0;
mark_WD = [mark_2WD; mark_4WD];
for i=1:2
    plot_value = max(all_eff(:,marker_DT_full & mark_WD(i,:)), [], 2)*100;
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('2WD', '4WD');
lgd.Location = 'North';
title(lgd,'Driven axles')


% 2WD / 4WD Energy consumption
figure;
all_eff(8,:) = res_eff_grain;
all_eff(9,:) = res_eff_vineyard;
mark_2WD = res_mot_pwr_f == 0;
mark_4WD = res_mot_pwr_f > 0;
mark_WD = [mark_2WD; mark_4WD];
for i=2 %i=1:2 if 2WD and 4WD included

for j = 1:9
    [~, I_max] = max(all_eff(j,marker_DT_full & mark_WD(i,:)), [], 2);
    res_E_all = res_E(j,marker_DT_full & mark_WD(i,:));
    plot_value(j) = res_E_all(I_max);
end
scatter(1:9, plot_value, 60, 'filled')
hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
%ylim([65 90])
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Energy consumption in cycle in kWh')
lgd = legend('2WD', '4WD');
lgd.Location = 'North';
title(lgd,'Driven axles')

% Power share rear
figure;
vis_pwr_share = res_mot_pwr_r./res_mot_pwr;
array_pwr_share = [0 0.6, 0.7, 0.8, 0.96];
for i=1:4
    plot_value = max(all_eff(:,marker_DT_full & vis_pwr_share < array_pwr_share(i+1) & vis_pwr_share >= array_pwr_share(i)), [], 2)*100;
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('50 - 59 %', '60 - 69 %', '70 - 79 %', '80 - 95 %');
lgd.Location = 'North';
title(lgd,'Power share rear axle')

% Shift algorithm Efficiency
data = [85.4	47	85.1	40	84.0	0.6	84.8	29
86.0	33	86.4	27	83.7	1.1	85.4	20
74.2	11	74.2	6	73.5	1.1	74.0	6
78.4	47	79.1	43	72.6	1.4	76.7	30
77.7	17	78.9	15	72.8	1.0	76.5	11
83.1	25	83.4	23	80.8	0.3	82.4	16
78.7	30	79.6	26	76.2	0.9	78.2	19
80.10	36	80.60	31	78.0	1	79.6	23
76.5	25	77.2	22	74.4	1	76.0	16
];
% Extracting the required columns
plot_max_eff = data(:, [1, 3, 5, 7]);
plot_num_shifts = data(:, [2, 4, 6, 8]);
figure;
for i=1:3
    plot_value = plot_max_eff(:,i);
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Maximum cycle efficiency in %')
lgd = legend('Hysteresis-band', 'Hysteresis-area', 'Minimum shift');
lgd.Location = 'North';
title(lgd,'Shift algorithms')

% Shift algorithm number of shifts
figure;
for i=1:3
    plot_value = plot_num_shifts(:,i);
    scatter(1:9, plot_value, 60, 'filled')
    hold on
end
xline(6.5)
xlim([0.5 9.5])
xticks(1:9)
ylim([0 50])
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations ", "Grain\newline farm", " Vineyard\newline& orchard "];
xticklabels(operation)
grid on
ylabel('Avg. number of shifts within cycle')
lgd = legend('Hysteresis-band', 'Hysteresis-area', 'Minimum shift');
%lgd.Location = 'North';
title(lgd,'Shift algorithms')

% Best drivetrain for each operation
figure;
label = ["110 kW, 2 gears, \newline\phi = 2.5, PSM", "80 kW, 2 gears, \newline\phi = 2.5, PSM", "60 kW, 3 gears, \newline\phi = 2.5, IM", "", "", "", ""];
plot_value = max(all_eff(1:7,marker_DT_full), [], 2)*100;
scatter(1:7, plot_value, 60, 'filled')
text((1:7)+0.3, plot_value+0.02, label)
xlim([0.5 7.5])
xticks(1:7)
ylim([60 90])
yticks([60, 65, 70, 75, 80, 85, 90])
yticklabels({'0', '65', '70', '75', '80', '85', '90'})
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "      All   \newlinecombined"];
xticklabels(operation)
grid on
ylabel('Max. efficiency within cycle in %')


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
% %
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
[max_eff, I] = max(all_eff(7,marker_DT_full));
for i = 1:n_ops+1
%     [all_eff_sort, I_sort]= sort(all_eff(i,marker_DT_full));
%     I_sort = flip(I_sort);
    [max_eff, I] = max(all_eff(i,marker_DT_full));
for i = 1
    %I = I_sort(i);
    pos = find(marker_DT_full == 1, I);
    %Write results
    results(1,i) = all_eff(7,pos(end))*100;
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
results(4,:) = results(5,:) + results(6,:); %sum of Motor power
results = results';



%% Lukas
    
% Define possible values for res_mot_type, two_gears, and res_phi
mot_types = ["PSM", "IM"];
gears = [1, 2, 3];
phis = [1.3, 1.7, 2.1, 2.5];

% Loop through all combinations
for mot_type = mot_types
    for gear = gears
        for phi = phis
            % Generate logical arrays for the current combination
            mot_type_array = (res_mot_type == mot_type);
            gear_array = (res_num_gears == gear);
            phi_array = (res_phi == phi);
            
            % Debug: Check the number of true values in each condition
            fprintf('Motor type: %s, Gears: %d, Gear step: %.1f\n', char(mot_type), gear, phi);
            fprintf('Number of matching motor types: %d\n', sum(mot_type_array));
            fprintf('Number of matching gears: %d\n', sum(gear_array));
            fprintf('Number of matching gear steps: %d\n', sum(phi_array));
            
            % Find indices matching the current combination
            a = res_index(marker_DT_full & mot_type_array & gear_array & phi_array);
            fprintf('Number of indices found: %d\n\n', length(a)); % Debug: Check number of indices found
            
            if isempty(a)
                continue; % Skip to the next iteration if no indices found
            end

            result_array = zeros(1, size(res_mot_pwr,2));
            result_array(a) = 1;

            % Plot results for the current combination
            figure;
            array_power = [0 68, 95, 125, 155];
            plot_colors = ['b', 'r', 'g', 'm']; % Define different colors for different ranges
            legend_entries = {}; % Initialize an empty cell array for legend entries

            for i = 1:4
                % Create a logical index for the current power range
                idx = result_array & res_mot_pwr < array_power(i+1) & res_mot_pwr >= array_power(i);

                % Check if there are any true values in idx
                if any(idx)
                    % Select the relevant columns from all_eff
                    selected_columns = all_eff(:, idx);

                    % Compute the maximum values for the current power range
                    if ~isempty(selected_columns)
                        plot_value = max(selected_columns, [], 2) * 100;

                        % Scatter plot the results with a specific color for each range
                        scatter(1:9, plot_value, 60, 'filled', 'MarkerFaceColor', plot_colors(i));

                        % Add the corresponding legend entry
                        legend_entries{end+1} = [num2str(array_power(i)), ' - ', num2str(array_power(i+1)), ' kW'];
                    end
                end

                hold on;
            end

            % Additional plot settings
            xline(6.5);
            xlim([0.5 9.5]);
            xticks(1:9);
            ylim([50 90]);
            yticks([55, 60, 65, 70, 75, 80, 85, 90]);
            yticklabels({'55', '60', '65', '70', '75', '80', '85', '90'});

            operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "Even split of\newline operations", "Grain\newline farm", "Vineyard\newline& orchard"];
            xticklabels(operation);

            grid on;
            ylabel('Maximum cycle efficiency in %');

            % Update the legend with the dynamically created legend entries
            lgd = legend(legend_entries);
            lgd.Location = 'North';
            title(lgd, 'Drivetrain power in kW');

            % Adding a box around the text
            annotation('textbox', [0.7, 0.8, 0.25, 0.15], 'String', {['Motor type: ', char(mot_type)], ['Gears used: ', num2str(gear)], ['Gear step: ', num2str(phi)]}, ...
                'FontSize', 10, 'FontWeight', 'bold', 'EdgeColor', 'black');

            % Title for each figure to identify the combination
            title(['Motor type: ', char(mot_type), ', Gears: ', num2str(gear), ', Gear step: ', num2str(phi)]);

            % Save the figure with a descriptive filename
            filename = sprintf('MotorType_%s_Gears_%d_GearStep_%.1f.png', char(mot_type), gear, phi);
            saveas(gcf, filename);
        end
    end
end




%% Boxplot with different combinations

% Define possible values for res_mot_type, res_num_gears, and res_phi
mot_types = ["PSM", "IM"];
gears = [1, 2, 3];
phis = [1.3, 1.7, 2.1, 2.5];

% Initialize storage for the results
efficiency_data = [];
combination_labels = {};

% Loop through all combinations
for mot_type = mot_types
    for gear = gears
        for phi = phis
            % Generate logical arrays for the current combination
            mot_type_array = (res_mot_type == mot_type);
            gear_array = (res_num_gears == gear);
            phi_array = (res_phi == phi);
            topo_array = (res_topo == 2); % Filter for res_topo == 2
            
            % Find indices matching the current combination 
            a = find(marker_DT_full & mot_type_array & gear_array & phi_array & topo_array);
            num_indices_found = length(a);
            fprintf('Motor type: %s, Gears: %d, Gear step: %.1f\n', char(mot_type), gear, phi);
            fprintf('Number of indices found: %d\n\n', num_indices_found); % Debug: Check number of indices found
            
            if isempty(a)
                continue; % Skip to the next iteration if no indices found
            end
            
            % Select the relevant columns from all_eff
            selected_columns = all_eff(7, a);
            plot_value = selected_columns * 100; % Efficiency in percentage

            % Store the results
            efficiency_data = [efficiency_data; plot_value'];
            combination_labels = [combination_labels; repmat({sprintf('%s, %d Gears, Phi=%.1f (n=%d)', char(mot_type), gear, phi, num_indices_found)}, length(plot_value), 1)];
        end
    end
end

% Create a boxplot for the combined data
figure;
boxplot(efficiency_data, combination_labels, 'Orientation', 'horizontal', 'PlotStyle', 'compact');
xlabel('Average Efficiency in %');
title('Distribution of Cycle Efficiency for Different Combinations (Even Split of Operations)');
grid on;




























%% Best drivetrain for each operation (wheel near), based on maximum average efficiency
% Define possible values for res_mot_type, res_num_gears, and res_phi
mot_types = ["PSM", "IM"];
gears = [1, 2, 3];
phis = [1.3, 1.7, 2.1, 2.5];

% Initialize storage for the results
best_efficiencies = zeros(7, 1);
best_labels = strings(7, 1);
best_indices = zeros(7, 1);  % To store the index of the best drivetrain
operation_labels = ["Plow", "Cultivator", "Transport", "Mower", "Power Harrow", "Seeder", "All combined"];

% Loop through all combinations and find the best drivetrain for each operation
for mot_type = mot_types
    for gear = gears
        for phi = phis
            % Generate logical arrays for the current combination
            mot_type_array = (res_mot_type == mot_type);
            gear_array = (res_num_gears == gear);
            phi_array = (res_phi == phi);
            topo_array = (res_topo == 2); % Filter for res_topo == 2

            % Find indices matching the current combination
            a = find(marker_DT_full & mot_type_array & gear_array & phi_array & topo_array);
            
            if isempty(a)
                continue; % Skip to the next iteration if no indices found
            end
            
            % Compute the maximum efficiency values for this combination
            for op = 1:7
                efficiencies = all_eff(op, a) * 100; % Efficiency in percentage
                [max_efficiency, max_idx] = max(efficiencies);
                
                % Check if we found a new best efficiency for this operation
                if max_efficiency > best_efficiencies(op)
                    best_efficiencies(op) = max_efficiency;
                    best_indices(op) = a(max_idx);  % Store the index of the best drivetrain
                    motor_power = res_mot_pwr(best_indices(op));
                    topology = res_topo(best_indices(op));
                    best_labels(op) = sprintf('%d kW, %d Gears, \\phi=%.1f, %s, Topo: %d', motor_power, gear, phi, char(mot_type), topology);
                end
            end
        end
    end
end

% Display the best drivetrain indices and details for each operation
for op = 1:7
    fprintf('Operation: %s\n', operation_labels(op));
    fprintf('Max Efficiency: %.2f%%\n', best_efficiencies(op));
    fprintf('Best Drivetrain Index: %d\n', best_indices(op));
    fprintf('Best Drivetrain: %s\n', best_labels(op));
    fprintf('----------------------------\n');
end

% Plot the best drivetrain for each operation
figure;
scatter(1:7, best_efficiencies, 60, 'filled');
text((1:7) + 0.3, best_efficiencies + 0.02, best_labels);
xlim([0.5 7.5]);
xticks(1:7);
ylim([60 90]);
yticks([60, 65, 70, 75, 80, 85, 90]);
yticklabels({'60', '65', '70', '75', '80', '85', '90'});
xticklabels(operation_labels);
grid on;
ylabel('Max. average efficiency within cycle in %');
title('Best Drivetrain for Each Operation (Wheel-near)');
%% Compare best overall efficiency drivetrain with best specific drivetrains

% Calculate efficiency of the "All combined" best drivetrain for each operation
eff_for_all_operations = zeros(6, 1); % Preallocate for 6 operations
best_combined_idx = best_indices(7); % Index of the best "All combined" drivetrain

for op = 1:6
    eff_for_all_operations(op) = all_eff(op, best_combined_idx) * 100; % Efficiency in percentage for each operation
end

% Plot comparison between specific and combined best drivetrains with clear annotations
figure('Color', 'w');
tiledlayout(2, 1); % Create a 2-row layout for the plot and text

% First row: Bar plot for efficiencies
nexttile;
hold on;

% Plot the best drivetrain efficiencies for each specific operation
bar(1:6, best_efficiencies(1:6), 0.4, 'FaceColor', [0.2, 0.6, 0.8]); % Bar plot for specific best drivetrains

% Plot the efficiency of the "All combined" best drivetrain in each operation
scatter(1:6, eff_for_all_operations, 100, 'r', 'filled'); % Red dots for "all combined" efficiencies

% Add labels and titles
xticks(1:6);
xticklabels(operation_labels(1:6));
xtickangle(45); % Rotate x-tick labels for better readability
ylim([0 90]);
yticks([0, 25, 50, 75, 80, 85, 90]);

% Customize y-label and title with larger fonts
ylabel('Average Efficiency (%)', 'FontSize', 14, 'FontWeight', 'bold');
title('Comparison of Best Drivetrains: Operation Specific vs. All Operations Combined', 'FontSize', 16, 'FontWeight', 'bold');

% Add a legend for "All Combined"
legend({'Best Drivetrain (Specific Operation)', 'Best Drivetrain (All Operations Combined)'}, 'Location', 'southeast', 'FontSize', 12);

% Add grid
grid on;
hold off;

% Second row: Simulating table with text annotations
nexttile;

% Hide axes for the table part
axis off;

% Define table headers
headers = {'Operation', 'Gears', 'Rear Motor (kW)', 'Front Motor (kW)', 'Gear Step', 'Motor Type'};

% Display the headers in bold
for h = 1:numel(headers)
    text(0.1 + (h-1)*0.15, 0.9, headers{h}, 'FontSize', 12, 'FontWeight', 'bold');
end

% Fill in the drivetrain details for each operation
for i = 1:6
    % Extract drivetrain details for each operation
    operation = operation_labels(i);
    gears = res_num_gears(best_indices(i));
    rear_power = res_mot_pwr_r(best_indices(i));
    front_power = res_mot_pwr_f(best_indices(i));
    phi_value = res_phi(best_indices(i));
    motor_type = res_mot_type(best_indices(i));
    
    % Display the data in table format
    text(0.1, 0.9 - i * 0.1, operation, 'FontSize', 12); % Operation
    text(0.25, 0.9 - i * 0.1, num2str(gears), 'FontSize', 12); % Gears
    text(0.4, 0.9 - i * 0.1, num2str(rear_power), 'FontSize', 12); % Rear Motor Power
    text(0.55, 0.9 - i * 0.1, num2str(front_power), 'FontSize', 12); % Front Motor Power
    text(0.7, 0.9 - i * 0.1, sprintf('%.1f', phi_value), 'FontSize', 12); % Gear step (phi)
    text(0.85, 0.9 - i * 0.1, motor_type, 'FontSize', 12); % Motor Type
end


% Extract drivetrain details for the "All Combined" configuration
best_combined_idx = best_indices(7);  % Index of the best "All combined" drivetrain

num_gears_all = res_num_gears(best_combined_idx);  % Gears for all combined
motor_power_rear_all = res_mot_pwr_r(best_combined_idx);  % Rear motor power for all combined
motor_power_front_all = res_mot_pwr_f(best_combined_idx);  % Front motor power for all combined
phi_all = res_phi(best_combined_idx);  % Gear step (phi) for all combined
motor_type_all = res_mot_type(best_combined_idx);  % Motor type for all combined


% Add the "All Combined" drivetrain details
text(0.1, 0.2, 'All operations combined', 'FontSize', 12, 'FontWeight', 'bold');
text(0.25, 0.2, num2str(num_gears_all), 'FontSize', 12); % Gears for all combined
text(0.4, 0.2, num2str(motor_power_rear_all), 'FontSize', 12); % Rear motor for all combined
text(0.55, 0.2, num2str(motor_power_front_all), 'FontSize', 12); % Front motor for all combined
text(0.7, 0.2, sprintf('%.1f', phi_all), 'FontSize', 12); % Gear step (phi) for all combined
text(0.85, 0.2, motor_type_all, 'FontSize', 12); % Motor type for all combined


%% Improved Plot for Paper
% Indices for operations excluding "plow" and "cultivator" (plow = 1, cultivator = 2)
included_operations = [3, 4, 5, 6]; 

% Calculate efficiency of the "All combined" best drivetrain for each operation (excluding plow and cultivator)
eff_for_all_operations = zeros(length(included_operations), 1); % Preallocate for the remaining operations
best_combined_idx = best_indices(7); % Index of the best "All combined" drivetrain

for idx = 1:length(included_operations)
    op = included_operations(idx);
    eff_for_all_operations(idx) = all_eff(op, best_combined_idx) * 100; % Efficiency in percentage for each operation
end

% Plot comparison between specific and combined best drivetrains with clear annotations
figure('Color', 'w');
tiledlayout(2, 1); % Create a 2-row layout for the plot and text

% First row: Bar plot for efficiencies
nexttile;
hold on;

% Plot the best drivetrain efficiencies for each specific operation 
bar(1:length(included_operations), best_efficiencies(included_operations), 0.2, 'FaceColor', [0.7, 0.7, 0.7]);

% Plot the efficiency of the "All combined" best drivetrain in each operation (line plot)
plot(1:length(included_operations), eff_for_all_operations, '-r', 'LineWidth', 2); % Red line for "all combined" efficiencies

% Add labels and titles
xticks(1:length(included_operations));
xticklabels(operation_labels(included_operations));
xtickangle(45); % Rotate x-tick labels for better readability
ylim([0 100]); % Scale up to 100%
yticks([0, 25, 50, 75, 80, 85, 90, 100]);

% Customize y-label and title with specified font sizes
ylabel('Average Efficiency (%)', 'FontSize', 11, 'FontWeight', 'bold');
title('Comparison of Best Drivetrains: Operation Specific vs. All Operations Combined', 'FontSize', 11, 'FontWeight', 'bold');

% Add a legend for "All Combined"
legend({'Best Drivetrain (Specific Operation)', 'Best Drivetrain (All Operations Combined)'}, 'Location', 'southeast', 'FontSize', 11);

% Customize grid with dashed lines
grid on;
ax = gca;
ax.GridLineStyle = '--'; % Set grid lines to dashed
ax.GridAlpha = 1;
ax.YGrid = 'on';
ax.GridColor = [0.2, 0.2, 0.2]; % Darker grid lines
ax.LineWidth = 1.5; % Thicker grid lines

hold off;

% Second row: Simulating table with text annotations
nexttile;

% Hide axes for the table part
axis off;

% Define table headers
headers = {'Operation', 'Gears', 'Rear Motor (kW)', 'Front Motor (kW)', 'Gear Step', 'Motor Type'};

% Display the headers in bold
for h = 1:numel(headers)
    text(0.1 + (h-1)*0.15, 0.9, headers{h}, 'FontSize', 11, 'FontWeight', 'bold'); % Changed font size to 11
end

% Fill in the drivetrain details for each operation (excluding plow and cultivator)
for idx = 1:length(included_operations)
    op = included_operations(idx);
    
    % Extract drivetrain details for each operation
    operation_name = operation_labels(op); % Avoid conflict with 'operation' variable
    gears = res_num_gears(best_indices(op));
    rear_power = res_mot_pwr_r(best_indices(op));
    front_power = res_mot_pwr_f(best_indices(op));
    phi_value = res_phi(best_indices(op));
    motor_type = res_mot_type(best_indices(op));
    
    % Display the data in table format
    text(0.1, 0.9 - idx * 0.1, operation_name, 'FontSize', 11); % Operation
    text(0.25, 0.9 - idx * 0.1, num2str(gears), 'FontSize', 11); % Gears
    text(0.4, 0.9 - idx * 0.1, num2str(rear_power), 'FontSize', 11); % Rear Motor Power
    text(0.55, 0.9 - idx * 0.1, num2str(front_power), 'FontSize', 11); % Front Motor Power
    text(0.7, 0.9 - idx * 0.1, sprintf('%.1f', phi_value), 'FontSize', 11); % Gear step (phi)
    text(0.85, 0.9 - idx * 0.1, motor_type, 'FontSize', 11); % Motor Type
end

% Extract drivetrain details for the "All Combined" configuration
best_combined_idx = best_indices(7);  % Index of the best "All combined" drivetrain

num_gears_all = res_num_gears(best_combined_idx);  % Gears for all combined
motor_power_rear_all = res_mot_pwr_r(best_combined_idx);  % Rear motor power for all combined
motor_power_front_all = res_mot_pwr_f(best_combined_idx);  % Front motor power for all combined
phi_all = res_phi(best_combined_idx);  % Gear step (phi) for all combined
motor_type_all = res_mot_type(best_combined_idx);  % Motor type for all combined

% Add the "All Combined" drivetrain details
text(0.1, 0.2, 'All operations combined', 'FontSize', 11, 'FontWeight', 'bold');
text(0.25, 0.2, num2str(num_gears_all), 'FontSize', 11); % Gears for all combined
text(0.4, 0.2, num2str(motor_power_rear_all), 'FontSize', 11); % Rear motor for all combined
text(0.55, 0.2, num2str(motor_power_front_all), 'FontSize', 11); % Front motor for all combined
text(0.7, 0.2, sprintf('%.1f', phi_all), 'FontSize', 11); % Gear step (phi) for all combined
text(0.85, 0.2, motor_type_all, 'FontSize', 11); % Motor type for all combined

%% Further improved plot for paper

% Indices for operations excluding "plow" and "cultivator" (plow = 1, cultivator = 2)
included_operations = [3, 4, 5, 6]; 

% Define categories for the best drivetrains (Mower, Seeder, Harvester, etc.)
best_mower_idx = best_indices(4); % Index of the best drivetrain for Mower
best_seeder_idx = best_indices(6); % Index of the best drivetrain for Seeder
best_powerharrow_idx = best_indices(5); % Index of the best drivetrain for Power Harrow
best_transport_idx = best_indices(3); % Index of the best drivetrain for Transport

% Initialize matrices to store efficiencies for each operation
eff_for_mower = zeros(length(included_operations), 1); 
eff_for_seeder = zeros(length(included_operations), 1); 
eff_for_powerharrow = zeros(length(included_operations), 1); 
eff_for_transport = zeros(length(included_operations), 1); 

% Calculate efficiency for each drivetrain over the included operations
for idx = 1:length(included_operations)
    op = included_operations(idx);
    
    % Efficiency for each operation (in percentages)
    eff_for_mower(idx) = all_eff(op, best_mower_idx) * 100; 
    eff_for_seeder(idx) = all_eff(op, best_seeder_idx) * 100; 
    eff_for_powerharrow(idx) = all_eff(op, best_powerharrow_idx) * 100;
    eff_for_transport(idx) = all_eff(op, best_transport_idx) * 100;
end

% Plot comparison between the different best drivetrains (Mower, Seeder, etc.)
figure('Color', 'w');
tiledlayout(2, 1); % Create a 2-row layout for the plot and text

% First row: Line plot for efficiencies
nexttile;
hold on;

% Define custom colors for the lines
mower_color = [0, 101/255, 189/255];         % Blue
seeder_color = [227/255, 114/255, 34/255];   % Orange
powerharrow_color = [162/255, 173/255, 0];   % Yellow-green
transport_color = [0.5, 0, 0.5];             % Purple

% Plot the efficiency lines for each drivetrain category with the specified colors
plot(1:length(included_operations), eff_for_mower, 'Color', mower_color, 'LineWidth', 2); % Mower
plot(1:length(included_operations), eff_for_seeder, 'Color', seeder_color, 'LineWidth', 2); % Seeder
plot(1:length(included_operations), eff_for_powerharrow, 'Color', powerharrow_color, 'LineWidth', 2); % Power Harrow
plot(1:length(included_operations), eff_for_transport, 'Color', transport_color, 'LineWidth', 2); % Transport

% Add labels and titles
xticks(1:length(included_operations));
xticklabels(operation_labels(included_operations));
xtickangle(45); % Rotate x-tick labels for better readability
ylim([0 100]); % Scale up to 100%
yticks([0, 25, 50, 75, 80, 85, 90, 100]);

% Customize y-label and title with specified font sizes
ylabel('Average Efficiency (%)', 'FontSize', 11, 'FontWeight', 'bold');
title('Comparison of Best Drivetrains: Mower, Seeder, Power Harrow, Transport', 'FontSize', 11, 'FontWeight', 'bold');

% Add a legend for each type of drivetrain
legend({'Best Mower', 'Best Seeder', 'Best Power Harrow', 'Best Transport'}, 'Location', 'southeast', 'FontSize', 11);

% Customize grid with dashed lines
grid on;
ax = gca;
ax.GridLineStyle = '--'; % Set grid lines to dashed
ax.GridAlpha = 1;
ax.YGrid = 'on';
ax.GridColor = [0.2, 0.2, 0.2]; % Darker grid lines
ax.LineWidth = 1.5; % Thicker grid lines

hold off;

% Second row: Simulating table with text annotations (same as before)
nexttile;

% Hide axes for the table part
axis off;

% Define table headers
headers = {'Operation', 'Gears', 'Rear Motor (kW)', 'Front Motor (kW)', 'Gear Step', 'Motor Type'};

% Display the headers in bold
for h = 1:numel(headers)
    text(0.1 + (h-1)*0.15, 0.9, headers{h}, 'FontSize', 11, 'FontWeight', 'bold'); % Changed font size to 11
end

% Fill in the drivetrain details for each operation (excluding plow and cultivator)
for idx = 1:length(included_operations)
    op = included_operations(idx);
    
    % Extract drivetrain details for each operation
    operation_name = operation_labels(op); % Avoid conflict with 'operation' variable
    gears = res_num_gears(best_indices(op));
    rear_power = res_mot_pwr_r(best_indices(op));
    front_power = res_mot_pwr_f(best_indices(op));
    phi_value = res_phi(best_indices(op));
    motor_type = res_mot_type(best_indices(op));
    
    % Display the data in table format
    text(0.1, 0.9 - idx * 0.1, operation_name, 'FontSize', 11); % Operation
    text(0.25, 0.9 - idx * 0.1, num2str(gears), 'FontSize', 11); % Gears
    text(0.4, 0.9 - idx * 0.1, num2str(rear_power), 'FontSize', 11); % Rear Motor Power
    text(0.55, 0.9 - idx * 0.1, num2str(front_power), 'FontSize', 11); % Front Motor Power
    text(0.7, 0.9 - idx * 0.1, sprintf('%.1f', phi_value), 'FontSize', 11); % Gear step (phi)
    text(0.85, 0.9 - idx * 0.1, motor_type, 'FontSize', 11); % Motor Type
end

%% 
% Custom efficiencies of best 1 gear config with 130 kW (all 4 cycles possible)
% and best 2 gear config, for paper plot

% Custom efficiency values for 1-gear and 2-gear configurations
eff_1gear = [80.41, 76.56, 76.13, 83.91];  % Efficiencies for 1-gear configuration
eff_2gear = [82.83, 80.87, 80.47, 84.37];  % Efficiencies for 2-gear configuration

% Operation labels for the included operations (Transport, Mower, Power Harrow, Seeder)
operation_labels = {'Transport', 'Mower', 'Power Harrow', 'Seeder'};

% Plot comparison between 1-gear and 2-gear configurations
figure('Color', 'w');
tiledlayout(1, 1); % Change to a single-tile layout

% Plot efficiencies for each gear configuration with markers only
nexttile;
hold on;

% Define colors for the points
gear1_color = [0, 101/255, 189/255];        % Blue for 1-gear
gear2_color = [227/255, 114/255, 34/255];   % Orange for 2-gear

% Plot the efficiency points for each gear configuration with the specified colors
plot(1:length(eff_1gear), eff_1gear, 'o', 'Color', gear1_color, 'MarkerSize', 8, 'MarkerFaceColor', gear1_color); % 1-Gear configuration
plot(1:length(eff_2gear), eff_2gear, 's', 'Color', gear2_color, 'MarkerSize', 8, 'MarkerFaceColor', gear2_color); % 2-Gear configuration

% Add labels and titles
xticks(1:length(operation_labels));
xticklabels(operation_labels);
xtickangle(45); % Rotate x-tick labels for better readability
ylim([50 100]); % Scale up to 100%
yticks([0, 25, 50, 75, 80, 85, 90, 100]);

% Customize y-label and title with specified font sizes
ylabel('Average Efficiency (%)', 'FontSize', 11, 'FontWeight', 'bold');
title('Comparison of 1-Gear and 2-Gear Configurations Across Operations', 'FontSize', 11, 'FontWeight', 'bold');

% Add a legend for each type of configuration
legend({'1-Gear Configuration', '2-Gear Configuration'}, 'Location', 'southeast', 'FontSize', 11);

% Customize grid with dashed lines
grid on;
ax = gca;
ax.GridLineStyle = '--'; % Set grid lines to dashed
ax.GridAlpha = 1;
ax.YGrid = 'on';
ax.GridColor = [0.2, 0.2, 0.2]; % Darker grid lines
ax.LineWidth = 1.5; % Thicker grid lines

hold off;




%% Comparison of best cultivator drivetrain to other best drivetrains, based on avg. efficiency
% Define possible values for res_mot_type, res_num_gears, and res_phi
mot_types = ["PSM", "IM"];
gears = [1, 2, 3];
phis = [1.3, 1.7, 2.1, 2.5];

% Initialize storage for the results
best_efficiencies = zeros(7, 1);
best_labels = strings(7, 1);
best_indices = zeros(7, 1);  % To store the index of the best drivetrain
operation_labels = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "All combined"];

% Loop through all combinations and find the best drivetrain for each operation
for mot_type = mot_types
    for gear = gears
        for phi = phis
            % Generate logical arrays for the current combination
            mot_type_array = (res_mot_type == mot_type);
            gear_array = (res_num_gears == gear);
            phi_array = (res_phi == phi);
            topo_array = (res_topo == 2); % Filter for res_topo == 2

            % Find indices matching the current combination
            a = find(marker_DT_full & mot_type_array & gear_array & phi_array & topo_array);
            
            if isempty(a)
                continue; % Skip to the next iteration if no indices found
            end
            
            % Compute the maximum efficiency values for this combination
            for op = 1:7
                efficiencies = all_eff(op, a) * 100; % Efficiency in percentage
                [max_efficiency, max_idx] = max(efficiencies);
                
                % Check if we found a new best efficiency for this operation
                if max_efficiency > best_efficiencies(op)
                    best_efficiencies(op) = max_efficiency;
                    best_indices(op) = a(max_idx);  % Store the index of the best drivetrain
                    motor_power = res_mot_pwr(best_indices(op));
                    topology = res_topo(best_indices(op));
                    best_labels(op) = sprintf('%d kW, %d Gears, \\phi=%.1f, %s, Topo: %d', motor_power, gear, phi, char(mot_type), topology);
                end
            end
        end
    end
end

% Now we have the best drivetrain for each operation. 
% Compare the best "Cultivator" drivetrain with others.

% Extract the best drivetrain for "Cultivator" (operation index 2)
best_cultivator_idx = best_indices(2);
best_cultivator_efficiencies = zeros(7, 1); % To store efficiencies when using the Cultivator drivetrain

% Apply the best "Cultivator" drivetrain to all operations
for op = 1:7
    best_cultivator_efficiencies(op) = all_eff(op, best_cultivator_idx) * 100; % Efficiency in percentage
end

% Plot the comparison
figure;
hold on;

% Plot the best efficiency for each operation as points
scatter(1:7, best_efficiencies, 80, 'filled', 'o', 'DisplayName', 'Best Efficiency per Operation');

% Plot the efficiency of the best "Cultivator" drivetrain applied to each operation as points
scatter(1:7, best_cultivator_efficiencies, 80, 'filled', 's', 'DisplayName', 'Cultivator Drivetrain Efficiency');

% Annotate the best efficiency points with the configuration details
for op = 1:7
    text(op + 0.15, best_efficiencies(op) + 0.5, best_labels(op), 'FontSize', 9);
end

% Annotate the best "Cultivator" drivetrain efficiency points with the configuration details
cultivator_label = best_labels(2); % Use the Cultivator's best drivetrain label for all annotations
for op = 1:7
    text(op + 0.15, best_cultivator_efficiencies(op) - 1.5, cultivator_label, 'FontSize', 9, 'Color', 'blue');
end

% Annotate the plot
xlim([0.5 7.5]);
xticks(1:7);
xticklabels(operation_labels);
ylim([min(min(best_efficiencies), min(best_cultivator_efficiencies)) - 5, max(max(best_efficiencies), max(best_cultivator_efficiencies)) + 5]);
yticks(60:5:100);
ylabel('Efficiency (%)');
title('Comparison of Cultivator Drivetrain with Best Drivetrains for Other Operations');
legend('Location', 'SouthWest');
grid on;

% Display best drivetrain details for each operation
for op = 1:7
    fprintf('Operation: %s\n', operation_labels(op));
    fprintf('Best Efficiency: %.2f%%\n', best_efficiencies(op));
    fprintf('Best Drivetrain: %s\n', best_labels(op));
    fprintf('Cultivator Drivetrain Efficiency: %.2f%%\n', best_cultivator_efficiencies(op));
    fprintf('----------------------------\n');
end



%% Best drivetrain for each operation (wheel near), based on minimum energy consumption
% Define possible values for res_mot_type, res_num_gears, and res_phi
mot_types = ["PSM", "IM"];
gears = [1, 2, 3];
phis = [1.3, 1.7, 2.1, 2.5];

% Initialize storage for the results
best_energies = inf(7, 1); % Initialize with infinity for minimization
best_labels = strings(7, 1);
best_indices = zeros(7, 1);  % To store the index of the best drivetrain
operation_labels = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder", "All combined"];

% Loop through all combinations and find the best drivetrain for each operation
for mot_type = mot_types
    for gear = gears
        for phi = phis
            % Generate logical arrays for the current combination
            mot_type_array = (res_mot_type == mot_type);
            gear_array = (res_num_gears == gear);
            phi_array = (res_phi == phi);
            topo_array = (res_topo == 2); % Filter for res_topo == 2

            % Find indices matching the current combination
            a = find(marker_DT_full & mot_type_array & gear_array & phi_array & topo_array);
            
            if isempty(a)
                continue; % Skip to the next iteration if no indices found
            end
            
            % Compute the minimum energy usage values for this combination
            for op = 1:7
                energies = res_E(op, a); % Energy usage
                [min_energy, min_idx] = min(energies);
                
                % Check if we found a new minimum energy usage for this operation
                if min_energy < best_energies(op)
                    best_energies(op) = min_energy;
                    best_indices(op) = a(min_idx);  % Store the index of the best drivetrain
                    motor_power = res_mot_pwr(best_indices(op));
                    topology = res_topo(best_indices(op));
                    best_labels(op) = sprintf('%d kW, %d Gears, \\phi=%.1f, %s, Topo: %d', motor_power, gear, phi, char(mot_type), topology);
                end
            end
        end
    end
end

% Display the best drivetrain indices and details for each operation
for op = 1:7
    fprintf('Operation: %s\n', operation_labels(op));
    fprintf('Min Energy Usage: %.2f\n', best_energies(op));  % Energy usage value
    fprintf('Best Drivetrain Index: %d\n', best_indices(op));
    fprintf('Best Drivetrain: %s\n', best_labels(op));
    fprintf('----------------------------\n');
end

% Plot the best drivetrain for each operation
figure;
scatter(1:7, best_energies, 60, 'filled')
text((1:7) + 0.3, best_energies + 0.02, best_labels)
xlim([0.5 7.5])
xticks(1:7)
ylim([min(best_energies)*0.9 max(best_energies)*1.1]) % Adjust y-axis limits based on the energy values
yticks(linspace(min(best_energies), max(best_energies), 7)) % Adjust y-ticks based on the energy values
yticklabels(compose('%.2f', yticks)) % Format the y-tick labels to 2 decimal places
xticklabels(operation_labels)
grid on
ylabel('Min. Energy Usage within cycle')
title('Best Drivetrain for Each Operation (Wheel-near)')














%% Find out impact of different Factors on mean Efficiency

% Filter drivetrains to include only those where marker_DT_full is true
valid_DT_indices = find(marker_DT_full);
valid_all_eff = all_eff(:, valid_DT_indices);

% Define factors and their corresponding values
factors = {'Motor Power Rear', 'Motor Power Front', 'Gear Step', 'Number of Gears', 'Topology'};
num_factors = length(factors);

% Preallocate arrays for min/max average efficiency values
min_efficiency = zeros(num_factors, 1);
max_efficiency = zeros(num_factors, 1);

% Calculate min/max average efficiency for each factor
for i = 1:num_factors
    switch factors{i}
%         case 'Motor Type'
%             unique_mottypes = unique(mot_type(valid_DT_indices));
%             group_mottypes = arrayfun(@(type) mean(valid_all_eff(7, res_mot_type(valid_DT_indices) == type)), unique_mottypes);
        case 'Motor Power Rear'
            unique_powers = unique(res_mot_pwr_r(valid_DT_indices));
            group_efficiencies = arrayfun(@(pwr) mean(valid_all_eff(7, res_mot_pwr_r(valid_DT_indices) == pwr)), unique_powers);
        case 'Motor Power Front'
            unique_powers = unique(res_mot_pwr_f(valid_DT_indices));
            group_efficiencies = arrayfun(@(pwr) mean(valid_all_eff(7, res_mot_pwr_f(valid_DT_indices) == pwr)), unique_powers);
        case 'Gear Step'
            unique_steps = unique(res_phi(valid_DT_indices));
            group_efficiencies = arrayfun(@(step) mean(valid_all_eff(7, res_phi(valid_DT_indices) == step)), unique_steps);
        case 'Number of Gears'
            unique_gears = unique(res_num_gears(valid_DT_indices));
            group_efficiencies = arrayfun(@(gears) mean(valid_all_eff(7, res_num_gears(valid_DT_indices) == gears)), unique_gears);
        case 'Topology'
            unique_topos = unique(res_topo(valid_DT_indices));
            group_efficiencies = arrayfun(@(topo) mean(valid_all_eff(7, res_topo(valid_DT_indices) == topo)), unique_topos);
%         case 'Shift Algorithm'
%             % Combine shifts for rear and front, ensure they are vectors of the same length
%             valid_shifts_r = res_num_shifts_r(valid_DT_indices);
%             valid_shifts_f = res_num_shifts_f(valid_DT_indices);
%             
%             % Ensure both vectors are column vectors
%             valid_shifts_r = valid_shifts_r(:);
%             valid_shifts_f = valid_shifts_f(:);
%             
%             % Combine rear and front shifts into a matrix for comparison
%             combined_shifts = [valid_shifts_r, valid_shifts_f];
%             
%             % Find unique rows in the combined shift matrix
%             [unique_shifts, ~, ic] = unique(combined_shifts, 'rows');
%             
%             % Calculate group efficiencies for each unique shift combination
%             group_efficiencies = arrayfun(@(i) mean(valid_all_eff(7, ic == i)), 1:size(unique_shifts, 1));
    
        end
    
    % Determine the min and max efficiency for each factor
    min_efficiency(i) = min(group_efficiencies);
    max_efficiency(i) = max(group_efficiencies);
end

% Calculate the range (sensitivity) for each factor
efficiency_range = max_efficiency - min_efficiency;

% Sort the factors by their sensitivity
[sorted_range, sorted_idx] = sort(efficiency_range, 'descend');
sorted_factors = factors(sorted_idx);

% Create the tornado diagram
figure;
barh(sorted_range);
set(gca, 'yticklabel', sorted_factors, 'YDir', 'reverse');
xlabel('Change in Average Efficiency');
title('Impact of Factors Affecting Average Efficiency (Even Split of Operations, Only Valid Drivetrains)');
grid on;



%% Find out at what boundaries 2 gears and 3 gears are needed; for strong motors one gear is sufficient, use of minimum Energy

valid_mot_pwr = res_mot_pwr(marker_DT_full&res_topo==2);
valid_num_gears = res_num_gears(marker_DT_full&res_topo==2);
valid_energy_usage = res_E(7, marker_DT_full&res_topo==2);

% Combine motor power and number of gears into one matrix
combined_data = [valid_mot_pwr(:), valid_num_gears(:)];
            
% Find unique combinations of motor power and number of gears
[unique_combinations, ~, idx] = unique(combined_data, 'rows');

% Use accumarray to find the minimum energy usage for each unique combination
min_energy_usage = accumarray(idx, valid_energy_usage(:), [], @min);

% Display the unique combinations along with the respective minimal energy usage
disp('Motor Power (kW)  Number of Gears  Minimum Energy Usage');
disp([unique_combinations, min_energy_usage]);


% Extracting the motor power and number of gears from the unique combinations
motor_power = unique_combinations(:, 1);
num_gears = unique_combinations(:, 2);

% Create a 2D scatter plot
figure;
hold on; % Allow multiple plots in the same figure

% Define different markers for each number of gears
marker_types = {'o', 's', '^'}; % circle, square, and triangle markers
unique_gears = unique(num_gears); % Get the unique number of gears
colors = lines(length(unique_gears)); % Generate distinct colors for each number of gears

% Plot data for each unique number of gears
for i = 1:length(unique_gears)
    % Filter data for the current gear
    gear_filter = num_gears == unique_gears(i);
    
    % Plot the data for this gear
    scatter(motor_power(gear_filter), min_energy_usage(gear_filter), 75, ...
        'Marker', marker_types{i}, 'MarkerEdgeColor', colors(i,:), ...
        'MarkerFaceColor', colors(i,:), 'DisplayName', ['Gears: ', num2str(unique_gears(i))]);
end

% Add labels and title
xlabel('Motor Power (kW)', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Minimum Energy Usage (kWh)', 'FontSize', 14, 'FontWeight', 'bold');
title('Minimum Energy Usage by Motor Power and Number of Gears (Axle-Near)', 'FontSize', 14, 'FontWeight', 'bold');

% Add grid lines
grid on;

% Add a legend
legend('Location', 'northeastoutside');

% Customize the figure 
set(gca, 'FontSize', 12, 'LineWidth', 1.5); % Adjust the font size and axis line width
hold off;

%% Find out at what boundaries 2 gears and 3 gears are needed; for strong motors one gear is sufficient, use of maximum average Efficiency

% Filter data for valid conditions
valid_mot_pwr = res_mot_pwr(marker_DT_full & res_topo == 2);
valid_num_gears = res_num_gears(marker_DT_full & res_topo == 2);
valid_efficiency = all_eff(7, marker_DT_full & res_topo == 2);  % Energy efficiency values

% Combine motor power and number of gears into one matrix
combined_data = [valid_mot_pwr(:), valid_num_gears(:)];
            
% Find unique combinations of motor power and number of gears
[unique_combinations, ~, idx] = unique(combined_data, 'rows');

% Use accumarray to find the maximum efficiency for each unique combination
max_efficiency = accumarray(idx, valid_efficiency(:), [], @max);

% Display the unique combinations along with the respective maximum efficiency
disp('Motor Power (kW)  Number of Gears  Maximum Energy Efficiency');
disp([unique_combinations, max_efficiency]);

% Extracting the motor power and number of gears from the unique combinations
motor_power = unique_combinations(:, 1);
num_gears = unique_combinations(:, 2);

% Create a 2D scatter plot
figure;
hold on; % Allow multiple plots in the same figure

% Define different markers for each number of gears
marker_types = {'o', 's', '^'}; % circle, square, and triangle markers
unique_gears = unique(num_gears); % Get the unique number of gears
colors = lines(length(unique_gears)); % Generate distinct colors for each number of gears

% Plot data for each unique number of gears
for i = 1:length(unique_gears)
    % Filter data for the current gear
    gear_filter = num_gears == unique_gears(i);
    
    % Plot the data for this gear
    scatter(motor_power(gear_filter), max_efficiency(gear_filter), 75, ...
        'Marker', marker_types{i}, 'MarkerEdgeColor', colors(i,:), ...
        'MarkerFaceColor', colors(i,:), 'DisplayName', ['Gears: ', num2str(unique_gears(i))]);
end

% Add labels and title
xlabel('Sum of Motor Power (kW)', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Maximum Energy Efficiency (%)', 'FontSize', 14, 'FontWeight', 'bold');
title('Maximum Energy Efficiency by Motor Power and Number of Gears (Axle-Near)', 'FontSize', 14, 'FontWeight', 'bold');

% Add grid lines
grid on;

% Add a legend
legend('Location', 'northeastoutside');

% Customize the figure 
set(gca, 'FontSize', 12, 'LineWidth', 1.5); % Adjust the font size and axis line width
hold off;

