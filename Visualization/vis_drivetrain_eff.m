function [] = vis_drivetrain_eff(mot, TM, side)   
% Visualizes the drivetrain efficiency map
    Plot_Label_Vektor_eta = [0.4,0.5,0.6,0.7,0.75,0.775,0.8,0.82,0.83,0.84,0.85,0.86,0.87,0.88,0.89,0.9];
    figure;
    contourf(mot.n, mot.T, TM.eff_DT(:,:,1), Plot_Label_Vektor_eta)
    xlabel('Motor speed in rpm');
    ylabel('Motor torque in Nm');
    %title('Drivetrain efficiency ' + string(side) + ' (' + string(mot.pwr) + ' kW)');
    colormap(jet)
    colorbar;
    hold on
    plot(mot.n, mot.T_max)
end