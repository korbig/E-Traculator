function [m, C] = Shaft_Calculation(T_max, l_diff)
% Calculation of mass an cost of shaft inside the axle

%% Mass Calculation
% Calculation of Shaft diameter for mass calculation based on Niemann /
% Winter / Höhn (NWH)

% Shaft length is the distance from differential to planetary wheel hub.
% The length of planetary wheel hub  is derived from the Liebherr axle used
% in our prototype is taken with a value of 95 mm.  
%pwr = 50;  %%% Tractor power is assumed to be always 50 kW %%%
%tractor_width = 481.73 * log(pwr) - 149.13;   % from Excel "Liefertabelle Neuzulassungen"
tractor_width = 1735.4; % [mm]
l = (tractor_width - l_diff)/2 - 95;   

S = 5;   % Safety value
rho = 7.85/1000000;  %[kg/mm^3], Steel
tau = 20;  % according to NWH p. 266

d = 1.72 * (T_max * S / tau)^(1/3);  % [mm] NWH p. 266

m = rho * d^2 * pi/4 * l *3; % kg


%% Cost calculation

% C_material = 1.5 * m; % [€]   1.5 €/kg (Ergolu p. 71)
% C_production = C_material * 3;  %%% Value estimated by myself %%%
% C = C_material + C_production; 

C = 1.5 * m; % [€]  aus Dissertation Adrian König, Anhang E 
end