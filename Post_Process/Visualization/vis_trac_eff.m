%% Plot preparation
slip= linspace(0, 0.5, 500);   % Slip from 0 to 80%
figure()
tractor_config;
CI_f=900;
Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN);
VEH.Fwf_kN=VEH.Fwf_kN*0.9;
b=Tire_f(1);
d=Tire_f(2);
CI=Tire_f(3);
delta=Tire_f(4);
h=Tire_f(5);


Bn = (b*d*CI)/VEH.Fwf_kN*(1+5*delta/h)/(1+3*b/d);
k = 0.88*(1-exp(-0.08*Bn))*(1-exp(-7.0*slip))-(1.2/Bn+(0.5*slip)/sqrt(Bn));
rho = 1.2/Bn+(0.5*slip)/sqrt(Bn)+0.03;
eta=k./(k+rho).*(1-slip);
plot(slip,eta)
title('CI',CI_f)
xlabel('SLip')
ylabel('eff te')
