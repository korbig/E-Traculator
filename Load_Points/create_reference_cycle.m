% Load data
PowerHarrow = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\PowerHarrow_ftm.mat').cycle;
Fertilizing = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Fertilizing_ftm.mat').cycle;
Seeder = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Seeder_ftm.mat').cycle;
Mower = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Mower_cycle.mat').cycle;
Transport = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Transport_ftm.mat').cycle;

% Select representative phase of each cycle
fields = fieldnames(Transport); % Get all field names of the struct

for i = 1:length(fields)
    Transport.(fields{i}) = Transport.(fields{i})(1001:end, :); % Keep data from index 1001 onwards
end

for i = 1:length(fields)
    Mower.(fields{i}) = Mower.(fields{i})(200:end, :);
end

for i = 1:length(fields)
    PowerHarrow.(fields{i}) = PowerHarrow.(fields{i})(5000:end, :);
end

for i = 1:length(fields)
    Seeder.(fields{i}) = Seeder.(fields{i})(10000:end, :);
end

for i = 1:length(fields)
    Fertilizing.(fields{i}) = Fertilizing.(fields{i})(10000:end, :);
end



% Time shares in percentage
timeShare = struct('Tillage', 16, 'Fertilizing', 24, 'Seeding', 21.33, ...
                   'Mowing', 20, 'Transport', 18.67);

%Samples 1 to 800: PowerHarrow
%Samples 801 to 1733: Transport
%Samples 1734 to 2933: Fertilizing
%Samples 2934 to 4000: Seeding
%Samples 4001 to 5000: Mowing


% Convert percentages to proportions
timeProportions = structfun(@(x) x / 100, timeShare, 'UniformOutput', true);

% Number of samples for the reference cycle (choose desired length, e.g., 5000)
numSamples = 5000;

% Manually calculate the number of samples to take from each cycle
numSamplesPerOperation.PowerHarrow = round(timeProportions(1) * numSamples);
numSamplesPerOperation.Fertilizing = round(timeProportions(2) * numSamples);
numSamplesPerOperation.Seeding = round(timeProportions(3) * numSamples);
numSamplesPerOperation.Mowing = round(timeProportions(4) * numSamples);
numSamplesPerOperation.Transport = round(timeProportions(5) * numSamples);

% Initialize reference cycle struct
ReferenceCycle = struct('speed', [], 'power', [], 'PTO_speed', [], ...
                        'PTO_power', [], 'PTO_torque', [], 'traction_power', [], 'force', []);

% Concatenate data from each operation proportionally
ReferenceCycle.speed = [
    PowerHarrow.speed(1:numSamplesPerOperation.PowerHarrow)
    Transport.speed(1:numSamplesPerOperation.Transport);
    Fertilizing.speed(1:numSamplesPerOperation.Fertilizing);
    Seeder.speed(1:numSamplesPerOperation.Seeding);
    Mower.speed(1:numSamplesPerOperation.Mowing);
];



ReferenceCycle.power = [
    PowerHarrow.power(1:numSamplesPerOperation.PowerHarrow)
    Transport.power(1:numSamplesPerOperation.Transport);
    Fertilizing.power(1:numSamplesPerOperation.Fertilizing);
    Seeder.power(1:numSamplesPerOperation.Seeding);
    Mower.power(1:numSamplesPerOperation.Mowing);
];

ReferenceCycle.PTO_speed = [
    PowerHarrow.PTO_speed(1:numSamplesPerOperation.PowerHarrow)
    Transport.PTO_speed(1:numSamplesPerOperation.Transport);
    Fertilizing.PTO_speed(1:numSamplesPerOperation.Fertilizing);
    Seeder.PTO_speed(1:numSamplesPerOperation.Seeding);
    Mower.PTO_speed(1:numSamplesPerOperation.Mowing);
];

ReferenceCycle.PTO_power = [
    PowerHarrow.PTO_power(1:numSamplesPerOperation.PowerHarrow)
    Transport.PTO_power(1:numSamplesPerOperation.Transport);
    Fertilizing.PTO_power(1:numSamplesPerOperation.Fertilizing);
    Seeder.PTO_power(1:numSamplesPerOperation.Seeding);
    Mower.PTO_power(1:numSamplesPerOperation.Mowing);
];

ReferenceCycle.PTO_torque = [
    PowerHarrow.PTO_torque(1:numSamplesPerOperation.PowerHarrow)
    Transport.PTO_torque(1:numSamplesPerOperation.Transport);
    Fertilizing.PTO_torque(1:numSamplesPerOperation.Fertilizing);
    Seeder.PTO_torque(1:numSamplesPerOperation.Seeding);
    Mower.PTO_torque(1:numSamplesPerOperation.Mowing);
];

ReferenceCycle.traction_power = [
    PowerHarrow.traction_power(1:numSamplesPerOperation.PowerHarrow)
    Transport.traction_power(1:numSamplesPerOperation.Transport);
    Fertilizing.traction_power(1:numSamplesPerOperation.Fertilizing);
    Seeder.traction_power(1:numSamplesPerOperation.Seeding);
    Mower.traction_power(1:numSamplesPerOperation.Mowing);
];

ReferenceCycle.force = [
    PowerHarrow.force(1:numSamplesPerOperation.PowerHarrow)
    Transport.force(1:numSamplesPerOperation.Transport);
    Fertilizing.force(1:numSamplesPerOperation.Fertilizing);
    Seeder.force(1:numSamplesPerOperation.Seeding);
    Mower.force(1:numSamplesPerOperation.Mowing);
];
