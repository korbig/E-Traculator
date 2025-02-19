function [] = vis_inv_eff(mot, inv, side)   
% Visualizes the inverter efficiency map
    Plot_Label_Vektor_eta = [0.9, 0.92, 0.94, 0.96, 0.98, 0.99, 0.995, 0.996];
    figure;
    inv.eff(isnan(mot.eff))=nan;
    % Set figure size to 15 cm (width) x 10 cm (height)
    set(gcf, 'Units', 'centimeters', 'Position', [0, 0, 15, 10]);
    contourf(inv.n, inv.T, inv.eff, Plot_Label_Vektor_eta)
    colormap(jet);
    xlabel('Motor speed (rpm)');
    ylabel('Motor torque (Nm)');
    %title('Inverter efficiency ' + string(side) + ' (' + string(mot.pwr) + ' kW)');
    colorbar;
    hold on
    %plot(mot.n, mot.T_max)
    set(gca, 'FontSize', 11); % Set axes font size to 11 pt
    set(findall(gcf, 'Type', 'Text'), 'FontSize', 11); % Set all text objects to 11 pt
    set(findall(gcf, 'Type', 'axes'), 'FontSize', 11); % Set axes labels to 11 pt
    set(findall(gcf, 'Type', 'colorbar'), 'FontSize', 11); % Set colorbar font size to 11 pt
end