function [] = vis_inv_eff(mot, inv, side)   
% Visualizes the inverter efficiency map
    Plot_Label_Vektor_eta = [0.9, 0.92, 0.94, 0.96, 0.98, 0.99, 0.995, 0.996];
    figure;
    contourf(inv.n, inv.T, inv.eff, Plot_Label_Vektor_eta)
    xlabel('Motor speed in rpm');
    ylabel('Motor torque in Nm');
    %title('Inverter efficiency ' + string(side) + ' (' + string(mot.pwr) + ' kW)');
    colorbar;
    hold on
    plot(mot.n, mot.T_max)
end