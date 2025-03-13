%% Visualize Impact of Implement Width
%% Figure Setup
Corporate_design_colors;
load("colormap_VWteardown_final.mat")
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 12]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
col={prim_blue,akz_orange,akz_green,prim_black};
figure(1); hold on; 

s1=scatter(nan,nan,50,'filled','Marker','diamond','MarkerEdgeColor',col{2},'MarkerFaceColor',col{2});
s2=scatter(nan,nan,50,'filled','Marker','diamond','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
s3=scatter(nan,nan,50,'filled','Marker','diamond','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
s4=scatter(nan,nan,50,'filled','Marker','diamond','MarkerEdgeColor',sek_grey_middle,'MarkerFaceColor',sek_grey_middle);
s5=scatter(nan,nan,50,'Marker','*','MarkerEdgeColor',col{4});

%opt_goal=["Reference","One Gear","Central Motor"];
%% Data
motor_r=[90 80];
motor_f=[70 60];
motor_c=[175, 155];
gear=[1.6 1.5];
pto_power=80;
%% Plotting
yyaxis right      % Rechte y-Achse aktivieren
scatter([3 5],gear,100,'filled','Marker','*','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1})
ax=gca; ax.YColor = col{1};
ylabel('Gear step') 
xlim([1 6]); ylim([0 2])

yyaxis left  
scatter([2 3],motor_r,100,'filled','Marker','diamond','MarkerEdgeColor',col{2},'MarkerFaceColor',col{2})
scatter([2 3],motor_f,100,'filled','Marker','diamond','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3})
scatter([4 5],motor_c,100,'filled','Marker','diamond','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4})
plot([0 6],pto_power*ones(2,1),'--','Color',sek_grey_middle,'LineWidth',0.75)
xticks([1 2 3 4 5 6]); xticklabels({' ','Axle Near, One Gear', 'Axle Near, Two Gear', 'Central Motor, One Gear', 'Central Motor, Two Gear'});

grid on; box on; ylabel("Power in kW");ylim([0 200])
legend([s1,s2,s3,s5],"Rear Motor","Front Motor","Central Motor","Gear step", 'Location', 'southoutside')
% set(gcf, 'Units', 'centimeters', 'Position', [0, 0, 9, 6]);
% exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250312_Opt_Config.pdf', 'ContentType', 'vector','Resolution', 300)
% print(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250305_Opt_Config.svg', '-dsvg');