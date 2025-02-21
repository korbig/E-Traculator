function [k,rho] = tire_model(Fw_rear_kN,slip, data)
%Parameters
b=data(1);
d=data(2);
CI=data(3);
delta=data(4);
h=data(5);
%Calculation: 
Bn = (b*d*CI)/Fw_rear_kN*(1+5*delta/h)/(1+3*b/d);
k = 0.88*(1-exp(-0.08*Bn))*(1-exp(-7.0*slip))-(1.2/Bn+(0.5*slip)/sqrt(Bn));
rho = 1.2/Bn+(0.5*slip)/sqrt(Bn)+0.03;
display(Bn)
end