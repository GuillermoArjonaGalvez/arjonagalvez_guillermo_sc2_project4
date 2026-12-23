#!/bin/bash

######## TESTS OF PART 3 ########
# Effect of the population density, of p_c and of initial vaccination rates (15 runs and their plots).
# Compile the program first (see the README file in the src directory). Then, while in
# this directory (run folder), run in this order:
#       chmod u+x run_tests.sh
#       ./run_tests.sh

# Compiled executable program
EXE=../src/epidemic

# Output settings (nothing is printed to screen, xyz file is left empty)
OUTPUT="print_interval=0 xyz_interval=0 xyz_file='tests.xyz'"
# (NOTE: The main program creates the xyz file even when xyz_interval = 0 (and leaves it empty), so
# the tests use their own xyz file, instead of the one named in input.dat, and delete it at the end.)

## TESTS ##
# When executing the epidemic program, we add this at the end of the command:
#    >> test_(variable).log: Instead of printing the result of every test run on screen, save it inside a log file.
#    || echo "(message)": If a test run stops with an error (exit status 1), print error message on screen

# Delete existing log files, so that we create new ones from scratch
rm -f test_popdensity.log
rm -f test_pc.log
rm -f test_vaxx.log

# TEST 1) Population density M/N**2: different numbers of walkers M on the same 50 x 50 grid
files=""
for M in 125 250 500 1000 2000
do
    $EXE input.dat M=$M $OUTPUT "counts_file='popdensity_M$M.dat'" >> test_popdensity.log || echo "*** Test run with M=$M failed"
    files="$files popdensity_M$M.dat"
done
python3 plot_countsper100.py popdensity.png $files

# TEST 2) Infection probability p_c: different probabilities of infection p_c
files=""
for pc in 0.02 0.05 0.1 0.2 0.5
do
    $EXE input.dat p_c=$pc $OUTPUT "counts_file='pc_$pc.dat'" >> test_pc.log || echo "*** Test run with p_c=$pc failed"
    files="$files pc_$pc.dat"
done
python3 plot_counts.py pc.png $files

# TEST 3) Vaccination fraction frac0_vaxx: proportion frac0_vaxx of the walkers that are immune at the start
files=""
for fvaxx in 0.0 0.2 0.4 0.6 0.8
do
    $EXE input.dat frac0_vaxx=$fvaxx $OUTPUT "counts_file='vaccinated_$fvaxx.dat'" >> test_vaxx.log || echo "*** Test run with frac0_vaxx=$fvaxx failed"
    files="$files vaccinated_$fvaxx.dat"
done
python3 plot_counts.py vaccination.png $files

# Delete the empty xyz file of the tests
rm -f tests.xyz   
