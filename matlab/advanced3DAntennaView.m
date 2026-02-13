function advanced3DAntennaView(antennaType, frequency, varargin)
% ADVANCED3DANTENNAVIEW Professional 3D antenna visualization with radiation pattern
%
% Syntax:
%   advanced3DAntennaView(antennaType, frequency)
%   advanced3DAntennaView(antennaType, frequency, 'param', value)
%
% Description:
%   Creates professional-grade 3D visualization of antenna geometry and
%   radiation pattern with multiple viewing angles and analysis plots.
%
% Inputs:
%   antennaType - 'dipole', 'monopole', 'patch', 'yagi', 'helix'
%   frequency   - Operating frequency in Hz
%
% Optional Parameters:
%   'Gain'        - Antenna gain in dBi (default: auto-calculated)
%   'Efficiency'  - Radiation efficiency 0-1 (default: 0.95)
%   'Impedance'   - Input impedance (default: antenna-specific)
%
% Example:
%   advanced3DAntennaView('dipole', 2.4e9);
%   advanced3DAntennaView('patch', 1800e6, 'Gain', 8);

% Author: Smart AntennaLine Toolkit - Advanced Edition
% Version: 2.0
% Compatible with MATLAB R2024b

%% Parse inputs
p = inputParser;
addParameter(p, 'Gain', [], @(x) isempty(x) || (isnumeric(x) && isscalar(x)));
addParameter(p, 'Efficiency', 0.95, @(x) isnumeric(x) && x > 0 && x <= 1);
addParameter(p, 'Impedance', [], @(x) isempty(x) || isnumeric(x));
parse(p, varargin{:});

efficiency = p.Results.Efficiency;
customGain = p.Results.Gain;
customZ = p.Results.Impedance;

%% Physical constants
c = 299792458;
lambda = c / frequency;

%% Generate 3D radiation pattern
theta = linspace(0, pi, 181);
phi = linspace(0, 2*pi, 361);
[THETA, PHI] = meshgrid(theta, phi);

%% Antenna-specific parameters and pattern
switch lower(antennaType)
    case 'dipole'
        gain_dBi = 2.15;
        Z_in = 73;
        % Dipole pattern
        pattern_theta = (cos(pi/2 * cos(THETA)) ./ sin(THETA)).^2;
        pattern_theta(isnan(pattern_theta)) = 0;
        pattern_theta(isinf(pattern_theta)) = 0;
        antennaName = 'Half-Wave Dipole';
        
    case 'monopole'
        gain_dBi = 2.15;
        Z_in = 36.5;
        % Monopole (hemisphere)
        pattern_theta = (cos(pi/2 * cos(THETA)) ./ sin(THETA)).^2;
        pattern_theta(THETA > pi/2) = 0;  % Only upper hemisphere
        pattern_theta(isnan(pattern_theta)) = 0;
        antennaName = 'Quarter-Wave Monopole';
        
    case 'patch'
        gain_dBi = 7.0;
        Z_in = 150;
        % Patch pattern (directional)
        pattern_theta = (cos(THETA).^2) .* (1 + 0.5*cos(2*PHI));
        pattern_theta(THETA > pi/2) = pattern_theta(THETA > pi/2) * 0.01;
        antennaName = 'Microstrip Patch';
        
    case 'yagi'
        gain_dBi = 12.0;
        Z_in = 50;
        % Yagi pattern (highly directional)
        pattern_theta = (cos(THETA).^4) .* (1 + cos(PHI));
        pattern_theta(THETA > pi/3) = pattern_theta(THETA > pi/3) * 0.1;
        antennaName = 'Yagi-Uda Array';
        
    case 'helix'
        gain_dBi = 15.0;
        Z_in = 140;
        % Helical pattern (endfire)
        pattern_theta = exp(-2*(THETA).^2) .* (1 + 0.3*sin(3*PHI));
        antennaName = 'Helical Antenna';
        
    otherwise
        error('Unsupported antenna type');
end

% Override with custom values
if ~isempty(customGain)
    gain_dBi = customGain;
end
if ~isempty(customZ)
    Z_in = customZ;
end

%% Normalize and convert to dB
pattern_theta = pattern_theta / max(pattern_theta(:));
pattern_dB = 10*log10(pattern_theta + 1e-6);
pattern_dB(pattern_dB < -40) = -40;

%% Convert to Cartesian for 3D plot
pattern_linear = 10.^(pattern_dB/10);
X = pattern_linear .* sin(THETA) .* cos(PHI);
Y = pattern_linear .* sin(THETA) .* sin(PHI);
Z = pattern_linear .* cos(THETA);

%% Create comprehensive visualization
fig = figure('Name', '3D Antenna Analysis', 'Position', [50 50 1600 900], ...
    'Color', 'w');

%% Subplot 1: 3D Radiation Pattern
subplot(2,3,1);
surf(X, Y, Z, pattern_dB, 'EdgeColor', 'none', 'FaceAlpha', 0.9);
hold on;
% Add antenna element representation
if strcmpi(antennaType, 'dipole')
    plot3([0 0], [0 0], [-lambda/4 lambda/4], 'r-', 'LineWidth', 4);
elseif strcmpi(antennaType, 'monopole')
    plot3([0 0], [0 0], [0 lambda/4], 'r-', 'LineWidth', 4);
    % Ground plane
    [xg, yg] = meshgrid(linspace(-lambda/2, lambda/2, 20));
    zg = zeros(size(xg));
    mesh(xg, yg, zg, 'FaceAlpha', 0.3, 'EdgeColor', 'k');
end
colormap('jet');
colorbar;
caxis([-40 0]);
axis equal;
grid on;
xlabel('X (normalized)');
ylabel('Y (normalized)');
zlabel('Z (normalized)');
title([antennaName ' - 3D Pattern']);
view(45, 30);
lighting gouraud;
camlight('headlight');

%% Subplot 2: E-plane cut
subplot(2,3,2);
theta_deg = linspace(0, 180, 181);
E_plane = pattern_dB(1, :);  % phi = 0 cut
polarplot(deg2rad([theta_deg, theta_deg+180]), [E_plane, E_plane], 'LineWidth', 2);
ax = gca;
ax.ThetaDir = 'clockwise';
ax.ThetaZeroLocation = 'top';
title('E-Plane Pattern (dB)');

%% Subplot 3: H-plane cut
subplot(2,3,3);
phi_deg = linspace(0, 360, 361);
H_plane_idx = round(size(pattern_dB, 2)/2);
H_plane = pattern_dB(:, H_plane_idx);
polarplot(deg2rad(phi_deg), H_plane, 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
title('H-Plane Pattern (dB)');

%% Subplot 4: Gain Pattern vs Elevation Angle
subplot(2,3,4);
elevation = -90:90;
azimuth_0 = interp1(theta_deg, E_plane, abs(elevation), 'linear', -40);
plot(elevation, azimuth_0, 'LineWidth', 2);
grid on;
xlabel('Elevation Angle (degrees)');
ylabel('Relative Gain (dB)');
title('Elevation Pattern (Azimuth = 0°)');
xlim([-90 90]);
ylim([-40 5]);

%% Subplot 5: Beamwidth Analysis
subplot(2,3,5);
% Calculate 3dB beamwidth
threshold_3dB = max(E_plane) - 3;
indices_3dB = find(E_plane >= threshold_3dB);
if ~isempty(indices_3dB)
    beamwidth_3dB = theta_deg(indices_3dB(end)) - theta_deg(indices_3dB(1));
else
    beamwidth_3dB = 0;
end

% Plot beamwidth visualization
plot(theta_deg, E_plane, 'b-', 'LineWidth', 2);
hold on;
yline(threshold_3dB, 'r--', '3dB Line', 'LineWidth', 1.5);
if ~isempty(indices_3dB)
    plot(theta_deg(indices_3dB), E_plane(indices_3dB), 'g-', 'LineWidth', 3);
end
grid on;
xlabel('Angle (degrees)');
ylabel('Gain (dB)');
title(sprintf('3dB Beamwidth: %.1f°', beamwidth_3dB));
legend('Pattern', '3dB Threshold', 'Beamwidth', 'Location', 'best');

%% Subplot 6: Antenna Parameters Summary
subplot(2,3,6);
axis off;

% Create text summary
summaryText = {
    ['Antenna Type: ' antennaName];
    '';
    ['Frequency: ' sprintf('%.2f MHz', frequency/1e6)];
    ['Wavelength: ' sprintf('%.3f m', lambda)];
    '';
    ['Gain: ' sprintf('%.2f dBi', gain_dBi)];
    ['Directivity: ' sprintf('%.2f dBd', gain_dBi - 2.15)];
    ['Efficiency: ' sprintf('%.1f%%', efficiency*100)];
    '';
    ['Input Impedance: ' sprintf('%.1f Ω', real(Z_in))];
    ['VSWR (50Ω): ' sprintf('%.2f:1', calcVSWR(Z_in, 50))];
    '';
    ['3dB Beamwidth: ' sprintf('%.1f°', beamwidth_3dB)];
    ['Front-to-Back: ' sprintf('%.1f dB', max(E_plane) - min(E_plane))];
    '';
    ['Effective Aperture: ' sprintf('%.3f m²', (lambda^2/(4*pi)) * 10^(gain_dBi/10))];
    ['Radiation Pattern: ' upper(antennaType)];
};

text(0.1, 0.95, summaryText, 'VerticalAlignment', 'top', ...
    'FontSize', 10, 'FontName', 'Consolas', 'FontWeight', 'bold');

%% Main title
sgtitle(sprintf('%s @ %.1f MHz - Comprehensive Analysis', ...
    antennaName, frequency/1e6), 'FontSize', 14, 'FontWeight', 'bold');

end

%% Helper function for VSWR
function vswr = calcVSWR(Z_load, Z0)
    gamma = abs((Z_load - Z0) / (Z_load + Z0));
    if gamma < 1
        vswr = (1 + gamma) / (1 - gamma);
    else
        vswr = inf;
    end
end
