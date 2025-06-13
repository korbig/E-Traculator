%% Visualize Run Time of 100 kWh Battery
%% Figure Setup
Corporate_design_colors;
load("colormap_VWteardown_final.mat");
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 8]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
markers = {'*', 'd','o', 's', 'x'};
figure(1); hold on; 
%% Plot
velocity=[0.8, 1, 1.2];
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Bat_size_kWh=100;
%% Reference Cycle
Opt_Config_2G_1604
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=2:2%1:length(velocity)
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
% errorbar(6.9, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'o');
% plot(6.9*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{3},'LineWidth', 3)
scatter(7,Runtime(2),'Marker','o','MarkerEdgeColor',col{3})
% yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

% Opt_Config_1G_1604
% Runtime=zeros(length(velocity),1);
% for k=2:2%1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     A=zeros(length(Operation),1);
%     for i=1:length(Operation)
%         operation=Operation(i);
%         Single_Calculation;
%         vel_factor=velocity(k);
%         Longitudinal_init;
%         out=sim('Longitudinal_sim.slx');
%         LDS_PostP; clear out
%         E(i)=integral_E;
%         t(i)=lds.time_s(end);
%         A(i)=Area_ha;
%     end
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
% end
% disp(A_100)
% % errorbar(6.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
% % errorbar(6.7, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'o');
% % plot(6.7*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{1},'LineWidth', 3)
% scatter(6.7,Runtime(2),'Marker','o','MarkerEdgeColor',col{1})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_1G_2405
% Runtime=zeros(length(velocity),1);
% for k=2:2%1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     for i=1:length(Operation)
%         operation=Operation(i);
%         Single_Calculation;
%         vel_factor=velocity(k);
%         Longitudinal_init;
%         out=sim('Longitudinal_sim.slx');
%         LDS_PostP; clear out
%         E(i)=integral_E;
%         t(i)=lds.time_s(end);
%         A(i)=Area_ha;
%     end
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
% end
% disp(A_100)
% % errorbar(7.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
% % errorbar(7.1, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'o');
% % plot(7.1*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{4},'LineWidth', 3)
% scatter(7.1,Runtime(2),'Marker','o','MarkerEdgeColor',col{4})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_2G_2405
% Runtime=zeros(length(velocity),1);
% for k=2:2%1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     for i=1:length(Operation)
%         operation=Operation(i);
%         Single_Calculation;
%         vel_factor=velocity(k);
%         Longitudinal_init;
%         out=sim('Longitudinal_sim.slx');
%         LDS_PostP; clear out
%         E(i)=integral_E;
%         t(i)=lds.time_s(end);
%         A(i)=Area_ha;
%     end
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
% end
% disp(A_100)
% % errorbar(7.3, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'none');
% % errorbar(7.3, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'o');
% % plot(7.3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{5},'LineWidth', 3)
% scatter(7.3,Runtime(2),'Marker','o','MarkerEdgeColor',col{5})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
%% Mowing
Opt_Config_2G_1604
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
throttle=zeros(length(velocity),1);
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
    throttle(k)=mean(lds.throttle(lds.throttle>0));
end
disp(A_100)
throttle
% errorbar(1.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
% errorbar(1.9, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'o');
plot(2*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{3},'LineWidth', 3)
scatter(2,Runtime(2),'Marker','o','MarkerEdgeColor',col{3})
% yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

% Opt_Config_1G_1604
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     A=zeros(length(Operation),1);
% 
%     operation=Operation(1);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(1.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
% % errorbar(1.7, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'o');
% plot(1.7*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{1},'LineWidth', 3)
% scatter(1.7,Runtime(2),'Marker','o','MarkerEdgeColor',col{1})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_1G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(1);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(2.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
% % errorbar(2.1, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'o');
% plot(2.1*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{4},'LineWidth', 3)
% scatter(2.1,Runtime(2),'Marker','o','MarkerEdgeColor',col{4})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_2G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(1);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(2.3, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'none');
% % errorbar(2.3, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'o');
% plot(2.3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{5},'LineWidth', 3)
% scatter(2.3,Runtime(2),'Marker','o','MarkerEdgeColor',col{5})
%  yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

%% Seeding
Opt_Config_2G_1604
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
    throttle(k)=mean(lds.throttle(lds.throttle>0));
end
disp(A_100)
throttle
% errorbar(2.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
% errorbar(2.9, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'o');
plot(3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{3},'LineWidth', 3)
scatter(3,Runtime(2),'Marker','o','MarkerEdgeColor',col{3})
% yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

% Opt_Config_1G_1604
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     A=zeros(length(Operation),1);
% 
%     operation=Operation(2);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(2.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
% % errorbar(2.7, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'o');
% plot(2.7*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{1},'LineWidth', 3)
% scatter(2.7,Runtime(2),'Marker','o','MarkerEdgeColor',col{1})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_1G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(2);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(3.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
% % errorbar(3.1, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'o');
% plot(3.1*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{4},'LineWidth', 3)
% scatter(3.1,Runtime(2),'Marker','o','MarkerEdgeColor',col{4})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_2G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(2);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(3.3, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'none');
% % errorbar(3.3, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'o');
% plot(3.3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{5},'LineWidth', 3)
% scatter(3.3,Runtime(2),'Marker','o','MarkerEdgeColor',col{5})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
%% Disc Harrow
Opt_Config_2G_1604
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
    throttle(k)=mean(lds.throttle(lds.throttle>0));
end
disp(A_100)
throttle
% errorbar(3.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
% errorbar(3.9, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'o');
plot(4*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{3},'LineWidth', 3)
scatter(4,Runtime(2),'Marker','o','MarkerEdgeColor',col{3})
% yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

% Opt_Config_1G_1604
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     A=zeros(length(Operation),1);
% 
%     operation=Operation(3);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(3.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
% % errorbar(3.7, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'o');
% plot(3.7*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{1},'LineWidth', 3)
% scatter(3.7,Runtime(2),'Marker','o','MarkerEdgeColor',col{1})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_1G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(3);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(4.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
% % errorbar(4.1, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'o');
% plot(4.1*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{4},'LineWidth', 3)
% scatter(4.1,Runtime(2),'Marker','o','MarkerEdgeColor',col{4})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_2G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(3);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(4.3, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'none');
% % errorbar(4.3, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'o');
% plot(4.3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{5},'LineWidth', 3)
% scatter(4.3,Runtime(2),'Marker','o','MarkerEdgeColor',col{5})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
%% Fertilize
Opt_Config_2G_1604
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
    throttle(k)=mean(lds.throttle(lds.throttle>0));
end
disp(A_100)
throttle
% errorbar(4.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
% errorbar(4.9, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'o');
plot(5*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{3},'LineWidth', 3)
scatter(5,Runtime(2),'Marker','o','MarkerEdgeColor',col{3})
% yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

% Opt_Config_1G_1604
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     A=zeros(length(Operation),1);
% 
%     operation=Operation(4);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(4.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
% % errorbar(4.7, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'o');
% plot(4.7*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{1},'LineWidth', 3)
% scatter(4.7,Runtime(2),'Marker','o','MarkerEdgeColor',col{1})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_1G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(4);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(5.1, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'none');
% % errorbar(5.1, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'o');
% plot(5.1*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{4},'LineWidth', 3)
% scatter(5.1,Runtime(2),'Marker','o','MarkerEdgeColor',col{4})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_2G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation=Operation(4);
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(5.3, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'none');
% % errorbar(5.3, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'o');
% plot(5.3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{5},'LineWidth', 3)
% scatter(5.3,Runtime(2),'Marker','o','MarkerEdgeColor',col{5})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
%% Transport
Opt_Config_2G_1604
Runtime=zeros(length(velocity),1);
A_100=zeros(length(velocity),1);
for k=1:length(velocity)
    E=zeros(length(Operation),1);
    t=zeros(length(Operation),1);
    A=zeros(length(Operation),1);
    Prod=0;

    operation="ReferenceCycle_Transport_110_kW";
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
    throttle(k)=mean(lds.throttle(lds.throttle>0));
end
disp(A_100)
throttle
% errorbar(5.9, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'none');
% errorbar(5.9, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
%          'CapSize', 10, 'LineWidth', 1, 'Color', col{3}, 'Marker', 'o');
plot(6*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{3},'LineWidth', 3)
scatter(6,Runtime(2),'Marker','o','MarkerEdgeColor',col{3})
% yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left

% Opt_Config_1G_1604
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
%     A=zeros(length(Operation),1);
% 
%     operation="ReferenceCycle_Transport_110_kW";
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(5.7, Runtime(2), Runtime(3), Runtime(1), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'none');
% % errorbar(5.7, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{1}, 'Marker', 'o');
% plot(5.7*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{1},'LineWidth', 3)
% scatter(5.7,Runtime(2),'Marker','o','MarkerEdgeColor',col{1})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_1G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation="ReferenceCycle_Transport_110_kW";
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(6.1, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{4}, 'Marker', 'o');
% plot(6.1*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{4},'LineWidth', 3)
% scatter(6.1,Runtime(2),'Marker','o','MarkerEdgeColor',col{4})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
% 
% Opt_Config_CM_2G_2405
% Runtime=zeros(length(velocity),1);
% for k=1:length(velocity)
%     E=zeros(length(Operation),1);
%     t=zeros(length(Operation),1);
% 
%     operation="ReferenceCycle_Transport_110_kW";
%     Single_Calculation;
%     vel_factor=velocity(k);
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     E(i)=integral_E;
%     t(i)=lds.time_s(end);
%     A(i)=Area_ha;
% 
%     Prod=sum(E)/sum(A);
%     A_100(k)=Bat_size_kWh/Prod;
%     Runtime(k)=Bat_size_kWh/(sum(E)/(sum(t)/3600));
%     E
%     throttle(k)=mean(lds.throttle(lds.throttle>0));
% end
% disp(A_100)
% throttle
% % errorbar(6.3, Runtime(2), Runtime(2)-Runtime(3), Runtime(1)-Runtime(2), 'vertical', ...
% %          'CapSize', 10, 'LineWidth', 1, 'Color', col{5}, 'Marker', 'o');
% plot(6.3*ones(1,length(Runtime(Runtime>0.1))),Runtime(Runtime>0.1),'-','Color',col{5},'LineWidth', 3)
% scatter(6.3,Runtime(2),'Marker','o','MarkerEdgeColor',col{5})
% % yyaxis right; scatter(4.9, Bat_size_kWh/Runtime(2),1,'Marker','o','MarkerEdgeColor','w'); yyaxis left
%% Figure setting 
yyaxis right; ylabel('Consumption in kWh/h');ax=gca; ax.YColor = prim_black; set(gca, 'YDir', 'reverse');set(gca, 'YScale', 'log'); ylim([100/12 100/1]); yticks([10 20 30 40 50 60 70 80 90]); yyaxis left
s1=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
s2=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
s3=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
s4=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
ylabel('Battery Runtime in h'); box on 
xlim([1 8]); ylim([1 12]);
set(gca, 'YScale', 'log'); yticks([1 2 3 4 5 6 7 8 9 10 12])
xticks([1 2 3 4 5 6 7 8]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilize','Transport','Reference Cycle',' '});
% legend([s1,s2,s3,s4],'Axle Near, Two Gear', 'Central Motor, One Gear', 'Central Motor, Two Gear','Location', 'southoutside', 'NumColumns', 2)
% print(fig, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250305_Battery_Runtime.svg', '-dsvg');
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250527_Battery_Runtime.pdf', 'ContentType', 'vector','Resolution', 300)