% Simple Dipole Antenna Example
% This script demonstrates basic antenna line design for a dipole antenna
%
% Compatible with MATLAB R2024b

%% Setup
clear;
clc;
fprintf('=== Simple Dipole Antenna Example ===\n\n');

%% Add toolkit to path
addpath('../matlab');

%% Define operating parameters
frequency = 900e6;  % 900 MHz (typical cellular band)
antennaType = 'dipole';
lineLength = 20;  % 20 meters of feed line
lineZ0 = 50;  % 50 ohm coaxial cable

fprintf('Operating Frequency: %.0f MHz\n', frequency/1e6);
fprintf('Antenna Type: %s\n', antennaType);
fprintf('Feed Line Length: %.0f m\n\n', lineLength);

%% Design the antenna line system
antennaSystem = antennaLineDesigner(frequency, antennaType, ...
    'LineImpedance', lineZ0, ...
    'LineLength', lineLength, ...
    'LineLoss', 0.25);  % 0.25 dB/m typical for RG-213

%% Analyze transmission line
lineParams.Z0 = lineZ0;
lineParams.length = lineLength;
lineParams.freq = frequency;
lineParams.ZL = antennaSystem.antennaZ;  % Antenna impedance as load

lineModel = transmissionLineModel(lineParams);

%% Calculate system performance
fprintf('=== System Performance ===\n');
fprintf('Antenna VSWR: %.2f:1\n', antennaSystem.vswr);
fprintf('Return Loss: %.2f dB\n', antennaSystem.returnLoss);
fprintf('Feed Line Loss: %.2f dB\n', lineModel.loss_dB);
fprintf('Overall Efficiency: %.1f%%\n\n', antennaSystem.efficiency*100);

%% Visualize antenna pattern
fprintf('Generating antenna pattern visualization...\n');
antennaPatternPlotter(antennaType, frequency, 'PlotType', '2D');

%% What-if analysis: Different cable lengths
fprintf('\n=== Cable Length Analysis ===\n');
lengths = [5 10 20 30 50];
efficiency = zeros(size(lengths));

for i = 1:length(lengths)
    tempSys = antennaLineDesigner(frequency, antennaType, ...
        'LineLength', lengths(i), 'LineLoss', 0.25);
    efficiency(i) = tempSys.efficiency * 100;
end

figure('Name', 'Cable Length Analysis');
plot(lengths, efficiency, 'o-', 'LineWidth', 2, 'MarkerSize', 8);
grid on;
xlabel('Cable Length (m)');
ylabel('System Efficiency (%)');
title('System Efficiency vs Cable Length');

fprintf('\nCable Length Analysis:\n');
for i = 1:length(lengths)
    fprintf('  %2.0f m: %.1f%% efficiency\n', lengths(i), efficiency(i));
end

%% Key takeaways
fprintf('\n=== Key Takeaways ===\n');
fprintf('1. Dipole antenna has good natural match to 50-ohm systems\n');
fprintf('2. Cable loss increases linearly with length\n');
fprintf('3. Minimizing cable length improves overall efficiency\n');
fprintf('4. For %.0f m cable, loss is %.2f dB (%.1f%% power loss)\n', ...
    lineLength, lineModel.loss_dB, 100*(1 - 10^(-lineModel.loss_dB/10)));
fprintf('\nExample complete!\n');
