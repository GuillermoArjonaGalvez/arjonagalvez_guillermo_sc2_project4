module parameters_mod

    ! MODULE DESCRIPTION: Constants and parameters of the simulation (data type kinds, string lengths, default values),
    ! reading of the input file and of the command line, checking of the values and printing of the values on the screen

    ! MODULES
    use iso_fortran_env, only: real64  ! 8-byte real type kind

    ! No implicit types
    implicit none

    ! DEFINITIONS
    
    ! Constants of the simulation
    integer, parameter :: rk = real64   ! Double precision real type kind
    integer, parameter :: MAXBUF = 200  ! Length of strings (file names, arguments)
    
    ! Input parameters of the simulation and their default values (used if not given in the input)
    integer :: N = 50                                           ! Number of rows and columns in the N x N site grid
    integer :: M = 1000                                         ! Number of random walkers
    integer :: n_steps = 2000                                   ! Number of time steps
    integer :: n0_sick = 5                                      ! Number of sick walkers at the start
    real(rk) :: frac0_vaxx = 0.0_rk                             ! Fraction of walkers that are immune at the start
    real(rk) :: p_c = 0.1_rk                                    ! Probability of getting sick when sharing site with sick walker
    real(rk) :: p_h = 0.01_rk                                   ! Probability of healing in a given step
    integer :: seed = 12345                                     ! Seed of random numbers
    integer :: print_interval = 100                             ! Screen output every ... steps (0: never)
    integer :: xyz_interval = 20                                ! xyz output every ... steps (0: never)
    character(len=MAXBUF) :: counts_file = "output_counts.dat"  ! Output file: number of walkers in each state at every step
    character(len=MAXBUF) :: xyz_file = "output_grid.xyz"       ! Output file: grid configurations (xyz)

    ! Other variables
    character(len=MAXBUF) :: input_file                ! Name of the input file (first command-line argument)
    integer :: n0_vaxx                                 ! Number of immune walkers at the start (calculated)

    ! Namelist: list of the parameters that can be given in the input file and the command line
    namelist /init_params/ N, M, n_steps, n0_sick, frac0_vaxx, p_c, p_h, seed, print_interval, xyz_interval, counts_file, xyz_file

contains

    subroutine read_parameters()  ! Reads the input file and the command line, then checks them

        character(len=MAXBUF) :: arg             ! One command-line argument
        character(len=MAXBUF) :: msg             ! Error message given by Fortran
        character(len=MAXBUF+30) :: paramchange  ! Small namelist built from one argument name=value
        ! (NOTE: "paramchange" needs more length space than "arg" so that "&init_params " and " /" can fit inside it)
        integer :: n_args                        ! Number of command-line arguments
        integer :: i                             ! Loop iterator
        integer :: unit_in                       ! Unit number of the input file
        integer :: ios                           ! Status of the IO operations

        ! First argument: help option or name of the input file (required)
        n_args = command_argument_count()

        if (n_args == 0) then
            print '(a)', "*** Error: The name of the input file is missing"
            call print_help(); stop 1
        end if

        call get_command_argument(1, arg)

        if (arg == "-h" .or. arg == "--help") then
            call print_help(); stop
        end if

        if (index(arg, "=") /= 0) then  ! A change name=value cannot be the first argument
            print '(2a)', "*** Error: The first argument must be the name of the input file, not ", trim(arg)
            call print_help(); stop 1
        end if

        input_file = arg

        ! We open the input file and (if opened successfully) read the namelist from it; then, we close the input file
        open(newunit = unit_in, file = input_file, status = "old", action = "read", iostat = ios, iomsg = msg)
        if (ios /= 0) then
            print '(4a)', "*** Error: Cannot open the input file ", trim(input_file), ": ", trim(msg); stop 1
        end if
        read(unit_in, nml = init_params, iostat = ios, iomsg = msg)
        if (ios /= 0) then
            print '(4a)', "*** Error: Cannot read namelist init_params in ", trim(input_file), ": ", trim(msg); stop 1
        end if
        close(unit_in)

        ! Changes from the command line (from the 2nd argument on): each name=value is read as a tiny namelist
        do i = 2, n_args

            call get_command_argument(i, arg)
            
            if (index(arg, "=") == 0) then
                print '(3a)', "*** Error: Argument ", trim(arg), " is not of the form name=value"; stop 1
            end if
           
            paramchange = "&init_params " // trim(arg) // " /"
            read(paramchange, nml = init_params, iostat = ios, iomsg = msg)
            if (ios /= 0) then
                print '(4a)', "*** Error: Cannot use the argument ", trim(arg), ": ", trim(msg); stop 1
            end if
        
        end do

        call check_parameters()

    end subroutine read_parameters

    subroutine check_parameters() ! Stops the program if a parameter has an impossible value; also calculates n0_vaxx (see def)

        if (N < 1) then
            print '(a)', "*** Error: N must be at least 1"; stop 1
        end if
        if (M < 1) then
            print '(a)', "*** Error: M must be at least 1"; stop 1
        end if
        if (n_steps < 0) then
            print '(a)', "*** Error: n_steps cannot be negative"; stop 1
        end if
        if (n0_sick < 0 .or. n0_sick > M) then
            print '(a)', "*** Error: n0_sick must be between 0 and M"; stop 1
        end if
        if (frac0_vaxx < 0.0_rk .or. frac0_vaxx > 1.0_rk) then
            print '(a)', "*** Error: frac0_vaxx must be between 0 and 1"; stop 1
        end if
        if (p_c < 0.0_rk .or. p_c > 1.0_rk) then
            print '(a)', "*** Error: p_c must be between 0 and 1"; stop 1
        end if
        if (p_h < 0.0_rk .or. p_h > 1.0_rk) then
            print '(a)', "*** Error: p_h must be between 0 and 1"; stop 1
        end if
        ! (No check for "seed": any seed is allowed)
        if (print_interval < 0) then
            print '(a)', "*** Error: print_interval cannot be negative"; stop 1
        end if
        if (xyz_interval < 0) then
            print '(a)', "*** Error: xyz_interval cannot be negative"; stop 1
        end if

        ! Number of vaccinated walkers: the fraction times M, rounded to the nearest integer
        n0_vaxx = nint(frac0_vaxx * real(M, rk))
        if (n0_sick + n0_vaxx > M) then
            print '(a)', "*** Error: Too many sick (n0_sick) and vaccinated (n0_vaxx = frac0_vaxx * M) walkers at the start;"
            print '(a)', "*** their sum must be smaller than or equal to M"
            stop 1
        end if

    end subroutine check_parameters

    subroutine print_help()  ! Short usage help text, printed with the option -h (or --help)

        print '(a)', "Usage: epidemic input_file [name=value ...]"
        print '(a)', "  input_file:  file with the namelist &init_params (required)"
        print '(a)', "  name=value:  changes one parameter of the input file, e.g. p_c=0.2"
        print '(a)', "               (text values need quotes, e.g. ""counts_file='run2.dat'"")"
        print '(a)', "  -h, --help:  prints this help"

    end subroutine print_help

    subroutine print_parameters()  ! Prints the parameters of the simulation on the screen

        print '(a)', " ############## SIMPLE EPIDEMIC SIMULATOR ##############"
        print *
        print '(2a)', "  Input file                  : ", trim(input_file)
        print '(a,i0,a,i0)', "  Grid size N x N             : ", N, " x ", N
        print '(a,i0)', "  Number of walkers M         : ", M
        print '(a,f8.4)', "  Density M/N**2              : ", real(M, rk) / real(N, rk)**2
        print '(a,i0)', "  Number of time steps        : ", n_steps
        print '(a,i0)', "  Sick walkers at the start   : ", n0_sick
        print '(a,i0)', "  Vaccinated (immune) walkers : ", n0_vaxx
        print '(a,f8.4)', "  Infection probability pc    : ", p_c
        print '(a,f8.4)', "  Healing probability ph      : ", p_h
        print '(a,i0)', "  Seed of the random numbers  : ", seed
        print '(2a)', "  Counts output file          : ", trim(counts_file)
        if (xyz_interval > 0) then
            print '(3a,i0,a)', "  xyz grid output file        : ", trim(xyz_file), " (every ", xyz_interval, " steps)"
        else
            print '(3a)', "  xyz grid output file        : ", trim(xyz_file), " (empty; no steps written)"
        end if

    end subroutine print_parameters

end module parameters_mod
