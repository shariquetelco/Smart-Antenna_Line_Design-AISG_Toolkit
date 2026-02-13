function antennaSystem = antennaLineDesigner(frequency, antennaType, varargin)
% ANTENNALINEDESIGNER Design and analyze antenna feed line systems
%
% Syntax:
%   antennaSystem = antennaLineDesigner(frequency, antennaType)
%   antennaSystem = antennaLineDesigner(frequency, antennaType, 'param', value)
%
% Description:
%   Creates an antenna system model with specified characteristics and
%   calculates key parameters including impedance, VSWR, and efficiency.
%
% Inputs:
%   frequency    - Operating frequency in Hz
%   antennaType  - Type of antenna: 'dipole', 'monopole', 'patch'
%   
% Optional Parameters:
%   'LineImpedance'   - Feed line characteristic impedance (default: 50 ohms)
%   'LineLength'      - Feed line length in meters (default: 10)
%   'LineLoss'        - Attenuation in dB/m (default: 0.2)
%
% Output:
%   antennaSystem - Structure containing:
%       .frequency       - Operating frequency
%       .antennaType     - Antenna type
%       .antennaZ        - Antenna impedance (complex)
%       .lineZ0          - Line characteristic impedance
%       .lineLength      - Physical line length
%       .vswr            - Voltage standing wave ratio
%       .returnLoss      - Return loss in dB
%       .efficiency      - System efficiency (0-1)
%       .wavelength      - Operating wavelength
%
% Example:
%   % Design a dipole system at 900 MHz
%   sys = antennaLineDesigner(900e6, 'dipole');
%   fprintf('VSWR: %.2f:1\n', sys.vswr);
%   fprintf('Efficiency: %.1f%%\n', sys.efficiency*100);
%
% See also: transmissionLineModel, impedanceMatcher

% Author: Smart AntennaLine Toolkit
% Version: 1.0
% Compatible with MATLAB R2024b

%% Input validation
validateattributes(frequency, {'numeric'}, {'scalar', 'positive', 'finite'}, ...
    'antennaLineDesigner', 'frequency');
validateattributes(antennaType, {'char', 'string'}, {'scalartext'}, ...
    'antennaLineDesigner', 'antennaType');

%% Parse optional parameters
p = inputParser;
addParameter(p, 'LineImpedance', 50, @(x) isnumeric(x) && isscalar(x) && x > 0);
addParameter(p, 'LineLength', 10, @(x) isnumeric(x) && isscalar(x) && x > 0);
addParameter(p, 'LineLoss', 0.2, @(x) isnumeric(x) && isscalar(x) && x >= 0);
parse(p, varargin{:});

lineZ0 = p.Results.LineImpedance;
lineLength = p.Results.LineLength;
lineLossdB = p.Results.LineLoss;

%% Physical constants
c = 299792458;  % Speed of light (m/s)
wavelength = c / frequency;

%% Antenna impedance calculation
switch lower(antennaType)
    case 'dipole'
        % Half-wave dipole impedance
        % Real part: radiation resistance ~73 ohms
        % Imaginary part: small reactive component
        radiationResistance = 73;
        reactance = 42.5 * (wavelength/(c/frequency) - 0.5);  % Frequency dependent
        antennaZ = radiationResistance + 1j*reactance;
        
    case 'monopole'
        % Quarter-wave monopole over ground plane
        % Approximately half the dipole impedance
        radiationResistance = 36.5;
        reactance = 21 * (wavelength/(c/frequency) - 0.25);
        antennaZ = radiationResistance + 1j*reactance;
        
    case 'patch'
        % Microstrip patch antenna
        % Typically higher impedance, depends on feed point
        % Simplified model
        radiationResistance = 150;
        reactance = 20;  % Small reactive component
        antennaZ = radiationResistance + 1j*reactance;
        
    otherwise
        error('Antenna type must be: dipole, monopole, or patch');
end

%% Reflection coefficient and VSWR
reflectionCoeff = (antennaZ - lineZ0) / (antennaZ + lineZ0);
reflectionMag = abs(reflectionCoeff);

if reflectionMag < 1
    vswr = (1 + reflectionMag) / (1 - reflectionMag);
else
    vswr = inf;  % Perfect reflection
end

%% Return loss
returnLoss = -20 * log10(reflectionMag);

%% Line loss calculation
% Total attenuation including mismatch
lineLossLinear = 10^(lineLossdB * lineLength / 10);
mismatchLoss = 1 - reflectionMag^2;  % Fraction of power delivered
efficiency = mismatchLoss / lineLossLinear;

%% Build output structure
antennaSystem = struct();
antennaSystem.frequency = frequency;
antennaSystem.antennaType = antennaType;
antennaSystem.antennaZ = antennaZ;
antennaSystem.lineZ0 = lineZ0;
antennaSystem.lineLength = lineLength;
antennaSystem.lineLoss_dB = lineLossdB * lineLength;
antennaSystem.vswr = vswr;
antennaSystem.returnLoss = returnLoss;
antennaSystem.reflectionCoeff = reflectionCoeff;
antennaSystem.efficiency = efficiency;
antennaSystem.wavelength = wavelength;

%% Display results
fprintf('\n--- Antenna Line Design Results ---\n');
fprintf('Frequency: %.2f MHz\n', frequency/1e6);
fprintf('Antenna Type: %s\n', antennaType);
fprintf('Antenna Impedance: %.2f %+.2fj Ω\n', real(antennaZ), imag(antennaZ));
fprintf('Line Impedance: %.2f Ω\n', lineZ0);
fprintf('VSWR: %.2f:1\n', vswr);
fprintf('Return Loss: %.2f dB\n', returnLoss);
fprintf('System Efficiency: %.1f%%\n', efficiency*100);
fprintf('-----------------------------------\n\n');

end
