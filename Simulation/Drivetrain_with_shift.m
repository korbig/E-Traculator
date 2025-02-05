 function [mot_load, eff_DT_cycle, gear_select, stop, num_shifts, eff_DT_weighted] = Drivetrain_with_shift(T_load, n_load, ratio_FD, TM, topo, shift_map, timestep)

% This function simulates the drivetrain in the "driving process". The
% drivetrain already needs to be designed. Every time stamp of the load
% cycle is processed within this function with application of the gear
% shifting algorithm. If a load point can not be reached in any gear, the
% simulation is stopped. The efficiency, power, gear number and energy use 
% for every time stamp is monitored and calculated.

% Simon Mailhammer
% 25.01.2024
% Updated by Lukas Mayr
% 06.09.2024


% Create empty matrices
n_i = length(TM.i);
a = length(T_load);
eff_DT_cycle = zeros(a,1);
gear_select = zeros(a,1);
stop = 0;

% Run drivetrain with gear selection according to gear shift map
for j=1:a  % for lenght of cycle
    % Only load points where the tractor actually is moving are necessary (speed > 0 km/h)
    if n_load(j) == 0
        if j > 1
            gear_select(j) = gear_select(j-1);  % assign the same gear as in the time stamp before
        else
            gear_select(j) = 1;   % for the very first time stamp, assign gear 1
        end
        % Assign all other output values to zero
        mot_load.T(j) = 0;
        mot_load.n(j) = 0;
        eff_DT_cycle(j) = 0;
        continue
    end
    
    %Select gear according to load point
    gear_select(j) = interp2(TM.n_WH(:,end), TM.T_WH(:,1), shift_map, n_load(j), T_load(j), 'nearest');
    %if gear_select(j) == 0 || isnan(gear_select(j))  %Load point can not be reached in any gear
    if isnan(gear_select(j))  %Load point can not be reached in any gear  %%% !!! CHANGES HERE !!! %%%
        stop = 1;
        break
    elseif gear_select(j) == (n_i + 1)  || gear_select(j) == 0  % if load point is just between two gears   %%% !!! CHANGES HERE !!! %%% : LAST PART
        if j == 1   % if this happens at the very first time stamp, select gear 1
            gear_select(j) = 1;   
        else
            gear_select(j) = gear_select(j-1); % otherwise select the gear from the last time stamp
        end
    end
    
    % Calculate efficiency to load point
    % It can happen that preselected gear does not work, but other gears
    % can be possible. Check this here in while-loop
    count = 0;
    down = 0;
    up = 0;
    gears_count = 1:n_i;
    while gear_select(j) <= n_i && gear_select(j) > 0  % Check if any gear can reach the load point
        eff = interp2(TM.n_WH(:,gear_select(j)), TM.T_WH(:,gear_select(j)), TM.eff_DT(:,:,gear_select(j)), n_load(j), T_load(j));
        gears_count(gears_count == gear_select(j)) = 0;
        if isnan(eff) && sum(gears_count)>0
%             if gear_select(j) == 1 || n_load(j) > TM.n_WH(end,gear_select(j)) % if already in first gear or necessary speed is higher than possible in selected gear
%                 gear_select(j) = gear_select(j) + 1;  % shift one gear up
%             elseif gear_select(j) == n_i || T_load(j) > TM.T_WH(end, gear_select(j)) % if already in highest gear or necessary torque is higher than possible
%                 gear_select(j) = gear_select(j) - 1;  % shift one gear down
%             elseif (TM.T_WH(end, gear_select(j)) - T_load(j)) < (TM.T_WH(end, gear_select(j)) - TM.T_WH(end-1, gear_select(j)))  % special case PSM: Torque is just too high
%                 gear_select(j) = gear_select(j) - 1;  % shift one gear down
%             else % special case for IM: if in one of the middle gears and load point can not be reached because its just too high speed
%                 gear_select(j) = gear_select(j) + 1;  % shift one gear up
%             end
            %if not(ismember(gear_select(j), gears_count))
               gears_left = find(gears_count > 0);
               gear_select(j) = gears_left(1);
            %end
        else
            break;   % if selected gear can reach the load point or load point is not possible at all, continue with efficiency calculation
        end
    end
    
    if eff == 0 % Efficiency 0 is not valid for mathematical reasons
        eff = 0.01; 
    elseif isnan(eff) %Load point can not be reached in any gear
        stop = 1;
        break
    end
    %Calculate motor load
    if topo == 2 || topo == 4
        mot_load.T(j) = T_load(j) / (TM.i(gear_select(j)) * ratio_FD * eff) * 4/topo;
    end
    if topo == 1
        mot_load.T(j) = T_load(j) / (TM.i(gear_select(j)) * ratio_FD * eff) * 2/topo;
    end
    mot_load.n(j) = n_load(j) * TM.i(gear_select(j)) * ratio_FD;
    eff_DT_cycle(j) = eff;
end  

% Stop simulation if a load point cannot be reached 
if stop == 1
    % Assign values to variables in order to avoid Matlab errors
    mot_load.E = 0;
    mot_load.T = 0;
    mot_load.n = 0;
    mot_load.P = 0;
    eff_DT_cycle = 0;
    gear_select = 0;
    shift_map = 0;
    num_shifts = 0;
    eff_DT_weighted = 0;
    return
end

%% Count number of gear shifts
% Initialize the count variable
num_shifts = 0;

% Check each element in the array
for i = 2:length(gear_select)
    % If the current element is different from the previous one
    if gear_select(i) ~= gear_select(i-1)
        % Increment the count of changes
        num_shifts = num_shifts + 1;
    end
end

%% Calculate motor power & energy at every time step
mot_load.P = mot_load.T.* mot_load.n*2*pi/(60*1000); % This is actually the power taken out of the Battery

if topo == 2 || topo == 4
    mot_load.E = sum(mot_load.P .* topo/2)*timestep/3600; % This is actually the energy taken out of the Battery
end
if topo == 1
    mot_load.E = sum(mot_load.P)*timestep/3600; % This is actually the energy taken out of the Battery
end
%% Calculate weighted efficiency (efficiency weighted with used Power)
    motor_power = mot_load.P(:);
    eff_DT_weighted = sum(eff_DT_cycle.* motor_power) / sum(motor_power);
end























% %%BACKUP, without central motor
%  function [mot_load, eff_DT_cycle, gear_select, stop, num_shifts, eff_DT_weighted] = Drivetrain_with_shift(T_load, n_load, ratio_FD, TM, topo, shift_map)
% 
% % This function simulates the drivetrain in the "driving process". The
% % drivetrain already needs to be designed. Every time stamp of the load
% % cycle is processed within this function with application of the gear
% % shifting algorithm. If a load point can not be reached in any gear, the
% % simulation is stopped. The efficiency, power, gear number and energy use 
% % for every time stamp is monitored and calculated.
% 
% % Simon Mailhammer
% % 25.01.2024
% % Updated by Lukas Mayr
% % 06.09.2024
% 
% 
% % Create empty matrices
% n_i = length(TM.i);
% a = length(T_load);
% eff_DT_cycle = zeros(a,1);
% gear_select = zeros(a,1);
% stop = 0;
% 
% % Run drivetrain with gear selection according to gear shift map
% for j=1:a  % for lenght of cycle
%     % Only load points where the tractor actually is moving are necessary (speed > 0 km/h)
%     if n_load(j) == 0
%         if j > 1
%             gear_select(j) = gear_select(j-1);  % assign the same gear as in the time stamp before
%         else
%             gear_select(j) = 1;   % for the very first time stamp, assign gear 1
%         end
%         % Assign all other output values to zero
%         mot_load.T(j) = 0;
%         mot_load.n(j) = 0;
%         eff_DT_cycle(j) = 0;
%         continue
%     end
%     
%     %Select gear according to load point
%     gear_select(j) = interp2(TM.n_WH(:,end), TM.T_WH(:,1), shift_map, n_load(j), T_load(j), 'nearest');
%     %if gear_select(j) == 0 || isnan(gear_select(j))  %Load point can not be reached in any gear
%     if isnan(gear_select(j))  %Load point can not be reached in any gear  %%% !!! CHANGES HERE !!! %%%
%         stop = 1;
%         break
%     elseif gear_select(j) == (n_i + 1)  || gear_select(j) == 0  % if load point is just between two gears   %%% !!! CHANGES HERE !!! %%% : LAST PART
%         if j == 1   % if this happens at the very first time stamp, select gear 1
%             gear_select(j) = 1;   
%         else
%             gear_select(j) = gear_select(j-1); % otherwise select the gear from the last time stamp
%         end
%     end
%     
%     % Calculate efficiency to load point
%     % It can happen that preselected gear does not work, but other gears
%     % can be possible. Check this here in while-loop
%     count = 0;
%     down = 0;
%     up = 0;
%     gears_count = 1:n_i;
%     while gear_select(j) <= n_i && gear_select(j) > 0  % Check if any gear can reach the load point
%         eff = interp2(TM.n_WH(:,gear_select(j)), TM.T_WH(:,gear_select(j)), TM.eff_DT(:,:,gear_select(j)), n_load(j), T_load(j));
%         gears_count(gears_count == gear_select(j)) = 0;
%         if isnan(eff) && sum(gears_count)>0
% %             if gear_select(j) == 1 || n_load(j) > TM.n_WH(end,gear_select(j)) % if already in first gear or necessary speed is higher than possible in selected gear
% %                 gear_select(j) = gear_select(j) + 1;  % shift one gear up
% %             elseif gear_select(j) == n_i || T_load(j) > TM.T_WH(end, gear_select(j)) % if already in highest gear or necessary torque is higher than possible
% %                 gear_select(j) = gear_select(j) - 1;  % shift one gear down
% %             elseif (TM.T_WH(end, gear_select(j)) - T_load(j)) < (TM.T_WH(end, gear_select(j)) - TM.T_WH(end-1, gear_select(j)))  % special case PSM: Torque is just too high
% %                 gear_select(j) = gear_select(j) - 1;  % shift one gear down
% %             else % special case for IM: if in one of the middle gears and load point can not be reached because its just too high speed
% %                 gear_select(j) = gear_select(j) + 1;  % shift one gear up
% %             end
%             %if not(ismember(gear_select(j), gears_count))
%                gears_left = find(gears_count > 0);
%                gear_select(j) = gears_left(1);
%             %end
%         else
%             break;   % if selected gear can reach the load point or load point is not possible at all, continue with efficiency calculation
%         end
%     end
%     
%     if eff == 0 % Efficiency 0 is not valid for mathematical reasons
%         eff = 0.01; 
%     elseif isnan(eff) %Load point can not be reached in any gear
%         stop = 1;
%         break
%     end
%     %Calculate motor load
%     mot_load.T(j) = T_load(j) / (TM.i(gear_select(j)) * ratio_FD * eff) * 4/topo;
%     mot_load.n(j) = n_load(j) * TM.i(gear_select(j)) * ratio_FD;
%     eff_DT_cycle(j) = eff;
% end  
% 
% % Stop simulation if a load point cannot be reached 
% if stop == 1
%     % Assign values to variables in order to avoid Matlab errors
%     mot_load.E = 0;
%     mot_load.T = 0;
%     mot_load.n = 0;
%     mot_load.P = 0;
%     eff_DT_cycle = 0;
%     gear_select = 0;
%     shift_map = 0;
%     num_shifts = 0;
%     eff_DT_weighted = 0;
%     return
% end
% 
% %% Count number of gear shifts
% % Initialize the count variable
% num_shifts = 0;
% 
% % Check each element in the array
% for i = 2:length(gear_select)
%     % If the current element is different from the previous one
%     if gear_select(i) ~= gear_select(i-1)
%         % Increment the count of changes
%         num_shifts = num_shifts + 1;
%     end
% end
% 
% %% Calculate motor power & energy at every time step
% mot_load.P = mot_load.T.* mot_load.n*2*pi/(60*1000); % This is actually the power taken out of the Battery
% 
% mot_load.E = sum(mot_load.P .* topo/2)/3600; % This is actually the energy taken out of the Battery
% 
% %% Calculate weighted efficiency (efficiency weighted with used Power)
%     motor_power = mot_load.P(:);
%     eff_DT_weighted = sum(eff_DT_cycle.* motor_power) / sum(motor_power);
% end