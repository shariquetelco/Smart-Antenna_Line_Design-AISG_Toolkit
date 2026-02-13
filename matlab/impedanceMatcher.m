function matchResult = impedanceMatcher(ZL, Z0, frequency, method)
% IMPEDANCEMATCHER Design impedance matching networks
%
% Syntax:
%   matchResult = impedanceMatcher(ZL, Z0, frequency, method)
%
% Description:
%   Designs impedance matching networks to transform load impedance ZL
%   to characteristic impedance Z0 using various matching techniques.
%
% Inputs:
%   ZL        - Load impedance (complex, in ohms)
%   Z0        - Target characteristic impedance (real, in ohms)
%   frequency - Operating frequency (Hz)
%   method    - Matching method: 'quarterwave', 'series', 'shunt', 'lc'
%
% Output:
%   matchResult - Structure containing:
%       .method          - Matching method used
%       .components      - Component values required
%       .matchedZ        - Resulting impedance
%       .vswr            - VSWR after matching
%       .bandwidth       - Approximate bandwidth
%       .description     - Text description of solution
%
% Methods:
%   'quarterwave' - Quarter-wave transformer (real impedances only)
%   'series'      - Series reactive element matching
%   'shunt'       - Shunt reactive element matching
%   'lc'          - L-network matching (LC components)
%
% Example:
%   % Match a 75-ohm antenna to 50-ohm line at 900 MHz
%   ZL = 75;
%   Z0 = 50;
%   freq = 900e6;
%   result = impedanceMatcher(ZL, Z0, freq, 'quarterwave');
%
% See also: antennaLineDesigner, transmissionLineModel

% Author: Smart AntennaLine Toolkit
% Version: 1.0
% Compatible with MATLAB R2024b

%% Input validation
validateattributes(ZL, {'numeric'}, {'scalar', 'finite'}, 'impedanceMatcher', 'ZL');
validateattributes(Z0, {'numeric'}, {'scalar', 'positive', 'finite'}, 'impedanceMatcher', 'Z0');
validateattributes(frequency, {'numeric'}, {'scalar', 'positive', 'finite'}, 'impedanceMatcher', 'frequency');

if nargin < 4
    method = 'lc';  % Default method
end

%% Physical constants
c = 299792458;  % Speed of light (m/s)
lambda = c / frequency;
omega = 2 * pi * frequency;

%% Initialize output structure
matchResult = struct();
matchResult.method = method;
matchResult.frequency = frequency;
matchResult.ZL = ZL;
matchResult.Z0 = Z0;

%% Perform matching based on selected method
switch lower(method)
    case 'quarterwave'
        matchResult = quarterWaveMatch(ZL, Z0, lambda, matchResult);
        
    case 'series'
        matchResult = seriesMatch(ZL, Z0, omega, matchResult);
        
    case 'shunt'
        matchResult = shuntMatch(ZL, Z0, omega, matchResult);
        
    case 'lc'
        matchResult = lcNetworkMatch(ZL, Z0, omega, matchResult);
        
    otherwise
        error('Unknown matching method: %s', method);
end

%% Display results
fprintf('\n--- Impedance Matching Results ---\n');
fprintf('Method: %s\n', matchResult.method);
fprintf('Load Impedance: %.2f %+.2fj Ω\n', real(ZL), imag(ZL));
fprintf('Target Impedance: %.2f Ω\n', Z0);
fprintf('Frequency: %.2f MHz\n', frequency/1e6);
fprintf('%s\n', matchResult.description);
fprintf('Resulting VSWR: %.2f:1\n', matchResult.vswr);
fprintf('----------------------------------\n\n');

end

%% Quarter-wave transformer matching
function result = quarterWaveMatch(ZL, Z0, lambda, result)
    % Quarter-wave transformer works for real impedances
    RL = real(ZL);
    XL = imag(ZL);
    
    if abs(XL) > 0.1
        warning('Quarter-wave transformer requires real load impedance. Using real part only.');
    end
    
    % Transformer impedance
    Ztransformer = sqrt(RL * Z0);
    
    % Physical length
    length = lambda / 4;
    
    result.components.transformerZ = Ztransformer;
    result.components.length_m = length;
    result.components.length_lambda = 0.25;
    result.matchedZ = Z0;
    result.vswr = 1.0;  % Perfect match at design frequency
    result.bandwidth = 0.1;  % Approximate 10% bandwidth
    result.description = sprintf('Quarter-wave transformer: Z = %.2f Ω, Length = %.3f m', ...
        Ztransformer, length);
end

%% Series reactance matching
function result = seriesMatch(ZL, Z0, omega, result)
    RL = real(ZL);
    XL = imag(ZL);
    
    % Series reactance needed to cancel load reactance
    Xseries = -XL;
    
    % Check if resistance matches
    if abs(RL - Z0) < 1
        % Only reactive component needed
        if Xseries > 0
            % Inductive
            L = Xseries / omega;
            result.components.type = 'inductor';
            result.components.L_nH = L * 1e9;
            result.components.X_ohms = Xseries;
            result.description = sprintf('Series inductor: L = %.2f nH (X = %.2f Ω)', ...
                L*1e9, Xseries);
        else
            % Capacitive
            C = -1 / (Xseries * omega);
            result.components.type = 'capacitor';
            result.components.C_pF = C * 1e12;
            result.components.X_ohms = Xseries;
            result.description = sprintf('Series capacitor: C = %.2f pF (X = %.2f Ω)', ...
                C*1e12, Xseries);
        end
        result.matchedZ = Z0;
        result.vswr = 1.0;
    else
        result.description = 'Series matching insufficient - resistance mismatch remains';
        result.matchedZ = RL;
        gamma = (RL - Z0) / (RL + Z0);
        result.vswr = (1 + abs(gamma)) / (1 - abs(gamma));
    end
    result.bandwidth = 0.05;  % Narrow bandwidth for single element
end

%% Shunt reactance matching
function result = shuntMatch(ZL, Z0, omega, result)
    GL = 1/real(ZL);  % Conductance
    BL = -imag(ZL)/abs(ZL)^2;  % Susceptance
    
    G0 = 1/Z0;
    
    % Shunt susceptance needed
    Bshunt = -BL;
    
    if abs(GL - G0) < 0.001
        Xshunt = -1/Bshunt;
        
        if Xshunt > 0
            L = Xshunt / omega;
            result.components.type = 'shunt_inductor';
            result.components.L_nH = L * 1e9;
            result.description = sprintf('Shunt inductor: L = %.2f nH', L*1e9);
        else
            C = -1 / (Xshunt * omega);
            result.components.type = 'shunt_capacitor';
            result.components.C_pF = C * 1e12;
            result.description = sprintf('Shunt capacitor: C = %.2f pF', C*1e12);
        end
        result.matchedZ = Z0;
        result.vswr = 1.0;
    else
        result.description = 'Shunt matching insufficient - conductance mismatch remains';
        result.matchedZ = 1/GL;
        gamma = (result.matchedZ - Z0) / (result.matchedZ + Z0);
        result.vswr = (1 + abs(gamma)) / (1 - abs(gamma));
    end
    result.bandwidth = 0.05;
end

%% LC network matching
function result = lcNetworkMatch(ZL, Z0, omega, result)
    RL = real(ZL);
    XL = imag(ZL);
    
    % L-network matching
    % Two possible topologies depending on impedance relationship
    
    if RL > Z0
        % High to low impedance - series element first
        Q = sqrt(RL/Z0 - 1);
        Xs = Q * Z0;
        Xp = RL / Q;
        
        % Series element (to ground side)
        if Xs > 0
            Ls = Xs / omega;
            result.components.series.type = 'inductor';
            result.components.series.L_nH = Ls * 1e9;
        else
            Cs = -1 / (Xs * omega);
            result.components.series.type = 'capacitor';
            result.components.series.C_pF = Cs * 1e12;
        end
        
        % Parallel element
        Xp_total = Xp - XL;
        if Xp_total > 0
            Lp = Xp_total / omega;
            result.components.parallel.type = 'inductor';
            result.components.parallel.L_nH = Lp * 1e9;
        else
            Cp = -1 / (Xp_total * omega);
            result.components.parallel.type = 'capacitor';
            result.components.parallel.C_pF = Cp * 1e12;
        end
        
        result.description = sprintf('LC network (high-to-low): Q = %.2f', Q);
        
    else
        % Low to high impedance - parallel element first
        Q = sqrt(Z0/RL - 1);
        Xp = RL * Q;
        Xs = Z0 / Q;
        
        % Parallel element
        Xp_total = Xp - XL;
        if Xp_total > 0
            Lp = Xp_total / omega;
            result.components.parallel.type = 'inductor';
            result.components.parallel.L_nH = Lp * 1e9;
        else
            Cp = -1 / (Xp_total * omega);
            result.components.parallel.type = 'capacitor';
            result.components.parallel.C_pF = Cp * 1e12;
        end
        
        % Series element
        if Xs > 0
            Ls = Xs / omega;
            result.components.series.type = 'inductor';
            result.components.series.L_nH = Ls * 1e9;
        else
            Cs = -1 / (Xs * omega);
            result.components.series.type = 'capacitor';
            result.components.series.C_pF = Cs * 1e12;
        end
        
        result.description = sprintf('LC network (low-to-high): Q = %.2f', Q);
    end
    
    result.matchedZ = Z0;
    result.vswr = 1.0;
    result.bandwidth = 0.15;  % Better bandwidth than single element
end
