%% Tire Parameters
function Tire_f=Front_540I65R24(CI,Fwf_kN)
tire_diam_r=1.312;
Tire_f.b=0.532;%0.53; % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)
Tire_f.d=tire_diam_r;
Tire_f.CI=CI; % Soil
Tire_f.delta=(Tire_f.d/2-0.573); % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)
Tire_f.section_height=0.65*Tire_f.b; % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)
Tire_f.Bn=(Tire_f.b*Tire_f.d*CI)/Fwf_kN*(1+5*Tire_f.delta/Tire_f.section_height)/(1+3*Tire_f.b/Tire_f.d);
cellArray_r = struct2cell(Tire_f);
Tire_f = cell2mat(cellArray_r);
end