%% Visualize Efficiency of RearDraft non-linearity
%% Figure Setup
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 16, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 2);
set(groot, 'defaultAxesFontSize', 12);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 12);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_black,prim_blue,akz_blue_light};
%% Simulate operations: Efficiency
figure(1); hold on; 
s1=scatter(nan,nan,'Marker','x','MarkerEdgeColor',col{1});
s2=scatter(nan,nan,'Marker','o','MarkerEdgeColor',col{2});
s3=scatter(nan,nan,'Marker','s','MarkerEdgeColor',col{3});
Operation=["ReferenceCycle_Mowing","ReferenceCycle_Seeding","ReferenceCycle_DiscHarrow","ReferenceCycle_Fertilizing","ReferenceCycle_Transport"];
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_RC_1702; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','x','MarkerEdgeColor',col{1});
end
xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
xlim([1 7])
grid on; ylabel("Total Drivetrain Efficiency \eta [-]"); title('Efficiency Design')

for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_TC_1702; %Optimized on Transport Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','o','MarkerEdgeColor',col{2});
end    
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_SC_1702; %Optimized on Seeding Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','s','MarkerEdgeColor',col{3});
end

legend([s1,s2,s3],'Reference Config.','Transport Config.','Seeding Config.')
