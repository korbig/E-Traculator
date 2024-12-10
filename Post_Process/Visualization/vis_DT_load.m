% function [] = vis_DT_load(TM, mot, n_load, T_load, eff_map, side, operation)
% figure
% Plot_Label_Vektor_eta = [0.3,0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.85,0.86,0.87,0.88,0.89,0.9,0.91,0.92,0.93,0.94,0.95];
% contourf(TM.n_WH(:,end), TM.T_WH(:,1)*2, eff_map, Plot_Label_Vektor_eta)
% colorbar
% hold on
% scatter(n_load, T_load*2)
% xlabel('Axle Speed (RPM)');
% ylabel('Axle Torque (Nm)');
% title('Drivetrain efficiency & load at ' + string(side) + ' axle (' + string(mot.pwr) + ' kW, ' + string(length(TM.i)) + ' gears): ' + string(operation));
% %title('Drivetrain efficiency at ' + string(side) + ' wheel-hub (' + string(mot.pwr) + ' kW, ' + string(length(TM.i)) + ' gears)')
% 
% end


function [] = vis_DT_load(TM, mot, n_load, T_load, eff_map, side, operation)
    figure;
    
    % Define efficiency contour plot
    Plot_Label_Vektor_eta = [0.3,0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.85,0.86,0.87,0.88,0.89,0.9,0.91,0.92,0.93,0.94,0.95];
    contourf(TM.n_WH(:,end), TM.T_WH(:,1)*2, eff_map, Plot_Label_Vektor_eta);
    colorbar;
    hold on;
    
    % Plot the load point
    scatter(n_load, T_load*2, 'k');
    
    % Label the axes
    xlabel('Axle Speed (RPM)');
    ylabel('Axle Torque (Nm)');
    
    % Get the correct maximum speed and torque values for each gear
    max_speed_1st = max(TM.n_WH(:, 1)); % Max speed in 1st gear
    max_torque_1st = max(TM.T_WH(:, 1)) * 2; % Max torque in 1st gear
    
    max_speed_2nd = max(TM.n_WH(:, end)); % Max speed in 2nd gear
    max_torque_2nd = max(TM.T_WH(:, 2)) * 2; % Max torque in 2nd gear
    
    % Calculate the gear step (ratio between the speeds of 2nd and 1st gears)
    gear_step = max_speed_2nd / max_speed_1st;

    % Plot outlines for 1st gear region
    plot([0, max_speed_1st, max_speed_1st, 0, 0], [0, 0, max_torque_1st, max_torque_1st, 0], 'b-', 'LineWidth', 2, 'DisplayName', '1st Gear');
    
    % Plot outlines for 2nd gear region
    plot([0, max_speed_2nd, max_speed_2nd, 0, 0], [0, 0, max_torque_2nd, max_torque_2nd, 0], 'r-', 'LineWidth', 2, 'DisplayName', '2nd Gear');
    
    % Add a legend to differentiate between gear ranges and the load point
    legend('Efficiency Contours', 'Load Point', '1st Gear', '2nd Gear');
    
    % Add gear step and motor type to the title
    title(sprintf('Efficiency & load at %s axle (%.1f kW, %d gears, \\phi = %.2f, Motor Type: %s), %s cycle', ...
        string(side), mot.pwr, length(TM.i), gear_step, mot.type, string(operation)));

    hold off;
end



