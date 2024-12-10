% Preallocate space for arrays based on expected sizes
prealloc_size = 20000;  % Change this to an appropriate value based on your needs
DB_mot_type = strings(1, prealloc_size);
DB_mot_pwr_r = zeros(1, prealloc_size);
DB_mot_pwr_f = zeros(1, prealloc_size);
DB_mot_prop_r = zeros(6, prealloc_size);
DB_mot_prop_f = zeros(6, prealloc_size);
DB_inv_prop_r = zeros(2, prealloc_size);
DB_inv_prop_f = zeros(2, prealloc_size);
DB_split_r_f = zeros(1, prealloc_size);
DB_E_r = zeros(1, prealloc_size);
DB_E_f = zeros(1, prealloc_size);
DB_eff_r = zeros(1, prealloc_size);
DB_eff_f = zeros(1, prealloc_size);
DB_num_shifts_r = zeros(1, prealloc_size);
DB_num_shifts_f = zeros(1, prealloc_size);
DB_numb_gears = zeros(1, prealloc_size);
DB_topo = zeros(1, prealloc_size);
DB_TM_prop_r = zeros(8, prealloc_size);
DB_TM_prop_f = zeros(8, prealloc_size);
DB_FD_prop_r = zeros(3, prealloc_size);
DB_FD_prop_f = zeros(3, prealloc_size);
DB_gear_ratio_r = zeros(3, prealloc_size);
DB_gear_ratio_f = zeros(3, prealloc_size);
DB_phi = zeros(1, prealloc_size);
DB_operation = strings(1, prealloc_size);
DB_shift_mode = strings(1, prealloc_size);
DB_DT_num = zeros(1, prealloc_size);
DB_eff_DT_max = zeros(1, prealloc_size);

% Initialize a counter for the preallocated arrays
index = 1;
DT_num = 1; 
%% Agricultural load cycles
operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
shift_mode = "Hys-Band";
motor_types = ["PSM", "IM"];
gear_step = 1.3 : 0.4 : 2.5;  

%% Definition of the Solution space
for mot_type = motor_types(1:2)
    for topo = 2:2:4
        for mot_pwr_r = 10:2.5:150
            for mot_pwr_f = 0:2.5:75
                mot_pwr = (mot_pwr_r + mot_pwr_f) * topo / 2;
                if mot_pwr >= 40 && mot_pwr <= 150 && mot_pwr_f <= mot_pwr_r
                    if mot_pwr < 70 || (mot_pwr >= 70 && mod(mot_pwr, 10) == 0)
                        if topo == 4 || (topo == 2 && mod(mot_pwr_r, 5) == 0 && mod(mot_pwr_f, 5) == 0)
                            for n_i = 1:3
                                for phi = gear_step
                                    if n_i > 1 || (n_i == 1 && phi == gear_step(1))

                                        %% Define & calculate vehicle parameter
                                        tau = 1.41 / 1.81;
                                        tire_diam_r = 1.5;
                                        tire_diam_f = tau * tire_diam_r;
                                        v_max = 40;
                                        rear_axle_load = 0.6;
                                        if mot_pwr_f > 0
                                            split_r_f = ((1 - rear_axle_load) / rear_axle_load * tau + 1)^(-1);
                                            eff_diff_2WD = 1;
                                        else
                                            split_r_f = 1;
                                            eff_diff_2WD = 1.187;
                                        end

                                        n_r_max = v_max * 60 / (3.6 * 2 * pi * tire_diam_r / 2);
                                        n_f_max = v_max * 60 / (3.6 * 2 * pi * tire_diam_f / 2);

                                        %% Drivetrain Design 
                                        [motor_r] = load_motor(mot_pwr_r, mot_type);
                                        [inverter_r] = load_inverter(mot_pwr_r, mot_type);
                                        [FD_r, TM_r, shift_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);

                                        if mot_pwr_f > 0
                                            [motor_f] = load_motor(mot_pwr_f, mot_type);
                                            [inverter_f] = load_inverter(mot_pwr_f, mot_type);
                                            [FD_f, TM_f, shift_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, n_i, topo, phi, 'front', shift_mode);
                                            eff_DT_max = (1 - split_r_f) * max(max(max(TM_f.eff_DT))) + split_r_f * max(max(max(TM_r.eff_DT)));
                                        else
                                            FD_f.i_diff = 0;
                                            FD_f.pwr = 0;
                                            [FD_f] = Final_Drive(FD_f, topo, 'front');
                                            eff_DT_max = max(max(max(TM_r.eff_DT)));
                                        end

                                        if isempty(DB_DT_num) == 0
                                            if DB_DT_num(end) == DT_num
                                                DT_num = DT_num + 1;
                                            end
                                        end

                                        %% Drivetrain simulation with different operations
                                        for cyc = 1:length(operation)
                                            [cycle] = load_cycle(operation(cyc));
                                            T_r_load = split_r_f * eff_diff_2WD * cycle.force / 2 * tire_diam_r / 2;
                                            T_f_load = (1 - split_r_f) * cycle.force / 2 * tire_diam_f / 2;
                                            n_r_load = cycle.speed * 60 / (3.6 * 2 * pi * tire_diam_r / 2);
                                            n_f_load = cycle.speed * 60 / (3.6 * 2 * pi * tire_diam_f / 2);

                                            [motor_load_r, eff_DT_r, gear_select_r, stop_r, num_shifts_r] = Drivetrain_with_shift(T_r_load, n_r_load, FD_r.i, TM_r, topo, shift_map_r);

                                            if mot_pwr_f > 0
                                                [motor_load_f, eff_DT_f, gear_select_f, stop_f, num_shifts_f] = Drivetrain_with_shift(T_f_load, n_f_load, FD_f.i, TM_f, topo, shift_map_f);
                                            else
                                                stop_f = 0;
                                            end

                                            if stop_r == 1 || stop_f == 1
                                                continue
                                            end

                                            %% Save Data
                                            if all(~isnan(motor_load_r.E(1))) && all(~isnan(motor_load_f.E(1)))
                                                DB_mot_type(index) = mot_type;
                                                DB_mot_pwr_r(index) = mot_pwr_r;
                                                DB_mot_pwr_f(index) = mot_pwr_f;
                                                DB_mot_prop_r(:, index) = [motor_r.pwr; motor_r.dim_m; motor_r.dim_V; motor_r.dim_L; motor_r.dim_d; motor_r.C];
                                                DB_inv_prop_r(:, index) = [inverter_r.m; inverter_r.C];
                                                DB_split_r_f(index) = split_r_f;
                                                DB_eff_r(index) = mean(eff_DT_r(eff_DT_r > 0));
                                                DB_numb_gears(index) = n_i;
                                                DB_topo(index) = topo;
                                                DB_TM_prop_r(:, index) = [TM_r.i2; TM_r.dim_m; TM_r.dim_V; TM_r.dim_L; TM_r.dim_d1; TM_r.dim_d2; TM_r.dim_x; TM_r.C];
                                                DB_FD_prop_r(:, index) = [FD_r.i; FD_r.m; FD_r.C];
                                                
                                                if n_i < 3
                                                    x = zeros(1, 3 - n_i);
                                                    TM_r_temp.i = [TM_r.i, x];
                                                    TM_f_temp.i = [TM_f.i, x];
                                                else
                                                    TM_r_temp.i = TM_r.i;
                                                    TM_f_temp.i = TM_f.i;
                                                end
                                                DB_E_r(index) = motor_load_r.E;
                                                DB_gear_ratio_r(:, index) = TM_r_temp.i';
                                                DB_num_shifts_r(index) = num_shifts_r;
                                                DB_phi(index) = phi;
                                                DB_operation(index) = operation(cyc);
                                                DB_shift_mode(index) = shift_mode;
                                                DB_DT_num(index) = DT_num;
                                                DB_eff_DT_max(index) = eff_DT_max;
                                                DB_FD_prop_f(:, index) = [FD_f.i; FD_f.m; FD_f.C];
                                                
                                                if mot_pwr_f == 0
                                                    DB_mot_prop_f(:, index) = zeros(6, 1);
                                                    DB_inv_prop_f(:, index) = zeros(2, 1);
                                                    DB_eff_f(index) = 0;
                                                    DB_TM_prop_f(:, index) = zeros(8, 1);
                                                    DB_E_f(index) = 0;
                                                    DB_gear_ratio_f(:, index) = zeros(3, 1);
                                                    DB_num_shifts_f(index) = 0;
                                                else
                                                    DB_mot_prop_f(:, index) = [motor_f.pwr; motor_f.dim_m; motor_f.dim_V; motor_f.dim_L; motor_f.dim_d; motor_f.C];
                                                    DB_inv_prop_f(:, index) = [inverter_f.m; inverter_f.C];
                                                    DB_eff_f(index) = mean(eff_DT_f(eff_DT_f > 0));
                                                    DB_TM_prop_f(:, index) = [TM_f.i2; TM_f.dim_m; TM_f.dim_V; TM_f.dim_L; TM_f.dim_d1; TM_f.dim_d2; TM_f.dim_x; TM_f.C];
                                                    DB_E_f(index) = motor_load_f.E;
                                                    DB_gear_ratio_f(:, index) = TM_f_temp.i';
                                                    DB_num_shifts_f(index) = num_shifts_f;
                                                end

                                                index = index + 1;
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

% Trim preallocated arrays to actual used size
DB_mot_type = DB_mot_type(1:index-1);
DB_mot_pwr_r = DB_mot_pwr_r(1:index-1);
DB_mot_pwr_f = DB_mot_pwr_f(1:index-1);
DB_mot_prop_r = DB_mot_prop_r(:, 1:index-1);
DB_mot_prop_f = DB_mot_prop_f(:, 1:index-1);
DB_inv_prop_r = DB_inv_prop_r(:, 1:index-1);
DB_inv_prop_f = DB_inv_prop_f(:, 1:index-1);
DB_split_r_f = DB_split_r_f(1:index-1);
DB_E_r = DB_E_r(1:index-1);
DB_E_f = DB_E_f(1:index-1);
DB_eff_r = DB_eff_r(1:index-1);
DB_eff_f = DB_eff_f(1:index-1);
DB_num_shifts_r = DB_num_shifts_r(1:index-1);
DB_num_shifts_f = DB_num_shifts_f(1:index-1);
DB_numb_gears = DB_numb_gears(1:index-1);
DB_topo = DB_topo(1:index-1);
DB_TM_prop_r = DB_TM_prop_r(:, 1:index-1);
DB_TM_prop_f = DB_TM_prop_f(:, 1:index-1);
DB_FD_prop_r = DB_FD_prop_r(:, 1:index-1);
DB_FD_prop_f = DB_FD_prop_f(:, 1:index-1);
DB_gear_ratio_r = DB_gear_ratio_r(:, 1:index-1);
DB_gear_ratio_f = DB_gear_ratio_f(:, 1:index-1);
DB_phi = DB_phi(1:index-1);
DB_operation = DB_operation(1:index-1);
DB_shift_mode = DB_shift_mode(1:index-1);
DB_DT_num = DB_DT_num(1:index-1);
DB_eff_DT_max = DB_eff_DT_max(1:index-1);