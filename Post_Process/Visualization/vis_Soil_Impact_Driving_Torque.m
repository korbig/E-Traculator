%% Plot Impact of CI
filename = '314_Sowing.csv'; 
% Read the CSV file into a table
rec_cycle = readtable(filename);

rear_axle_load = 0.6;  % Value based on Fendt 718 Vario from Ettl (Axle load derived from DLG Test Fendt 724 Vario)
tau = 1.41/1.81;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
% split_r_f = ((1- rear_axle_load) / (rear_axle_load) * tau + 1)^(-1); % Split load, Mailhammer
split_r_f=4060/6380; % Measurement

CI= [450]; % Soil
VEH.m_kg=6380; %mass
VEH.lead_fw=1.0369; % lead of front wheels 2.58% (Matteti)
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; %
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000;

% Tire Soil Parameters
CI_f=450; % Firm, Stubble at springtime Renius S.31
tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN); %Front Tire
CI_r=CI_f*(1+1.8*exp(-0.11*tire_f(6))); % Multi Pass Brixius

tire_r=VF650I60R38(CI_r); %Rear Tire

% tire_r=Rear_420I85R30(400); %Rear Tire
% tire_f=Front_320I85R20(400); %Front Tire

%Slip
s_f= movmean(slip(smooth(rec_cycle.FrontAxleSpeed__km_h_./3.6),smooth(rec_cycle.SpeedOverGround__m_s_)),100); %slip
s_f(s_f>1)=1;
s_f(s_f<0)=0;

s_r= movmean(slip(smooth(rec_cycle.FrontAxleSpeed__km_h_./3.6./VEH.lead_fw),smooth(rec_cycle.SpeedOverGround__m_s_)),100); %slip
s_r(s_r>1)=1;
s_r(s_r<0)=0;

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

for i = 1:length(CI)
    tire_f(3) = CI(i);
    % tire_f(3) = CI(i);
    tire_r(3)=CI*(1+1.8*exp(-0.11*tire_f(6))); %Multi-pass

    [kr, rhor] = tire_model(VEH.Fwr_kN, s_r, tire_r); % Tire model
    [kf, rhof] = tire_model(VEH.Fwf_kN, s_f, tire_f); % Tire model
    
    % Calculate power
    P_Driving_W = cos(theta) * 1000 *2.* (VEH.Fwr_kN*(kr + rhor)+VEH.Fwf_kN*(kf+rhof)) .* (rec_cycle.FrontAxleSpeed__km_h_ ./ 3.6);
    
    % Sort Slip
    [s_sorted_f, indices_f] = sort(s_f);
    [s_sorted_r, indices_r] = sort(s_r);

    % Plot in Figure 1
    figure(1);
    plot(s_sorted_f, kf(indices_f), 'DisplayName', ['fw, CI =', num2str(CI(i))]);
    plot(s_sorted_r, kr(indices_r), 'DisplayName', ['rw, CI =', num2str(CI(i))]);
    xlim([0, 0.3]); ylim([0 1])
    xlabel('Slip');
    ylabel('$\kappa$', 'Interpreter', 'latex');
    
    % Plot in Figure 2
    figure(2);
    plot(rec_cycle.distance_m, P_Driving_W ./ 1000, 'DisplayName', ['Driving Power, CI =', num2str(CI(i))]);
    xlabel('Distanz [m]'); xlim([1000,2000])
    ylabel('P_{Driving} [kW]');
    
    P_PTO_kW=movmean((P_motor_cycle_W./1000 - 4.5 - P_Driving_W ./ 1000 *1/0.76)*0.95,20); % PTO Power
    P_PTO_kW(P_PTO_kW<0)=0;
    figure(3); plot(rec_cycle.distance_m, P_PTO_kW, 'DisplayName', ['PTO Power CI =', num2str(CI(i))]); 
    xlabel('Distanz [m]'); xlim([2000,3000])
    ylabel('Power[kW]');
   
end
sl=linspace(0,20,length(rec_cycle.distance_m))';
figure(2);
plot(rec_cycle.distance_m, P_motor_cycle_W./1000 , '-k', 'DisplayName', 'Motor power'); 
plot(rec_cycle.distance_m,(2.205 * 10^-6 .* (s_f*100).^3 - 4.206 * 10^-4 .* (s_f*100).^2 + 0.02591 .* (s_f*100) + 0.005).*cos(theta) * VEH.Fwr_kN *(2+2*(1-split_r_f)/split_r_f) .* rec_cycle.FrontAxleSpeed__km_h_ / 3.6,'DisplayName', ['Lukas Driving Power']);
figure(1);
plot(sl./100,2.205 * 10^-6 .* sl.^3 - 4.206 * 10^-4 .* sl.^2 + 0.02591 .* sl + 0.005,'DisplayName', ['Lukas Slip Curve'])

figure(3)
plot(rec_cycle.distance_m, P_motor_cycle_W./1000 * 0.159, 'DisplayName', ['Mailhammer PTO']);