function [] = vis_gears_load_at_tire(mot, TM, ratio_FD, tire_diam, Load_speed, T_load, topo, shift_map, side)
    
figure
contourf(TM.n_WH(:,end)*2*pi/60*tire_diam/2*3.6, TM.T_WH(:,1), shift_map)
hold on
for i = 1:length(TM.i)
    n = TM.n_WH(:,i) * 2*pi/60 * tire_diam/2 * 3.6;
    T = mot.T_max * topo/4 * (ratio_FD * TM.i(i));
    n(end+1) = n(end); %Goal is that Torque line ends with a vertical line at zero
    T(end+1) = 0;
    plot(n, T, 'k')
    hold on
end
scatter(Load_speed, T_load);
xlabel('Tire speed in km/h');
ylabel('Tire torque in Nm');
title('Motor curves at ' + string(side) + ' tire for different gears (' + string(mot.pwr) + ' kW)')
% title('Motor curves at ' + string(side) + ' tire for three gear transmission and all implement cycles (' + string(mot.pwr) + ' kW)')
% title('Implement cycles at tractor tires')
end