%% Calculate Inertia of System
recordedData=1;
A=0;
B=0;
S=0;
C=0;
fi=0;
W=0;
DT=0;
%% Ettls Data
if recordedData==0
    data = readtable(operation);
    s_sim_m = zeros(length(T_r_load), 1);
    v_target_mIs=data.GPSSpeed_km_h_/3.6;
    % Iteriere über die Messpunkte und berechne die kumulative Distanz
    for i = 2:length(data.Time_s_)
        % Berechne die Distanz zwischen dem aktuellen und dem vorherigen Punkt
        s_sim_m(i) = trapz(data.Time_s_(1:i), data.GPSSpeed_km_h_(1:i)./3.6);
    end
    s_m=s_sim_m([true; abs(diff(s_sim_m)) > 0.1]);
    v_mIs=v_target_mIs([true; abs(diff(s_sim_m)) > 0.1]);
    n_r_sim=n_r_load([true; abs(diff(s_sim_m)) > 0.1]);
    T_r_sim=T_r_load([true; abs(diff(s_sim_m)) > 0.1]);
    %n_r_sim=[(1:length(s_m))',n_r_load([true; abs(diff(s_sim_m)) > 0.1])];
    %T_r_sim=[(1:length(s_m))',T_r_load([true; abs(diff(s_sim_m)) > 0.1])];

    % a_mIs2=[1; diff(smooth(n_r_load)*pi/30)./diff(data.Time_s_)];
    w_dot_radIs2=[0;diff(smooth(n_r_load)*pi/30)./diff(data.Time_s_)];
    s= slip(data.FrontAxleSpeed_km_h_,data.GPSSpeed_km_h_);

    %calculate resistance force
    %F_a_N=VEH.m_kg*a_mIs2;
    F_grad=0;
    F_drag_N=v_target_mIs.^2*rho_air*cw_A;
    [k,rho]=tire_model(VEH.Fwr_kN,s,tire)
    F_MR_N=VEH.Fwr_kN*1000 * (k+rho); %2*(tau+1)
    %F_trac_N=F_tractive_N(A,B,S,C,fi,W,DT);
    % wheel equilibrium
    % T_wheel_N= T_r_load*4-(F_a_N+F_grad+F_drag_N+F_MR_N+F_trac_N)*tire_diam_r/2;
    T_wheel_Nm=F_MR_N*tire_diam_r/2;
    %calc inertia
    %[a_nonzero_mIs2,index]=a_mIs2(or(a_mIs2>0.01,a_mIs2<-0.01))
    J_t_kgIm2=T_wheel_Nm./w_dot_radIs2; %or(a_mIs2>0.01,a_mIs2<-0.01)
    [w_dot_radIs2,index]=sort(w_dot_radIs2(or(w_dot_radIs2>0.7,w_dot_radIs2<-0.7)));
    %J_t_kgIm2=J_t_kgIm2(index);
    %plot(w_dot_radIs2,J_t_kgIm2(index)*(2*(tau+1))^-1);
    v_target_mIs_overTime=[(1:length(v_target_mIs))',v_target_mIs];
    plot(J_t_kgIm2(and(J_t_kgIm2<1000000,J_t_kgIm2>-1000000)))
    xlabel('Time [s]')   % Label for the x-axis
    ylabel('Inertia [kgIm^2]')   % Label for the y-axis
    %plot(J_t_kgIm2);
end

%% Andrews Zyklus
if recordedData==1
    VEH.Fwr_kN=tau*0.5*7500*9.81/1000; %5010
    %v_target_mIs = cycle.SpeedOverGround__m_s_./3.6; % velocity in m/s or km/h
    %timeStr = cycle.Time__s_;          % time as a string
    %n = length(cycle.Time__s_);    
    %time=size(cycle.Time__s_);
    %dt = datetime(timeStr, 'InputFormat', 'yyyy-MM-dd HH:mm:ss.SSSSSSXXX', 'TimeZone', '+02:00');

    % calculate distance with integration
    cycle.distance_m=(cycle.GroundBasedImplementDistance__mm_-cycle.GroundBasedImplementDistance__mm_(1))/1000; % distance 
    
    s= slip(smooth(cycle.FrontAxleSpeed__km_h_./3.6),smooth(cycle.SpeedOverGround__m_s_)); %slip
    s(s>0.5)=0;
    s(s<-0.5)=0;
    theta= atan([0;smooth(diff(cycle.Altitude_y)) ./ smooth(diff(cycle.distance_m))]); % gradient

    [k,rho]=tire_model(VEH.Fwr_kN,s,tire); % tire model

    %calculate power
    P_Driving_W=smooth(cos(theta)*VEH.Fwr_kN*1000 .*(k+rho))*(2+2*(1-split_r_f)/split_r_f) .*cycle.FrontAxleSpeed__km_h_./3.6;
    %i=smooth(cycle.EngSpeed__RPM_*pi/30)./smooth(cycle.FrontAxleSpeed__km_h_./3.6./tire_diam_r/2);
    P_motor_cycle_W=(cycle.ActualEngPercentTorque____./100.*cycle.EngReferenceTorque__Nm_.*cycle.EngSpeed__RPM_*pi/30);%./(cycle.FrontAxleSpeed__km_h_./3.6./tire_diam_r/2);
    P_gradient_W=smooth(VEH.Fwr_kN*1000* 4* sin(theta).*cycle.FrontAxleSpeed__km_h_./3.6); %Power needed to overcome gradient resistance
    P_draft_W=cycle.RearDraft__N_.*cycle.FrontAxleSpeed__km_h_./3.6*-1;% + 5000*9.81*sin(theta).*cycle.FrontAxleSpeed__km_h_./3.6; % Negative Draft Force
    P_PTO_W=(P_motor_cycle_W-P_Driving_W-P_gradient_W)*0.95; % PTO Power
    
    %% Plotting
    figure; %yyaxis left;
    plot(cycle.distance_m,P_Driving_W,'-g'); hold on;
    plot(cycle.distance_m,P_draft_W,'-r')
    plot(cycle.distance_m,P_gradient_W,'-b')
    plot(cycle.distance_m,P_motor_cycle_W,'-k')
    plot(cycle.distance_m,P_PTO_W,'-c')
    xlim([0,7e3])
    ylabel('Power (W)');
    xlabel('Distanz (m)');
    legend('Driving Power','Draft Power','Gradient Power','Motor Power','PTO Power')
    %yyaxis right
    %plot(cycle.distance_m(2:end),diff(cycle.Altitude_y) ./ diff(cycle.distance_m) * 100,'-g','LineWidth', 0.1)
    %ylabel('Steigung (%)');
    %ylim([-20,20])
    legend('show', 'Location', 'Best');
    figure;
    plot(cycle.distance_m,P_Driving_W+P_draft_W+P_gradient_W+P_PTO_W,'-g'); hold on;
    plot(cycle.distance_m,P_motor_cycle_W,'-k')
    legend('Draft + Motion Resistance+ PTO Power', 'Motor Power')
        ylabel('Power (W)');
    xlabel('Distanz (m)');

    % Plot k 
    [s_sorted, indices] = sort(s); figure
    plot(s_sorted,k(indices)); xlim([0,0.3]);  xlabel('Schlupf');ylabel('$\kappa$' ,'Interpreter', 'latex');
end
