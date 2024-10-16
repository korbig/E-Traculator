function [inverter] = load_inverter(mot_pwr, mot_type)
% Loads an inverter efficiency which was scaled for each motor and assigns
% the inverter a cost and mass value. 

load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Inverter\Datasets\Inverter_' + string(mot_pwr) + '_' + string(mot_type) + '.mat')
inverter.m = 0.0886 * mot_pwr + 3.357;  % [kg] Pesce p. 53
inverter.C = 1.32*(7.5 * mot_pwr + 145); % [€]  Eroglu p. 82
end