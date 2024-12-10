
%operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
operation = ["Mower", "PowerHarrow", "Seeder"];
%symbol = ["o", "+", "*", "square", "^", "pentagram"];
symbol = ["o", "+", "square"];

figure
for cyc = 1:length(operation) 
    % Load cycle
    [cycle] = load_cycle(operation(cyc));
    
    %scatter(cycle.speed, cycle.force/1000, symbol(cyc))
    scatter(cycle.PTO_speed, cycle.PTO_torque, symbol(cyc))
    hold on
end
%xlim([0 40])
xlim([700 1200])
%xlabel('Tractor speed in km/h')
xlabel('PTO speed in rpm')
%ylabel('Implement force in kN')
ylabel('PTO torque in Nm')
legend(operation)

