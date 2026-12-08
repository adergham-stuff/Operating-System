#!/bin/bash
# Andrew Dergham, Mason Andrade, Chris Felumero, Omar Mahmoud
# Project E build script: builds the disk image, kernel, shell and all user programs

# 1. blank 512KB disk (1000 sectors) + bootloader in sector 0
dd if=/dev/zero of=diskc.img bs=512 count=1000
nasm bootload.asm
dd if=bootload of=diskc.img bs=512 conv=notrunc seek=0

# 2. host-side utility that copies files onto the disk image
gcc -o loadFile loadFile.c

# 3. kernel (kernel.asm now has the timer + process routines)
as86 -o kernel_asm.o kernel.asm
bcc -ansi -c -o kernel_c.o kernel.c
ld86 -d -o kernel kernel_c.o kernel_asm.o

# 4. user programs, all linked with userlib.asm (syscall + enableInterrupts)
as86 -o userlib.o userlib.asm
for p in shell tstpr1 tstpr2 number letter; do
    bcc -ansi -c -o $p.o $p.c
    ld86 -d -o $p $p.o userlib.o
done

# 5. put everything on the disk (kernel first so it lands at sector 3)
./loadFile kernel
./loadFile shell
./loadFile tstpr1
./loadFile tstpr2
./loadFile number
./loadFile letter
./loadFile message.txt
