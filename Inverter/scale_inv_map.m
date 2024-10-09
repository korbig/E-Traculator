function [map_scaled_I_II, n_I_II, T_I_II] = scale_inv_map (map, n, T, ... 
    n_n_base, n_max_base, T_max_base, T_max_min_base,  ...
    n_n_des, n_max_des, T_max_des, T_max_min_des)
%SCALE_INV_MAP scales an inverter efficiency map that is depending on 
%torque and speed. The corner speed divides the map into 2 Sections. Both
%sections are scaled regarding the new maximum torque, corner speed and 
%maximum speed. Scaling happens from the BASE value to the DESired value.

%Author: Sebastian Krapf
%11/12/2017

%% Divide PF map in 2 sections: before (I) and after corner speed (II)
n_I = n(n<=n_n_base); 
n_II = n(n>n_n_base);
map_I = map(:,1:length(n_I));
map_II = map(:,length(n_I)+1:end);

%% Scale first section (I)
% create unisized vectors from x,y
[nData,TData] = ndgrid(n_I, T);
% create meshgrid with desired resolution (needed f. (extra-)interpolation)
step_original = max(n_I)/(length(n_I)-1);
step = step_original*((n_n_base/n_max_base)*(n_max_des/n_n_des));
n_s = 0 : step : max(n_I); %stepsize changes according to up or down scaling
[nq, Tq] = meshgrid(n_s, T);
% interpolate section I
FI = griddedInterpolant(nData,TData,map_I'); %change of extrapolation method can lead to different results!
map_I_scaled = FI( nq, Tq);

%% Scale second section (II) - according to nominal speed
% create unisized vectors from x,y
[nData,TData] = ndgrid(n_II, T);
% create meshgrid with desired resolution (needed f. (extra-)interpolation)
step_original = (max(n_II)-max(n_I))/(length(n_II));
step = step_original*(((n_max_base-n_s(end))/n_max_base)*(n_max_des/(n_max_des-n_n_des)));
n_s = n_s(end) : step : max(n_II); %stepsize changes according to up or down scaling
[nq, Tq] = meshgrid(n_s, T);
% interpolate section II
FII = griddedInterpolant(nData,TData,map_II'); %change of extrapolation method can lead to different results!
map_II_scaled = FII( nq, Tq);

%% Scale second section (II) - according to max. torque at max. speed
% create scaling vector (linear increased scaling after n_n)
[r,c] = size(map_II_scaled);
T_ratio_base = T_max_min_base/T_max_base; %ratio T_max to T_max_min
T_ratio_des = T_max_min_des/T_max_des; %ratio T_max to T_max_min

scale_factor = T_ratio_des/T_ratio_base;
    
if scale_factor >= 1 %scale up
    step = (scale_factor-1)/c;
    scale_T = 1+step:step:scale_factor; %vector that defines scale factor for each column
elseif scale_factor < 1 %scale down
    step = (1-scale_factor)/c;
    scale_T = scale_factor:step:1-step;
    scale_T = fliplr(scale_T); %vector that defines scale factor for each column
end

map_III_scaled = map_II_scaled; %init new map
% run through all coloms after n_n and scale column acc. to scale vector
for i = 1:c
    % get non NaN vector
    v = map_II_scaled(:,i);
    v = v(~isnan(v));
    % scale non NaN vector
    x = 1:length(v);
    FIII = griddedInterpolant(x,v); %change of extrapolation method can lead to different results!
    if length(v)*scale_T(i)>r %catch to large vector sizes
        x_scale = 1:r;
    else
        x_scale = 1:length(v)*scale_T(i);
    end
    v_scaled = FIII(x_scale);
    % fill rest with NaN
    v_scaled(end:end+r-length(v_scaled)) = NaN;
    %write in new scaled map
    map_III_scaled(:,i) = v_scaled;
end

%% Reallocate both sections
%PF map
map_scaled_I_II = zeros(size(map_III_scaled,1),size(map_I_scaled,2)+size(map_III_scaled,2));
map_scaled_I_II(:,1:size(map_I_scaled,2)) = map_I_scaled;
map_scaled_I_II(:,size(map_I_scaled,2)+1:size(map_I_scaled,2)+size(map_III_scaled,2)) = map_III_scaled;
%axis
[~,c] = size(map_scaled_I_II);
step = n_max_des/(c-1);
n_I_II = 0 : step : n_max_des;
%T_I_II = 0 : T_max_des/T_max_base : T_max_des;
T_I_II = linspace(0, T_max_des, T_max_base);  % changed by S. Mailhammer 28.11.2023

% %% Visualize if wished:
% mesh(n, T, map);
% title('Original Power Factor Map');
% colorbar; xlabel('Speed in rpm'); ylabel('Torque in Nm');
% figure; mesh(n_I_II,T_I_II,map_scaled_I_II)
% title('Scaled Power Factor Map');
% colorbar; xlabel('Speed in rpm'); ylabel('Torque in Nm');
end