Plot_Label_Vektor_eta = [0.3,0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98,0.99,0.995];
n=motor.eff_n_mot;
M=motor.eff_T_mot;
eta=motor.eff_mot;
n_max=motor.T_max_n_mot;
M_max=motor.T_max_mot;
% while M_max(32) < max(M_max)
%     x = [max(M_max); M_max];
%     M_max = x;
% end
M_max = M_max(1:100);
P = n.*M_max;
max(P);
max(M_max);
figure
contourf(n*60/(2*pi), M, eta, Plot_Label_Vektor_eta)
colorbar
title('Efficiency map of motor (35 kW)')
xlabel('Speed [rpm]')
ylabel('Torque [Nm]')
hold on
%plot(n*60/(2*pi),M_max)
%xlim([0 12000])
grid on
figure
plot(n*60/(2*pi),P)
grid on