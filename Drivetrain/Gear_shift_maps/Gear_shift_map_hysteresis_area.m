    function [shift_map, eff_map] = Gear_shift_map_hysteresis_area(TM)
% Create a gear shift map with a hysteresis area where the efficiency
% between the different gears only differ by 5 %

% Size of efficiency maps of motor, transmission, etc.
a = 100;
b = 60;

%% Define virtual load map (all possible load points at wheel-hub)
n = linspace(0, max(max(TM.n_WH)), a/2);  % Only half of points for computational speed
T = linspace(0, max(max(TM.T_WH)), b/2);  % --> this code just takes 1/3 of time

% Create empty matricces for the shift map
shift_map = zeros(b/2, a/2);
eff_map = zeros(b/2, a/2);

% Create a variable for number of gears
n_i = size(TM.eff_DT,3);

%% Create shift map by comparing the efficiencies of all three gears for all load points 
eff = zeros(n_i,1);
for i = 1:b/2  % iterate over y-axis
    for j = 1:a/2   % iterate over x-axis 
        for k = 1:n_i  % iterate over all gears
            eff(k) = interp2(TM.n_WH(:,k), TM.T_WH(:,k), TM.eff_DT(:,:,k), n(j), T(i));
        end
        if all(isnan(eff))  % if load point is not possible in any gear, set point to zero
            shift_map(i,j) = 0;
        else
            [eff_map(i,j), shift_map(i,j)] = max(eff);  % if load point is possible, select gear with highest efficiency
            if min(diff(eff)) < 0.05    % additionally mark points with hysteresis, where efficiencies only differ by 5 %
                shift_map(i,j) = n_i + 1;
            end
        end
    end
end

%% Cleaning of efficiency map
% Get rid of positions with NaN and assign zero to them
shift_map(isnan(TM.eff_DT(1:2:end,1:2:end,end))) = 0;

% Extend map to full efficiency map size (60 x 100)
[x, y] = meshgrid(1:a/2, 1:b/2);
[xq, yq] = meshgrid(linspace(1, a/2, a), linspace(1, b/2, b));
shift_map = interp2(x, y, shift_map, xq, yq, 'nearest');
eff_map = interp2(x, y, eff_map, xq, yq);

%Assign a rational gear selection for small speeds
shift_map(:,1:2) = 1;
%shift_map((shift_map(:,1:4) > 2)) = 2;

%% Widen the hysteresis area
% shift_map_new = zeros(60,100);
% for i = 2:b-1  % iterate over x-axis (except for verge)
%     for j = 2:a-1   % iterate over y-axis (except for verge)
%         if shift_map(i,j) == n_i + 1 && (i<3 || i>b-3 || j<3 || j>a-3)  % special case: selected point is close to verge of map 
%             shift_map_new(i-1:i+1,j) = n_i + 1;
%             shift_map_new(i,j-1:j+1) = n_i + 1;
%         elseif shift_map(i,j) == n_i + 1 && (i<4 || i>b-4 || j<4 || j>a-4)   % special case: selected point is close to verge of map 
%             shift_map_new(i-2:i+2,j) = n_i + 1;
%             shift_map_new(i,j-2:j+2) = n_i + 1;
%         elseif shift_map(i,j) == n_i + 1   % all other cases at the hysteresis band in the middle of the map
%             shift_map_new(i-3:i+3,j) = n_i + 1;
%             shift_map_new(i,j-3:j+3) = n_i + 1;
%         elseif shift_map_new(i,j) == 0    % point is not in the old hysteresis band nor in the new on
%             shift_map_new(i,j) = shift_map(i,j);
%         end
%     end
% end
% shift_map(2:end-1, 2:end-1) = shift_map_new(2:end-1, 2:end-1);   % rename the hysteresis band to the old name

end