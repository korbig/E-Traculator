
% This script is used to transform the original data which is in 15x11
% matrices, into the correct dimensions for the code

% Load in the matrices
% Torque_VW (15x11), RPM_VW (15x11), Eff_VW (15x11)
load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Machine_Base_Maps\ID3_Kennfeld_Interpoliert.mat');
% Define original torque and RPM grid 
orig_torque = Torque_VW(1,:); % 1x11 (extract the torque values along one dimension)
orig_rpm = RPM_VW(:,1);       % 15x1 (extract the RPM values along one dimension)

% Define the new desired torque and RPM vectors
new_torque = linspace(min(orig_torque), max(orig_torque), 60); % 1x60
new_rpm = linspace(min(orig_rpm), max(orig_rpm), 100);         % 1x100
new_rpm=new_rpm(:); %100x1
% Perform 2D interpolation to get the new efficiency map
[New_RPM_Grid, New_Torque_Grid] = meshgrid(new_rpm, new_torque); % Create a new meshgrid for interpolation

% Interpolate efficiency data to the new grid
Eff_new = interp2(orig_rpm, orig_torque, Eff_VW', New_RPM_Grid, New_Torque_Grid, 'linear');

% Now Eff_new is the 60x100 matrix corresponding to the new torque and RPM vectors

% Plot the new efficiency map
% contourf(new_rpm, new_torque, Eff_new);
% xlabel('RPM');
% ylabel('Torque');
% title('Efficiency Map');
% colorbar;

% Remove too high Power values
% Calculate the angular velocity (omega) for each RPM value
omega = (new_rpm * 2 * pi) / 60; % Converts RPM to radians per second

% Create a meshgrid of torque and omega to compute power for each point
[Omega_Grid, Torque_Grid] = meshgrid(omega, new_torque);

% Calculate power for each point in the grid
Power_Grid = Torque_Grid .* Omega_Grid; % Power in watts

% Set efficiency to NaN where power exceeds 150000 W
Eff_new(Power_Grid > 150000) = NaN;

% Plot the updated efficiency map
contourf(new_rpm, new_torque, Eff_new);
xlabel('RPM');
ylabel('Torque');
title('Efficiency Map with Power Limit');
colorbar;

T_max_n_mot = new_rpm;

% Define the maximum power limit
P_max = 145000; % 145 kW in watts

% Calculate the angular velocity (omega) for each RPM value
omega = (new_rpm * 2 * pi) / 60; % Converts RPM to radians per second

% Calculate the maximum torque at each RPM
T_max_mot = P_max ./ omega; % Torque in Nm

% Ensure no unrealistic values (e.g., for very low RPMs, torque could be very high)
T_max_mot(isinf(T_max_mot) | T_max_mot > max(new_torque)) = max(new_torque);

% Plot the maximum torque vs RPM curve
figure;
plot(new_rpm, T_max_mot, 'LineWidth', 2);
xlabel('RPM');
ylabel('Max Torque (Nm)');
title('Maximum Torque vs RPM');
grid on;

% Create Motor Variable
motor.eff_mot = Eff_new;
motor.eff_n_mot = new_rpm./10; %somehow, the RPM need to be divided by 10 to match the power scale script
motor.eff_T_mot = new_torque;
motor.T_max_mot = T_max_mot;
motor.T_max_n_mot = T_max_n_mot./10; %somehow, the RPM need to be divided by 10 to match the power scale script
motor.settings.n_max = 14043;
motor.settings.n_n = 4400;
motor.settings.power = 145;
motor.settings.T_max = 309.75;
motor.settings.type = 'PSM';
motor.settings.U_n = 360;
save('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Machine_Base_Maps\BASE_PSM_150_4400_14000_360_VW_ID3.mat', 'motor');