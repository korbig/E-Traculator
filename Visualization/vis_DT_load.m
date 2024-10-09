function [] = vis_DT_load(TM, mot, n_load, T_load, eff_map, side, operation)
figure
Plot_Label_Vektor_eta = [0.3,0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.85,0.86,0.87,0.88,0.89,0.9,0.91,0.92,0.93,0.94,0.95];
contourf(TM.n_WH(:,end), TM.T_WH(:,1), eff_map, Plot_Label_Vektor_eta)
colorbar
hold on
scatter(n_load, T_load)
xlabel('motor speed in rpm');
ylabel('motor torque in Nm');
title('Drivetrain efficiency & load at ' + string(side) + ' wheel-hub (' + string(mot.pwr) + ' kW, ' + string(length(TM.i)) + ' gears): ' + string(operation));
%title('Drivetrain efficiency at ' + string(side) + ' wheel-hub (' + string(mot.pwr) + ' kW, ' + string(length(TM.i)) + ' gears)')

end