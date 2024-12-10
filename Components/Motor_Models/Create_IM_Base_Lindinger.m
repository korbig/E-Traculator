p=3;
load('E:\Uni\Master´s Thesis\Working\MY_MODEL\Motor_Models\IM\p=' + string(p) + '\Config21\efficiencyMap.mat')
load('E:\Uni\Master´s Thesis\Working\MY_MODEL\Motor_Models\IM\p=' + string(p) + '\Config21\motorDesignFinal.mat')
load('E:\Uni\Master´s Thesis\Working\MY_MODEL\Motor_Models\IM\p=' + string(p) + '\Config21\motorOutput.mat')

n = Speed(:,1);
n0 = motorDesign.n_0;
T_max = max(max(Shaft_Torque));
T = linspace(0, T_max, 10);
T_peak = motorDesign.T_peak;
P_peak = n0 * T_peak *2*pi / (60 * 1000);
eff = Efficiency(:,1:10)/100 * 0.965;   %%% Efficiency is scaled lower so it fits to PSM %%%

n_max = 12000;
motor.eff_n_mot = linspace(0, n_max, 100)';
motor.eff_T_mot = linspace(0, T_peak, 60);
motor.eff_mot = interp2(n, T, flip(eff(:,:,end)'), motor.eff_n_mot, motor.eff_T_mot);
for i = 1:60
    for j = 1:100
        if (motor.eff_T_mot(i) * motor.eff_n_mot(j) *2*pi / (60 * 1000)) > 72
            motor.eff_mot(i,j) = NaN;
        end
    end
end
motor.eff_mot(:,1) = 0.01;

const = find(motor.eff_n_mot < n0);
motor.T_max_mot = P_peak * 60 * 1000 ./ (motor.eff_n_mot' * 2*pi);
motor.T_max_mot(const) = T_peak;
motor.T_max_n_mot = motor.eff_n_mot;

motor.settings.type = 'IM';
motor.settings.power = 70;
motor.settings.n_n = 4200;
motor.settings.n_max = 12000;
motor.settings.U_n = 360;
motor.settings.T_max = T_peak;

% In the end, the variable "motor" needs to be saved manually as BASE_IM_070
% _4200_12000_360.mat in the same folder