function [] = vis_mot_eff(mot, side) 
% Visualizes the motor efficiency map
    Plot_Label_Vektor_eta = [0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98];
    figure;
    contourf(mot.n, mot.T, mot.eff, Plot_Label_Vektor_eta)
    xlabel('Motor speed in rpm');
    ylabel('Motor torque in Nm');
    %title('Motor efficiency ' + string(side) + ' (' + string(mot.pwr) + ' kW)');
    colorbar;
    hold on
    plot(mot.n, mot.T_max)
end