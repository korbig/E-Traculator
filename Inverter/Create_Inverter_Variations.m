% Function for the creation of scaled efficiency maps for inverter from a base
% map. For now, this function is designed for the used base maps with the
% size 60 x 100. The motor efficiency maps already need to exist and it 
% needs to be selected whether the motors is a PSM or IM. Furthermore, the 
% notation of the motor efficiency maps files need to fit to this function.
% The files will be automatically saved with a predefined name. 
% The scaling process itself is based on the Master's Thesis of Krapf with
% the efficiency map from Chang et al.

% Simon Mailhammer
% 25.01.2024


%% Load the inverter base dataset
load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Inverter\Inverter_from_Sim_IGBT.mat');

%% !!!
%% Define the inverter (motor) sizes  
% Define here the range of the motor power in kW including the step size.  
P_requ = 2.5:2.5:250;
%% !!!


for k = 1:length(P_requ)
    %% Load a motor
    
    %% !!!
    % Define here whether the motor is PSM and IM
    mot_type = 'PSM';  % PSM or IM
    %% !!!
    
    [mot] = load_motor(P_requ(k), mot_type);
    
    %% Scale efficiency map of inverter
    [inverter.eff, inverter.n, inverter.T] = scale_inv_map (eff, n, T, 6890, 12000, 275, 158, mot.n_nom, max(mot.n), max(mot.T_max), mot.T_max(end));

    %% Resize the efficiency matrix
    % Scale the inverter efficincy matrix to the same size as the motor
    % efficiency matp (60 x 100)
    [xq, yq] = meshgrid(linspace(0,max(mot.n),100), linspace(0,max(mot.T_max),60));
    inverter.eff = interp2(inverter.n, inverter.T, inverter.eff, xq, yq);
    inverter.n = xq;
    inverter.T = yq;
    
    %% Extrapolate missing values
    % There are some points where the motor efficiency map is defined, but
    % the inveter map is not. These points need to be extrapolated.
    z = (isnan(inverter.eff) & ~isnan(mot.eff)) | inverter.eff < 0;
    [y,x] = find(z);
    for a = 1:length(x)
        i = x(a);
        j = y(a);
        inverter.eff(j,i) = interp2(inverter.n, inverter.T, inverter.eff, inverter.n(i), inverter.T(j), 'spline');
        if inverter.eff(j,i) < 0  % sometimes the method has negative values as results
            inverter.eff(j,i) = 0.04;
        elseif inverter.eff(j,i) > 0.9  % sometimes the method can not interpolate properly
            inverter.eff(j,i) = 0.9955;
        end
    end
    
    
    %% Save efficiency map of inverter
    save(['C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Inverter\Datasets\Inverter_' + string(P_requ(k)) + '_' + string(mot.type) + '.mat'],'inverter'); %
end
