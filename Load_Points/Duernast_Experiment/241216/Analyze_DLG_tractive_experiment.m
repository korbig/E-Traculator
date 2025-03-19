%  In this script, the tractive experiment of the DLG is compared to the
%  net traction force calculated with kappa and rho

F_weight_r_N = 9.81*7280;
F_weight_f_N = 9.81*7040; %Fendt 936 (DLG)
% Rear tires: 710/70 R42
Tire_r.d=2.075; % Fendt 936 (https://www.heuver.com/webshop/product/b71070042fidmax00/710-70r42-firestone-maxi-traction-173d-170e-tl)
Tire_r.b=0.730;
Tire_r.CI=1200; % Soil
Tire_r.delta=(Tire_r.d/2-0.938); 
Tire_r.section_height=0.7*Tire_r.b;

% Front tires 600/65 R34
Tire_f.d=1.641;  
Tire_f.b=0.607;
Tire_f.CI=1200; % Soil
Tire_f.delta=(Tire_f.d/2-0.737); 
Tire_f.section_height=0.65*Tire_f.b; 

Bn_r = Tire_r.b*Tire_r.d*(Tire_r.CI*1000)/(F_weight_r_N/2)*(1+5*Tire_r.delta/Tire_r.section_height)/(1+3*Tire_r.b/Tire_r.d); % Typical values of Bn (soft–firm) are about 15–40, see Renius p. 31
Bn_f = Tire_f.b*Tire_f.d*(Tire_f.CI*1000)/(F_weight_f_N/2)*(1+5*Tire_f.delta/Tire_f.section_height)/(1+3*Tire_f.b/Tire_f.d); % Typical values of Bn (soft–firm) are about 15–40, see Renius p. 31

kappa_plot_r = 0.88 .* (1 - exp(-0.08 .* Bn_r)) .* (1 - exp(-7 .* linspace(0, 1, 1000))) - ...
          (1 / Bn_r + 0.5 .* linspace(0, 1, 1000) ./ sqrt(Bn_r));
kappa_plot_f = 0.88 .* (1 - exp(-0.08 .* Bn_f)) .* (1 - exp(-7 .* linspace(0, 1, 1000))) - ...
          (1 / Bn_f + 0.5 .* linspace(0, 1, 1000) ./ sqrt(Bn_f));
plot(linspace(0, 1, 1000), (kappa_plot_r.*F_weight_r_N+kappa_plot_f.*F_weight_f_N)/1000)
hold on

xlabel('Wheel Slip (Rear Axle)');
ylabel('Tractive Force (kN)');
ylim([0 110])
grid on;