function kWh_per_km = calculate_kWh_per_km(motor_load_E, motor_load_PTO_E, cycle, timestep)
    % calculates the Energy consumed per km for the specific implement
    % Default values for optional energy inputs

    % Initialize variables
    % Calculate total distance from cycle.distance_m (distance may reset to
    % 0 within cycle)
    %distance_m = cycle.distance_m;
    distance_m = sum(cycle.speed_over_ground_kmh / 3.6 * timestep); % Distance calculated from speed, because of filtered out values for Transport cycle of speeds > 40 km/h -> distance is incorrect
%     total_distance_m = 0;
%     previous_distance = distance_m(1);
%     
%     % Loop through the distance data
%     for i = 2:length(distance_m)
%         current_distance = distance_m(i);
%         
%         % Check for a reset (current distance is less than previous distance)
%         if current_distance < previous_distance
%             % Add the distance before the reset
%             total_distance_m = total_distance_m + previous_distance;
%         end
%         
%         % Update the previous distance
%         previous_distance = current_distance;
%     end
%     
%     % Add the last segment of distance
%     total_distance_m = total_distance_m + distance_m(end);

    total_distance_m = distance_m;
    
    % Convert total distance to kilometers
    total_distance_km = total_distance_m / 1000;

    % Calculate total energy consumption (ignore NaN values)
    total_energy_kWh = nansum([motor_load_E, motor_load_PTO_E]);
    
    % Calculate kWh per km
    kWh_per_km = total_energy_kWh / total_distance_km;
end