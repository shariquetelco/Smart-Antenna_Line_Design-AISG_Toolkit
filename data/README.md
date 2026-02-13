# Data Directory

This directory stores sample datasets and measurement data.

## Purpose

Repository for:
- Sample measurement data
- Calibration datasets
- Test cases
- Validation data
- Example inputs

## Data Formats

Supported formats:
- `.mat` - MATLAB data files
- `.csv` - Comma-separated values
- `.txt` - Text data
- `.json` - Structured data

## Example Datasets

Future additions may include:
- Measured antenna patterns
- Field strength measurements
- Cable loss measurements
- VSWR sweep data
- RET tilt response data

## Using Data Files

Load data in MATLAB:

```matlab
% Load MAT file
load('data/sample_measurements.mat');

% Read CSV
data = readtable('data/field_strength.csv');

% Load text file
measurements = load('data/sweep_data.txt');
```

## Contributing Data

When adding datasets:
1. Include metadata (measurement date, equipment, conditions)
2. Document data format and units
3. Provide example usage code
4. Keep files < 10MB when possible
5. Add README for complex datasets

## Data Structure Example

For measurement data, include:
- Frequency points
- Measured values
- Uncertainty/error bounds
- Measurement conditions
- Equipment specifications
