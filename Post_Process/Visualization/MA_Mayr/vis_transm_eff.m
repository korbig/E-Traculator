function [] = vis_transm_eff(TM, mot, gear)    
    figure;
    Plot_Label_Vektor_eta = [0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97];
        % Set figure size to 15 cm (width) x 10 cm (height)
    set(gcf, 'Units', 'centimeters', 'Position', [0, 0, 15, 10]);
    for k = 1:60
        for j = 1:100
            if TM.n(j) * TM.T(k) * (2.*pi./(60*1000)) > mot.n(j) * mot.T_max(j) *(2*pi)/(60*1000)
                TM.eff(k,j,1) = NaN;
            end
        end
    end
    contourf(TM.n, TM.T, TM.eff(:,:,1), Plot_Label_Vektor_eta);
    colormap(jet)
    xlabel('Motor speed (rpm)');
    ylabel('Motor torque (Nm)');
    %zlabel('efficiency in %');
    %title('Transmission efficiency Gear ' + string(gear));
    colorbar;
    hold on
    plot(mot.n, mot.T_max)
    set(gca, 'FontSize', 11); % Set axes font size to 11 pt
    set(findall(gcf, 'Type', 'Text'), 'FontSize', 11); % Set all text objects to 11 pt
    set(findall(gcf, 'Type', 'axes'), 'FontSize', 11); % Set axes labels to 11 pt
    set(findall(gcf, 'Type', 'colorbar'), 'FontSize', 11); % Set colorbar font size to 11 pt
end