% Function that calculates the used energy of the configuration for the
% desired working cycle

function Energy_Consumed = calculate_Energy(Topology, Motor_Type, Motor_Power_Rear, Motor_Power_Front, Number_Gears, Gearstep,Imp_width)
    %% CYCLE
close all;
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Energy=zeros(length(Operation),1);
for o=1:length(Operation)
    % Load Cycle
    % Possible cycles: Plow, Cultivator, Transport, Mower, PowerHarrow, Seeder
    %operation = 'Transport';
    %operation = "Plow";
    %operation = cyc(i);
    load(Operation(o));
    % load("Seeder_ftm.mat")
    %% Tractor configuration
    tractor_config;   
    %% Simulation parameter
    
    %% !!!
    % Definition of the desired drivetrain configuration
    timestep = 0.1;
    topo = Topology; % Drivetrain architecture: 1 motor (central motor), 2 motors (axle individual), or 4 motors (wheel individual)
    mot_type = Motor_Type;   % PSM, IM
    mot_pwr_r = Motor_Power_Rear; % Rear motor power in kW
    mot_pwr_f = Motor_Power_Front; % Front motor power in kW
    mot_pwr_central = Motor_Power_Rear; % Central motor power in kW
    n_i = Number_Gears; %number of gears
    phi = Gearstep; % gear step   
    mot_pwr_PTO = 80; % PTO power
    % Select shift mode
    shift_mode = "Hys-Area";  % Possible shift mode: "Hys-Band"; "Hys-Area"; "Minimum_shift"; 
    %% !!!
    
    %Vehicle parameter
    tau = tire_diam_f/tire_diam_r;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
    % tire_diam_r = 1.5;  % in m.   
    % tire_diam_f = tau * tire_diam_r; % in m.    
    %v_max = 50;  % in km/h
    
    % Calculate overall tractor power
    if topo == 1 
        mot_pwr = mot_pwr_central;
    else % for axle-individual and wheel-individual motors
        mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;
    end
    
    % Calculate torque distribution between front and rear 
    rear_axle_load = 0.6;  % Value based on Fendt 718 Vario from Ettl (Axle load derived from DLG Test Fendt 724 Vario)
    
    if topo == 1 % For central motor topology
        split_r_f = 1; 
        eff_diff_2WD = 1; % Only 4WD for Central Motor Architecture, for 2WD select axle near topology, as there is no difference
    end
    
    if topo == 2 || topo == 4
        if mot_pwr_f > 0  % for 4WD
            split_r_f = ((1- rear_axle_load) / (rear_axle_load) * tau + 1)^(-1); % This is a constant value that assigns ca. 2/3 of load to rear axle and 1/3 of load to front axle
            eff_diff_2WD = 1;
        else   % for 2WD
            split_r_f = 1;
            eff_diff_2WD = 1.187;  % See appendix F for more information
        end
    end


    
    % Initialize stop variables
    stop = 0;
    stop_r = 0;
    stop_f = 0;
    
    % Maximum tire speed
    n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
    n_f_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]
    
    % Calculate Wheel-hub speed and torque based on cycle
    T_r_load = split_r_f * eff_diff_2WD * cycle.force/2 * tire_diam_r/2;
    T_f_load = (1-split_r_f) * cycle.force/2 * tire_diam_f/2;
    n_r_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
    n_f_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]
    
    %% Run Simulation
    if topo == 1 % Central motor configuration
        [motor_central] = load_motor(mot_pwr_central, mot_type);
        [inverter_central] = load_inverter(mot_pwr_central, mot_type);
        [FD, TM, shift_map, eff_map] = Drivetrain_Design(motor_central, inverter_central, n_r_max, n_i, topo, phi, 'central', shift_mode);
        % Calculate drivetrain efficiency with central motor
        [motor_load, eff_DT, gear_select, stop, num_shifts, eff_DT_weighted] = Drivetrain_with_shift(T_r_load, n_r_load, FD.i, TM, topo, shift_map, timestep);
        eff_DT_max = max(max(max(TM.eff_DT))); % Max efficiency for central motor
        Energy_Consumed = motor_load.E;
    
    else % Axle-near motor or wheel-near motor configuration
    
    % Load motor maps
    [motor_r] = load_motor(mot_pwr_r, mot_type);
    
    % Design Inverter
    [inverter_r] = load_inverter(mot_pwr_r, mot_type);
    
    %Call Drivetrain Design function
    [FD_r, TM_r, shift_map_r, eff_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);
    
    %Call drivetrain function with gear shift algorithm
    [motor_load_r, eff_DT_r, gear_select_r, stop_r, num_shifts_r, eff_DT_weighted_r] = Drivetrain_with_shift(T_r_load, n_r_load, FD_r.i, TM_r, topo, shift_map_r, timestep);
    
    % Calculate front motor if 4WD architecture
    if mot_pwr_f > 0  % for 4WD
        [motor_f] = load_motor(mot_pwr_f, mot_type);
        [inverter_f] = load_inverter(mot_pwr_f, mot_type);
            if topo == 2
            % Front axle in axle individual architecture can only have one gear
            [FD_f, TM_f, shift_map_f, eff_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, 1, topo, phi, 'front', shift_mode);
        elseif topo == 4
            % Wheel individual architecture can have multiple gears
            [FD_f, TM_f, shift_map_f, eff_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, n_i, topo, phi, 'front', shift_mode);
        end
        [motor_load_f, eff_DT_f, gear_select_f, stop_f, num_shifts_f, eff_DT_weighted_f] = Drivetrain_with_shift(T_f_load, n_f_load, FD_f.i, TM_f, topo, shift_map_f, timestep);
        % Calculate maximum drivetrain efficiency (weighted efficiency for front and rear)
        eff_DT_max = (1-split_r_f) * max(max(max(TM_f.eff_DT))) + split_r_f * max(max(max(TM_r.eff_DT)));
        % Calculate drivetrain efficiency weighted with delivered Power (weighted efficiency for front and rear, 4WD)
        eff_DT_weighted = (1-split_r_f) * eff_DT_weighted_f + split_r_f * eff_DT_weighted_r;
    else   % for 2WD
        FD_f.i_diff  = 0;
        FD_f.pwr = 0; 
        [FD_f] = Final_Drive(FD_f, topo, 'front');
        stop_f = 0;
        % Calculate maximum drivetrain efficiency (only rear for 2WD)
        eff_DT_max = max(max(max(TM_r.eff_DT)));
        % Calculate drivetrain efficiency weighted with delivered Power (only rear for 2WD)
        eff_DT_weighted = eff_DT_weighted_r/eff_diff_2WD;
    end
    end
    
    %Stop current iteration if load point cannot be reached in any of the gears
    % if stop == 1 || stop_r == 1 || stop_f == 1
    %    %disp('Drivetrain configuration not possible')
    %    eff_DT_r(eff_DT_r>0)=0.01;
    %    eff_DT_f(eff_DT_f>0)=0.01;
    % end
    
    % Calculate PTO if implement needs PTO
    if length(fieldnames(cycle)) > 4
        [motor_PTO, TM_PTO, motor_load_PTO, eff_PTO] = PTO_Drivetrain(cycle.PTO_speed, cycle.PTO_torque, mot_pwr_PTO, mot_type, timestep); 
    end
    %% Longitudinal simulation
    %if stop_r == 0 || stop_f == 0 % To choose only feasible Variants from 
    operation=Operation(o);
    open_system('Longitudinal_sim'); %open simulink model
    
    % Implement width
    Imp.b=Imp_width;
    
    % Load initial variables
    Longitudinal_init; % Ensure this script loads all required variables into the workspace
    
    % Access the model workspace
    mdlWs = get_param('Longitudinal_sim', 'ModelWorkspace');
    
    % Clear existing variables in the model workspace (optional but safer)
    mdlWs.clear();
    
    % Assign variables dynamically to the model workspace
    vars = who; % List all variables in the current workspace
    for i = 1:length(vars)
        varName = vars{i};
        try
            varValue = eval(varName); % Get the variable value
            mdlWs.assignin(varName, varValue); % Assign to model workspace
        catch ME
            warning('Variable "%s" could not be assigned: %s', varName, ME.message);
        end
    end
    clear vars
    % Run the simulation
    out = sim('Longitudinal_sim');
    
    % Close the Simulink model without saving changes
    close_system('Longitudinal_sim', 0);
    % PostP
    filter=1;
    lds.motor_load_r.T(1,:)=out.mot_load_r_T_Nm(1:filter:end);
    lds.motor_load_r.T(lds.motor_load_r.T<0)=0;
    lds.motor_load_r.n(1,:)=out.mot_load_r_n_1Imin(1:filter:end);
    %General
    lds.time_s=out.time_s(1:filter:end);
    stop_s=out.stop_r(end)
    %front wheel
    lds.motor_load_f.T(1,:)=out.mot_load_f_T_Nm(1:filter:end);
    lds.motor_load_f.T(lds.motor_load_f.T<0)=0;
    lds.motor_load_f.n(1,:)=out.mot_load_f_n_1Imin(1:filter:end);
    %CM
    lds.T_r_load=out.T_r_load(1:filter:end);
    lds.T_r_load(lds.T_r_load<0)=0;
    lds.T_f_CM_load=out.T_f_CM_load(1:filter:end);
    lds.T_f_CM_load(lds.T_f_CM_load<0)=0;
    % Calculate motor power & energy at every time step
    lds.motor_load_r.P = lds.motor_load_r.T.* lds.motor_load_r.n*2*pi/(60*1000); 
    lds.motor_load_f.P = lds.motor_load_f.T.* lds.motor_load_f.n*2*pi/(60*1000); 
    % PTO_Power_kW=cycle.PTO_power(1:10:end);
    % PTO_Power_kW(isnan(PTO_Power_kW))=0;
    %% Central Motor
    if topo ==1; 
    lds.motor_load_r.P=2*(lds.T_r_load.* out.n_r_load(1:filter:end)*2*pi/(60*1000)+(1./VEH.eff_transfercase).*lds.T_f_CM_load.* out.n_f_load(1:filter:end)*2*pi/(60*1000)).*(1./out.mot_load_r_eff(1:filter:end));
    end
    %% Energy Calculation
    % E = sum(lds.mot_load_r.P  .* topo/2)/3600+sum(lds.mot_load_f.P  .* topo/2)/3600;
    integral_E = trapz(lds.time_s, lds.motor_load_r.P(:)+lds.motor_load_f.P(:))./3600 %+ sum(PTO_Power_kW)/3600
    % Area_ha=out.s_COG_m(end)*Imp.b/10000;
    clear out lds
    Simulink.sdi.clear
    % Energy_Consumed=E/Area_ha;
    Energy(o)=integral_E(end)
    %end
    %% old part
    if exist('motor_load', 'var')
        Energy_Consumed_old = motor_load.E;
    end
    
    if exist('motor_load_r', 'var')
        Energy_Consumed_old = motor_load_r.E + motor_load_f.E;
    end
    
    if stop_s == 1 
       Energy(:)=100000; %Assign Consumed Energy = 100000 if load point cannot be reached in any of the gears, Drivetrain configuration not possible
       break 
    end
end


Energy_Consumed=sum(Energy)


end


