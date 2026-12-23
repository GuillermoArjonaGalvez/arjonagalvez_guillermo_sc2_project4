module output_mod

    ! MODULE DESCRIPTION: Output files;  number of walkers in each state at every step, and grid configurations (xyz)

    ! MODULES
    use parameters_mod, only: rk  ! Real type kind
    use walkers_mod               ! Derived type walker

    ! No implicit types
    implicit none

    ! DEFINITIONS
    integer :: counts_unit = -1  ! Unit number of the counts file (-1: file not open)
    integer :: xyz_unit = -1     ! Unit number of the xyz file (-1: file not open)

contains

    subroutine open_output_files(counts_file, xyz_file)  ! Creates the output files

        character(len=*), intent(in) :: counts_file, xyz_file  ! Names of the files
        integer :: ios                                         ! Status of the open statements

        open(newunit = counts_unit, file = counts_file, status = "replace", action = "write", iostat = ios)
        if (ios /= 0) then
            print '(2a)', "*** Error: Cannot create the output file ", trim(counts_file); stop 1
        end if
        ! We write the header comment at the beginning of the counts file
        write(counts_unit, '(a)') "# step healthy sick immune"

        open(newunit = xyz_unit, file = xyz_file, status = "replace", action = "write", iostat = ios)
        if (ios /= 0) then
            print '(2a)', "*** Error: Cannot create the xyz file ", trim(xyz_file); stop 1
        end if

    end subroutine open_output_files

    subroutine write_counts(tstep, counts)  ! Writes one line of the counts file

        integer, intent(in) :: tstep        ! Time step
        integer, intent(in) :: counts(0:2)  ! Number of healthy, sick and immune walkers

        write(counts_unit, '(i0,3(1x,i0))') tstep, counts

    end subroutine write_counts

    subroutine write_xyz(tstep, walkers)  ! Writes one configuration to the xyz file

        integer, intent(in) :: tstep            ! Time step
        type(walker), intent(in) :: walkers(:)  ! All the walkers
        integer :: i                            ! Loop iterator

        ! 1st line: number of walkers. 2nd line: comment
        write(xyz_unit, '(i0)') size(walkers)
        write(xyz_unit, '(a,i0)') "#Step ", tstep

        ! One line per walker: state, x, y and z = 0.01*i (separates walkers in the same site)
        do i = 1, size(walkers)
            write(xyz_unit, '(i0,2(1x,f8.1),1x,f10.2)') walkers(i)%state, real(walkers(i)%x, rk), &
                real(walkers(i)%y, rk), 0.01_rk * real(i, rk)
        end do

    end subroutine write_xyz

    subroutine close_output_files()  ! Closes the output files that are open

        if (counts_unit /= -1) close(counts_unit)
        if (xyz_unit /= -1) close(xyz_unit)

    end subroutine close_output_files

end module output_mod
