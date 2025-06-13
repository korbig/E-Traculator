%% Visualize impact of RearDraft non-linearity
%% Figure Setup
Corporate_design_colors;
set(groot, 'defaultLineLineWidth', 1.5);
set(groot, 'defaultAxesFontSize', 16);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 16);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={akz_blue_light,sek_grey_dark};
%% Drivetrain Setup
operation="ReferenceCycle_Seeding";
load(operation) 
F_measure_RearDraft_N=-cycle.RearDraft_N./1000;
v_VEH_kmIh=cycle.speed_over_ground_kmh;
s_VEH_m=cycle.distance_m-cycle.distance_m(1);
%% Implement Parameters
if operation=="ReferenceCycle_Seeding"
    A=3700;
    B=0;
    C=0;
    fi=1;
    W=3;
    D=0.01;
end
if operation=="ReferenceCycle_DiscHarrow"
    A=2000; %Spring Tooth Harrow
    B=0;
    C=0;
    fi=1;
    W=5;
    D=0.01;
end
%% Calculate RearDraft like ASABE
F_calculate_RearDraft_N=(A+B*v_VEH_kmIh+C*v_VEH_kmIh.^2)*fi*W*D*100/1000;

%% Visualization
figure(1); hold on; title('Rear Draft Validation:  '+ operation)
plot(s_VEH_m,F_measure_RearDraft_N,'Color',akz_orange);
plot(s_VEH_m,F_calculate_RearDraft_N,'Color',prim_blue);
legend('Rear Draft Fendt 314 ' ,'Rear Draft ASABE','Location','best')
xlim([0 50]); ylim([0 20]); xlabel('Distance [m]'); ylabel('Rear Draft [kN]')
