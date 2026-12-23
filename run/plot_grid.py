### GRID PLOT ###
# Draws the walkers of one grid frame (configuration) of an xyz file of the epidemic program.
# Usage:  python3 plot_grid.py figure.png output_grid.xyz frame
# frame:  0 = first frame, 1 = second frame, ..., -1 = last frame

## IMPORT LIBRARIES

import sys                       # Obtain name data from the command-line arguments
import matplotlib
matplotlib.use("Agg")            # Draw directly into a file (no window is needed)
import matplotlib.pyplot as plt  # Plotting

## DATA EXTRACTION

# The script needs exactly 4 arguments, in this order: the script itself (1),
# the name of the .png file it will create (2), the .xyz data file (3), and
# the frame to extract from the xyz file (4). If the amount of arguments detected
# is different than 4, exit the script and print a basic usage instruction.

if len(sys.argv) != 4:
    sys.exit("Usage: python3 plot_grid.py figure.png output_grid.xyz frame")
figure_name, xyz_name, frame = sys.argv[1], sys.argv[2], int(sys.argv[3])

# Open the xyz file, and read all of it into a list of lines
with open(xyz_name) as f:
    lines = f.read().splitlines()

# Split the list of lines into frames
# Each element in "frames" is a pair, with:
#   1. Comment line ("#Step ...")
#   2. List of walkers (for each walker: state x y z)

frames = []  # The frame list starts empty

# Loop steps:
#   1. Obtain m = Number of walkers
#   2. Add the element pair to "frames":
#      - lines[i + 1] = Comment line
#      - List with elements line.split() = walker data
#        (we do this for every walker using a for loop)
#   3. Move to the next frame in the file

i = 0        # Start at first line in the file
while i < len(lines):
    m = int(lines[i])
    frames.append((lines[i + 1], [line.split() for line in lines[i + 2:i + 2 + m]]))
    i = i + 2 + m

# The epidemic program creates an empty xyz file when xyz_interval = 0
# If no frames were extracted (the file was empty), exit the script and print the error
if not frames:  
    sys.exit("No configurations in " + xyz_name + " (check whether xyz_interval = 0)")

# Select the data pair of the frame we want to print from the "frames" list
comment, walkers = frames[frame]

## PLOT CREATION

# Colour palette and name identifiers for healthy, sick and immune walkers, respectively
colours = {"0": "tab:green", "1": "tab:red", "2": "tab:blue"}
names = {"0": "healthy", "1": "sick", "2": "immune"}

# Define the plot's figure
fig, ax = plt.subplots(figsize = (6, 6))

# Create the grid plot, one state at a time
# Inside the outer for loop:
#    1. Collect coordinate x from walker w (w[1]), if its state (w[0]) is "state"
#    2. Collect coordinate y from walker w (w[2]), if its state (w[0]) is "state"
#    3. Draw all the walkers in state "state" (the label includes the number of them)

for state in ["0", "1", "2"]:
    x = [float(w[1]) for w in walkers if w[0] == state]
    y = [float(w[2]) for w in walkers if w[0] == state]
    ax.scatter(x, y, s = 10, color = colours[state], label = names[state] + " (" + str(len(x)) + ")")

# Title of the figure (the comment line, without the hash #)
ax.set_title(comment.lstrip("#"))  # e.g. "Step 100"

# Axis labels
ax.set_xlabel("x")
ax.set_ylabel("y")

# Set aspect ratio ("equal" creates a square) and place legend in the plot, centered and below the grid
ax.set_aspect("equal")
ax.legend(loc = "upper center", bbox_to_anchor = (0.5, -0.1), ncol = 3)

# Better figure layout
fig.tight_layout()

# Save the .png file, with extra quality (dpi = Dots Per Inch)
fig.savefig(figure_name, dpi = 150)
print("Figure saved to", figure_name)
