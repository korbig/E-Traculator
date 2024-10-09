function [] = vis_transm_eff(TM, mot, gear)    
    figure;
    Plot_Label_Vektor_eta = [0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95];
    for k = 1:60
        for j = 1:100
            if TM.n(j) * TM.T(k) * (2.*pi./(60*1000)) > mot.n(j) * mot.T_max(j) *(2*pi)/(60*1000)
                TM.eff(k,j,1) = NaN;
            end
        end
    end
    contourf(TM.n, TM.T, TM.eff(:,:,1), Plot_Label_Vektor_eta);
    xlabel('Motor speed in rpm');
    ylabel('Motor torque in Nm');
    %zlabel('efficiency in %');
    %title('Transmission efficiency Gear ' + string(gear));
    colorbar;
    hold on
    plot(mot.n, mot.T_max)
end