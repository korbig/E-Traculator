function[m_g_1]=Masse_Geh_1stg(V_i_1,V_a_1)

%d2=d1*uebersetzung;
rho_GGG=7.2;%[kg/dm^3] weil Volumen in dm^3
%rho_St=7.9;
m_G=(V_a_1-V_i_1)*rho_GGG;
%m_Z=(pi/4)*b*(d1^2+d2^2)*10^-6*rho_St;
m_g_1=m_G;%+m_Z;

end