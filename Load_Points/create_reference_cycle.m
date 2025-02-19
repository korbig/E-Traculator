% This script is used to load the different cycles and create a reference
% cycle from them, which contains portions of each cycle. The reference
% cycle is automatically stored.

% Load data
DiscHarrow = load('Load_Points\Disc_Harrow_ftm.mat').cycle;
Fertilizing = load('Load_Points\Fertilizer_ftm.mat').cycle;
Seeder = load('Load_Points\Seeder_ftm.mat').cycle;
Mower = load('Load_Points\Mower_ftm.mat').cycle;
Transport = load('Load_Points\Transport_ftm.mat').cycle;
powerLevel = 110; % Assign power level that determines the share of operations

% Select representative phase of each cycle
fields = fieldnames(Transport); % Get all field names of the struct

for i = 1:length(fields)
    Transport.(fields{i}) = Transport.(fields{i})(23630:end, :); 
end

for i = 1:length(fields)
    Mower.(fields{i}) = Mower.(fields{i})(5400:end, :);
end

for i = 1:length(fields)
    DiscHarrow.(fields{i}) = DiscHarrow.(fields{i})(5000:end, :);
end

for i = 1:length(fields)
    Seeder.(fields{i}) = Seeder.(fields{i})(10000:end, :);
end

for i = 1:length(fields)
    Fertilizing.(fields{i}) = Fertilizing.(fields{i})(10000:end, :);
end


switch powerLevel % Timeshares from Renius in percentage
        case 30
            timeShare = struct('Tillage', 7, 'Fertilizing', 25, 'Seeding', 26, ...
                               'Mowing', 23, 'Transport', 19);
        case 50
            timeShare = struct('Tillage', 16, 'Fertilizing', 24, 'Seeding', 21.33, ...
                               'Mowing', 20, 'Transport', 18.67);
        case 100
            timeShare = struct('Tillage', 41, 'Fertilizing', 14, 'Seeding', 11, ...
                               'Mowing', 16, 'Transport', 18);
        case 110
            timeShare = struct('Tillage', 45, 'Fertilizing', 12, 'Seeding', 10, ...
                               'Mowing', 15, 'Transport', 18);
        otherwise
            error('Power level not defined. Add values for other power levels as needed.');
end

disp(timeShare);

% Convert percentages to proportions
timeProportions = structfun(@(x) x / 100, timeShare, 'UniformOutput', true);
numSamples = 5000;

% Manually calculate the number of samples
numSamplesPerOperation.DiscHarrow = round(timeProportions(1) * numSamples);
numSamplesPerOperation.Fertilizing = round(timeProportions(2) * numSamples);
numSamplesPerOperation.Seeding = round(timeProportions(3) * numSamples);
numSamplesPerOperation.Mowing = round(timeProportions(4) * numSamples);
numSamplesPerOperation.Transport = round(timeProportions(5) * numSamples);

% Initialize reference cycle struct
cycle = struct('speed', [], 'power', [], 'PTO_speed', [], 'PTO_power', [], 'PTO_torque', [], 'traction_power', [], 'force', [], ...
               'speed_over_ground_kmh', [], 'altitude_m', [], 'distance_m', [], 'status_numeric', [], 'rear_hitch_working_numeric',  [], 'RearDraft_N', []);

% Initialize individual operation structs
DiscHarrowSegment = cycle;
FertilizingSegment = cycle;
SeederSegment = cycle;
MowerSegment = cycle;
TransportSegment = cycle;

% Extract segments for each operation
vars = fieldnames(cycle);
for v = 1:length(vars)
    varName = vars{v};
    DiscHarrowSegment.(varName) = DiscHarrow.(varName)(1:numSamplesPerOperation.DiscHarrow);
    TransportSegment.(varName) = Transport.(varName)(1:numSamplesPerOperation.Transport);
    FertilizingSegment.(varName) = Fertilizing.(varName)(1:numSamplesPerOperation.Fertilizing);
    SeederSegment.(varName) = Seeder.(varName)(1:numSamplesPerOperation.Seeding);
    MowerSegment.(varName) = Mower.(varName)(1:numSamplesPerOperation.Mowing);
end

% Concatenate data
for v = 1:length(vars)
    varName = vars{v};
    cycle.(varName) = [
        DiscHarrow.(varName)(1:numSamplesPerOperation.DiscHarrow);
        Transport.(varName)(1:numSamplesPerOperation.Transport);
        Fertilizing.(varName)(1:numSamplesPerOperation.Fertilizing);
        Seeder.(varName)(1:numSamplesPerOperation.Seeding);
        Mower.(varName)(1:numSamplesPerOperation.Mowing);
    ];
end

% Save reference cycle
filename = sprintf('Load_Points/ReferenceCycle_%d_kW.mat', powerLevel);
save (filename, 'cycle');

% Save individual segments
cycle = DiscHarrowSegment;
filename = sprintf('Load_Points/ReferenceCycle_DiscHarrow_%d_kW.mat', powerLevel);
save(filename, 'cycle');
cycle = TransportSegment;
filename = sprintf('Load_Points/ReferenceCycle_Transport_%d_kW.mat', powerLevel);
save(filename, 'cycle');
cycle = FertilizingSegment;
filename = sprintf('Load_Points/ReferenceCycle_Fertilizing_%d_kW.mat', powerLevel);
save(filename, 'cycle');
cycle = SeederSegment;
filename = sprintf('Load_Points/ReferenceCycle_Seeding_%d_kW.mat', powerLevel);
save(filename, 'cycle');
cycle = MowerSegment;
filename = sprintf('Load_Points/ReferenceCycle_Mowing_%d_kW.mat', powerLevel);
save(filename, 'cycle');