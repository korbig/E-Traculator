% Function for the design of the drivetrain. At first, the gear ratios are
% determined, then the transmission and final drive efficiency maps as well
% as the component masses are calculated and then the efficiency maps are 
% combined to one drivetrain efficiency map. In the end, the drivetrain 
% efficiency map, which is "located" at the transmission input, is 
% transfered to the drivetrain output, thus the wheel hubs. Finally, the 
% costs of the transmission and final drive costs are determined. The mass 
% is already determined when the efficiency is calculated. 

function [FD, TM, shift_map, eff_map] = Drivetrain_Design(mot, inv, n_max, n_i, topo, phi, side, shift_mode)

% Gear ratios
ratio_tot_min = max(mot.n)/n_max;           % Highest gear: Maximum speed

FD.i_diff = 4; % Renius p. 60, 165   [3 - 5]; Roloff Maschinenelemente p. 722: i <= 6
FD.i_WH = 7; % Renius p. 60, 165  [5 - 8]

% Select if central motor, axle drive, or wheel-near drive
if topo == 1  % central motor: differential + WH-planetary gear
    FD.i = FD.i_diff * FD.i_WH;
elseif topo == 2  % axle motor: diff + WH-planetary gear
    FD.i = FD.i_diff * FD.i_WH;
elseif topo == 4 % wheel-near motor: only WH-planetary gear
    FD.i = FD.i_WH;
    FD.i_diff = 1; % no differential, thus ratio = 1
end

ratio_gear(1) = ratio_tot_min/FD.i;  % Calculate gear ratio of highest gear

% Calculate gear ratios of higher gears according to gear step
if n_i > 1
    for i = 2:max(n_i)
        ratio_gear(i) = phi^(i-1) * ratio_gear(1);
    end
end
ratio_gear = fliplr(ratio_gear); % Bring gear ratio vector in right order

% Second stage if gear ratio is too high for one stage
if any(ratio_gear > 6)  % Roloff Maschinenelemente p. 722, NWH p. 261: i <= 6 
    ratio_stage1 = 0.8 * ratio_gear(1)^(2/3);  % according to Nieman, Winter, Höhn (NWH) p.261 (22.1/8)
    ratio_stage2 = ratio_gear(1) / ratio_stage1; 
else
    ratio_stage2 = 1;
end

%% Initialization

eff_n_min = 0.95; % speed-dependent min efficiency
eff_n_max = 1; % speed-dependent max efficiency
eff_T_min = 0; % torque-dependent min efficiency
eff_T_max = 1; % torque-dependent max efficiency
T_border = 0.1; % percent of torque where efficiency reaches its max

%% Maximum gear efficiency
vzks; % Initialize the vzks struct (initial data for Seeger/Krapf Transmission calculation)

% Calculate the efficiency, mass, and dimensions of the transmission
[TM.dim_m, ~, ~, ~, ~, ~, eff_gears, ~, ~, TM.dim_V, TM.dim_d1, TM.dim_d2, TM.dim_L, TM.dim_x] = Transmission_Mass_Inertia_Efficiency ...
    (ratio_gear, length(ratio_gear), max(mot.T_max), mot.n_nom, ... 
    ratio_stage2, FD.i_diff, vzkonst);
% Transmission Volume in l, mass in kg

% Define the grid size
n_grid = 100; 
T_grid = 60; 

% Efficiency depending on speed
eff_n = eff_n_min:(eff_n_max - eff_n_min) / (n_grid - 1):eff_n_max;
eff_n = fliplr(eff_n);

% Efficiency depending on torque
load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Drivetrain\Transmission_Design_Seeger,_Eroglu_&_Krapf\90_Bibliothek_Koch\LIB\Gearbox\Multi_Stage_Multi_Gear_Transmission\DATA\MSMGT_Eff_Load.mat');
eff_T = interp1(1:length(Eff_Load), Eff_Load, 1:length(Eff_Load) / T_grid:length(Eff_Load));

% Overall efficiency
eff = eff_n .* eff_T';

% Reduce efficiency in relation to gear-specific efficiency
for i = 1:length(eff_gears)
    TM.eff(:,:,i) = eff * eff_gears(i);
end

% Define a second "layer" to create a 3D lookup table for Simulink
if length(ratio_gear) == 1
    TM.eff(:,:,2) = TM.eff; 
end
    
n_max_mot = max(mot.n); % Maximum motor speed in rad/s
mot.T_max = max(mot.T_max); % Maximum motor torque in Nm

% Fill the transmission data set
TM.i = ratio_gear;  % Gear ratios of the whole transmission for all gears
TM.i2 = ratio_stage2; % Gear ratio of the second stage of the transmission
TM.n = 0:n_max_mot / (n_grid - 1):n_max_mot;
TM.T = 0:mot.T_max / (T_grid - 1):mot.T_max;

%% Final drive efficiency

eff_planetary = 0.98;  % NWH p. 6
eff_bevel = 0.97;  % NWH p. 6; Roloff Maschinenelemente p. 736
eff_spur = 0.98; % NWH p. 6, 

% Calculate the final drive efficiency 
if topo == 4
    TM.FD_eff = eff_planetary * ones(60, 100);
elseif topo == 2
    eff_diff = eff_bevel * ones(60, 100);
    TM.FD_eff = eff_diff * eff_planetary; 
elseif topo == 1
    eff_diff = eff_bevel * ones(60, 100);
    eff_transfercase = eff_spur - 0.02; %additional losses for clutch
    TM.FD_eff = eff_transfercase * eff_diff * eff_planetary;
end

% Calculate Final Drive specific data
FD.T_input = max(TM.T) * TM.i(1);
FD.n_input = mot.n_nom / TM.i(1);
FD.pwr = mot.pwr * topo / 2;

%% Calculate overall Drivetrain efficiency and transfer to drivetrain output
% (this is the Wheel-hub)
% The special thing is the torque transfer to the drivetrain output,
% because its value is changed throughout the drivetrain by the efficiency 

mot.eff(mot.eff == 0) = 0.01;   % Replace all zeros in motor efficiency map with 0.01
TM.T_matrix_out = zeros(60, 100, n_i);
TM.eff_DT = zeros(60, 100, n_i); 
for k = 1:n_i    % for all gears
    TM.n_WH(:,k) = TM.n / (TM.i(k) * FD.i);  % Transfer speed to wheel hub (TM output) for all speeds
    TM.eff_DT(:,:,k) = inv.eff .* mot.eff .* TM.eff(:,:,k) .* TM.FD_eff;  % Calculate overall drivetrain efficiency at TM input side
    for i = 1:100   % for all speeds
        for j = 1:60   % for all torques
            if topo == 2 || topo == 4
                TM.T_matrix_out(j,i,k) = TM.T(j) * TM.i(k) * TM.eff(j,i,k) * topo / 4 * FD.i_diff * TM.FD_eff(j,i) * FD.i_WH;  % Transfer in transmission to TM output (only happens with TM and Diff efficiency)
            elseif topo == 1
                TM.T_matrix_out(j,i,k) = TM.T(j) * TM.i(k) * TM.eff(j,i,k) * topo / 2 * FD.i_diff * TM.FD_eff(j,i) * FD.i_WH;  % Transfer in transmission to TM output (only happens with TM and Diff efficiency)
            end
        end
    end
    TM.T_WH(:,k) = linspace(0, max(max(TM.T_matrix_out(:,:,k))), 60); % Calculate new y-axis (torque) with maximum value of transmission output
end

%% Create gear shift map and select the type of shift map
% The gear shift map is calculated according to the gear shifting algorithm
% selected in the main Run_simulation.m function
if shift_mode == "Hys-Band"
    [shift_map, eff_map] = Gear_shift_map_hysteresis_band(TM);
elseif shift_mode == "Hys-Area" 
    [shift_map, eff_map] = Gear_shift_map_hysteresis_area(TM);
elseif shift_mode == "Minimum_shift"
    [shift_map, eff_map] = Gear_shift_map_minimum_shifts(TM);
end

%% Transmission Cost in €
is_OD = 0;  % No open differential for now, because differential costs are included in axle costs
[TM.C] = Mass_Cost_Transmission(TM, mot.n_nom, max(mot.T_max), is_OD, FD.i_diff); % 4000 is motor (& transmission) nominal speed
[FD] = Final_Drive(FD, topo, side); % Calculate final drive costs 

end

% %% BACKUP, without central Motor
% % Function for the design of the drivetrain. At first, the gear ratios are
% % determined, then the transmission and final drive efficiency maps as well
% % as the component masses are calculated and then the efficiency maps are 
% % combined to one drivetrain efficiency map. In the end, the drivetrain 
% % efficiency map, which is "located" at the transmission input, is 
% % transfered to the drivetrain output, thus the wheel hubs. Finally, the 
% % costs of the transmission and final drive costs are determined. The mass 
% % is already determined when the efficiency is calculated. 
% 
% 
% function [FD, TM, shift_map, eff_map] = Drivetrain_Design(mot, inv, n_max, n_i, topo, phi, side, shift_mode)
% 
% % Gear ratios
% ratio_tot_min = max(mot.n)/n_max;           %Highest gear: Maximum speed
% 
% FD.i_diff = 4; %Renius p. 60, 165   [3 - 5]; Roloff Maschinenelemente p. 722: i <= 6
% FD.i_WH = 7; %Renius p. 60, 165  [5 - 8]
% 
% %Select if axle drive or wheel-near drive
% if topo == 2  % axle motor: diff + WH-planetary gear
%     FD.i = FD.i_diff * FD.i_WH;
% elseif topo == 4 % wheel-near motor: only WH-planetary gear
%     FD.i = FD.i_WH;
%     FD.i_diff = 1; % no differential, thus ratio = 1
% end
% 
% ratio_gear(1) = ratio_tot_min/FD.i;  % Calculate gear ratio of highest gear
% 
% %Calculate gear ratios of higher gears according to gear step
% if n_i > 1
%     for i = 2:max(n_i)
%         ratio_gear(i) = phi^(i-1) * ratio_gear(1);
%     end
% end
% ratio_gear = fliplr(ratio_gear); % Bring gear ratio vector in right order
% 
% % Second stage if gear ratio is too high for one stage
% if any(ratio_gear > 6)  % Roloff Maschinenelemente p. 722, NWH p. 261: i <= 6 
%     ratio_stage1 = 0.8*ratio_gear(1)^(2/3);  % according to Nieman, Winter, Höhn (NWH) p.261 (22.1/8)
%     ratio_stage2 = ratio_gear(1)/ratio_stage1; 
% else
%     ratio_stage2 = 1;
% end
% 
% %% Initialization
% 
% eff_n_min = 0.95; %speed dependend min efficiency
% eff_n_max = 1; %speed dependend max efficiency
% eff_T_min = 0; %torque dependend min efficiency
% eff_T_max = 1; %torque dependend max efficiency
% T_border = 0.1; %percent of torque where efficiency reaches its max
% 
% %% Maximum gear efficiency
% vzks; %Initialize the vzks struct (initial data for Seeger/Krapf Transmission calculation)
% 
% % Calculate the efficiency, mass and dimensions of the transmission of the 
% [TM.dim_m, ~, ~ ,~, ~, ~, eff_gears, ~, ~, TM.dim_V, TM.dim_d1, TM.dim_d2, TM.dim_L, TM.dim_x] = Transmission_Mass_Inertia_Efficiency ...
%     (ratio_gear, length(ratio_gear), max(mot.T_max), mot.n_nom, ... 
%     ratio_stage2, FD.i_diff, vzkonst);
% % Transmission Volume in l, mass in kg
% 
% % Define the grid size
% n_grid = 100; 
% T_grid = 60; 
% 
% %efficiency depending on speed
% eff_n = eff_n_min:(eff_n_max-eff_n_min)/(n_grid-1):eff_n_max;
% eff_n = fliplr(eff_n);
% 
% %efficiency depending on torque
% load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Drivetrain\Transmission_Design_Seeger,_Eroglu_&_Krapf\90_Bibliothek_Koch\LIB\Gearbox\Multi_Stage_Multi_Gear_Transmission\DATA\MSMGT_Eff_Load.mat');
% eff_T = interp1(1:length(Eff_Load),Eff_Load,1:length(Eff_Load)/T_grid:length(Eff_Load));
% 
% %overall efficiency
% eff = eff_n.*eff_T';
% 
% %reduce efficiency in relation to gear specific efficiency
% for i = 1:length(eff_gears)
%     TM.eff(:,:,i) = eff*eff_gears(i);
% end
% 
% %define a second "layer" to create a 3D lookup table, which is need for Simulink
% if length(ratio_gear) == 1
%     TM.eff(:,:,2) = TM.eff; 
% end
%     
% n_max_mot = max(mot.n); %maximum motor speed in rad/s
% mot.T_max = max(mot.T_max); %maximum motor torque in Nm
% 
% % Fill the transmission data set
% TM.i = ratio_gear;  % gear ratios of the whole transmission for all gears
% TM.i2 = ratio_stage2; % gear ratio of the second stage of the transmission
% TM.n = 0:n_max_mot/(n_grid-1):n_max_mot;
% TM.T = 0:mot.T_max/(T_grid-1):mot.T_max;
% 
% %% Final drive efficiency
% 
% eff_planetary = 0.98;  % NWH p. 6
% eff_bevel = 0.97;  % NWH p. 6; Roloff Maschinenelemente p. 736
% 
% % Calculate the final drive efficiency 
% if topo == 4
%     TM.FD_eff = eff_planetary * ones(60,100);
% else
%     eff_diff = eff_bevel * ones(60,100);
%     TM.FD_eff = eff_diff * eff_planetary; 
% end
% 
% % Calculate Final Drive specific data
% FD.T_input = max(TM.T) * TM.i(1);
% FD.n_input = mot.n_nom / TM.i(1);
% FD.pwr = mot.pwr * topo/2;
% 
% %%  Calculate overall Drivetrain efficiency and transfer to drivetrain output
% % (this is the Wheel-hub)
% % The special thing is the torque transfer to the drivetrain output,
% % because its value is changed throughout the drivetrain by the efficiency 
% 
% mot.eff(mot.eff == 0) = 0.01;   %Exchange all zeros in motor efficiency map by 0.01
% TM.T_matrix_out = zeros(60,100,n_i);
% TM.eff_DT = zeros(60,100,n_i); 
% for k = 1:n_i    % for all gears
%     TM.n_WH(:,k) = TM.n / (TM.i(k) * FD.i);  % Transfer speed to wheel hub (TM output) for all speeds
%     TM.eff_DT(:,:,k) = inv.eff .* mot.eff .* TM.eff(:,:,k) .* TM.FD_eff;  % Calculate overall drivetrain efficiency at TM input side
%     for i = 1:100   % for all speeds
%         for j = 1:60   % for all torques
%             TM.T_matrix_out(j,i,k) = TM.T(j) * TM.i(k) * TM.eff(j,i,k) * topo/4 * FD.i_diff * TM.FD_eff(j,i) * FD.i_WH;  %Tranfer in transmission to TM output (only happens with TM and Diff efficiency)
%         end
%     end
%     TM.T_WH(:,k) = linspace(0, max(max(TM.T_matrix_out(:,:,k))), 60); % Calculate new y-axis (torque) with maximum value of transmission output
% end
% 
% %% Create gear shift map and select the type of shift map
% % The gear shift map is calculated according to the gear shifting algorithm
% % selected in the main Run_simulation.m function
% if shift_mode == "Hys-Band"
%     [shift_map, eff_map] = Gear_shift_map_hysteresis_band(TM);
% elseif shift_mode == "Hys-Area" 
%     [shift_map, eff_map] = Gear_shift_map_hysteresis_area(TM);
% elseif shift_mode == "Minimum_shift"
%     [shift_map, eff_map] = Gear_shift_map_minimum_shifts(TM);
% end
% 
% %%  Transmission Cost in €
% is_OD = 0;  % No open differential for now, because differential costs will be included in axle costs
% [TM.C] = Mass_Cost_Transmission(TM, mot.n_nom, max(mot.T_max), is_OD, FD.i_diff);% 4000 is motor (& transmission) nominal speed
% [FD] = Final_Drive(FD, topo, side); % The final drive costs are calculated. 
% 
% 
% end