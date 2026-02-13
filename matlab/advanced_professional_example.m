% ADVANCED PROFESSIONAL ANTENNA ANALYSIS
% Comprehensive demonstration of all advanced features
% For experienced RF engineers
%
% Compatible with MATLAB R2024b

%% Setup
clear;
clc;
close all;

fprintf('========================================\n');
fprintf('   ADVANCED ANTENNA ANALYSIS SUITE     \n');
fprintf('========================================\n\n');

%% Add paths
addpath('C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit\Smart-AntennaLine-Toolkit\matlab');

%% SECTION 1: 3D Antenna Visualization
fprintf('SECTION 1: 3D Antenna Visualization\n');
fprintf('------------------------------------\n\n');

frequencies = [900e6, 1800e6, 2400e6];
antennaTypes = {'dipole', 'patch', 'yagi'};

for i = 1:length(frequencies)
    fprintf('Generating 3D view for %s at %.0f MHz...\n', ...
        antennaTypes{i}, frequencies(i)/1e6);
    
    advanced3DAntennaView(antennaTypes{i}, frequencies(i));
    
    % Save figure
    filename = sprintf('3D_%s_%.0fMHz.png', antennaTypes{i}, frequencies(i)/1e6);
    saveas(gcf, fullfile('..', 'assets', filename));
    fprintf('  Saved: %s\n\n', filename);
end

%% SECTION 2: Smith Chart Analysis
fprintf('SECTION 2: Smith Chart Impedance Analysis\n');
fprintf('------------------------------------------\n\n');

% Scenario 1: Single impedance point
fprintf('Analyzing single impedance: 75+30j ohms...\n');
Z_single = 75 + 30j;
smithChartAnalysis(Z_single, 50);
saveas(gcf, fullfile('..', 'assets', 'SmithChart_SinglePoint.png'));
fprintf('  Saved: SmithChart_SinglePoint.png\n\n');

pause(1);

% Scenario 2: Frequency sweep
fprintf('Performing frequency sweep analysis...\n');
freqs = linspace(800e6, 2500e6, 100);
% Simulated antenna impedance vs frequency
Z_base = 50;
Z_sweep = Z_base + 25*sin(2*pi*freqs/1e9) + ...
    1j*(15*cos(2*pi*freqs/1.5e9) + 10*sin(2*pi*freqs/2e9));

smithChartAnalysis(Z_sweep, 50, 'FreqRange', freqs);
saveas(gcf, fullfile('..', 'assets', 'SmithChart_FrequencySweep.png'));
fprintf('  Saved: SmithChart_FrequencySweep.png\n\n');

%% SECTION 3: Comprehensive Antenna Array Analysis
fprintf('SECTION 3: Antenna Array Performance\n');
fprintf('-------------------------------------\n\n');

% Compare multiple antenna configurations
configs = {
    struct('type', 'dipole', 'freq', 900e6, 'gain', 2.15, 'name', 'GSM900 Dipole')
    struct('type', 'patch', 'freq', 1800e6, 'gain', 7, 'name', 'DCS1800 Patch')
    struct('type', 'yagi', 'freq', 2400e6, 'gain', 12, 'name', 'WiFi Yagi')
};

figure('Name', 'Multi-Antenna Comparison', 'Position', [100 100 1600 900]);

for i = 1:length(configs)
    cfg = configs{i};
    fprintf('Analyzing %s...\n', cfg.name);
    
    % Generate pattern
    theta = linspace(0, pi, 181);
    switch cfg.type
        case 'dipole'
            pattern = (cos(pi/2 * cos(theta)) ./ sin(theta)).^2;
        case 'patch'
            pattern = (cos(theta).^2);
        case 'yagi'
            pattern = (cos(theta).^4);
    end
    pattern(isnan(pattern)) = 0;
    pattern(isinf(pattern)) = 0;
    pattern = pattern / max(pattern);
    pattern_dB = 10*log10(pattern + 1e-6);
    pattern_dB(pattern_dB < -40) = -40;
    
    % Plot
    subplot(2, 3, i);
    polarplot(theta, pattern_dB, 'LineWidth', 2);
    title(cfg.name);
    
    subplot(2, 3, i+3);
    plot(theta*180/pi, pattern_dB, 'LineWidth', 2);
    grid on;
    xlabel('Angle (degrees)');
    ylabel('Gain (dB)');
    title([cfg.name ' - Rectangular']);
    xlim([0 180]);
    ylim([-40 5]);
end

sgtitle('Multi-Antenna Configuration Comparison', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile('..', 'assets', 'MultiAntenna_Comparison.png'));
fprintf('  Saved: MultiAntenna_Comparison.png\n\n');

%% SECTION 4: Advanced Transmission Line Analysis
fprintf('SECTION 4: Advanced Transmission Line Analysis\n');
fprintf('-----------------------------------------------\n\n');

% Multi-cable comparison with detailed analysis
cables = {
    struct('name', 'RG-58', 'loss', 0.65, 'vf', 0.66, 'cost', 2)
    struct('name', 'RG-213', 'loss', 0.30, 'vf', 0.66, 'cost', 5)
    struct('name', 'LMR-400', 'loss', 0.22, 'vf', 0.85, 'cost', 12)
    struct('name', 'LMR-600', 'loss', 0.14, 'vf', 0.87, 'cost', 20)
    struct('name', '7/8" Hardline', 'loss', 0.09, 'vf', 0.88, 'cost', 35)
};

lengths = [10 20 30 50 75 100];
freq_analysis = 1800e6;

% Calculate performance matrix
fprintf('Cable Performance Analysis at %.0f MHz:\n', freq_analysis/1e6);
fprintf('%-15s', 'Cable Type');
for L = lengths
    fprintf('%8.0fm', L);
end
fprintf('\n');
fprintf(repmat('-', 1, 80));
fprintf('\n');

figure('Name', 'Cable Loss Comparison', 'Position', [100 100 1400 700]);

for i = 1:length(cables)
    cable = cables{i};
    losses = cable.loss * lengths;
    fprintf('%-15s', cable.name);
    for loss = losses
        fprintf('%8.2f', loss);
    end
    fprintf('\n');
    
    % Plot
    subplot(2,3,1);
    plot(lengths, losses, 'o-', 'LineWidth', 2, 'MarkerSize', 8, 'DisplayName', cable.name);
    hold on;
end

subplot(2,3,1);
grid on;
xlabel('Cable Length (m)');
ylabel('Total Loss (dB)');
title('Loss vs Length');
legend('Location', 'northwest');
hold off;

% Cost vs Performance
subplot(2,3,2);
for i = 1:length(cables)
    cable = cables{i};
    test_length = 50;  % meters
    total_loss = cable.loss * test_length;
    total_cost = cable.cost * test_length;
    efficiency = 10^(-total_loss/10) * 100;
    
    scatter(total_cost, efficiency, 200, 'filled', 'DisplayName', cable.name);
    hold on;
    text(total_cost+20, efficiency, cable.name, 'FontSize', 9);
end
grid on;
xlabel('Total Cost ($)');
ylabel('Efficiency (%)');
title('Cost vs Efficiency (50m run)');
hold off;

% Frequency response for best cable
subplot(2,3,3);
best_cable = cables{end};  % Lowest loss
freq_sweep = linspace(500e6, 3000e6, 100);
% Loss typically increases with sqrt(frequency)
loss_vs_freq = best_cable.loss * 30 * sqrt(freq_sweep / freq_analysis);
plot(freq_sweep/1e6, loss_vs_freq, 'LineWidth', 2);
grid on;
xlabel('Frequency (MHz)');
ylabel('Loss (dB)');
title([best_cable.name ' - 30m Frequency Response']);

% VSWR vs Cable Loss
subplot(2,3,4);
vswr_values = 1:0.1:3;
for i = 1:3:length(cables)
    cable = cables{i};
    test_loss = cable.loss * 30;
    % Additional loss from VSWR
    mismatch_loss = -10*log10(1 - ((vswr_values-1)./(vswr_values+1)).^2);
    total_system_loss = test_loss + mismatch_loss;
    plot(vswr_values, total_system_loss, 'LineWidth', 2, 'DisplayName', cable.name);
    hold on;
end
grid on;
xlabel('VSWR');
ylabel('Total System Loss (dB)');
title('System Loss vs VSWR (30m cable)');
legend('Location', 'northwest');
hold off;

% Power delivery efficiency
subplot(2,3,5);
for i = 1:length(cables)
    cable = cables{i};
    test_lengths = linspace(0, 100, 100);
    losses_dB = cable.loss * test_lengths;
    efficiency_pct = 10.^(-losses_dB/10) * 100;
    plot(test_lengths, efficiency_pct, 'LineWidth', 2, 'DisplayName', cable.name);
    hold on;
end
grid on;
xlabel('Cable Length (m)');
ylabel('Power Delivery (%)');
title('Efficiency vs Distance');
legend('Location', 'southwest');
yline(50, 'r--', '50% Power', 'LineWidth', 1.5);
hold off;

% Summary table
subplot(2,3,6);
axis off;
summary = {
    '=== CABLE SELECTION GUIDE ===';
    '';
    'SHORT RUNS (<20m):';
    '  RG-213: Best cost/performance';
    '  Loss acceptable for most apps';
    '';
    'MEDIUM RUNS (20-50m):';
    '  LMR-400: Recommended';
    '  Good balance of loss & cost';
    '';
    'LONG RUNS (>50m):';
    '  LMR-600 or Hardline';
    '  Low loss justifies cost';
    '';
    'HIGH POWER (>100W):';
    '  Hardline preferred';
    '  Better power handling';
    '';
    sprintf('Analysis Frequency: %.0f MHz', freq_analysis/1e6);
};
text(0.1, 0.9, summary, 'VerticalAlignment', 'top', 'FontSize', 9, ...
    'FontName', 'Consolas', 'FontWeight', 'bold');

sgtitle('Advanced Cable Performance Analysis', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile('..', 'assets', 'AdvancedCable_Analysis.png'));
fprintf('\n  Saved: AdvancedCable_Analysis.png\n\n');

%% SECTION 5: RET Optimization Matrix
fprintf('SECTION 5: RET Multi-Scenario Optimization\n');
fprintf('-------------------------------------------\n\n');

% Different scenarios
scenarios = {
    struct('name', 'Urban Dense', 'height', 25, 'optimal_tilt', 6)
    struct('name', 'Suburban', 'height', 35, 'optimal_tilt', 4)
    struct('name', 'Highway', 'height', 45, 'optimal_tilt', 2)
    struct('name', 'Rural', 'height', 50, 'optimal_tilt', 3)
};

figure('Name', 'RET Scenario Analysis', 'Position', [100 100 1600 900]);

for s = 1:length(scenarios)
    scenario = scenarios{s};
    fprintf('Simulating %s scenario...\n', scenario.name);
    
    % Generate coverage for different tilts
    tilts = 0:1:10;
    distances = linspace(0, 5000, 200);
    
    subplot(2, 2, s);
    hold on;
    colors = jet(length(tilts));
    
    for t = 1:length(tilts)
        tilt = tilts(t);
        % Simplified coverage model
        elevation = atand(scenario.height ./ distances);
        pattern_gain = -12 * ((elevation - tilt) / 7).^2;
        pattern_gain(pattern_gain < -30) = -30;
        
        % Path loss
        fspl = 20*log10(sqrt(distances.^2 + scenario.height^2)) + ...
            20*log10(1800e6) - 147.55;
        
        received = 18 + pattern_gain - fspl;
        
        if tilt == scenario.optimal_tilt
            plot(distances/1000, received, 'LineWidth', 3, 'Color', 'r', ...
                'DisplayName', sprintf('Optimal: %d°', tilt));
        elseif mod(tilt, 2) == 0
            plot(distances/1000, received, 'LineWidth', 1, 'Color', colors(t,:), ...
                'DisplayName', sprintf('%d°', tilt));
        end
    end
    
    yline(-100, 'k--', 'Service Threshold', 'LineWidth', 1.5);
    grid on;
    xlabel('Distance (km)');
    ylabel('Signal Level (dBm)');
    title(sprintf('%s (h=%dm)', scenario.name, scenario.height));
    legend('Location', 'southwest');
    ylim([-120 -40]);
    hold off;
end

sgtitle('RET Optimization: Multi-Scenario Analysis', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile('..', 'assets', 'RET_MultiScenario.png'));
fprintf('  Saved: RET_MultiScenario.png\n\n');

%% Summary Report
fprintf('\n========================================\n');
fprintf('   ANALYSIS COMPLETE                   \n');
fprintf('========================================\n\n');
fprintf('Generated Visualizations:\n');
fprintf('  - 3D Antenna Views (3 types)\n');
fprintf('  - Smith Chart Analysis (2 scenarios)\n');
fprintf('  - Multi-Antenna Comparison\n');
fprintf('  - Advanced Cable Analysis\n');
fprintf('  - RET Multi-Scenario Optimization\n\n');
fprintf('All images saved to: ../assets/\n');
fprintf('Ready for GitHub upload!\n\n');
