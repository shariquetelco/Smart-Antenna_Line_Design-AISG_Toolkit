% RET (Remote Electrical Tilt) Basic Simulation Example
% This script demonstrates electrical tilt effects on coverage
%
% Compatible with MATLAB R2024b

%% Setup
clear;
clc;
fprintf('=== RET Simulation Example ===\n\n');

%% Add toolkit to path
addpath('../matlab');

%% Base configuration
frequency = 1800e6;  % 1800 MHz (LTE)
antennaHeight = 30;  % 30 meters
gain = 18;  % 18 dBi typical sector antenna
beamwidth = [65 7];  % 65° horizontal, 7° vertical

fprintf('Antenna Configuration:\n');
fprintf('  Frequency: %.0f MHz\n', frequency/1e6);
fprintf('  Height: %.0f m\n', antennaHeight);
fprintf('  Gain: %.0f dBi\n', gain);
fprintf('  Beamwidth: %.0f° × %.0f°\n\n', beamwidth(1), beamwidth(2));

%% Scenario 1: No tilt (0 degrees)
fprintf('=== Scenario 1: No Electrical Tilt ===\n');
sim0 = retSimulator(0, 'Height', antennaHeight, 'Gain', gain, 'Frequency', frequency);

%% Scenario 2: Moderate tilt (4 degrees)
fprintf('\n=== Scenario 2: 4° Electrical Tilt ===\n');
sim4 = retSimulator(4, 'Height', antennaHeight, 'Gain', gain, 'Frequency', frequency);

%% Scenario 3: High tilt (8 degrees)
fprintf('\n=== Scenario 3: 8° Electrical Tilt ===\n');
sim8 = retSimulator(8, 'Height', antennaHeight, 'Gain', gain, 'Frequency', frequency);

%% Scenario 4: Combined mechanical and electrical tilt
fprintf('\n=== Scenario 4: 3° Mechanical + 3° Electrical ===\n');
simCombined = retSimulator(3, 'Height', antennaHeight, 'Gain', gain, ...
    'MechTilt', 3, 'Frequency', frequency);

%% Compare coverage ranges
fprintf('\n=== Coverage Comparison ===\n');
fprintf('Tilt Angle    Coverage Range\n');
fprintf('--------------------------------\n');
fprintf('0° (no tilt)  %.0f m\n', sim0.coverage.range_m);
fprintf('4° tilt       %.0f m\n', sim4.coverage.range_m);
fprintf('8° tilt       %.0f m\n', sim8.coverage.range_m);
fprintf('3° + 3°       %.0f m\n', simCombined.coverage.range_m);

%% Visualize tilt comparison
figure('Name', 'RET Tilt Comparison', 'Position', [100 100 1400 500]);

% Coverage profiles
subplot(1,2,1);
hold on;
plot(sim0.coverage.distance/1000, sim0.coverage.receivedLevel, 'b-', 'LineWidth', 2);
plot(sim4.coverage.distance/1000, sim4.coverage.receivedLevel, 'g-', 'LineWidth', 2);
plot(sim8.coverage.distance/1000, sim8.coverage.receivedLevel, 'r-', 'LineWidth', 2);
plot([0 5], [-20 -20], 'k--', 'LineWidth', 1);
grid on;
xlabel('Distance (km)');
ylabel('Signal Level (dB)');
title('Coverage Profile Comparison');
legend('0° tilt', '4° tilt', '8° tilt', 'Threshold', 'Location', 'best');
ylim([-40 10]);

% Vertical patterns
subplot(1,2,2);
hold on;
plot(sim0.pattern.theta, sim0.pattern.patternV, 'b-', 'LineWidth', 2);
plot(sim4.pattern.theta, sim4.pattern.patternV, 'g-', 'LineWidth', 2);
plot(sim8.pattern.theta, sim8.pattern.patternV, 'r-', 'LineWidth', 2);
grid on;
xlabel('Elevation Angle (°)');
ylabel('Relative Gain (dB)');
title('Vertical Radiation Patterns');
legend('0° tilt', '4° tilt', '8° tilt', 'Location', 'best');
xlim([-20 20]);
ylim([-30 5]);

%% Tilt optimization sweep
fprintf('\n=== Tilt Optimization Sweep ===\n');
fprintf('Finding optimal tilt for maximum coverage...\n\n');

tiltAngles = 0:0.5:10;
coverageRanges = zeros(size(tiltAngles));

for i = 1:length(tiltAngles)
    tempSim = retSimulator(tiltAngles(i), 'Height', antennaHeight, ...
        'Gain', gain, 'Frequency', frequency);
    coverageRanges(i) = tempSim.coverage.range_m;
end

% Find optimal
[maxCoverage, maxIdx] = max(coverageRanges);
optimalTilt = tiltAngles(maxIdx);

figure('Name', 'Tilt Optimization');
plot(tiltAngles, coverageRanges, 'o-', 'LineWidth', 2, 'MarkerSize', 6);
hold on;
plot(optimalTilt, maxCoverage, 'r*', 'MarkerSize', 15, 'LineWidth', 2);
grid on;
xlabel('Electrical Tilt (degrees)');
ylabel('Coverage Range (m)');
title('Coverage Range vs Tilt Angle');
legend('Coverage', sprintf('Optimum (%.1f°)', optimalTilt), 'Location', 'best');

fprintf('Optimization Results:\n');
fprintf('  Optimal tilt: %.1f degrees\n', optimalTilt);
fprintf('  Maximum range: %.0f m\n', maxCoverage);

%% Near/far field balance analysis
fprintf('\n=== Near vs Far Field Analysis ===\n');

% Calculate signal at different distances for each tilt
distances = [100 500 1000 2000 3000];

fprintf('Signal level at different distances:\n');
fprintf('Distance(m)  0° tilt   4° tilt   8° tilt   Best\n');
fprintf('---------------------------------------------------\n');

for d = distances
    [~, idx] = min(abs(sim0.coverage.distance - d));
    
    sig0 = sim0.coverage.receivedLevel(idx);
    sig4 = sim4.coverage.receivedLevel(idx);
    sig8 = sim8.coverage.receivedLevel(idx);
    
    [maxSig, maxIdx] = max([sig0 sig4 sig8]);
    tiltLabels = {'0°', '4°', '8°'};
    bestTilt = tiltLabels{maxIdx};
    
    fprintf('%5.0f       %6.1f    %6.1f    %6.1f    %s\n', ...
        d, sig0, sig4, sig8, bestTilt);
end

%% Time-of-day optimization concept
fprintf('\n=== Time-of-Day Optimization Concept ===\n');
fprintf('Different tilts optimize for different scenarios:\n\n');

fprintf('Urban commute hours (morning/evening):\n');
fprintf('  Lower tilt (2-4°) extends range along highways\n');
fprintf('  Covers commuter traffic better\n\n');

fprintf('Business hours (mid-day):\n');
fprintf('  Moderate tilt (4-6°) balances near/far coverage\n');
fprintf('  Optimizes for concentrated users\n\n');

fprintf('Evening/night:\n');
fprintf('  Higher tilt (6-8°) focuses on nearby residential\n');
fprintf('  Reduces interference to distant cells\n\n');

%% Visualize one complete simulation
fprintf('Generating detailed visualization for 6° tilt...\n');
simDetail = retSimulator(6, 'Height', antennaHeight, 'Gain', gain, 'Frequency', frequency);
simDetail.visualize();

%% Key takeaways
fprintf('\n=== Key Takeaways ===\n');
fprintf('1. Increasing tilt reduces far-field coverage\n');
fprintf('2. Tilt improves near-field signal strength\n');
fprintf('3. Optimal tilt depends on coverage objectives\n');
fprintf('4. Combined mech + electrical tilt gives flexibility\n');
fprintf('5. RET enables dynamic optimization for traffic patterns\n');
fprintf('6. At %.0f m height, %.0f° tilt maximizes coverage range\n', ...
    antennaHeight, optimalTilt);
fprintf('\nExample complete!\n');
