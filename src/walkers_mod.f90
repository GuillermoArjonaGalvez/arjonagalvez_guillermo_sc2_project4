module walkers_mod

    ! MODULE DESCRIPTION: Random walkers on a periodic N x N grid and the rules of the epidemic

    ! MODULES
    use mtmod, only: igrnd, grnd  ! Random numbers (from file mtfort90.f90)
    use parameters_mod, only: rk  ! Real type kind
    
    ! No implicit types
    implicit none

    ! DEFINITIONS
    type :: walker        ! Derived type for one random walker
        integer :: x, y   ! Position (site) on the grid; both coordinates go from 1 to N
        integer :: state  ! healthy (0), sick (1) or immune (2)
    end type walker

contains

    subroutine init_walkers(walkers, N, n0_sick, n0_vaxx)  ! Set the initial state of the walkers

        type(walker), intent(out) :: walkers(:)   ! All the walkers
        integer, intent(in) :: N                  ! Number of rows and columns in the N x N site grid
        integer, intent(in) :: n0_sick, n0_vaxx   ! Number of walkers that start sick and vaccinated (immune), respectively
        integer :: i                              ! Loop iterator

        do i = 1, size(walkers)

            ! Random site of the grid
            walkers(i)%x = igrnd(1, N)
            walkers(i)%y = igrnd(1, N)
            
            ! The sites are random, so we can simply make the first walkers sick and the next vaccinated
            if (i <= n0_sick) then
                walkers(i)%state = 1
            else if (i <= n0_sick + n0_vaxx) then
                walkers(i)%state = 2
            else
                walkers(i)%state = 0 ! The rest of the walkers are set as healthy
            end if

        end do

    end subroutine init_walkers

    subroutine move_walkers(walkers, N)  ! RULE 1: Every walker makes one random step

        type(walker), intent(inout) :: walkers(:)  ! All the walkers
        integer, intent(in) :: N                   ! Number of rows and columns in the N x N site grid
        integer :: i                               ! Loop iterator

        do i = 1, size(walkers)

            ! Five options with the same probability (0.2): stay, right, left, up or down
            select case (igrnd(1, 5))
                
                case (1)        ! Stay in the same site
                    ! Nothing changes, so no executable statement is required here

                case (2)        ! One step right
                    walkers(i)%x = walkers(i)%x + 1
                
                case (3)        ! One step left
                    walkers(i)%x = walkers(i)%x - 1
                
                case (4)        ! One step up
                    walkers(i)%y = walkers(i)%y + 1
                
                case (5)        ! One step down
                    walkers(i)%y = walkers(i)%y - 1
                
                case default    ! Impossible, but we check it anyway just in case
                    print '(a)', "*** Error: Wrong random direction in move_walkers"; stop 1
                
            end select

            ! Periodic boundaries: a walker that leaves the grid comes back on the opposite side
            ! (NOTE: "modulo(z,N)" wraps z into 0..N-1, so we shift coordinates down by 1, wrap them, and shift them back to 1..N)
            walkers(i)%x = modulo(walkers(i)%x - 1, N) + 1
            walkers(i)%y = modulo(walkers(i)%y - 1, N) + 1

        end do

    end subroutine move_walkers

    subroutine infect_walkers(walkers, N, p_c)  ! RULE 2: infections

        type(walker), intent(inout) :: walkers(:)  ! All the walkers
        integer, intent(in) :: N                   ! Number of rows and columns in the N x N site grid
        real(rk), intent(in) :: p_c                ! Probability of getting sick when sharing site with sick walker
        integer, allocatable :: sick_count(:,:)    ! Number of sick walkers in each site of the grid
        integer :: i                               ! Loop iterator

        ! Before any calculations, we allocate space for the sick walker counter and initialise it to zero on every site
        allocate(sick_count(N, N))
        sick_count = 0

        ! First, we count the sick walkers in every site
        do i = 1, size(walkers)
            
            if (walkers(i)%state == 1) then
                sick_count(walkers(i)%x, walkers(i)%y) = sick_count(walkers(i)%x, walkers(i)%y) + 1
            end if
        
        end do

        ! Then, a healthy walker in a site with at least one sick walker gets sick (probability p_c)
        do i = 1, size(walkers)
            
            if (walkers(i)%state == 0) then
                if (sick_count(walkers(i)%x, walkers(i)%y) > 0) then
                    if (grnd() < p_c) walkers(i)%state = 1
                end if
            end if
        
        end do

    end subroutine infect_walkers

    subroutine heal_walkers(walkers, p_h)  ! RULE 3: each sick walker heals with probability p_h

        type(walker), intent(inout) :: walkers(:)  ! All the walkers
        real(rk), intent(in) :: p_h                ! Probability of healing in a given step
        integer :: i                               ! Loop iterator

        do i = 1, size(walkers)
            
            if (walkers(i)%state == 1) then
                if (grnd() < p_h) walkers(i)%state = 2
            end if

        end do

    end subroutine heal_walkers

    function count_states(walkers) result(counts)  ! Count the number of healthy, sick and immune walkers

        type(walker), intent(in) :: walkers(:)  ! All the walkers
        integer :: counts(0:2)                  ! Result (index = walker state)

        counts(0) = count(walkers%state == 0)
        counts(1) = count(walkers%state == 1)
        counts(2) = count(walkers%state == 2)

    end function count_states

end module walkers_mod
