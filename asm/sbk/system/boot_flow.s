# What the game shows once it has started: the first screens, or with START held
# nothing before the title. Each routine is what the main task does until it
# is given another.

.set noreorder
.set noat
.set nomacro

# @routine 80072C30 BootFlowInit
# WHAT IT DOES: Begins the game: loads the first pictures and empties the
#   object list.
# HOW: Then waits ten frames in BootFlowWait.
# Entry: nothing. Exit: nothing.
.section .text.BootFlowInit, "ax", @progbits
.globl BootFlowInit
BootFlowInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, 0x3270
    addiu $a0, $a0, 0x27D0
    jal FileLoadPacked
     li $a2, 0x6
    jal ObjectListInit
     move $a0, $zero
    lui $t7, %hi(current_task)
    lw $t7, %lo(current_task)($t7)
    li $t6, 0xA
    lui $a0, %hi(BootFlowWait)
    addiu $a0, $a0, %lo(BootFlowWait)
    move $a1, $zero
    jal TaskSetStep
     sw $t6, 0x18($t7)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072C88 BootFlowWait
# WHAT IT DOES: Waits, then stops the motors of all four controllers.
# HOW: Counts the task's frames down.
# Entry: nothing. Exit: nothing.
.section .text.BootFlowWait, "ax", @progbits
.globl BootFlowWait
BootFlowWait:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t6, 0x18($v0)
    nop
    addiu $t7, $t6, -0x1
    sw $t7, 0x18($v0)
    lw $t8, 0x0($v1)
    nop
    lw $t9, 0x18($t8)
    nop
    bne $t9, $zero, 1f
     lw $ra, 0x14($sp)
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    lui $a0, %hi(BootFlowChoose)
    addiu $a0, $a0, %lo(BootFlowChoose)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072D04 BootFlowChoose
# WHAT IT DOES: Goes the longer way when START is held on the first controller.
# HOW: That way shows one screen more, PakNotesOpen.
# Entry: nothing. Exit: nothing.
.section .text.BootFlowChoose, "ax", @progbits
.globl BootFlowChoose
BootFlowChoose:
    lui $t6, %hi(buttons_held)
    lw $t6, %lo(buttons_held)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x1000
    beq $t7, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(BootFlowExtraScreen)
    addiu $a0, $a0, %lo(BootFlowExtraScreen)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(BootFlowFirstScreen)
    addiu $a0, $a0, %lo(BootFlowFirstScreen)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072D54 BootFlowExtraScreen
# WHAT IT DOES: Shows the screen that comes only with START held.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.BootFlowExtraScreen, "ax", @progbits
.globl BootFlowExtraScreen
BootFlowExtraScreen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(BootFlowFirstScreen)
    addiu $a0, $a0, %lo(BootFlowFirstScreen)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(PakNotesOpen)
    addiu $a1, $a1, %lo(PakNotesOpen)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072D98 BootFlowFirstScreen
# WHAT IT DOES: Shows the first screen.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.BootFlowFirstScreen, "ax", @progbits
.globl BootFlowFirstScreen
BootFlowFirstScreen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(BootFlowToTitle)
    addiu $a0, $a0, %lo(BootFlowToTitle)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(LogoOpen)
    addiu $a1, $a1, %lo(LogoOpen)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072DDC BootFlowToTitle
# WHAT IT DOES: Gives the game over to the title and ends itself.
# HOW: Starts the title as a task and ends its own group.
# Entry: nothing. Exit: nothing.
.section .text.BootFlowToTitle, "ax", @progbits
.globl BootFlowToTitle
BootFlowToTitle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(TitleToDemo)
    addiu $a1, $a1, %lo(TitleToDemo)
    li $a0, 0x3
    jal TaskStart
     li $a2, 0x64
    jal TaskEnd
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
