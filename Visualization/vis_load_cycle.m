function []=vis_load_cycle(cycle, operation)
figure
plot(cycle.force/1000)
xlabel('Time in s');
ylabel('Force in kN');
%title('Implement draft force of ' + string(operation))
grid on

figure
plot(cycle.power)
xlabel('Time in s');
ylabel('Power in kW');
title('Necessary power of ' + string(operation))
grid on
% figure
% plot(cycle.power/45 *100)
% xlabel('Time in s');
% ylabel('Power in %');
% title('Percentage of maximum power of ' + string(operation))
% grid on


figure
plot(cycle.speed)
xlabel('Time in s');
ylabel('Speed in km/h');
%title('Implement speed of ' + string(operation))
grid on

if length(fieldnames(cycle)) > 4
    figure
    plot(cycle.PTO_power)
    xlabel('Time in s');
    ylabel('PTO power in kW');
    title('Necessary PTO power of ' + string(operation))
    grid on
    
    figure
    plot(cycle.PTO_torque)
    xlabel('Time in s');
    ylabel('PTO torque in Nm');
    title('Necessary PTO torque at ' + string(round(mean(cycle.PTO_speed))) + ' rpm of ' + string(operation))
    grid on
    
    figure
    plot(cycle.PTO_speed)
    xlabel('Time in s');
    ylabel('PTO speed in rpm');
    title('Necessary PTO speed of' + string(operation))
    grid on
    
    figure
    plot(cycle.power)
    hold on
    plot(cycle.PTO_power)
    hold on
    plot(cycle.power - cycle.PTO_power)
    xlabel('Time in s');
    ylabel('Power in kW');
    title('Implement power demand of ' + string(operation))
    grid on
    legend('Overall power', 'PTO power', 'Traction power')
end
end