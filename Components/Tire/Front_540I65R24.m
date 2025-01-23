%% Tire Parameters
function Tire_r=Front_540I65R24(CI)
tire_diam_r=1.312;
Tire_r.b=0.532;%0.53; % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)
Tire_r.d=tire_diam_r;
Tire_r.CI=CI; % Soil
Tire_r.delta=(Tire_r.d/2-0.573); % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)
Tire_r.section_height=(Tire_r.d-0.6096)/2; % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)

cellArray_r = struct2cell(Tire_r);
Tire_r = cell2mat(cellArray_r);
end