# Quick Start Guide

Get started with the Smart AntennaLine Toolkit in 5 minutes.

## Step 1: Install MATLAB

You need MATLAB R2024b or later. If you don't have it:
- Students: Check if your university provides it
- Trial: Download 30-day trial from mathworks.com
- Alternative: Use GNU Octave (free, mostly compatible)

## Step 2: Download the Toolkit

### Option A: Download ZIP
1. Click the green "Code" button on GitHub
2. Select "Download ZIP"
3. Extract to `C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit`

### Option B: Clone with Git
```bash
cd C:\Shariq\matlab\antenna
git clone https://github.com/YOUR_USERNAME/Smart-AntennaLine-Toolkit.git
```

## Step 3: Setup in MATLAB

1. Open MATLAB
2. Navigate to the toolkit folder:
   ```matlab
   cd('C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit')
   ```
3. Add to path:
   ```matlab
   addpath('matlab')
   ```

## Step 4: Run Your First Example

Try the simple dipole example:

```matlab
cd examples
simple_dipole_example
```

This will:
- Design a dipole antenna system
- Calculate VSWR and efficiency
- Plot radiation patterns
- Show cable loss analysis

## Step 5: Try Other Examples

### Transmission Line Analysis
```matlab
coax_line_example
```

### RET Simulation
```matlab
ret_basic_simulation
```

## Basic Usage Examples

### Design an Antenna System

```matlab
% Design a monopole at 2.4 GHz
sys = antennaLineDesigner(2.4e9, 'monopole');

% Check the results
fprintf('VSWR: %.2f:1\n', sys.vswr);
fprintf('Efficiency: %.1f%%\n', sys.efficiency*100);
```

### Model a Transmission Line

```matlab
% Setup parameters
params.Z0 = 50;
params.length = 25;
params.freq = 1800e6;
params.ZL = 75;  % Mismatched load

% Create model
line = transmissionLineModel(params);
```

### Simulate RET

```matlab
% Simulate 5 degree electrical tilt
sim = retSimulator(5);
sim.visualize();
```

### Visualize Antenna Pattern

```matlab
% Plot patch antenna at 2.4 GHz
antennaPatternPlotter('patch', 2.4e9);
```

## Common Tasks

### Calculate VSWR

```matlab
% Given antenna impedance
Za = 75;  % 75 ohms
Z0 = 50;  % 50 ohm line

% Reflection coefficient
gamma = (Za - Z0) / (Za + Z0);

% VSWR
vswr = (1 + abs(gamma)) / (1 - abs(gamma));
fprintf('VSWR: %.2f:1\n', vswr);
```

### Design Impedance Matching

```matlab
% Match 75 ohms to 50 ohms at 900 MHz
result = impedanceMatcher(75, 50, 900e6, 'quarterwave');
```

### Compare Cable Types

```matlab
% Setup
params.Z0 = 50;
params.length = 30;
params.freq = 1800e6;

% Low-loss cable
params.loss_dB_m = 0.14;
line1 = transmissionLineModel(params);

% Standard cable
params.loss_dB_m = 0.30;
line2 = transmissionLineModel(params);

% Compare
fprintf('Low-loss: %.2f dB\n', line1.loss_dB);
fprintf('Standard: %.2f dB\n', line2.loss_dB);
```

## Understanding the Output

### Antenna Line Designer Output

```
--- Antenna Line Design Results ---
Frequency: 900.00 MHz           <- Operating frequency
Antenna Type: dipole            <- Type selected
Antenna Impedance: 73.00 +0.00j Ω  <- Complex impedance
Line Impedance: 50.00 Ω         <- Cable impedance
VSWR: 1.46:1                    <- How well matched (1:1 is perfect)
Return Loss: 13.98 dB           <- Higher is better (>10 dB good)
System Efficiency: 92.1%        <- Overall efficiency (accounting for cable loss)
```

### VSWR Guidelines

- 1.0:1 = Perfect (theoretical only)
- < 1.5:1 = Excellent
- 1.5 - 2.0:1 = Good (acceptable for most applications)
- 2.0 - 3.0:1 = Fair (may need improvement)
- > 3.0:1 = Poor (requires attention)

### Return Loss Guidelines

- > 20 dB = Excellent
- 15 - 20 dB = Very good
- 10 - 15 dB = Good
- < 10 dB = Needs improvement

## Customizing Examples

All example scripts can be modified. For instance, in `simple_dipole_example.m`:

```matlab
% Change these parameters to experiment:
frequency = 900e6;     % Try: 800e6, 1800e6, 2400e6
antennaType = 'dipole'; % Try: 'monopole', 'patch'
lineLength = 20;       % Try: 10, 30, 50
```

## Troubleshooting

### "Undefined function or variable"
**Solution:** Add the matlab folder to your path:
```matlab
addpath('C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit\matlab')
```

### "Unable to find examples"
**Solution:** Navigate to the examples folder:
```matlab
cd('C:\Shariq\matlab\antenna\Smart-AntennaLine-Toolkit\examples')
```

### Plots not appearing
**Solution:** Make sure figure windows aren't hidden. Try:
```matlab
shg  % Show graphics
```

## Next Steps

1. **Read the documentation** in the `docs` folder:
   - Start with `antenna_fundamentals.md`
   - Then read `transmission_lines.md`
   - Move to `antenna_line_design.md`
   - Finally `ret_system_basics.md`

2. **Modify the examples** to understand how parameters affect results

3. **Create your own analysis scripts** using the toolkit functions

4. **Explore advanced features** like frequency sweeps and optimization

## Getting Help

- Read the documentation in `/docs`
- Look at function comments in the MATLAB files
- Check the examples for usage patterns
- Open an issue on GitHub for bugs or questions

## Tips for Learning

1. **Start simple** - Run examples before modifying them
2. **Experiment** - Change one parameter at a time
3. **Visualize** - Use plots to understand behavior
4. **Compare** - Try different configurations side-by-side
5. **Document** - Save your configurations that work well

## Ready to Go!

You're now ready to design and analyze antenna systems. Start with the examples and work your way up to custom analysis.

For detailed information, see:
- `README.md` - Project overview
- `docs/` - Technical documentation
- `GITHUB_SETUP_GUIDE.md` - Git and GitHub help

Happy engineering!
