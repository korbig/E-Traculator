%% Calcultate Energy and Efficiencies from different Variants. 
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
% Operation=["ReferenceCycle_Transport_110_kW"];

Config=["Opt_Config_1G_1604","Opt_Config_2G_1604","Opt_Config_CM_1G_2405","Opt_Config_CM_2G_2405"];
% Config=["Opt_Config_CM_2G_2405","fix_design_250526"];
% Config=["Opt_Config_CM_1G_2405","Opt_Config_CM_2G_2405"];
% Config=["fix_design_250526"];
% filter=10000; % Filter Results 
%Init Variables
eta=zeros(length(Config),1);
eta_res=zeros(length(Config),1);
eta_tot=zeros(length(Config),1);
eta_TE=zeros(length(Config),1);
mean_eta_r_T=zeros(length(Config),1);
mean_eta_f_T=zeros(length(Config),1);
mean_eta_tot_T=zeros(length(Config),1);
eta_DT=zeros(length(Config),1);
Energy=zeros(length(Config),1);
Energy_tot=zeros(length(Config),1);
for c=1:length(Config)
    eval(Config(c))
    E=zeros(length(Operation),1);
    E_w=zeros(length(Operation),1);
    E_t=zeros(length(Operation),1);
    E_COG=zeros(length(Operation),1);
    E_work=zeros(length(Operation),1);
    eta_r_T=[];
    eta_f_T=[];
    eta_DT_r=[];
    eta_DT_f=[];
    P_m_r=[];
    P_m_f=[];
    P_r=[];
    P_f=[];
    T_r=[];
    T_CM=[];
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
            E_work(i)=trapz(lds.time_s,lds.F_work_N.*lds.v_COG_mIs./1000)./3600;
            eta_r_T=[eta_r_T; lds.eta_r_T]; % append cycle data
            eta_f_T=[eta_f_T; lds.eta_f_T];
            eta_DT_r=[eta_DT_r; lds.mot_load_r_eff];
            eta_DT_f=[eta_DT_f; lds.mot_load_f_eff];
            P_m_r=[P_m_r; lds.motor_load_r.P(:)];
            P_m_f=[P_m_f; lds.motor_load_f.P(:)];
            P_r=[P_r ;lds.P_r_load_kW];
            P_f=[P_f ;lds.P_f_load_kW];
            T_r=[T_r;lds.T_r_load];
            if motor_design==0; T_CM=[T_CM;lds.T_CM_load]; end
            n_r=[n_r;lds.n_r_load];
        end
    filter=1000;
    if motor_design==0; 
        eff_map_r=eff_map; 
        T_r=T_CM; 
    end
    vis_DT_load(TM_r, motor_r, n_r(1:filter:end), T_r(1:filter:end), eff_map_r, 'rear', Config(c)); ylim([0 inf]) % plot eff map 
    eta(c)=sum(E_w)/sum(E) % calc eff
    eta_DT(c)=sum(E_w)/sum(E_motor_trac_kWh);
    eta_res(c)=sum(E_COG)/sum(E)
    eta_tot(c)=sum(E_work)/sum(E)
    eta_TE(c)=sum(E_work)/sum(E_w)
    mean_eta_r_T(c)=sum(eta_r_T.*P_r)/sum(P_r) % calc eff traction
    mean_eta_f_T(c)=sum(eta_f_T.*P_f)/sum(P_f)
    mean_eta_tot_T(c)=sum(eta_f_T.*P_f+eta_r_T.*P_r)/sum(P_f+P_r)
    Energy(c)=sum(E)
    Energy_tot(c)=sum(E_t)
end
%exportgraphics(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250605_LP_AN_1G.pdf', 'ContentType', 'vector','Resolution', 300)