% Script that runs the PTO drivetrain simulation. The solution space is
% defined and then for every drivetrain configuration a subfunction is
% called that designs the drivetrain and runs it with the specific cycle. 
% The desired cycle needs to be already in the workspace or has to be
% loaded by another function. 


% Simon Mailhammer
% 25.01.2024

%% Agricultural load cycles
% Define all cycles that should be simulated

% Possible cycles with PTO: Mower, PowerHarrow, Seeder
%operation = ["Mower", "PowerHarrow", "Seeder"];
operation = ["PowerHarrow"];
%%  Define solution space
% If this script is called from another function where the solution space
% is already defined, the following needs to be uncommented.
% Solution space

% 1. Motor type
motor_types = ["PSM", "IM"];

% 2. Motor power
% max value Power Harrow: 31 kW
% mower: 27 kW
% seeder: 8 kW
mot_pwr_PTO_min = 25;  
mot_pwr_PTO_step = 5;
mot_pwr_PTO_max = 100;

% 3. Gear ratio
% Two gears would not make sense, because the speed is between 900 to 1020 rpm
% Thus, only the PTO gear ratio is analyzed 
i_PTO_min = 0.5;  
i_PTO_step = 0.5;
i_PTO_max = 12;

%% Define empty databases
DB_PTO_DT_num = [];
DB_PTO_operation = [];
DB_PTO_C = [];
DB_PTO_m = [];
DB_PTO_E = [];
DB_PTO_eff = [];
DB_PTO_pwr = [];
DB_PTO_i = [];
DB_PTO_i2 = [];
DB_PTO_mot_type = [];

%% Run simulation for the solution space
DT_num = 1;  % initialize drivetrain counger

for mot_type = motor_types(1:2)  % variate motor type according to definition above
    for mot_pwr_PTO = mot_pwr_PTO_min : mot_pwr_PTO_step : mot_pwr_PTO_max  % Different PTO power
        for i_PTO = i_PTO_min : i_PTO_step : i_PTO_max  % Different PTO gear ratios
            for cyc = 1:length(operation) % for all cycles defined above
                % Load cycle
                [cycle] = load_cycle(operation(cyc));
                
                [TM, motor, inverter, motor_load_PTO, eff_PTO, stop] = PTO_Drivetrain(cycle.PTO_speed, cycle.PTO_torque, mot_pwr_PTO, i_PTO, mot_type);
                if stop == 1
                    continue
                end
                
                %% Safe data in Databases
                DB_PTO_DT_num = [DB_PTO_DT_num, DT_num];
                DB_PTO_operation = [DB_PTO_operation, operation(cyc)]; 
                DB_PTO_C = [DB_PTO_C, TM.C+motor.C+inverter.C];
                DB_PTO_m = [DB_PTO_m, TM.dim_m+motor.dim_m+inverter.m];
                DB_PTO_i = [DB_PTO_i, i_PTO];
                DB_PTO_i2 = [DB_PTO_i2, TM.i2];
                DB_PTO_pwr = [DB_PTO_pwr, mot_pwr_PTO];
                DB_PTO_E = [DB_PTO_E, motor_load_PTO.E];
                DB_PTO_eff = [DB_PTO_eff, mean(eff_PTO)];
                DB_PTO_mot_type = [DB_PTO_mot_type, mot_type];
            end
            if sum(DB_PTO_DT_num == DT_num) > 0  % Only count if the drivetrain really worked with at least one of the cycles
                DT_num = DT_num + 1;
            end
        end
    end
end
