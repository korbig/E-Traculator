% Define filenames and corresponding labels
files = {'T016_Schlupf_längs_RH79.csv'}; %'T018_Schlupf_längs_RH22.csv', 'T016_Schlupf_längs_RH79.csv', 'T020_Schlupf_längs_RH100.csv'
labels = {'Rear Hitch Position 22%', 'RH79', 'RH100'};
colors = {'b', 'r', 'g'}; % Colors for each dataset
symbols = {'o', 's', 'd'}; % Different symbols for scatter plots

set(groot, 'DefaultAxesFontName', 'Arial');
set(groot, 'DefaultTextFontName', 'Arial');
% Fit options: 'exp2' or 'polyfit'
fit_type = 'exp2'; % Change to 'polyfit' for polynomial fit

% Polynomial degree (used if fit_type is 'polyfit')
poly_degree = 6;

m_kg = 6380; % Measurement of weight

% Initialize the figure
figure(1);
hold on;

% Load and process each dataset
for i = 1:length(files)
    % Load the data
    data = readtable(files{i});
    
    % Extract relevant variables
    RearDraft = -((data.RearDraft)); % Rear draft force (N)
    F_w = m_kg * 9.81;
    
    % Calculate slip
    sl = (data.WheelBasedVehicleSpeed - data.GroundBasedMachineSpeed .* 3.6) ./ data.WheelBasedVehicleSpeed;
    s = sl((isinf(sl) | isnan(sl) | sl < 0) == 0); % Filter 
    RearDraft = RearDraft((isinf(sl) | isnan(sl) | sl < 0) == 0); % Filter Draft accordingly 

    % Sort slip and corresponding RearDraft values
    [s_sort, index_s] = sort(s);
    RearDraft_sort = RearDraft(index_s);
    % [RearDraft_sort, index_R] = sort(RearDraft);
    % s_sort=s(index_R);
      
    % Normalize RearDraft by F_w
    normalized_force = RearDraft_sort / F_w;
    
    % Perform fitting based on fit_type
    if strcmp(fit_type, 'exp2')
        % Two-term exponential fit
        exp_fit = fit(s_sort, normalized_force, 'exp2');
        fitted_values = exp_fit(s_sort);
        fitted_kappa=@(s) exp_fit(s);
    elseif strcmp(fit_type, 'polyfit')
        % Polynomial fit
        coefficients = polyfit(s_sort, normalized_force, poly_degree);
        fitted_values = polyval(coefficients, s_sort);
    else
        error('Invalid fit_type. Choose either "exp2" or "polyfit".');
    end
    
    % Plot measured data
    scatter(s_sort, normalized_force, 20, ... % Marker size
        'Marker', symbols{i}, ...            % Different marker for each dataset
        'MarkerEdgeColor', colors{i}, ...    % Color for the edge
        'MarkerFaceColor', colors{i}, ...    % Fill color for the marker
        'MarkerFaceAlpha', 0.1, ...          % Transparency for the marker fill
        'MarkerEdgeAlpha', 0.1, ...          % Transparency for the marker edge
        'DisplayName', ['Measured, ' labels{i}]);
    
    % Plot the fitted curve
    plot(s_sort, fitted_values, ...
        'LineWidth', 1.5, ...
        'DisplayName', [fit_type ' Fit, ' labels{i}], ...
        'Color', colors{i});
end

% Add labels, title, and legend

[kf, rhof] = tire_model(VEH.Fwf_kN, s_sort, Tire_f);
plot(s_sort,kf,'r','DisplayName','\kappa (2.15a) with Bn=27.17 (CI=450)')
xlabel('Slip');
ylabel('$\kappa$', 'Interpreter', 'latex');
title('Net Traction Coefficient');
xlim([0 0.5]); ylim([0 0.7])
legend('Location', 'best');
grid on;

hold off;
