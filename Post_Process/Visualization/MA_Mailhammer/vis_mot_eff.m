function [] = vis_mot_eff(mot, side) 
% Visualizes the motor efficiency map
    Plot_Label_Vektor_eta = [0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98];
    figure;
    % Set figure size to 15 cm (width) x 10 cm (height)
    set(gcf, 'Units', 'centimeters', 'Position', [0, 0, 15, 10]);
    contourf(mot.n, mot.T, mot.eff, Plot_Label_Vektor_eta, 'DisplayName', 'Efficiency Contours')
    colormap(jet);
    xlabel('Motor speed (rpm)');
    ylabel('Motor torque (Nm)');
    %title('Motor efficiency ' + string(side) + ' (' + string(mot.pwr) + ' kW)');
    colorbar;
    hold on
    plot(mot.n, mot.T_max, "LineWidth", 2, "Color", 'K', 'DisplayName', 'Maximum Torque')
    legend('Location', 'best');
     % Set font size for all text (labels, legend, colorbar, etc.)
    set(gca, 'FontSize', 11); % Set axes font size to 11 pt
    set(findall(gcf, 'Type', 'Text'), 'FontSize', 11); % Set all text objects to 11 pt
    set(findall(gcf, 'Type', 'axes'), 'FontSize', 11); % Set axes labels to 11 pt
    set(findall(gcf, 'Type', 'colorbar'), 'FontSize', 11); % Set colorbar font size to 11 pt
end