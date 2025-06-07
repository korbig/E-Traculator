% Setup 
% dont forget to set filter in PostProcess to 1000!
clear
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW",...
           "ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW",...
           "ReferenceCycle_Transport_110_kW"];
Config=["Opt_Config_1G_1604","Opt_Config_2G_1604",...
        "Opt_Config_CM_1G_2405","Opt_Config_CM_2G_2405"];
velocity=[0.8, 1, 1.2];
xls_filename = '250524_LongitudinalSim_Results.xlsx';


% Hauptschleife
for k = 1:length(velocity)
    vel_factor = velocity(k);
    
    for c = 1:length(Config)
        eval(Config(c)) % Konfigurationsdaten laden
        group_prefix = sprintf('%s_%.1fmps', Config(c), vel_factor);
        
        for i = 1:length(Operation)
            operation = Operation(i);
            
            % Simulation
            Single_Calculation;
            Longitudinal_init;
            out = sim('Longitudinal_sim.slx');
            LDS_PostP; clear out

            % Daten sammeln
            data_matrix = [lds.time_s(:), lds.dist_m(1:1000:end), lds.v_COG_mIs(:), ...
                lds.slip_r(:), lds.slip_f(:), lds.working(:), ...
                lds.kappa_r(:), lds.kappa_f(:), lds.rho_r(:), lds.rho_f(:), ...
                lds.motor_load_f.P(:), lds.motor_load_f.T(:), lds.motor_load_f.n(:), lds.mot_load_f_eff(:), ...
                lds.motor_load_r.P(:), lds.motor_load_r.T(:), lds.motor_load_r.n(:), lds.mot_load_r_eff(:), ...
                lds.gear_r(:),lds.throttle(:),  ...
                lds.T_f_load(:), lds.n_f_load(:), lds.T_r_load(:), lds.n_r_load(:), ...
                lds.sum_F_res_N(:), lds.F_work_N(:)];

            var_names = {'time_s','dist_m','v_COG_mIs','slip_r','slip_f','working',...
                         'kappa_r','kappa_f','rho_r','rho_f','Motor P_f','Motor T_f','Motor n_f','eta_f',...
                         'Motor P_r','Motor T_r','Motor n_r','eta_r','gear_r','throttle',...
                         'T_f_load','n_f_load','T_r_load','n_r_load','F_res_N','F_RearDraft_N'};

            % KPI-Zeile
            KPI_names = {'integral_E','E_motor_trac_kWh','PTO_Energy_kWh','eta_DT','eta_TE','eta_res','eta_total','field_dist_m','Prod_kwHIha'};
            KPI_values = [integral_E, E_motor_trac_kWh, PTO_Energy_kWh, lds.eta_DT,lds.eta_TE, lds.eta_res, lds.eta_total,field_dist_m,Prod_kwHIha];

            % Excel schreiben
            short_config = extractAfter(Config(c), "Opt_Config_");
            short_op = erase(extractAfter(operation, "ReferenceCycle_"), "_110_kW");
            sheetname = sprintf('Conv%s_%.1fv_factor_%s', short_config, vel_factor, short_op);
            
            % Sheetname auf 31 Zeichen begrenzen (Excel-Grenze)
            if length(sheetname) > 31
                sheetname = sheetname(1:31);
            end


            % Daten schreiben
            writecell(var_names, xls_filename, 'Sheet', sheetname, 'Range', 'A1');
            writematrix(data_matrix, xls_filename, 'Sheet', sheetname, 'Range', 'A2');
            
            % Fortschritt
            fprintf('✅ Exportiert: %s | %s | %.1f m/s\n', Config(c), operation, vel_factor);

            % KPI schreiben
            writecell(KPI_names', xls_filename, 'Sheet', sheetname, 'Range', 'AA1');
            writematrix(KPI_values', xls_filename, 'Sheet', sheetname, 'Range', 'AB1');


        end
    end
end
