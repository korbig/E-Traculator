% Counts the number of configurations (no matter the tractor can reach all load
% points with it or not) and additionally puts out an array with all
% different motor power variations.

% Full Simulation: 17304 theoretical configurations, 11070 working
% configurations, 141 minutes = 2 h 20 min

count = 0;
count_2WD = 0;
count_1_speed = 0;
x = [0;0;0];

%%
%% Simulation start here
%%

shift_mode = "Hys-Area";  % Possible shift mode: "Hys-Band"; "Hys-Area"; "Minimum_shift"; 

motor_types = ["PSM", "IM"];
gear_step = 1.3 : 0.4 : 2.5;  %[1.1 ... 2.0] Naunheimer, p. 102, 119; https://jalopnik.com/an-extremely-detailed-look-at-the-porsche-taycans-engin-1837802533
                           % --> probably even higher gear step possible, because slower shifting process  
                           %(Also phi = 2.5 : "Loss minimizing gear shifting algorithm")
                           %(Aslo phi = 2.5 : "Modelling, Simulations, and Optimisation of Electric Vehicles for Analysis of Transmission Ratio Selection")

for mot_type = motor_types(1:2)
for topo = 2:2:4  % variate architecture: 2 motors (axle individual), 4 motors (wheel individual)
for mot_pwr_r = 10:2.5:150  % variate rear motor power
for mot_pwr_f = 0:2.5:75  % variate front motor power
mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;
if (mot_pwr >= 40 && mot_pwr <= 150 && mot_pwr_f <= mot_pwr_r)  % limit to 40 <= P <= 150 kW, motor in front not bigger than in rear
if (mot_pwr < 70) || (mot_pwr >= 70 && mod(mot_pwr,10) == 0)  % if motor power > 70 kW only simulate less variants (only in steps of 10 kW)
if topo == 4 || topo == 2 && (mod(mot_pwr_r,5) == 0 && mod(mot_pwr_f,5) == 0) % For axle near topology, limit motor power to steps of 5 kW
for n_i = 1:3   % variate number of gears, currently not more than 3 possible
for phi = gear_step(1:length(gear_step))
if (n_i > 1) ||  (n_i == 1 && phi == gear_step(1))  % Gear step is not relevant for single-speed transmissions  
%%    
%% Simulation ends here
%%

count = count +1;
if mot_pwr_f == 0
    count_2WD = count_2WD +1;
end
if n_i == 1
    count_1_speed = count_1_speed +1;
end
x(1,count)=mot_pwr_f;
x(2,count)=mot_pwr_r;
x(3,count)=mot_pwr;
end
end
end
end
end
end
end
end
end
end
count = count
unique(x(3,:))
count_1_speed = count_1_speed
count_2WD = count_2WD