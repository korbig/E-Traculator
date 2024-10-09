%% 0. Weight cycles
% ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
weight = [0.2, 0.2, 0.2, 0.2, 0.2, 0.2];  % even split of operations
% weight = [0.3, 0.3, 0.05, 0.1, 0.15, 0.1];  % heavy field work
% weight = [0.08, 0.08, 0.6, 0.08, 0.08, 0.08];  % high transport
% weight = [0.05, 0.05, 0.1, 0.275, 0.275, 0.25]; % high PTO
weight = weight * 5;

%% 1. Load cycles
all_cycles.speed = [];
all_cycles.force = [];
all_cycles.weight = [];
    
% Put speeds and forces of all cycles into one continuous array
operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
for cyc = 1:length(operation)  
    [cycle] = load_cycle(operation(cyc));
    all_cycles.speed = [all_cycles.speed, cycle.speed'];
    all_cycles.force = [all_cycles.force, cycle.force'];
    all_cycles.weight = [all_cycles.weight, ones(1, length(cycle.speed)) * weight(cyc)];
end

%% 2. Determine load point map
% Define grid for load points in speed-force-plane
x_length = 30;
y_length = 30;
%v = linspace(0,37.5, x_length);
v = linspace(0,30, x_length);
F = linspace(0, 35000, y_length);
frq = zeros(y_length,x_length);
% Determine frequency of each load points in map for all cycles
for i = 1:length(all_cycles.speed)
    [~, i_v] = min(abs(v - all_cycles.speed(i)));
    [~, i_F] = min(abs(F - all_cycles.force(i)));
    frq(i_F, i_v) = frq(i_F, i_v) + 1 * all_cycles.weight(i); 
end

%% 3. Clean map
% Load point v = 0 km/h and F = 0 N has an extremly high frequency (but the 
% technical relevance of this load point is low). This frequency is set to
% the same value as the load-point with the highest frequency. 
frq(1,1) = 0;
frq_max = max(max(frq));
frq(1,1) = frq_max;
X=frq;

%% Prepare map for heatmap plot

%%% Automatic Classification with Logarithm
frq_new = log(frq);
frq_new(frq_new == -Inf) = 0;
frq_max = max(max(frq_new));

%%% Manual Classification 
% for i = 1:y_length
%    for j = 1:x_length
% %     [~,k] = min(abs(bins - frq(i,j)));
% %     frq(i,j) = k-1;
%         if frq(i,j) < 1         % 0
%             frq(i,j) = 0; 
%         else if frq(i,j) < 5   % 1 - 4 (4)
%             frq(i,j) = 1;
%         else if frq(i,j) < 16   % 5 - 15 (11)
%             frq(i,j) = 2;
%         else if frq(i,j) < 31   % 16 - 30 (15)
%             frq(i,j) = 3;
%         else if frq(i,j) < 63   % 31 - 62 (32)
%             frq(i,j) = 4;
%         else if frq(i,j) < 105   % 63 - 104 (42)
%             frq(i,j) = 5;
%         else if frq(i,j) > 104  % 105 - end  
%             frq(i,j) = 6;
%             end
%             end
%             end
%             end
%             end
%             end
%         end
%    end
% end

tau = 1.41/1.81;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
tire_diam_r = 1.5;  % in m.   
tire_diam_f = tau * tire_diam_r; % in m. 
split_r_f = 0.6582;
T_r = split_r_f * F/2 * tire_diam_r/2;
T_f = (1-split_r_f) * F/2 * tire_diam_f/2;

figure
contourf(v, F/1000, frq_new)
%contourf(v, T_r, frq_new)
%colorbar('Ticks',[0,1,2,3,4,5,6], 'TickLabels',{'Not required','low','medium low','medium','medium high','high', 'full'})
%colorbar('Ticks',[0,1,2,3,4,5,6], 'TickLabels',{'0 %','< 1 %','1 - 3 %','3 - 5 %','5 - 12 %','12 - 20 %', '> 20 %'})
colorbar('Ticks',[0,frq_max/2,frq_max-0.13], 'TickLabels',{'low','medium','high'},'Location','southoutside')
colormap(jet)
xlabel('Tractor speed in km/h')
ylabel('Force in kN')
%ylabel('Tire torque in Nm')
%xlim([0 37.5])
%xticks([0 12.5 25 37.5 50]);
%ylim([0 9000])
%title('Requirement of load points at wheel-hub for high PTO share')


% figure
% contourf(v, F/1000, frq)
% colorbar('Ticks',[0,1,2,3,4,5,6], 'TickLabels',{'Not required','low','medium low','medium','medium high','high', 'full'})
% hold on
% scatter(all_cycles.speed, all_cycles.force/1000, 'k')
% xlabel('Speed [km/h]')
% ylabel('Pull force [kN]')
% title('Requirement of load points at wheel-hub with implement load points')
