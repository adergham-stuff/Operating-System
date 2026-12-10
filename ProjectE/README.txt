Project E - Processes and Multitasking
Andrew Dergham, Mason Andrade, Chris Felumero, Omar Mahmoud
(builds on Project C - loading files and executing programs, and Project D - writing and deleting files)

1) what we did

- kernel.asm and userlib.asm
  Replaced with the Project E versions from the assignment. They add the timer interrupt routine
  (makeTimerInterrupt, returnFromTimer), initializeProgram, setKernelDataSegment and
  restoreDataSegment, and enableInterrupts for user programs.

- Project C (original contributions, still in the code)
  kernel.c
  Andrew
    ReadFile() searches the disk to find a file.
     If the file exists then the computer will load the data so the computer can use it
    executeProgram() finds a program then loads it to the computers memory and then runs it
     (rewritten in Project E, see Step 3 below)
  Chris
    terminate() Returns to the shell after a program is done running
     (changed in Project E, see Step 5 below)
    handleInterupt21() Handles requests from the shell and other programs
    These requests include printing text and reading inputs and finding files and running programs
    main() starts the operating system by setting up the system calls then launching the shell
  Mason
    type(filename) finds a file then displays what is inside it
    exec(filename) find a program then runs it
     (now starts the program as a new process, see shell.c below)
    Invalid commands get displayed as Bad command! if the user enters a incorrect command

- kernel.c (current state, plus the Project D and E additions)
  handleInterrupt21() handles requests from the shell and other programs
    (0 print, 1 read string, 2 read sector, 3 read file, 4 execute program, 5 terminate,
     6 write sector, 7 delete file, 8 write file, 9 kill process).
  main() sets up the system calls, loads the shell, then starts the timer.

  Project D (still here)
  writeSector(), deleteFile() and writeFile() for changing the disk.

  Project E (new)
  Mason
  Step 1  handleTimerInterrupt() runs on every timer tick (interrupt 8) and ends with returnFromTimer().
  Mason
  Step 2  Process table: processActive[8], processStackPointer[8] and currentProcess.
          fillProcessTable() sets every entry inactive with a stack pointer of 0xff00 and currentProcess to -1.
          Segment 0x2000 is entry 0 and 0x9000 is entry 7, so segment = (entry + 2) * 0x1000.
  Omar
  Step 3  executeProgram() was rewritten. It reads the file, finds a free process table entry, copies the
          program into that segment, calls initializeProgram() and marks the entry active. It returns right away
          and the timer starts the program later. The table is only touched between setKernelDataSegment() and
          restoreDataSegment(), because the data segment belongs to the caller during an interrupt 0x21 call.
  Andrew
  Step 4  Scheduler (round robin) inside handleTimerInterrupt(): save the stack pointer of the current process,
          move to the next active entry, then return to it with returnFromTimer(). It also draws the active
          process numbers at the top right of the screen.
  Omar
  Step 5  main() calls makeTimerInterrupt() only after the shell is loaded. terminate() now marks the calling
          process inactive and waits for the timer to switch away, instead of reloading the shell.
  Chris
  Step 6  killProcess(id) marks a process inactive so it is never scheduled again (interrupt 0x21, AX=9, BX=id).

- shell.c
  type filename      prints a file ("File not found" if it doesn't exist)
  exec filename      starts the program as a new process and the shell keeps running
                     ("Program not found" if it doesn't exist)
  dir                lists the files on the disk
  del filename       deletes a file
  copy file1 file2   copies a file
  create filename    makes a text file, one line at a time, until an empty line
  kill N             stops process N (0-7). kill 0 is refused, since process 0 is the shell.
  Anything else prints "Bad Command!".
  The shell, tstpr1, tstpr2, number and letter all call enableInterrupts() first so the timer can preempt them.

- number.c, letter.c   test programs that print a message over and over, so you can watch them run at the same time
- compileOS.sh         builds the disk, kernel, shell and all the user programs, and loads them onto diskc.img

Step 7 (process blocking, the challenge) was not done.

2) HOW TO VERIFY
    ./compileOS.sh
    java -jar simulator.jar        (disk image: diskc.img; click "Boot Disk C:" and then click the screen)

  Multitasking (steps 1-5)
    SHELL> exec number    counts up while you can keep typing commands
    SHELL> dir            works while number is counting. The digits at the top right show which processes are active
    SHELL> exec letter    letter and number print at the same time
    SHELL> exec tstpr2    prints its message, and the shell keeps working
    SHELL> exec nothere   Program not found

  Kill (step 6)
    SHELL> exec number
    SHELL> kill 1         number stops right away and the shell still works
    SHELL> kill 0         Can't kill the shell
    SHELL> kill 9         Usage: kill 0-7

  Files (project D commands, still working)
    SHELL> copy messag mess2    then   type mess2    prints the message
    SHELL> del messag           then   type messag   File not found
    SHELL> create tf            type two lines and then an empty line, then   type tf

  Note: the simulator only reads the disk when it starts, so close and reopen it after every ./compileOS.sh.
