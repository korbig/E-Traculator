figure(1); hold on;
Corporate_design_colors;
col={prim_black,prim_blue,akz_blue_dark,akz_blue_light};
s1=scatter(nan,nan,'Marker','x','MarkerEdgeColor',col{1});
s2=scatter(nan,nan,'Marker','o','MarkerEdgeColor',col{1});
s3=scatter(nan,nan,'Marker','s','MarkerEdgeColor',col{1});
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_RC_2402; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.time_s(end),'MarkerEdgeColor',col{1},'SizeData',200,'Marker','x');
end
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_CM_2602; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.time_s(end),'MarkerEdgeColor',col{1},'SizeData',200,'Marker','o');
end
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_1G_2402; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.time_s(end),'MarkerEdgeColor',col{1},'SizeData',200,'Marker','s');
end


xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
xlim([1 7]); ylim([0 300])
grid on; ylabel("Time [s]"); title('Time per cyclce')
legend([s1,s2,s3],'Reference Config.','Central Motor Config.','One Gear Config.')
