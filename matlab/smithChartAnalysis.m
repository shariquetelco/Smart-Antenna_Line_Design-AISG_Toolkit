function smithChartAnalysis(Z_values, Z0, varargin)
% SMITHCHARTANALYSIS Professional Smith Chart visualization for impedance analysis
%
% Syntax:
%   smithChartAnalysis(Z_values, Z0)
%   smithChartAnalysis(Z_values, Z0, 'param', value)
%
% Description:
%   Creates professional Smith Chart with impedance trajectory, VSWR circles,
%   and comprehensive impedance matching analysis.
%
% Inputs:
%   Z_values - Array of complex impedances to plot
%   Z0       - Characteristic impedance (default: 50 ohms)
%
% Optional Parameters:
%   'FreqRange'  - Frequency range for sweep (Hz)
%   'Labels'     - Cell array of labels for each impedance point
%   'ShowVSWR'   - Show VSWR circles (default: true)
%
% Example:
%   % Single point
%   smithChartAnalysis(75+30j, 50);
%   
%   % Frequency sweep
%   freqs = linspace(800e6, 2000e6, 50);
%   Z_sweep = 50 + 20*sin(2*pi*freqs/1e9) + 1j*(10 + 15*cos(2*pi*freqs/1e9));
%   smithChartAnalysis(Z_sweep, 50, 'FreqRange', freqs);

% Author: Smart AntennaLine Toolkit - Advanced Edition
% Version: 2.0

%% Parse inputs
p = inputParser;
addParameter(p, 'FreqRange', [], @(x) isempty(x) || isnumeric(x));
addParameter(p, 'Labels', {}, @iscell);
addParameter(p, 'ShowVSWR', true, @islogical);
parse(p, varargin{:});

freqRange = p.Results.FreqRange;
labels = p.Results.Labels;
showVSWR = p.Results.ShowVSWR;

%% Calculate reflection coefficients
gamma = (Z_values - Z0) ./ (Z_values + Z0);

%% Create figure
fig = figure('Name', 'Smith Chart Analysis', 'Position', [100 100 1400 700], 'Color', 'w');

%% Main Smith Chart
subplot(1,2,1);
hold on;
axis equal;
grid off;
xlim([-1.2 1.2]);
ylim([-1.2 1.2]);

%% Draw Smith Chart grid
% Unit circle (VSWR = infinity)
theta = linspace(0, 2*pi, 200);
plot(cos(theta), sin(theta), 'k-', 'LineWidth', 1.5);

% Constant resistance circles
r_values = [0.2 0.5 1 2 5];
for r = r_values
    % Resistance circle
    center_x = r/(r+1);
    radius = 1/(r+1);
    x = center_x + radius*cos(theta);
    y = radius*sin(theta);
    plot(x, y, 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5);
    % Label
    text(center_x + radius, 0.05, sprintf('%.1f', r*Z0), ...
        'FontSize', 8, 'Color', [0.5 0.5 0.5]);
end

% Constant reactance arcs
x_values = [0.2 0.5 1 2 5];
for x = x_values
    % Positive reactance
    center_x = 1;
    center_y = 1/x;
    radius = 1/x;
    angles = linspace(-pi/2, atan2(0-center_y, -1-center_x), 100);
    arc_x = center_x + radius*cos(angles);
    arc_y = center_y + radius*sin(angles);
    plot(arc_x, arc_y, 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5);
    % Label
    text(0.95, 1/x, sprintf('+j%.1f', x*Z0), 'FontSize', 8, 'Color', [0.5 0.5 0.5]);
    
    % Negative reactance
    center_y = -1/x;
    angles = linspace(pi/2, atan2(0-center_y, -1-center_x), 100);
    arc_x = center_x + radius*cos(angles);
    arc_y = center_y + radius*sin(angles);
    plot(arc_x, arc_y, 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5);
    % Label
    text(0.95, -1/x, sprintf('-j%.1f', x*Z0), 'FontSize', 8, 'Color', [0.5 0.5 0.5]);
end

%% VSWR circles
if showVSWR
    vswr_values = [1.5 2 3];
    colors = {[0 0.7 0], [1 0.6 0], [0.8 0 0]};
    for i = 1:length(vswr_values)
        vswr = vswr_values(i);
        gamma_mag = (vswr - 1)/(vswr + 1);
        plot(gamma_mag*cos(theta), gamma_mag*sin(theta), '--', ...
            'Color', colors{i}, 'LineWidth', 1);
        text(gamma_mag, 0, sprintf('VSWR=%.1f', vswr), ...
            'FontSize', 8, 'Color', colors{i}, 'FontWeight', 'bold');
    end
end

%% Plot impedance points
if length(gamma) == 1
    % Single point
    plot(real(gamma), imag(gamma), 'ro', 'MarkerSize', 15, ...
        'MarkerFaceColor', 'r', 'LineWidth', 2);
    % Add impedance annotation
    Z = Z_values;
    text(real(gamma)+0.05, imag(gamma)+0.05, ...
        sprintf('%.1f%+.1fj Ω', real(Z), imag(Z)), ...
        'FontSize', 10, 'FontWeight', 'bold');
else
    % Trajectory
    plot(real(gamma), imag(gamma), 'b-', 'LineWidth', 2);
    % Start and end points
    plot(real(gamma(1)), imag(gamma(1)), 'go', 'MarkerSize', 12, ...
        'MarkerFaceColor', 'g', 'LineWidth', 2);
    plot(real(gamma(end)), imag(gamma(end)), 'ro', 'MarkerSize', 12, ...
        'MarkerFaceColor', 'r', 'LineWidth', 2);
    
    % Frequency markers
    if ~isempty(freqRange) && length(freqRange) == length(gamma)
        marker_indices = round(linspace(1, length(gamma), 5));
        for idx = marker_indices
            plot(real(gamma(idx)), imag(gamma(idx)), 'ko', 'MarkerSize', 8, ...
                'MarkerFaceColor', 'y');
            text(real(gamma(idx))+0.05, imag(gamma(idx)), ...
                sprintf('%.0f MHz', freqRange(idx)/1e6), ...
                'FontSize', 8);
        end
    end
end

% Center point
plot(0, 0, 'k+', 'MarkerSize', 15, 'LineWidth', 2);

xlabel('Real(Γ)');
ylabel('Imag(Γ)');
title(sprintf('Smith Chart (Z_0 = %d Ω)', Z0), 'FontWeight', 'bold');
legend('Unit Circle', 'Location', 'northeast');

%% Analysis panel
subplot(1,2,2);
axis off;

% Calculate parameters
gamma_mag = abs(gamma);
vswr = (1 + gamma_mag) ./ (1 - gamma_mag);
vswr(gamma_mag >= 1) = inf;
return_loss = -20*log10(gamma_mag);
reflection_pct = 100 * gamma_mag.^2;
mismatch_loss = -10*log10(1 - gamma_mag.^2);

% Statistics
if length(Z_values) > 1
    analysisText = {
        '=== IMPEDANCE ANALYSIS ===';
        '';
        'IMPEDANCE RANGE:';
        sprintf('  Min |Z|: %.2f Ω', min(abs(Z_values)));
        sprintf('  Max |Z|: %.2f Ω', max(abs(Z_values)));
        sprintf('  Avg |Z|: %.2f Ω', mean(abs(Z_values)));
        '';
        'VSWR STATISTICS:';
        sprintf('  Min VSWR: %.2f:1', min(vswr(isfinite(vswr))));
        sprintf('  Max VSWR: %.2f:1', max(vswr(isfinite(vswr))));
        sprintf('  Avg VSWR: %.2f:1', mean(vswr(isfinite(vswr))));
        '';
        'RETURN LOSS:';
        sprintf('  Best: %.2f dB', max(return_loss));
        sprintf('  Worst: %.2f dB', min(return_loss));
        '';
        'REFLECTION:';
        sprintf('  Min: %.2f%%', min(reflection_pct));
        sprintf('  Max: %.2f%%', max(reflection_pct));
        '';
        'MISMATCH LOSS:';
        sprintf('  Min: %.3f dB', min(mismatch_loss));
        sprintf('  Max: %.3f dB', max(mismatch_loss));
        '';
        '=== MATCHING RECOMMENDATIONS ===';
        '';
    };
    
    % Add frequency range if available
    if ~isempty(freqRange)
        analysisText = [analysisText; {
            sprintf('Frequency Range: %.0f - %.0f MHz', ...
                min(freqRange)/1e6, max(freqRange)/1e6);
            '';
        }];
    end
    
    % Matching recommendations
    Z_avg = mean(Z_values);
    if abs(imag(Z_avg)) < 5
        recommendation = 'Impedance is mostly resistive.';
        if real(Z_avg) > Z0
            recommendation = [recommendation ' Use series capacitor or shunt inductor.'];
        elseif real(Z_avg) < Z0
            recommendation = [recommendation ' Use series inductor or shunt capacitor.'];
        else
            recommendation = 'Good match! No matching needed.';
        end
    else
        if imag(Z_avg) > 0
            recommendation = 'Inductive. Add series capacitor to cancel reactance.';
        else
            recommendation = 'Capacitive. Add series inductor to cancel reactance.';
        end
    end
    
    analysisText = [analysisText; {
        'MATCHING STRATEGY:';
        recommendation;
        '';
        sprintf('Target Z0: %d Ω', Z0);
    }];
else
    % Single point analysis
    Z = Z_values;
    analysisText = {
        '=== IMPEDANCE POINT ANALYSIS ===';
        '';
        sprintf('Load Impedance: %.2f %+.2fj Ω', real(Z), imag(Z));
        sprintf('Magnitude: %.2f Ω', abs(Z));
        sprintf('Phase: %.2f°', angle(Z)*180/pi);
        '';
        sprintf('Reference Z0: %d Ω', Z0);
        '';
        sprintf('Reflection Coeff: %.3f ∠%.1f°', abs(gamma), angle(gamma)*180/pi);
        sprintf('VSWR: %.2f:1', vswr);
        sprintf('Return Loss: %.2f dB', return_loss);
        sprintf('Reflected Power: %.2f%%', reflection_pct);
        sprintf('Mismatch Loss: %.3f dB', mismatch_loss);
        '';
        '=== MATCHING SOLUTION ===';
        '';
    };
    
    % Matching recommendation
    if abs(imag(Z)) < 1
        match_text = 'Purely resistive load.';
    elseif imag(Z) > 0
        L_series = imag(Z) / (2*pi*1e9);  % Assumed 1 GHz
        match_text = sprintf('Add series C to cancel +j%.1f Ω', imag(Z));
    else
        C_series = -1 / (imag(Z) * 2*pi*1e9);
        match_text = sprintf('Add series L to cancel -j%.1f Ω', abs(imag(Z)));
    end
    
    analysisText = [analysisText; {match_text}];
end

text(0.05, 0.95, analysisText, 'VerticalAlignment', 'top', ...
    'FontSize', 9, 'FontName', 'Consolas', 'Interpreter', 'none');

%% Overall title
sgtitle('Smith Chart Impedance Analysis', 'FontSize', 14, 'FontWeight', 'bold');

end
