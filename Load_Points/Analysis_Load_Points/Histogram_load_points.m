
all_cycles.speed = [];
all_cycles.force = [];
all_cycles.power = [];
all_cycles.traction_power = [];
%all_cycles.PTO_torque = [];

operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
%operation = ["Mower", "PowerHarrow", "Seeder"];
for cyc = 1:length(operation)  
    [cycle] = load_cycle(operation(cyc));  % for all cycles
    all_cycles.speed = [all_cycles.speed, cycle.speed'];
    all_cycles.force = [all_cycles.force, cycle.force'/1000];
    all_cycles.power = [all_cycles.power, cycle.power'];
    all_cycles.traction_power = [all_cycles.traction_power, cycle.traction_power'];
    %all_cycles.PTO_torque = [all_cycles.PTO_torque, cycle.PTO_torque'];
end

numBins = 40;
edg_speed = linspace(0, 40, numBins);
edg_force = linspace(0, 35, numBins);
edg_power = linspace(0, 50, numBins);
edg_traction_power = linspace(0, 50, numBins);

h_speed = histogram(all_cycles.speed, edg_speed);
frq_speed = h_speed.Values;
frq_speed(1) = 0;
h_force = histogram(all_cycles.force, edg_force);
frq_force = h_force.Values;
frq_force(1) = 0;
h_power = histogram(all_cycles.power, edg_power);
frq_power = h_power.Values;
frq_power(1) = 0;
h_traction_power = histogram(all_cycles.traction_power, edg_traction_power);
frq_traction_power = h_traction_power.Values;
frq_traction_power(1) = 0;

figure
bar(linspace(0,40,numBins-1), frq_speed)
xlabel('Tractor speed in km/h')
ylabel('Frequency')
figure
bar(linspace(0,35,numBins-1), frq_force)
xlabel('Force in kN')
ylabel('Frequency')
figure
bar(linspace(0,50,numBins-1), frq_power)
xlabel('Power in kW')
ylabel('Frequency')
figure
bar(linspace(0,50,numBins-1), frq_traction_power)
xlabel('Traction power in kW')
ylabel('Frequency')


%% PTO torque
% edg_PTO_torque = linspace(0, 320, numBins);
% h_PTO_torque = histogram(all_cycles.PTO_torque, edg_PTO_torque);
% frq_PTO_torque = h_PTO_torque.Values;
% frq_PTO_torque(1) = 0;
% figure
% bar(linspace(0,320,numBins-1), frq_PTO_torque)
% xlabel('PTO torque in Nm')
% ylabel('Frequency')


% X(:,1) = all_cycles.speed;
% X(:,2) = all_cycles.force;
% edges = {edg_speed' edg_force'};
% h = hist3(X, 'Edges', edges);
% h(1,1) = 0;
% h(1,1) = max(max(h));
% % h = log(h);
% % h(h == -Inf) = 0;
% figure
% contourf(edg_speed, edg_force, h)
% hold on
% %scatter(X(:,1), X(:,2), 'k')