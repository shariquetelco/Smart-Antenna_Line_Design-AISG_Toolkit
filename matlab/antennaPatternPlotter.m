function antennaPatternPlotter(antennaType, frequency, varargin)
% ANTENNAPATTERNPLOTTER Visualize antenna radiation patterns
%
% Syntax:
%   antennaPatternPlotter(antennaType, frequency)
%   antennaPatternPlotter(antennaType, frequency, 'param', value)
%
% Description:
%   Creates visualization of antenna radiation patterns in 2D and 3D
%   for common antenna types.
%
% Inputs:
%   antennaType - Type of antenna: 'dipole', 'monopole', 'patch'
%   frequency   - Operating frequency in Hz
%
% Optional Parameters:
%   'PlotType'    - '2D', '3D', or 'both' (default: 'both')
%   'Gain'        - Antenna gain in dBi (default: calculated)
%   'Polarization'- 'vertical' or 'horizontal' (default: 'vertical')
%
% Example:
%   % Plot dipole pattern at 900 MHz
%   antennaPatternPlotter('dipole', 900e6);
%
%   % Plot patch antenna with custom gain
%   antennaPatternPlotter('patch', 2.4e9, 'Gain', 8, 'PlotType', '3D');
%
% See also: retSimulator

% Author: Smart AntennaLine Toolkit
% Version: 1.0
% Compatible with MATLAB R2024b

%% Input validation
validateattributes(antennaType, {'char', 'string'}, {'scalartext'}, ...
    'antennaPatternPlotter', 'antennaType');
validateattributes(frequency, {'numeric'}, {'scalar', 'positive', 'finite'}, ...
    'antennaPatternPlotter', 'frequency');

%% Parse optional parameters
p = inputParser;
addParameter(p, 'PlotType', 'both', @(x) any(validatestring(x, {'2D', '3D', 'both'})));
addParameter(p, 'Gain', [], @(x) isempty(x) || (isnumeric(x) && isscalar(x)));
addParameter(p, 'Polarization', 'vertical', @(x) any(validatestring(x, {'vertical', 'horizontal'})));
parse(p, varargin{:});

plotType = p.Results.PlotType;
customGain = p.Results.Gain;
polarization = p.Results.Polarization;

%% Physical constants
c = 299792458;
lambda = c / frequency;

%% Generate pattern based on antenna type
switch lower(antennaType)
    case 'dipole'
        [pattern3D, gain_dBi] = generateDipolePattern();
        antennaName = 'Half-Wave Dipole';
        
    case 'monopole'
        [pattern3D, gain_dBi] = generateMonopolePattern();
        antennaName = 'Quarter-Wave Monopole';
        
    case 'patch'
        [pattern3D, gain_dBi] = generatePatchPattern();
        antennaName = 'Microstrip Patch';
        
    otherwise
        error('Unknown antenna type: %s', antennaType);
end

% Override with custom gain if provided
if ~isempty(customGain)
    gain_dBi = customGain;
end

%% Create visualizations
if strcmpi(plotType, '2D') || strcmpi(plotType, 'both')
    plot2DPattern(pattern3D, antennaName, frequency, gain_dBi);
end

if strcmpi(plotType, '3D') || strcmpi(plotType, 'both')
    plot3DPattern(pattern3D, antennaName, frequency, gain_dBi);
end

%% Display information
fprintf('\n--- Antenna Pattern ---\n');
fprintf('Type: %s\n', antennaName);
fprintf('Frequency: %.2f MHz\n', frequency/1e6);
fprintf('Wavelength: %.3f m\n', lambda);
fprintf('Gain: %.2f dBi\n', gain_dBi);
fprintf('Polarization: %s\n', polarization);
fprintf('----------------------\n\n');

end

%% Generate dipole pattern
function [pattern, gain_dBi] = generateDipolePattern()
    % Half-wave dipole pattern
    theta = linspace(0, pi, 181);
    phi = linspace(0, 2*pi, 361);
    
    [THETA, PHI] = meshgrid(theta, phi);
    
    % Dipole pattern: cos((pi/2)*cos(theta)) / sin(theta)
    % Avoid division by zero at poles
    sinTheta = sin(THETA);
    sinTheta(sinTheta < 0.01) = 0.01;
    
    pattern = (cos(pi/2 * cos(THETA)) ./ sinTheta).^2;
    pattern = pattern / max(pattern(:));  % Normalize
    
    % Convert to dB
    pattern = 10*log10(pattern);
    pattern(pattern < -40) = -40;  % Floor
    
    gain_dBi = 2.15;  % Theoretical dipole gain
end

%% Generate monopole pattern
function [pattern, gain_dBi] = generateMonopolePattern()
    % Quarter-wave monopole over ground plane
    theta = linspace(0, pi/2, 91);  % Only upper hemisphere
    phi = linspace(0, 2*pi, 361);
    
    [THETA, PHI] = meshgrid(theta, phi);
    
    % Similar to dipole but only upper half
    sinTheta = sin(THETA);
    sinTheta(sinTheta < 0.01) = 0.01;
    
    pattern = (cos(pi/2 * cos(THETA)) ./ sinTheta).^2;
    pattern = pattern / max(pattern(:));
    
    pattern = 10*log10(pattern);
    pattern(pattern < -40) = -40;
    
    gain_dBi = 2.15;  % Similar to dipole (with ground reflection)
end

%% Generate patch pattern
function [pattern, gain_dBi] = generatePatchPattern()
    % Microstrip patch antenna pattern
    theta = linspace(0, pi/2, 91);
    phi = linspace(0, 2*pi, 361);
    
    [THETA, PHI] = meshgrid(theta, phi);
    
    % Simplified patch pattern
    % Cosine model in both planes
    pattern = (cos(THETA)).^2 .* (cos(PHI - pi)).^2;
    pattern = pattern / max(pattern(:));
    
    pattern = 10*log10(pattern);
    pattern(pattern < -40) = -40;
    
    gain_dBi = 7.0;  % Typical patch gain
end

%% 2D Pattern plot
function plot2DPattern(pattern3D, antennaName, freq, gain)
    figure('Name', '2D Radiation Pattern', 'NumberTitle', 'off', ...
        'Position', [100 100 1000 500]);
    
    % E-plane (vertical cut at phi=0)
    subplot(1,2,1);
    theta = linspace(0, 180, size(pattern3D, 2));
    Eplane = pattern3D(1, :);  % phi = 0 cut
    
    polarplot(deg2rad(theta), 10.^(Eplane/10), 'LineWidth', 2, 'Color', [0 0.45 0.74]);
    title('E-Plane Pattern');
    ax = gca;
    ax.ThetaDir = 'clockwise';
    ax.ThetaZeroLocation = 'top';
    
    % H-plane (horizontal cut at theta=90)
    subplot(1,2,2);
    phi = linspace(0, 360, size(pattern3D, 1));
    midIdx = round(size(pattern3D, 2)/2);
    Hplane = pattern3D(:, midIdx);
    
    polarplot(deg2rad(phi), 10.^(Hplane/10), 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
    title('H-Plane Pattern');
    
    % Overall title
    sgtitle(sprintf('%s @ %.1f MHz (Gain: %.1f dBi)', ...
        antennaName, freq/1e6, gain), 'FontWeight', 'bold');
end

%% 3D Pattern plot
function plot3DPattern(pattern3D, antennaName, freq, gain)
    figure('Name', '3D Radiation Pattern', 'NumberTitle', 'off', ...
        'Position', [150 150 800 700]);
    
    theta = linspace(0, pi, size(pattern3D, 2));
    phi = linspace(0, 2*pi, size(pattern3D, 1));
    
    [THETA, PHI] = meshgrid(theta, phi);
    
    % Convert pattern to linear scale for visualization
    patternLinear = 10.^(pattern3D/10);
    
    % Convert to Cartesian coordinates
    X = patternLinear .* sin(THETA) .* cos(PHI);
    Y = patternLinear .* sin(THETA) .* sin(PHI);
    Z = patternLinear .* cos(THETA);
    
    % Create surface plot
    surf(X, Y, Z, pattern3D, 'EdgeColor', 'none', 'FaceAlpha', 0.9);
    
    % Formatting
    colormap('jet');
    colorbar;
    caxis([-40 0]);
    
    xlabel('X');
    ylabel('Y');
    zlabel('Z');
    title(sprintf('%s 3D Pattern @ %.1f MHz (Gain: %.1f dBi)', ...
        antennaName, freq/1e6, gain), 'FontWeight', 'bold');
    
    axis equal;
    view(45, 30);
    grid on;
    lighting gouraud;
    camlight('headlight');
    
    % Add colorbar label
    c = colorbar;
    c.Label.String = 'Gain (dB)';
end
