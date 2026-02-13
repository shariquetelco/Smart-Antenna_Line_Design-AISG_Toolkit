function lineModel = transmissionLineModel(params)
% TRANSMISSIONLINEMODEL Model transmission line characteristics
%
% Syntax:
%   lineModel = transmissionLineModel(params)
%
% Description:
%   Calculates transmission line parameters including impedance, loss,
%   propagation constant, and VSWR for various load conditions.
%
% Input:
%   params - Structure with fields:
%       .Z0         - Characteristic impedance (ohms)
%       .length     - Physical length (meters)
%       .freq       - Operating frequency (Hz)
%       .loss_dB_m  - Attenuation constant (dB/m), optional (default: 0.2)
%       .VF         - Velocity factor, optional (default: 0.66)
%       .ZL         - Load impedance (ohms), optional (default: Z0)
%
% Output:
%   lineModel - Structure containing:
%       .Z0              - Characteristic impedance
%       .beta            - Phase constant (rad/m)
%       .wavelength      - Wavelength in line (m)
%       .loss_dB         - Total loss (dB)
%       .propDelay       - Propagation delay (s)
%       .inputZ          - Input impedance at generator
%       .vswr            - VSWR
%       .returnLoss      - Return loss (dB)
%       .calculateLoss   - Function handle for loss calculation
%       .plotResponse    - Function handle for frequency response
%
% Example:
%   params.Z0 = 50;
%   params.length = 15;
%   params.freq = 1800e6;
%   params.ZL = 75;  % Mismatched load
%   
%   line = transmissionLineModel(params);
%   fprintf('Input impedance: %.2f %+.2fj ohms\n', real(line.inputZ), imag(line.inputZ));
%
% See also: antennaLineDesigner, impedanceMatcher

% Author: Smart AntennaLine Toolkit
% Version: 1.0
% Compatible with MATLAB R2024b

%% Validate input structure
if ~isstruct(params)
    error('Input must be a structure with transmission line parameters');
end

requiredFields = {'Z0', 'length', 'freq'};
for i = 1:length(requiredFields)
    if ~isfield(params, requiredFields{i})
        error('params must contain field: %s', requiredFields{i});
    end
end

%% Extract parameters with defaults
Z0 = params.Z0;
length_m = params.length;
freq = params.freq;

if isfield(params, 'loss_dB_m')
    loss_dB_m = params.loss_dB_m;
else
    loss_dB_m = 0.2;  % Default attenuation
end

if isfield(params, 'VF')
    VF = params.VF;
else
    VF = 0.66;  % Typical for polyethylene
end

if isfield(params, 'ZL')
    ZL = params.ZL;
else
    ZL = Z0;  % Matched load
end

%% Physical constants and calculations
c = 299792458;  % Speed of light (m/s)

% Wavelength in free space
lambda0 = c / freq;

% Wavelength in transmission line
lambda = lambda0 * VF;

% Phase constant (rad/m)
beta = 2 * pi / lambda;

% Electrical length in radians
electricalLength = beta * length_m;

% Attenuation constant (Nepers/m)
alpha_Np_m = loss_dB_m / 8.686;

% Propagation constant
gamma = alpha_Np_m + 1j*beta;

% Total loss in dB
totalLoss_dB = loss_dB_m * length_m;

% Propagation delay
propDelay = length_m / (c * VF);

%% Input impedance calculation
% Input impedance looking into loaded transmission line
% Zin = Z0 * (ZL + Z0*tanh(gamma*l)) / (Z0 + ZL*tanh(gamma*l))

tanh_term = tanh(gamma * length_m);
Zin = Z0 * (ZL + Z0*tanh_term) / (Z0 + ZL*tanh_term);

%% VSWR calculation at input
reflectionCoeff = (Zin - Z0) / (Zin + Z0);
reflectionMag = abs(reflectionCoeff);

if reflectionMag < 1
    vswr = (1 + reflectionMag) / (1 - reflectionMag);
else
    vswr = inf;
end

returnLoss = -20 * log10(reflectionMag);

%% Build output structure
lineModel = struct();
lineModel.Z0 = Z0;
lineModel.length = length_m;
lineModel.frequency = freq;
lineModel.beta = beta;
lineModel.wavelength = lambda;
lineModel.loss_dB_m = loss_dB_m;
lineModel.loss_dB = totalLoss_dB;
lineModel.VF = VF;
lineModel.propDelay = propDelay;
lineModel.ZL = ZL;
lineModel.inputZ = Zin;
lineModel.vswr = vswr;
lineModel.returnLoss = returnLoss;

%% Add method for loss calculation
lineModel.calculateLoss = @() calculateLineLoss(loss_dB_m, length_m);

%% Add method for frequency response
lineModel.plotResponse = @(freqRange) plotFrequencyResponse(params, freqRange);

%% Display results
fprintf('\n--- Transmission Line Model ---\n');
fprintf('Characteristic Impedance: %.2f Ω\n', Z0);
fprintf('Length: %.2f m (%.2f wavelengths)\n', length_m, length_m/lambda);
fprintf('Frequency: %.2f MHz\n', freq/1e6);
fprintf('Total Loss: %.2f dB\n', totalLoss_dB);
fprintf('Propagation Delay: %.2f ns\n', propDelay*1e9);
fprintf('Load Impedance: %.2f %+.2fj Ω\n', real(ZL), imag(ZL));
fprintf('Input Impedance: %.2f %+.2fj Ω\n', real(Zin), imag(Zin));
fprintf('VSWR: %.2f:1\n', vswr);
fprintf('Return Loss: %.2f dB\n', returnLoss);
fprintf('------------------------------\n\n');

end

%% Helper function: Calculate line loss
function loss = calculateLineLoss(loss_dB_m, length_m)
    loss = loss_dB_m * length_m;
    fprintf('Total line loss: %.2f dB\n', loss);
end

%% Helper function: Plot frequency response
function plotFrequencyResponse(params, freqRange)
    if nargin < 2
        % Default frequency range: +/- 20% around center
        freqRange = linspace(params.freq*0.8, params.freq*1.2, 100);
    end
    
    % Calculate VSWR across frequency range
    vswrArray = zeros(size(freqRange));
    lossArray = zeros(size(freqRange));
    
    for i = 1:length(freqRange)
        tempParams = params;
        tempParams.freq = freqRange(i);
        tempModel = transmissionLineModel(tempParams);
        vswrArray(i) = tempModel.vswr;
        lossArray(i) = tempModel.loss_dB;
    end
    
    % Create figure with subplots
    figure('Name', 'Transmission Line Frequency Response', 'NumberTitle', 'off');
    
    subplot(2,1,1);
    plot(freqRange/1e6, vswrArray, 'LineWidth', 2);
    grid on;
    xlabel('Frequency (MHz)');
    ylabel('VSWR');
    title('VSWR vs Frequency');
    ylim([1 max(min(vswrArray)*2, 5)]);
    
    subplot(2,1,2);
    plot(freqRange/1e6, lossArray, 'LineWidth', 2, 'Color', [0.85 0.33 0.1]);
    grid on;
    xlabel('Frequency (MHz)');
    ylabel('Loss (dB)');
    title('Insertion Loss vs Frequency');
end
