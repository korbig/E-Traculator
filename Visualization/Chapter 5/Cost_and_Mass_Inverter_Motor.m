% Define emtpy power matrix
P = [];

%Define empty cost matrices
C_Inverter = [];
C_PSM = [];
C_IM = [];

% Define empty mass matrices
M_Inverter = [];
M_PSM = [];
M_IM = [];

% Calculate Costs for whole solution space
for pwr = 2.5:2.5:150
    % Cost functions
    c_Inverter = 1.32 * (7.5 * pwr + 145); % [€]  Eroglu p. 82
    c_PSM = 1.18 * (9.2 * pwr + 250);   % Ergolu (2017)
    c_IM = 1.18 * (8.5 * pwr + 220);     % Ergolu (2017)
    
    % Mass functions
    m_Inverter = 0.0886 * pwr + 3.357;  % [kg] Pesce p. 53
    m_PSM = ((13.847*log(pwr)-13.003)+(10.979*log(pwr/4000 * 60*1000/(2*pi))-17.908))/2; % Pesce p. 48 (2014)
    m_IM = ((16.152*log(pwr)-3.4576)+(24.184*log(pwr/4200 * 60*1000/(2*pi))-49.245))/2; % Pesce p. 48 (2014)
    
    % Power
    P = [P pwr];
    
    % Cost vector
    C_Inverter = [C_Inverter c_Inverter];
    C_PSM = [C_PSM c_PSM];
    C_IM = [C_IM c_IM];
    
    % Mass vector
    M_Inverter = [M_Inverter m_Inverter];
    M_PSM = [M_PSM m_PSM];
    M_IM = [M_IM m_IM];
end

% Plot costs
figure
plot(P, C_Inverter)
hold on
plot(P, C_PSM)
hold on
plot(P, C_IM)
grid on
xlabel('Power in kW')
ylabel('Cost in €')
legend('Inverter', 'PSM', 'IM', 'Location','northwest')

% Plot mass
figure
plot(P, M_Inverter)
hold on
plot(P, M_PSM)
hold on
plot(P, M_IM)
grid on
xlabel('Power in kW')
ylabel('Mass in kg')
legend('Inverter', 'PSM', 'IM', 'Location','northwest')