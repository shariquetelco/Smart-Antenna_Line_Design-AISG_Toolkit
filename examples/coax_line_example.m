% Coaxial Cable Transmission Line Example
% This script demonstrates transmission line analysis and optimization
%
% Compatible with MATLAB R2024b

%% Setup
clear;
clc;
fprintf('=== Coaxial Cable Analysis Example ===\n\n');

%% Add toolkit to path
addpath('../matlab');

%% Define transmission line parameters
params.Z0 = 50;  % Characteristic impedance
params.length = 30;  % 30 meters
params.freq = 1800e6;  % 1800 MHz (LTE Band 3)
params.loss_dB_m = 0.3;  % Loss per meter
params.VF = 0.66;  % Velocity factor (polyethylene)

fprintf('Cable Type: 50-ohm coaxial (e.g., LMR-400 equivalent)\n');
fprintf('Length: %.0f m\n', params.length);
fprintf('Frequency: %.0f MHz\n', params.freq/1e6);
fprintf('Velocity Factor: %.2f\n\n', params.VF);

%% Scenario 1: Matched load
fprintf('=== Scenario 1: Matched Load (50 ohms) ===\n');
params.ZL = 50;  % Perfectly matched
line1 = transmissionLineModel(params);

%% Scenario 2: Mismatched load (antenna)
fprintf('\n=== Scenario 2: Mismatched Load (75 ohms) ===\n');
params.ZL = 75;  % Impedance mismatch
line2 = transmissionLineModel(params);

%% Scenario 3: Complex load impedance
fprintf('\n=== Scenario 3: Complex Load (60 + j30 ohms) ===\n');
params.ZL = 60 + 1j*30;  % Reactive mismatch
line3 = transmissionLineModel(params);

%% Compare scenarios
fprintf('\n=== Comparison ===\n');
fprintf('Scenario          VSWR    Return Loss  Input Z (ohms)\n');
fprintf('-------------------------------------------------------\n');
fprintf('Matched (50Ω)     %.2f    %.2f dB      %.1f %+.1fj\n', ...
    line1.vswr, line1.returnLoss, real(line1.inputZ), imag(line1.inputZ));
fprintf('Mismatch (75Ω)    %.2f    %.2f dB      %.1f %+.1fj\n', ...
    line2.vswr, line2.returnLoss, real(line2.inputZ), imag(line2.inputZ));
fprintf('Complex Load      %.2f    %.2f dB      %.1f %+.1fj\n', ...
    line3.vswr, line3.returnLoss, real(line3.inputZ), imag(line3.inputZ));

%% Frequency sweep analysis
fprintf('\n=== Frequency Response Analysis ===\n');
fprintf('Analyzing VSWR and loss across frequency range...\n');

freqRange = linspace(1500e6, 2100e6, 100);  % 1.5 to 2.1 GHz
vswrArray = zeros(size(freqRange));
lossArray = zeros(size(freqRange));

for i = 1:length(freqRange)
    tempParams = params;
    tempParams.freq = freqRange(i);
    tempParams.ZL = 75;  % Fixed mismatch
    tempLine = transmissionLineModel(tempParams);
    vswrArray(i) = tempLine.vswr;
    lossArray(i) = tempLine.loss_dB;
end

% Plot results
figure('Name', 'Transmission Line Frequency Response', 'Position', [100 100 1200 500]);

subplot(1,2,1);
plot(freqRange/1e6, vswrArray, 'LineWidth', 2);
grid on;
xlabel('Frequency (MHz)');
ylabel('VSWR');
title('VSWR vs Frequency (75Ω Load)');
yline(2.0, 'r--', 'VSWR = 2.0 Limit');

subplot(1,2,2);
plot(freqRange/1e6, lossArray, 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
grid on;
xlabel('Frequency (MHz)');
ylabel('Loss (dB)');
title('Insertion Loss vs Frequency');

%% Cable comparison
fprintf('\n=== Cable Type Comparison ===\n');
fprintf('Comparing different cable types for %.0f m run:\n\n', params.length);

cableTypes = {
    'RG-58',  0.65, 50
    'RG-213', 0.30, 50
    'LMR-400', 0.22, 50
    'LMR-600', 0.14, 50
    '7/8" Hardline', 0.09, 50
};

fprintf('Cable Type        Loss (dB)  Efficiency  Power Lost\n');
fprintf('-----------------------------------------------------\n');

for i = 1:size(cableTypes, 1)
    cableName = cableTypes{i, 1};
    lossdBm = cableTypes{i, 2};
    
    totalLoss = lossdBm * params.length;
    efficiency = 10^(-totalLoss/10);
    powerLost = (1 - efficiency) * 100;
    
    fprintf('%-15s   %.2f       %.1f%%      %.1f%%\n', ...
        cableName, totalLoss, efficiency*100, powerLost);
end

%% Optimization recommendation
fprintf('\n=== Optimization Recommendations ===\n');

% Calculate break-even for cable upgrade
basicCableCost = 5;  % $/meter
premiumCableCost = 12;  % $/meter
basicCableLoss = 0.30;
premiumCableLoss = 0.14;

costDiff = (premiumCableCost - basicCableCost) * params.length;
basicLoss = basicCableLoss * params.length;
premiumLoss = premiumCableLoss * params.length;
lossImprovement = basicLoss - premiumLoss;

fprintf('Basic cable (RG-213): $%.0f, Loss: %.2f dB\n', ...
    basicCableCost * params.length, basicLoss);
fprintf('Premium cable (LMR-400): $%.0f, Loss: %.2f dB\n', ...
    premiumCableCost * params.length, premiumLoss);
fprintf('Cost difference: $%.0f\n', costDiff);
fprintf('Loss improvement: %.2f dB (%.1f%% more power delivered)\n', ...
    lossImprovement, (10^(lossImprovement/10) - 1)*100);

%% Key takeaways
fprintf('\n=== Key Takeaways ===\n');
fprintf('1. Impedance mismatch increases with load deviation from Z0\n');
fprintf('2. Cable loss increases with frequency and length\n');
fprintf('3. Premium cables worth the cost for long runs\n');
fprintf('4. VSWR affects system performance but not line loss directly\n');
fprintf('5. At %.0f m, basic cable loses %.1f%% of power vs %.1f%% for premium\n', ...
    params.length, (1-10^(-basicLoss/10))*100, (1-10^(-premiumLoss/10))*100);
fprintf('\nExample complete!\n');
