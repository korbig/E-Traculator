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


%% Displayed with axle torque and axle speeed (before final drive)
% function [] = vis_DT_load(TM, mot, n_load, T_load, eff_map, side, operation)
%     % Create figure with specified size 
%     figure('Units', 'centimeters', 'Position', [0, 0, 9, 8]); % 9 cm wide, 6 cm tall 
%     
%     % Apply the final drive ratio
%     final_drive_ratio = 7;
%     
%     % Define efficiency contour plot with adjusted torque and speed axes
%     Plot_Label_Vektor_eta = [0.3, 0.4, 0.5, 0.6, 0.7, 0.75, 0.8, 0.84, 0.85, 0.86, 0.87, 0.88, 0.89, 0.9, 0.91, 0.92, 0.93, 0.94, 0.95];
%     
%     % Adjust torque values by dividing by 7, speed values by multiplying by 7
%     contourf(TM.n_WH(:,end) * final_drive_ratio, TM.T_WH(:,1)*2 / 1000 / final_drive_ratio, eff_map, Plot_Label_Vektor_eta); % Convert torque to kNm, adjust RPM and torque
%     colorbar;
%     hold on;
%     
%     % Plot the load point with adjusted values
%     scatter(n_load * final_drive_ratio, (T_load * 2) / 1000 / final_drive_ratio, '+'); % Adjust speed and torque
%     
%     % Label the axes with font size 11 pt
%     xlabel('Axle Speed (RPM)', 'FontSize', 11);
%     ylabel('Axle Torque (kNm)', 'FontSize', 11);
%     
%     % Get the correct maximum speed and torque values for each gear, applying scaling
%     max_speed_1st = max(TM.n_WH(:, 1)) * final_drive_ratio; % Max speed in 1st gear, adjusted
%     max_torque_1st = max(TM.T_WH(:, 1)) * 2 / 1000 / final_drive_ratio; % Max torque in 1st gear, adjusted
%     
%     max_speed_2nd = max(TM.n_WH(:, end)) * final_drive_ratio; % Max speed in 2nd gear, adjusted
%     max_torque_2nd = max(TM.T_WH(:, 2)) * 2 / 1000 / final_drive_ratio; % Max torque in 2nd gear, adjusted
%     
%     % Calculate the gear step (ratio between the speeds of 2nd and 1st gears)
%     gear_step = max_speed_2nd / max_speed_1st;
% 
%     % Set 'beautiful' x-axis and y-axis ticks
%     % RPM tick marks at rounded intervals like 500 RPM steps
%     x_ticks = [0, 200, 400, 600, 800, max_speed_2nd]; 
%     xticks(x_ticks);
%     
%     % Torque tick marks at rounded intervals like 0.5 kNm steps
%     y_ticks = [0, 0.5, 1, 1.5, 2, max_torque_1st];
%     yticks(y_ticks);
%     
%     % Display tick labels as integers
%     xtickformat('%.0f'); % Format x-axis tick labels as whole numbers
%     ytickformat('%.1f'); % Format y-axis tick labels as one decimal number
% 
%     % Plot outlines for 1st gear region with adjusted values
%     plot([0, max_speed_1st, max_speed_1st, 0, 0], ...
%          [0, 0, max_torque_1st, max_torque_1st, 0], ...
%          'b-', 'LineWidth', 2, 'DisplayName', '1st Gear');
%     
%     % Plot outlines for 2nd gear region with adjusted values
%     plot([0, max_speed_2nd, max_speed_2nd, 0, 0], ...
%          [0, 0, max_torque_2nd, max_torque_2nd, 0], ...
%          'r-', 'LineWidth', 2, 'DisplayName', '2nd Gear');
%     
%     % Add a legend to differentiate between gear ranges and the load point
%     legend('Efficiency Contours', 'Load Point', '1st Gear', '2nd Gear', 'FontSize', 11);
%     
%     % Add gear step and motor type to the title
%     title(sprintf('Efficiency & Load at %s Axle (%.1f kW, %d Gears, \\phi = %.2f, Motor Type: %s), %s Cycle', ...
%         string(side), mot.pwr, length(TM.i), gear_step, mot.type, string(operation)), 'FontSize', 11);
% 
%     hold off;
% end

% displayed with Force and Speed
function [] = vis_DT_load(TM, mot, n_load, T_load, eff_map, side, operation)
    % Create figure with specified size 
    load("colormap_VWteardown_final.mat");
    Corporate_design_colors;
    figure('Units', 'centimeters', 'Position', [0, 0, 12, 9]); % 9 cm wide, 6 cm tall 
    set(groot, 'defaultAxesFontSize', 10);      % Font size for axes
    tractor_config;
    % Tire diameter and radius
    tire_diameter = tire_diam_r; % in meters
    tire_radius = tire_diameter / 2; % in meters

    % Conversion factor from wheel speed in RPM to km/h
    rpm_to_kmh = (tire_diameter * pi / 60) * 3.6;

    % Define efficiency contour plot with adjusted speed and force axes
    Plot_Label_Vektor_eta = [0.3, 0.4, 0.5, 0.6, 0.7, 0.75, 0.8, 0.84, 0.85, 0.861, 0.87, 0.88, 0.89, 0.9, 0.91, 0.92, 0.93, 0.94, 0.95];
    
    % Adjust the speed values for wheel speed in km/h
    wheel_speed_kmh = TM.n_WH(:, end) * rpm_to_kmh;

    % Convert torque to force (in kN)
    force_kN = TM.T_WH(:, 1) * 2 / 1000 / tire_radius; 

    % Plot efficiency contours with force and speed axes
    contourf(wheel_speed_kmh, force_kN, eff_map, Plot_Label_Vektor_eta);
    colormap(colormap_VWteardown_vfinal);
    caxis([0.3 0.9]);
    colorbar;
    hold on;
    
    % Plot the load point with adjusted values
    load_speed_kmh = n_load * rpm_to_kmh;
    load_force_kN = (T_load * 2) / 1000 / tire_radius;
    scatter(load_speed_kmh, load_force_kN, '+','Color',prim_blue); % Adjust speed and force
    
    % Label the axes with font size 11 pt
    xlabel('Speed in km/h');
    ylabel('Force in kN');
    
    % Get the correct maximum speed and force values for each gear
    max_speed_1st_kmh = max(TM.n_WH(:, 1)) * rpm_to_kmh; % Max wheel speed in 1st gear
    max_force_1st = max(TM.T_WH(:, 1)) * 2 / 1000 / tire_radius; % Max force in 1st gear
    
    max_speed_2nd_kmh = max(TM.n_WH(:, end)) * rpm_to_kmh; % Max wheel speed in 2nd gear
    max_force_2nd = max(TM.T_WH(:, 2)) * 2 / 1000 / tire_radius; % Max force in 2nd gear
    
    % Calculate the gear step (ratio between the speeds of 2nd and 1st gears)
    gear_step = max_speed_2nd_kmh / max_speed_1st_kmh;

    % Set x-axis and y-axis ticks
    % km/h tick marks at rounded intervals
    x_ticks = [0, 10, 20, 30, 40, max_speed_2nd_kmh]; 
    xticks(x_ticks);
    
    % Force tick marks at rounded intervals
    y_ticks = [0, 5, 10, 15 ,20 ,max_force_1st];
    yticks(y_ticks);
    
    % Display tick labels as integers
    xtickformat('%.0f'); % Format x-axis tick labels as whole numbers
    ytickformat('%.0f'); % Format y-axis tick labels as one decimal number

%     % Plot outlines for 1st gear region with adjusted values
%     plot([0, max_speed_1st_kmh, max_speed_1st_kmh, 0, 0], ...
%          [0, 0, max_force_1st, max_force_1st, 0], ...
%          'b-', 'LineWidth', 2, 'DisplayName', '1st Gear');
%     
%     % Plot outlines for 2nd gear region with adjusted values
%     plot([0, max_speed_2nd_kmh, max_speed_2nd_kmh, 0, 0], ...
%          [0, 0, max_force_2nd, max_force_2nd, 0], ...
%          'r-', 'LineWidth', 2, 'DisplayName', '2nd Gear');
    
    % Add a legend to differentiate between gear ranges and the load point
    legend('Efficiency Contours', 'Load Point', '1st Gear', '2nd Gear');
    
    % Add gear step and motor type to the title
    % title(sprintf('Efficiency & Load at %s Axle (%.1f kW, %d Gears, \\phi = %.2f, Motor Type: %s), %s Cycle', ...
    %     string(side), mot.pwr, length(TM.i), gear_step, mot.type, string(operation)), 'FontSize', 11);
    title(sprintf('At %s Axle, %.1f kW, %d Gears, \\phi = %.2f, Motor Type: %s', ...
        string(side), mot.pwr, length(TM.i), gear_step, mot.type), 'FontSize', 11);

    hold off;
end


