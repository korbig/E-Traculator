% Function for the creation of scaled efficiency maps for motors from a base
% map. For now, this function is designed for the used base maps with the
% size 60 x 100. The files will be automatically saved with a predefined
% name and in folders for PSM and IM. The scaling process itself is based
% on the Master's Thesis of Krapf.

% Simon Mailhammer
% 25.01.2024


%% Select which base machine should be scaled 
% Only one of the following lines can  be active

%load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Machine_Base_Maps\BASE_PSM_075_4800_12000_360_BMW_i3.mat');
%load('E:\Uni\Master´s Thesis\Working\MY_MODEL\Motor_Models\Machine_Base_Maps\BASE_IM_070_4200_12000_360_Lindinger.mat');
%load('E:\Uni\Master´s Thesis\Working\MY_MODEL\Motor_Models\Machine_Base_Maps\BASE_IM_160_4550_12000_400_MDL.mat');
load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Machine_Base_Maps\BASE_PSM_150_4400_14000_360_VW_ID3.mat');

BASE_MOT = motor;

%% !!!
%% Define the motor sizes  
% Define here the range of the motor power in kW including the step size. 
P_requ = 2.5:2.5:270;
%% !!!


for i = 1:length(P_requ)
    %% Scale motor 
    [motor] = Power_Scale_Motor(P_requ(i), BASE_MOT);
    motor.settings.T_max = max(motor.T_max_mot);
    
    %% Write motor file in right format
    mot.type = motor.settings.type;
    mot.T = motor.eff_T_mot;
    mot.eff = motor.eff_mot;
    mot.pwr = P_requ(i);
    
    % For PSM here
    if mot.type == "PSM"
        mot.n_nom = 14000;  % Change values if different motor is used
        mot.n = motor.eff_n_mot*60/(2*pi);
        mot.T_max = motor.T_max_mot;
        
%         % Adjust motor power curve, needed for BMW i3, not needed for VW
%         ID.3
%         mot.T_max(35:106) = mot.T_max(29:100);
%         mot.T_max(29:34) = mot.T_max(28);
%         mot.T_max = mot.T_max(1:100);
%         for k = 1:60
%             for j = 34:100
%                 if (mot.T(k) * mot.n(j) *2*pi / (60 * 1000)) > mot.n(j) * mot.T_max(j) *(2*pi)/(60*1000)
%                     mot.eff(k,j) = NaN;
%                 end
%             end
%         end
%         mot.eff(:,1) = 0.01;
    
    % For IM here
    else   % mot.type == "IM"
        mot.n_nom = 4200;  %Change value if different motor is used
        mot.n = motor.eff_n_mot;
        mot.T_max = motor.T_max_mot;
    end
    
    %% Add dimension and cost
%    Values for mass, cost and dimensions of the electric machine
    if mot.type == "PSM"
        mot.dim_m = ((13.847*log(mot.pwr)-13.003)+(10.979*log(max(mot.T_max))-17.908))/2; % Pesce p. 48 (2014)
        mot.dim_V = 5.70 + 0.05 * max(mot.T_max); % [l] from Disseratation Felgenhauer, Appendix B, Figure B4
        mot.dim_L = 3.1049 *10^(-6) * max(mot.T_max)^(1/2) * 4000^(11/6) + 86.1395;  % Seeger p. 51
        mot.C = 1.18*(9.2 * mot.pwr + 250);   % Ergolu (2017)
    else  % mot.type == "IM"
        mot.dim_m = ((16.152*log(mot.pwr)-3.4576)+(24.184*log(max(mot.T_max))-49.245))/2; % Pesce p. 48 (2014)
        mot.dim_V = 5.70 + 0.1 * max(mot.T_max); % [l]  from Disseratation Felgenhauer, Appendix B, Figure B4
        mot.C = 1.18*(8.5 * mot.pwr + 220);     % Ergolu (2017)
    end
    
%    Dimensions are calculated with the same formula for PSM & IM
    x = (0.26 + 7.02 *10^(-5) * max(mot.n));  % ratio L/d from Disseratation Felgenhauer, Appendix B, Figure B4
    mot.dim_d = (4 * mot.dim_V *10^6 / (pi * x))^(1/3); % [mm]
    mot.dim_L = x * mot.dim_d; % [mm]
    
    %% Add a 0 to filename, if power < 100, so the motors are sorted by size
    if P_requ(i) < 100
        PwrStr = ['0' num2str(P_requ(i))];
    elseif P_requ(i) < 10
        PwrStr = ['00' num2str(P_requ(i))];
        else
        PwrStr = num2str(P_requ(i));
    end
    
    %% Save motor data  
    % One of the two lines have to be uncommented. The first line save the
    % PSM data and the second line save the IM data. 
    
    save(['C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Scaled_Eff_Maps\PSM\PSM_' PwrStr '_3000_12000_320.mat'],'mot'); %save
    %save(['E:\Uni\Master´s Thesis\Working\MY_MODEL\Motor_Models\Scaled_Eff_Maps\IM\IM_' PwrStr '_3000_12000_320.mat'],'mot'); %save
end
