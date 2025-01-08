%% Tire Parameters
function Tire_r=VF650I60R38(CI)
tire_diam_r=1.742;
Tire_r.b=0.668;%0.53; % Fendt 314 (https://www.heuver.de/webshop/product/10003631/vf-650-60r38-michelin-axiobib-2-170d-167e-tl-da)
Tire_r.d=tire_diam_r;
Tire_r.CI=CI; % Soil
Tire_r.delta=(Tire_r.d/2-0.772); % Fendt 314 (hhttps://www.heuver.de/webshop/product/10003631/vf-650-60r38-michelin-axiobib-2-170d-167e-tl-da)
Tire_r.section_height=(Tire_r.d-0.97)/2; % Fendt 314 (https://www.heuver.de/webshop/product/10003631/vf-650-60r38-michelin-axiobib-2-170d-167e-tl-da)

cellArray_r = struct2cell(Tire_r);
Tire_r = cell2mat(cellArray_r);
end