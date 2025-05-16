%% Plot energy losses
%Settings
clear
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
figure(1); hold on; box on
%% plot
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Config=["Opt_Config_2G_1604","Opt_Config_CM_2G_2003"];
colors=hex2rgb({prim_black,akz_orange,prim_blue,akz_green,sek_grey_middle,akz_beige});
for c = 1:length(Config)
    eval(Config(c)) % Konfigurationsdaten laden
    E_DT=[];
    E_PTO=[];
    E_Aux=[];
    E_RR=[];
    E_Draft=[];
    E_Air=[];
    v_veh=[];
    for i = 1:length(Operation)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=1;
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        E_DT=[E_DT;trapz(lds.time_s, lds.motor_load_f.P(:).*(1-lds.mot_load_f_eff)+lds.motor_load_r.P(:).*(1-lds.mot_load_r_eff))/3600];
        E_PTO=[E_PTO;PTO_Energy_kWh];
        E_Aux=[E_Aux;integral_E*0.137];
        E_RR=[E_RR;trapz(lds.time_s,lds.F_roll_N.*lds.v_COG_mIs/1000)./3600];
        E_Draft=[E_Draft;trapz(lds.time_s,lds.F_RearDraft_N.*lds.v_COG_mIs/1000)./3600];
        E_Air=[E_Air;trapz(lds.time_s,lds.F_air_N.*lds.v_COG_mIs/1000)./3600];
    end
    data=[sum(E_DT),sum(E_RR),sum(E_Air),sum(E_Draft),sum(E_PTO),sum(E_Aux)]
    h=bar(c,data,'stacked','BarWidth', 0.4)
    for i = 1:numel(h)
        h(i).FaceColor = colors(i,:);
    end
end
xticks([1 2 ]);
xticklabels({'AN', 'CM'});
legend('Drivetrain losses','Rolling resistance losses','Air resistance losses', 'Rear draft work','PTO work','AUX work','Location', 'southoutside')
ylabel('Energy in kWh')
ylim([0 10])
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250508_losses.pdf', 'ContentType', 'vector','Resolution', 300)