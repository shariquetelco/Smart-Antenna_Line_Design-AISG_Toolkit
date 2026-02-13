function retSim = retSimulator(tiltAngle, varargin)
% RETSIMULATOR Simulate Remote Electrical Tilt antenna performance
%
% Syntax:
%   retSim = retSimulator(tiltAngle)
%   retSim = retSimulator(tiltAngle, 'param', value)
%
% Description:
%   Simulates the effect of electrical tilt on antenna radiation pattern
%   and coverage area for base station applications.
%
% Inputs:
%   tiltAngle - Electrical tilt angle in degrees (positive = downtilt)
%
% Optional Parameters:
%   'Frequency'     - Operating frequency in Hz (default: 1800e6)
%   'Gain'          - Antenna gain in dBi (default: 18)
%   'Beamwidth'     - 3dB beamwidth in degrees (default: 65 horizontal, 7 vertical)
%   'Height'        - Antenna height in meters (default: 30)
%   'MechTilt'      - Mechanical tilt in degrees (default: 0)
%
% Output:
%   retSim - Structure containing:
%       .tiltAngle       - Electrical tilt angle
%       .totalTilt       - Total tilt (electrical + mechanical)
%       .pattern         - Radiation pattern data
%       .coverage        - Coverage analysis
%       .visualize       - Function to plot results
%
% Example:
%   % Simulate 6 degree electrical tilt
%   sim = retSimulator(6);
%   sim.visualize();
%
%   % Custom configuration
%   sim = retSimulator(4, 'Height', 40, 'MechTilt', 2);
%
% See also: antennaPatternPlotter

% Author: Smart AntennaLine Toolkit
% Version: 1.0
% Compatible with MATLAB R2024b

%% Input validation
validateattributes(tiltAngle, {'numeric'}, {'scalar', 'real', 'finite'}, ...
    'retSimulator', 'tiltAngle');

%% Parse optional parameters
p = inputParser;
addParameter(p, 'Frequency', 1800e6, @(x) isnumeric(x) && isscalar(x) && x > 0);
addParameter(p, 'Gain', 18, @(x) isnumeric(x) && isscalar(x));
addParameter(p, 'Beamwidth', [65 7], @(x) isnumeric(x) && length(x) == 2);
addParameter(p, 'Height', 30, @(x) isnumeric(x) && isscalar(x) && x > 0);
addParameter(p, 'MechTilt', 0, @(x) isnumeric(x) && isscalar(x) && abs(x) < 30);
parse(p, varargin{:});

freq = p.Results.Frequency;
gain_dBi = p.Results.Gain;
beamwidth = p.Results.Beamwidth;
height_m = p.Results.Height;
mechTilt = p.Results.MechTilt;

%% Calculate total tilt
totalTilt = tiltAngle + mechTilt;

%% Generate radiation pattern
% Vertical angles from -90 to +90 degrees
theta = linspace(-90, 90, 361);

% Horizontal angles
phi = linspace(0, 360, 361);

% Vertical pattern with tilt
% Simplified cosine pattern model
thetaBoresight = totalTilt;  % Boresight direction
beamwidthV = beamwidth(2);

% Vertical pattern (dB)
patternV = -12 * ((theta - thetaBoresight) / beamwidthV).^2;
patternV(patternV < -30) = -30;  % Floor at -30 dB

% Horizontal pattern
beamwidthH = beamwidth(1);
% Simplified for sector antenna (120 degree sector)
patternH = -12 * (phi / (beamwidthH/2)).^2;
patternH(abs(phi) > 60 & abs(phi) < 300) = -20;  % Back lobe
patternH(patternH < -25) = -25;

%% Coverage calculation
% Ground distance from antenna base
distance = linspace(0, 5000, 500);  % 0 to 5 km

% Calculate received signal level at ground
% Simplified path loss model
c = 299792458;
lambda = c / freq;

% Elevation angle to each ground point
elevAngle = atand(height_m ./ distance);

% Pattern gain at each elevation angle
patternGain = interp1(theta, patternV, elevAngle - totalTilt, 'linear', -30);

% Free space path loss
pathDistance = sqrt(distance.^2 + height_m^2);
FSPL = 20*log10(pathDistance) + 20*log10(freq) - 147.55;  % Free space path loss

% Received signal level relative to EIRP
receivedLevel = gain_dBi + patternGain - FSPL;

%% Find coverage boundaries
% Coverage edge defined at -100 dBm threshold (simplified)
% Actual threshold would depend on receiver sensitivity
coverageThreshold = -20;  % dB relative to reference
coverageIdx = find(receivedLevel > coverageThreshold);

if ~isempty(coverageIdx)
    coverageRange = distance(coverageIdx(end));
else
    coverageRange = 0;
end

%% Build output structure
retSim = struct();
retSim.tiltAngle = tiltAngle;
retSim.mechTilt = mechTilt;
retSim.totalTilt = totalTilt;
retSim.frequency = freq;
retSim.gain_dBi = gain_dBi;
retSim.beamwidth = beamwidth;
retSim.height_m = height_m;

% Pattern data
retSim.pattern.theta = theta;
retSim.pattern.patternV = patternV;
retSim.pattern.phi = phi;
retSim.pattern.patternH = patternH;

% Coverage data
retSim.coverage.distance = distance;
retSim.coverage.receivedLevel = receivedLevel;
retSim.coverage.range_m = coverageRange;
retSim.coverage.elevAngle = elevAngle;

% Add visualization method
retSim.visualize = @() visualizeRET(retSim);

%% Display results
fprintf('\n--- RET Simulation Results ---\n');
fprintf('Electrical Tilt: %.1f°\n', tiltAngle);
fprintf('Mechanical Tilt: %.1f°\n', mechTilt);
fprintf('Total Tilt: %.1f°\n', totalTilt);
fprintf('Antenna Height: %.1f m\n', height_m);
fprintf('Frequency: %.1f MHz\n', freq/1e6);
fprintf('Antenna Gain: %.1f dBi\n', gain_dBi);
fprintf('3dB Beamwidth: %.1f° (H) × %.1f° (V)\n', beamwidth(1), beamwidth(2));
fprintf('Coverage Range: %.0f m\n', coverageRange);
fprintf('-----------------------------\n\n');

end

%% Visualization function
function visualizeRET(retSim)
    % Create comprehensive visualization of RET simulation
    
    figure('Name', 'RET Simulation Results', 'NumberTitle', 'off', ...
        'Position', [100 100 1200 800]);
    
    % Subplot 1: Vertical radiation pattern
    subplot(2,2,1);
    plot(retSim.pattern.theta, retSim.pattern.patternV, 'LineWidth', 2);
    hold on;
    plot([retSim.totalTilt retSim.totalTilt], [-30 0], 'r--', 'LineWidth', 1.5);
    grid on;
    xlabel('Elevation Angle (degrees)');
    ylabel('Relative Gain (dB)');
    title('Vertical Radiation Pattern');
    legend('Pattern', sprintf('Boresight (%.1f°)', retSim.totalTilt), 'Location', 'best');
    xlim([-30 30]);
    ylim([-30 5]);
    
    % Subplot 2: Coverage vs distance
    subplot(2,2,2);
    plot(retSim.coverage.distance/1000, retSim.coverage.receivedLevel, 'LineWidth', 2);
    hold on;
    plot([0 max(retSim.coverage.distance)/1000], [-20 -20], 'r--', 'LineWidth', 1);
    grid on;
    xlabel('Distance (km)');
    ylabel('Signal Level (dB)');
    title('Ground Coverage Profile');
    legend('Signal Level', 'Coverage Threshold', 'Location', 'best');
    
    % Subplot 3: Elevation angle vs distance
    subplot(2,2,3);
    plot(retSim.coverage.distance/1000, retSim.coverage.elevAngle, 'LineWidth', 2);
    hold on;
    plot([0 max(retSim.coverage.distance)/1000], [retSim.totalTilt retSim.totalTilt], ...
        'r--', 'LineWidth', 1.5);
    grid on;
    xlabel('Distance (km)');
    ylabel('Elevation Angle (degrees)');
    title('Elevation Angle to Antenna');
    legend('Elevation Angle', 'Boresight', 'Location', 'best');
    
    % Subplot 4: Polar pattern
    subplot(2,2,4);
    % Convert to polar coordinates
    thetaRad = deg2rad(retSim.pattern.theta);
    patternLinear = 10.^(retSim.pattern.patternV/10);  % Convert to linear
    polarplot(thetaRad, patternLinear, 'LineWidth', 2);
    title('Vertical Pattern (Polar)');
    
    % Add overall annotation
    annotation('textbox', [0.35 0.95 0.3 0.04], ...
        'String', sprintf('RET: %.1f° Electrical + %.1f° Mechanical = %.1f° Total', ...
        retSim.tiltAngle, retSim.mechTilt, retSim.totalTilt), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'FontWeight', 'bold', ...
        'FontSize', 11, ...
        'EdgeColor', 'none');
end
