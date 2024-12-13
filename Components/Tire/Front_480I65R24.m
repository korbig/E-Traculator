%% Tire Parameters
function Tire_f=Front_480I65R24(CI)
tire_diam_f=(24*25.4+2*0.65*480)/1000;
Tire_f.b=0.483; % Fendt 314 (https://www.heuver.de/webshop/product/b48065024midmul00/480-65r24-michelin-multibib-133d-tl)
Tire_f.d=tire_diam_f;
Tire_f.CI=CI; % Soil
Tire_f.delta=(Tire_f.d/2-0.546); % Fendt 314 (https://www.heuver.de/webshop/product/b48065024midmul00/480-65r24-michelin-multibib-133d-tl)
Tire_f.section_height=(Tire_f.d-0.61)/2; % Fendt 314 (https://www.heuver.de/webshop/product/b48065024midmul00/480-65r24-michelin-multibib-133d-tl)

cellArray_r = struct2cell(Tire_f);
Tire_f = cell2mat(cellArray_r);
end