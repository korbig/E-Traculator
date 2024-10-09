function [] = vis_motor_load(TM, mot, mot_load, gear, side)
figure
Plot_Label_Vektor_eta = [0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98];
contourf(TM.n, TM.T, mot.eff, Plot_Label_Vektor_eta)
colorbar
hold on
scatter(mot_load.n(gear,:), mot_load.T(gear,:))
hold on
%plot(mot.n, mot.T_max)
xlabel('motor speed in rpm');
ylabel('motor torque in Nm');
title('Motor efficiency & load ' + string(side) + ' at gear ' + string(gear) + ' (' + string(mot.pwr) + ' kW)');
end