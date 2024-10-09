function [] = vis_gear_selection (TM, tire_diam, shift_map, gear_select, side)
figure
plot(gear_select)
yticks(1 : max(unique(gear_select)))
xlabel('Time in s');
ylabel('Gear number');
title('Gear selection (Shifting pattern) ' + string(side));
grid on

figure
contourf(TM.n_WH(:,end)*2*pi/60*tire_diam/2*3.6, TM.T_WH(:,1), shift_map, [1 2 3 4])
xlabel('Tire speed in km/h');
ylabel('Tire torque in Nm');
title('Shift algorithm for ' + string(length(TM.i)) + ' gears at wheel-hub ('+ string(side) + ')');

%% Count number of gear shifts
% Initialize the count variable
num_changes = 0;

% Check each element in the array
for i = 2:length(gear_select)
    % If the current element is different from the previous one
    if gear_select(i) ~= gear_select(i-1)
        % Increment the count of changes
        num_changes = num_changes + 1;
    end
end

% Display the number of changes
fprintf('The number of gear shifts is: %d\n', num_changes);
end