function [] = vis_PTO_load_at_shaft(mot, TM, n_load, T_load)
Plot_Label_Vektor_eta = [0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98];
figure
contourf(TM.n_shaft, TM.T_shaft, TM.eff_DT, Plot_Label_Vektor_eta)
hold on
scatter(n_load, T_load);
xlabel('PTO speed in rpm');
ylabel('PTO torque in Nm');
title('PTO drivetrain efficiency at PTO shaft (' + string(mot.pwr) + ' kW, i=' + string(TM.i) +')')
colorbar
end