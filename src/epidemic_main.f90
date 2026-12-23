program epidemic

    ! ################# SCIENTIFIC COMPUTING II, FINAL PROJECT 4 #################
    ! ### Simple epidemic simulator: M random walkers on a periodic N x N grid ###

    ! MODULES
    use mtmod, only: sgrnd  ! Random numbers (from file mtfort90.f90)
    use parameters_mod      ! Data type kinds and parameters of the simulation (input file and command line)
    use walkers_mod         ! Random walkers and the rules of the epidemic
    use output_mod          ! Output files

    ! No implicit types
    implicit none

    ! DEFINITIONS
    ! (The parameters of the simulation are defined in module "parameters_mod")
    type(walker), allocatable :: walkers(:)  ! All the random walkers
    integer :: counts(0:2)                   ! Number of healthy, sick and immune walkers
    integer :: tstep = 0                     ! Time step (starts at zero)
    integer :: peak_sick, peak_tstep         ! Highest number of sick walkers and its time step
    integer :: end_tstep                     ! First time step with no sick walkers (a value of -1 means it was not reached)
    integer :: n_sick_total                  ! Number of all walkers that were sick at some point
    real(rk) :: cpu_t1, cpu_t2               ! CPU times at the start and at the end

    ! OBTENTION OF VALUES FOR PARAMETERS
    call read_parameters()   ! Input file, changes from the command line and checks
    call print_parameters()  ! We show them on the screen

    ! CALCULATIONS: INITIAL STATE
    
    ! Start time of calculations in this file
    call cpu_time(cpu_t1)   
    
    ! Initialize RNG for the calculations inside the "walkers_mod" module
    call sgrnd(seed)    
    
    ! Allocate space for the walkers, generate their initial states and count the number of them in each state
    allocate(walkers(M))    
    call init_walkers(walkers, N, n0_sick, n0_vaxx)
    counts = count_states(walkers)

    ! Open the output files (xyz_file is opened even if it is then left empty)
    call open_output_files(counts_file, xyz_file)

    ! Write the initial state (tstep = 0) in the output files
    call write_counts(tstep, counts)
    if (xyz_interval > 0) call write_xyz(tstep, walkers)

    ! Initialise the statistics of the epidemic
    peak_sick = counts(1)   ! Peak amount of sick walkers at the start is the initial amount of sick walkers
    peak_tstep = 0  ! Peak location is at the start
    end_tstep = -1  ! Since we start with some sick walkers, we have not reached a state with no sick walkers yet
    if (counts(1) == 0) end_tstep = tstep   ! If no walkers are sick at the start, then the "end step" is the start itself

    ! Header of the progress table on the screen (only printed if any progress output is printed on screen at all)
    if (print_interval > 0) then
        print '(/,a)', "       step    healthy       sick     immune"
        print '(4i11)', tstep, counts
    end if

    ! CALCULATIONS: TIME EVOLUTION
    do tstep = 1, n_steps

        ! The three rules of the epidemic
        call move_walkers(walkers, N)
        call infect_walkers(walkers, N, p_c)
        call heal_walkers(walkers, p_h)

        ! Update number of walkers in each state, then write it to the counts file
        counts = count_states(walkers)
        call write_counts(tstep, counts)

        ! Update peak sick walkers count and location (only if we have more sick walkers than at the previous peak)
        if (counts(1) > peak_sick) then
            peak_sick = counts(1)
            peak_tstep = tstep
        end if
        ! Set location of the end step (only if we have no sick walkers and we had not reached this state before)
        if (counts(1) == 0 .and. end_tstep == -1) end_tstep = tstep

        ! Write grid configuration every xyz_interval steps and print progress on screen every print_interval steps
        if (xyz_interval > 0) then
            if (mod(tstep, xyz_interval) == 0) call write_xyz(tstep, walkers)
        end if
        if (print_interval > 0) then
            if (mod(tstep, print_interval) == 0) print '(4i11)', tstep, counts
        end if

    end do

    ! Close the output files
    call close_output_files()

    ! Free the memory of the array of walkers (only if it was allocated at all)
    if (allocated(walkers)) deallocate(walkers)  
    
    ! End time of calculations in this file
    call cpu_time(cpu_t2)

    ! SUMMARY OF RESULTS

    ! Total amount of walkers that were ever sick = current sick + current immunised - initially vaccinated
    n_sick_total = counts(1) + counts(2) - n0_vaxx
    
    print *
    print '(a,i0,a)', " Simulation finished after ", n_steps, " steps."
    print '(a,3(1x,i0))', " Final numbers of healthy, sick and immune walkers:", counts
    print '(a,i0,a,i0)', " Highest number of sick walkers: ", peak_sick, " at step ", peak_tstep
    print '(a,i0)', " Total amount of walkers that were sick at some point: ", n_sick_total
    print '(a,f6.1,a)', " (As percentage of all the walkers:", 100.0_rk * real(n_sick_total, rk) / real(M, rk), " %)"
    if (end_tstep > 0) then
        print '(a,i0)', " The epidemic ended (no sick walkers left) at step ", end_tstep
    else if (end_tstep == 0) then
        print '(a)', " Did you seriously just run an epidemic simulator with no sick walkers at all from the start?"
    else
        print '(a)', " There are still sick walkers at the end of the simulation."
    end if
    print '(a,f9.3,a)', " CPU time used:", cpu_t2 - cpu_t1, " s"

    print *
    print *, "End of program."

    ! END OF PROGRAM

end program epidemic
