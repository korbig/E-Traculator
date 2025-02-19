function kWh_per_ha = calculate_kWh_per_ha(motor_load_E, motor_load_PTO_E, cycle, implement_width, timestep)
    % calculates the Energy consumed per ha for the specific implement
    % Default values for optional energy inputs
    if nargin < 1 || isempty(motor_load_E)
        motor_load_E = NaN;
    end
    if nargin < 2 || isempty(motor_load_PTO_E)
        motor_load_PTO_E = NaN;
    end

    % Check if cycle and implement_width are provided
    if nargin < 3 || isempty(cycle) || ~isfield(cycle, 'distance_m')
        error('cycle.distance_m is missing or invalid.');
    end
    if nargin < 4 || isempty(implement_width) || ~isnumeric(implement_width) || ~isscalar(implement_width)
        error('implement_width is missing or invalid.');
    end

    % Calculate total distance from cycle.distance_m (distance may reset to
    % 0 within cycle)
    % distance_m = cycle.distance_m;
    distance_m = sum(cycle.speed_over_ground_kmh / 3.6 * timestep); % Distance calculated from speed, because of filtered out values for Transport cycle of speeds > 40 km/h -> distance is incorrect
    % Initialize variables
    total_distance_m = 0;
%     previous_distance = distance_m(1);
%     count=0;
%     % Loop through the distance data
%     for i = 2:length(distance_m)
%         current_distance = distance_m(i);
%     
%         % Check for a reset (current distance is less than previous distance)
%         if current_distance < (previous_distance+100) % If distance is reset by more than 100 m 
%             % Add the distance before the reset
%             total_distance_m = total_distance_m + previous_distance;
%             count=count+1;
%         end
%     
%         % Update the previous distance
%         previous_distance = current_distance;
%     end
% 
%     % Add the last segment of distance
%     total_distance_m = total_distance_m + distance_m(end);
    
    total_distance_m = distance_m;

    % Calculate area in hectares
    area_ha = (total_distance_m * implement_width) / 10000; % Convert m2 to hectares

    % Calculate total energy consumption (ignore NaN values)
    total_energy_kWh = nansum([motor_load_E, motor_load_PTO_E]);

    % Calculate kWh per hectar
    kWh_per_ha = total_energy_kWh / area_ha;
    disp(['Distance: ', num2str(total_distance_m), ' m']);
    disp(['Area: ', num2str(area_ha), ' ha']);
    disp(['Energy: ', num2str(total_energy_kWh), ' kWh']);
end