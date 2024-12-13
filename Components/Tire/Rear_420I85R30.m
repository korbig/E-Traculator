%% Tire Parameters
function Tire_r=Rear_420I85R30(CI)
tire_diam_r=1.475;
Tire_r.b=0.438;%0.53; % Fendt 314 (https://www.heuver.de/webshop/product/b54065034midmul00/540-65r34-michelin-multibib-145d-tl)
Tire_r.d=tire_diam_r;
Tire_r.CI=CI; % Soil
Tire_r.delta=(Tire_r.d/2-0.661); % Fendt 314 (https://www.heuver.de/webshop/product/b54065034midmul00/540-65r34-michelin-multibib-145d-tl)
Tire_r.section_height=(Tire_r.d-0.76)/2; % Fendt 314 (https://www.heuver.de/webshop/product/b54065034midmul00/540-65r34-michelin-multibib-145d-tl)

cellArray_r = struct2cell(Tire_r);
Tire_r = cell2mat(cellArray_r);
end