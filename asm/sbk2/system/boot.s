# The start of the program: the first thread, and the idle thread it becomes.

.set noreorder
.set noat
.set nomacro

# @routine 80055FB0 BootStart
# WHAT IT DOES: Starts the game.
# HOW: Has the library set up and starts the idle thread, which does the rest.
# Entry: nothing. Exit: nothing.
.section .text.BootStart, "ax", @progbits
.globl BootStart
BootStart:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    jal osInitialize
     sw $s0, 0x18($sp)
    lui $s0, %hi(idle_thread)
    addiu $s0, $s0, %lo(idle_thread)
    addu $a0, $s0, $zero
    lui $v0, %hi(main_thread)
    addiu $v0, $v0, %lo(main_thread)
    sw $v0, 0x10($sp)
    li $v0, 0x2
    li $a1, 0x1
    lui $a2, %hi(BootIdleThread)
    addiu $a2, $a2, %lo(BootIdleThread)
    addu $a3, $zero, $zero
    jal osCreateThread
     sw $v0, 0x14($sp)
    jal osStartThread
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005600C BootIdleThread
# WHAT IT DOES: Starts the main thread, then idles for ever.
# HOW: Gives its own priority up, so that it only runs when nothing else does.
# Entry: what it was started with. Exit: never.
.section .text.BootIdleThread, "ax", @progbits
.globl BootIdleThread
BootIdleThread:
    addiu $sp, $sp, -0x20
    addu $a3, $a0, $zero
    sw $s0, 0x18($sp)
    lui $s0, %hi(main_thread)
    addiu $s0, $s0, %lo(main_thread)
    addu $a0, $s0, $zero
    li $a1, 0x2
    lui $v0, %hi(pads_port_events)
    addiu $v0, $v0, %lo(pads_port_events)
    sw $v0, 0x10($sp)
    li $v0, 0x2
    lui $a2, %hi(MainThread)
    addiu $a2, $a2, %lo(MainThread)
    sw $ra, 0x1C($sp)
    jal osCreateThread
     sw $v0, 0x14($sp)
    jal osStartThread
     addu $a0, $s0, $zero
    addu $a0, $zero, $zero
    jal osSetThreadPri
     addu $a1, $zero, $zero
1:
    j 1b
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
