# Models Directory

This directory contains reference antenna and transmission line models.

## Contents

- `antennaModels.mat` - Pre-configured antenna models
- `lineModels.mat` - Standard transmission line parameters

## Usage

Load models in MATLAB:

```matlab
load('models/antennaModels.mat');
load('models/lineModels.mat');
```

## Creating Your Own Models

You can save your custom configurations here:

```matlab
% Create custom antenna configuration
myAntenna.type = 'dipole';
myAntenna.frequency = 900e6;
myAntenna.impedance = 73 + 0j;

% Save it
save('models/myCustomAntenna.mat', 'myAntenna');
```

## Model Structure

### Antenna Models

Each antenna model contains:
- `type` - Antenna type (dipole, monopole, patch)
- `frequency` - Operating frequency (Hz)
- `impedance` - Complex impedance (ohms)
- `gain` - Gain in dBi
- `bandwidth` - Fractional bandwidth

### Line Models

Each transmission line model contains:
- `type` - Cable type (e.g., 'RG-213', 'LMR-400')
- `Z0` - Characteristic impedance (ohms)
- `loss_dB_m` - Loss per meter at reference frequency
- `VF` - Velocity factor
- `maxFreq` - Maximum recommended frequency (Hz)

## Future Extensions

This directory can be expanded with:
- Measured antenna data
- Manufacturer cable specifications
- Field-tested configurations
- Validation datasets
