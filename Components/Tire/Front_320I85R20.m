function Tire_f=Front_320I85R20(CI)
tire_diam_f=1.052;
Tire_f.b=0.329;%0.53; % Fendt 314 (https://www.heuver.de/webshop/product/b54065034midmul00/540-65r34-michelin-multibib-145d-tl)
Tire_f.d=tire_diam_f;
Tire_f.CI=CI; % Soil
Tire_f.delta=(Tire_f.d/2-0.467); % Fendt 314 (https://www.heuver.de/webshop/product/b54065034midmul00/540-65r34-michelin-multibib-145d-tl)
Tire_f.section_height=(Tire_f.d-0.51)/2; % Fendt 314 (https://www.heuver.de/webshop/product/b54065034midmul00/540-65r34-michelin-multibib-145d-tl)


cellArray_r = struct2cell(Tire_f);
Tire_f = cell2mat(cellArray_r);
end