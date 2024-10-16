function [mot] = load_motor(mot_pwr, mot_type)
% Script for loading of a motor data set including efficiency map for the
% drivetrain simulation.

% written by Simon Mailhammer, 28.11.2023


%% Load motor file 
if mot_pwr < 100
    power = '0' + string(mot_pwr);
else
    power = mot_pwr;
end

if mot_type == "PSM"
    load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Scaled_Eff_Maps\PSM\PSM_' + string(power) + '_3000_12000_320.mat')
else if mot_type == "IM"
    load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Scaled_Eff_Maps\IM\IM_' + string(power) + '_3000_12000_320.mat')
    end
end     

end
