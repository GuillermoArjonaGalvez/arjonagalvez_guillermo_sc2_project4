
### FOR INSTRUCTIONS READ FILE "README" ###

#Fortran compiler
FC = gfortran

#Compile flags
CFLAGS = -O2

#Source files
SOURCES = mtfort90.f90 parameters_mod.f90 walkers_mod.f90 output_mod.f90 epidemic_main.f90
OBJECTS = $(subst .f90,.o,$(SOURCES))

#Final executable name
PROGRAM = epidemic

# COMPILATION
$(PROGRAM): $(OBJECTS)
	$(FC) $(CFLAGS) -o $@ $^

# COMPILATION RULES: creation of .o and .mod files
%.o %.mod: %.f90
	$(FC) $(CFLAGS) -c $<
	@touch $@

# mtfort90.f90 and epidemic_main.f90 don't create a .mod file with their own name,
# so they get their own rule without .mod
mtfort90.o: mtfort90.f90
	$(FC) $(CFLAGS) -c $<
epidemic_main.o: epidemic_main.f90
	$(FC) $(CFLAGS) -c $<

# Dependencies between the files
# (parameters_mod.o has no dependencies)
walkers_mod.o: mtmod.mod parameters_mod.mod
output_mod.o: parameters_mod.mod walkers_mod.mod
epidemic_main.o: mtmod.mod parameters_mod.mod walkers_mod.mod output_mod.mod

# Delete object files, module files and the executable program.
.PHONY: clean
clean:
	rm -rf *.o *.mod $(PROGRAM)
