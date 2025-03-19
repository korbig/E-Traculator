%% Calcultate Energy and Efficiencies from different Variants. 
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Config=["Opt_Config_1G_1003","Opt_Config_2G_1103","Opt_Config_CM_1G_1003","Opt_Config_CM_2G_1103"];
filter=10000; % Filter Results 
%Init Variables
eta=zeros(length(Config),1);
eta_tot=zeros(length(Config),1);
mean_eta_r_T=zeros(length(Config),1);
mean_eta_f_T=zeros(length(Config),1);
Energy=zeros(length(Config),1);
Energy_tot=zeros(length(Config),1);
for c=1:length(Config)
    eval(Config(c))
    E=zeros(length(Operation),1);
    E_w=zeros(length(Operation),1);
    E_t=zeros(length(Operation),1);
    E_COG=zeros(length(Operation),1);
    eta_r_T=[];
    eta_f_T=[];
    P_r=[];
    P_f=[];
    T_r=[];
    n_r=[];
        for i=1:length(Operation)
            operation=Operation(i);
            Single_Calculation;
            vel_factor=1;
            Longitudinal_init;
            out=sim('Longitudinal_sim.slx');
            LDS_PostP; clear out
            E(i)=E_motor_trac_kWh;
            E_t(i)=integral_E;
            E_w(i)=lds.E_wheels_kWh ;
            E_COG(i)=trapz(lds.time_s,lds.sum_F_res_N.*lds.v_COG_mIs./1000)./3600;
            eta_r_T=[eta_r_T; lds.eta_r_T]; % append cycle data
            eta_f_T=[eta_f_T; lds.eta_f_T];
            P_r=[P_r ;lds.P_r_load_kW];
            P_f=[P_f ;lds.P_f_load_kW];
            T_r=[T_r;lds.T_r_load];
            n_r=[n_r;lds.n_r_load];
        end
    vis_DT_load(TM_r, motor_r, n_r(1:filter:end), T_r(1:filter:end), eff_map_r, 'rear', Config(c)); ylim([0 inf]) % plot eff map 
    eta(c)=sum(E_w)/sum(E) % calc eff
    eta_tot(c)=sum(E_COG)/sum(E)
    mean_eta_r_T(c)=sum(eta_r_T.*P_r)/sum(P_r) % calc eff traction
    mean_eta_f_T(c)=sum(eta_f_T.*P_f)/sum(P_f)
    Energy(c)=sum(E)
    Energy_tot(c)=sum(E_t)
end
