function[m_g_2]=Masse_Geh_2stg(V_i_2,V_a_2)

%d4=iG2*d3;
%d2=iG1*d1;
rho_GGG=7.2;
%rho_St=7.9;
m_G=(V_a_2-V_i_2)*rho_GGG;
%m_Z=((pi/4)*b_1_2*(d1^2+d2^2)+(pi/4)*b_3_4*(d3^2+d4^2))*10^-6*rho_St;
m_g_2=m_G;%+m_Z;

end