%% Plot Impact of CI
filename = '314_Säen_Field1.csv'; 
% Read the CSV file into a table
rec_cycle = readtable(filename);

% Tire
Rear_420I85R30
Front_320I85R20

CI= [400, 450, 500]; % Soil

%Slip
s= slip(smooth(rec_cycle.FrontAxleSpeed__km_h_./3.6),smooth(rec_cycle.SpeedOverGround__m_s_)); %slip
s(s>0.5)=0.5;
s(s<0)=0;

rec_cycle.distance_m=(rec_cycle.GroundBasedImplementDistance__mm_-rec_cycle.GroundBasedImplementDistance__mm_(1))/1000; % distance
theta= atan([0;smooth(diff(rec_cycle.Altitude_y)) ./ smooth(diff(rec_cycle.distance_m))]); % gradient
P_motor_cycle_W=(rec_cycle.ActualEngPercentTorque____./100.*rec_cycle.EngReferenceTorque__Nm_.*rec_cycle.EngSpeed__RPM_*pi/30); % Motor Power


figure(1); 
title('$\kappa$', 'Interpreter', 'latex'); 
legend show
hold on; 

figure(2); 
title('Power', 'Interpreter', 'latex'); 
legend show
hold on;

figure(3); 
title('PTO Power', 'Interpreter', 'latex'); 
legend show
hold on; 

for i = CI
    tire_r(3) = i;
    [k, rho] = tire_model(VEH.Fwr_kN, s, tire_r); % Tire model
    
    % Calculate power
    P_Driving_W = cos(theta) * VEH.Fwr_kN * 1000 .* (k + rho) * (2+2*(1-split_r_f)/split_r_f) .* ...
                  rec_cycle.FrontAxleSpeed__km_h_ / 3.6;

    % Sort Slip
    [s_sorted, indices] = sort(s);
    
    % Plot in Figure 1
    figure(1);
    plot(s_sorted, k(indices), 'DisplayName', ['CI =', num2str(i)]);
    xlim([0, 0.3]);  
    xlabel('Schlupf');
    ylabel('$\kappa$', 'Interpreter', 'latex');
    
    
    % Plot in Figure 2
    figure(2);
    plot(rec_cycle.distance_m, P_Driving_W ./ 1000, 'DisplayName', ['Driving Power, CI =', num2str(i)]);
    xlabel('Distanz [m]');
    ylabel('P_{Driving} [kW]');

    figure(3); plot(rec_cycle.distance_m, (P_motor_cycle_W./1000 - 5- P_Driving_W ./ 1000 *1/0.85)*0.95, 'DisplayName', ['PTO Power CI =', num2str(i)]); 
    xlabel('Distanz [m]');
    ylabel('Power[kW]');
   
end
figure(2);
plot(rec_cycle.distance_m, P_motor_cycle_W./1000 , '-k', 'DisplayName', 'Motor power'); 

figure(1);
plot(sl./100,2.205 * 10^-6 .* sl.^3 - 4.206 * 10^-4 .* sl.^2 + 0.02591 .* sl + 0.005)

figure(2);
plot()