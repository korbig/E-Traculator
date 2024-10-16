
load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Machine_Base_Maps\ASM_MDL.mat')

n = LDS_Lorenzo.n(1,:);
n0 = 4550;
%T_max = max(max(Shaft_Torque));
T = linspace(0,LDS_Lorenzo.M(1,1),241);
T_peak = max(T);
%P_peak = n0 * T_peak *2*pi / (60 * 1000);
eff = LDS_Lorenzo.eta;

n_max = 12000;
motor.eff_n_mot = linspace(0, n_max, 100)';
motor.eff_T_mot = linspace(0, T_peak, 60);
motor.eff_mot = interp2(n, T, eff, motor.eff_n_mot, motor.eff_T_mot);
% for i = 1:60
%     for j = 1:100
%         if (motor.eff_T_mot(i) * motor.eff_n_mot(j) *2*pi / (60 * 1000)) > 72
%             motor.eff_mot(i,j) = NaN;
%         end
%     end
% end
motor.eff_mot(motor.eff_mot == 0) = 0.01;

const = find(motor.eff_n_mot < n0);
motor.T_max_mot = interp1(LDS_Lorenzo.Mot.Kennlinie.rpm, LDS_Lorenzo.Mot.Kennlinie.trq, motor.eff_n_mot);
motor.T_max_mot(const) = T_peak;
motor.T_max_n_mot = motor.eff_n_mot;

motor.settings.type = 'IM';
motor.settings.power = 160;
motor.settings.n_n = n0;
motor.settings.n_max = 12000;
motor.settings.U_n = 400;
motor.settings.T_max = T_peak;

% In the end, the variable "motor" needs to be saved manually as
% BASE_IM_160_4550_12000_400_MDL.mat in the same folder