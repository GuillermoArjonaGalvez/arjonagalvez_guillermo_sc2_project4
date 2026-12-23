### COUNT PERCENTAGES PLOT ###
# Plots the percentage of sick and immune walkers, as a function of the time step
# Usage:  python3 plot_countsper100.py figure.png file1.dat [file2.dat ...]
# Each .dat file is a counts file of the epidemic program

## IMPORT LIBRARIES

import sys                       # Obtain name data from the command-line arguments
import numpy as np               # Load the data from the .dat files
import matplotlib
matplotlib.use("Agg")            # Draw directly into a file (no window is needed)
import matplotlib.pyplot as plt  # Plotting

## DATA EXTRACTION

# The script needs at least 3 arguments: the script itself (1st argument),
# the name of the .png file it will create (2nd argument), and at least one
# .dat file (3rd argument onwards). If less than 3 arguments are detected,
# exit the script and print a basic usage instruction.

# (Note: the script allows for more than 1 .dat file so that all .dat files
# created in each of the tests can be plotted together.)

if len(sys.argv) < 3:
    sys.exit("Usage: python3 plot_countsper100.py figure.png file1.dat [file2.dat ...]")
figure_name = sys.argv[1]   # The name of the .png file
data_files = sys.argv[2:]   # The names of the .dat files

## PLOT CREATION

# Define the full figure for sick and immune plots (2 rows, 1 column, same x axis)
fig, (ax_sick, ax_immune) = plt.subplots(2, 1, sharex = True, figsize = (7, 7))

# For each .dat file from the arguments:
#   1. Extract data for time step and walker counts for each state
#   2. Calculate total number of walkers m as healthy + sick + immune (the same at every time step)
#   3. Divide sick and immune counts by m and multiply by 100 to turn them into percentages
#   4. Obtain file name without the extension
#   5. Create sick walkers plot
#   6. Create immune walkers plot

for name in data_files:
    step, healthy, sick, immune = np.loadtxt(name, comments = "#", usecols = (0, 1, 2, 3), unpack = True)
    m = healthy + sick + immune
    sick, immune = sick / m * 100, immune / m * 100
    label = name.rsplit(".", 1)[0]
    ax_sick.plot(step, sick, label = label)
    ax_immune.plot(step, immune, label = label)

# Set axis labels and place legend on the plot
ax_sick.set_ylabel("Sick walkers (%)")
ax_immune.set_ylabel("Immune walkers (%)")
ax_immune.set_xlabel("Time step")
ax_sick.legend()

# Better figure layout
fig.tight_layout()

# Save the .png file, with extra quality (dpi = Dots Per Inch)
fig.savefig(figure_name, dpi = 150)
print("Figure saved to", figure_name)
