function [shift_map, eff_map] = Gear_shift_map_minimum_shifts(TM)
% Create a gear shift map with a hysteresis area where the two gears
% intersect. Basically, the shift_map advises only in which gear to shift
% where no other gear is possible.

% Size of efficiency maps of motor, transmission, etc.
a = 100;
b = 60;

%% Define virtual load map (all possible load points at wheel-hub)
n = linspace(0, max(max(TM.n_WH)), a/2);  %Only half of points for computational speed
T = linspace(0, max(max(TM.T_WH)), b/2);  % --> this code just takes 1/3 of time

% Create empty matricces for the shift map
shift_map = zeros(b/2, a/2);
eff_map = zeros(b/2, a/2);

% Create a variable for number of gears
n_i = size(TM.eff_DT,3);

%% Create shift map by comparing the efficiencies of all three gears for all load points 
eff = zeros(n_i,1);
for i = 1:b/2   % iterate over y-axis
    for j = 1:a/2   % iterate over x-axis 
        for k = 1:n_i   % iterate over all gears
            eff(k) = interp2(TM.n_WH(:,k), TM.T_WH(:,k), TM.eff_DT(:,:,k), n(j), T(i));
        end
        if all(isnan(eff))  % if load point is not possible in any gear, select 0
            shift_map(i,j) = 0;
        elseif sum(isnan(eff)) == (n_i-1)  % if only one gear speed is possible, select this one 
            [eff_map(i,j), shift_map(i,j)] = max(eff);
        else   % if more than one gear speed is possible, make it hysteresis area    
            shift_map(i,j) = n_i + 1;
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

end