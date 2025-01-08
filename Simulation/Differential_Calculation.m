function [m_diff, C_diff, l] = Differential_Calculation (FD)
% Differential main bevel gear calculated with formulas from Seeger, rest
% based on BA Thesis Zaehringer (p. 52)

% Mass currently without housing, because differential is integrated in
% axle

%%%
% For high differential input torques the bevel gear becomes very big
% --> d_4 up to 400 mm and m_bevel_4 up to 100 kg
%%%

%% Calculation of main bevel gear according to Seeger
vzks; %Initialize the vzks struct
[d_3, d_4, b_4, ~, m_n] = festigkeit_G1_S1(FD.T_input, FD.i_diff, FD.n_input, vzkonst);

%% Differential dimensions calculation based on Zähringer
d_diff = 10;  % wall thickness
d_sphere = 0.0055 * FD.T_input + 67.6808;   % Zaehringer, p. 54
d_basket = d_sphere + 2 * d_diff;
b_basket = d_sphere + d_diff; 
d_bevel_small = 0.0048 * FD.T_input + 52.0244;  % Kegelrad
b_bevel_small = 0.0023 * FD.T_input + 14.7502;  % Kegelrad
d_shaft_small = 18;  % Constant value  (Stange)
l = 2 * (d_diff + b_basket + b_4 / 2);  % adjusted formula from Zaehringer
d_sh = d_bevel_small - 5 * m_n;    % Shaft 

% Helper values for volume calculation of bevel gears
R_small = d_bevel_small / 2; 
r_small = R_small - (b_bevel_small * tand(45)); 
r_3 = d_3 / (2 * b_4 * cosd(45) * tand(45));
R_3 = d_3 - r_3;
r_4 = d_4 / (2 * b_4 * cosd(45) * tand(45));
R_4 = d_4 - r_4; 

%% Differential mass calculation based on Zähringer
rho_st = 7.85/1000000; %[kg/mm^3], Steel

m_bevel_small = rho_st * b_bevel_small/3 * pi * (R_small^2 + (R_small*r_small) + r_small^2);  % Kegelrad
m_shaft_small = rho_st * pi * d_shaft_small^2/4 * d_basket;   % Stange
m_basket = rho_st * (d_basket^3 -((d_basket - 2* d_diff)^2 * (d_basket - d_diff)) - (d_sh^2/4 * pi *d_diff) - 2 * (d_shaft_small^2 /4 * pi * d_diff));   % Korb
m_bevel_3 = rho_st * b_4*cosd(45)/3 * pi * (R_3^2 + (R_3*r_3) + r_3^2);  % Ritzel; added additionally to Zähringers calculation
m_bevel_4 = rho_st * b_4*cosd(45)/3 * pi * (R_4^2 + (R_4*r_4) + r_4^2);
m_shaft = rho_st * pi * l * d_sh^2 /4;

m_diff = m_basket + 4 * m_bevel_small + m_shaft_small + m_bevel_3 + m_bevel_4 + m_shaft;


%% Differential cost calculation 

C_diff = 3.2 * m_diff;  % [€]  from Dissertation Adrian König, Anhang E


end
