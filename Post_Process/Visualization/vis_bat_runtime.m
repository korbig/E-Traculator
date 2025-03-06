%% Visualize Run Time of 100 kWh Battery
%% Figure Setup
Corporate_design_colors;
load("colormap_VWteardown_final.mat");
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green};
markers = {'*', 'd','o', 's', 'x'};
figure(1); hold on; 
%% Plot
velocity=[0.8, 1, 1.2];
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW"];%,"ReferenceCycle_Transport_110_kW"];
Bat_size_kWh=100;
%% Reference Cycle
Opt_Config_RC_2402
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    Prod=0;
    for i=1:length(Operation)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        E(i)=integral_E;
        t(i)=lds.time_s(end);
        A(i)=Area_ha;
    end
    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(5.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
Opt_Config_1G_2602
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    for i=1:length(Operation)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        E(i)=integral_E;
        t(i)=lds.time_s(end);
        A(i)=Area_ha;
    end
    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(5.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
Opt_Config_CM_0303
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    for i=1:length(Operation)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        E(i)=integral_E;
        t(i)=lds.time_s(end);
        A(i)=Area_ha;
    end
    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(6.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');

%% Mowing
Opt_Config_RC_2402
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    Prod=0;

    operation=Operation(1);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(1.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
Opt_Config_1G_2602
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);

    operation=Operation(1);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(1.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
Opt_Config_CM_0303
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);

    operation=Operation(1);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(2.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
%% Seeding
Opt_Config_RC_2402
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    Prod=0;

    operation=Operation(2);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(2.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
Opt_Config_1G_2602
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);

    operation=Operation(2);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(2.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
Opt_Config_CM_0303
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);

    operation=Operation(2);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(3.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
%% Disc Harrow
Opt_Config_RC_2402
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    Prod=0;

    operation=Operation(3);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(3.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
Opt_Config_1G_2602
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);

    operation=Operation(3);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(3.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
Opt_Config_CM_0303
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);

    operation=Operation(3);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(4.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
%% Fertilize
Opt_Config_RC_2402
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    Prod=0;

    operation=Operation(4);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(4.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
Opt_Config_1G_2602
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);

    operation=Operation(4);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(4.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
Opt_Config_CM_0303
Runtime=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);

    operation=Operation(4);
    Single_Calculation;
    vel_factor=velocity(k);
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    E(i)=integral_E;
    t(i)=lds.time_s(end);
    A(i)=Area_ha;

    Prod=sum(E)/sum(A);
    A_100(k)=Bat_size_kWh/Prod;
    Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
    E
end
disp(A_100)
errorbar(5.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
         'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
%% Figure setting 
s1=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
s2=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
s3=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
ylabel('Battery Runtime in h'); box on 
xlim([1 7])
xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilize','All Field Work',' '});
legend([s1,s2,s3],'Axle Near, One Gear', 'Axle Near, Two Gear', 'Central Motor, One Gear', 'Location', 'southoutside')
% print(fig, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250305_Battery_Runtime.svg', '-dsvg');
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250306_Battery_Runtime.pdf', 'ContentType', 'vector','Resolution', 300)