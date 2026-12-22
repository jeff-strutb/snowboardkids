# The panels of the race against the clock: the time of day, which must not
# come to half past eight, and the one item the rider holds.

.set noreorder
.set noat
.set nomacro

# @routine 8004F424 RaceClockInit
# WHAT IT DOES: Starts the clock.
# HOW: Sets it to 25 past eight.
# Entry: the clock. Exit: nothing.
.section .text.RaceClockInit, "ax", @progbits
.globl RaceClockInit
RaceClockInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $v0, 0x4                         # 0x0004293C
    ori $v0, $v0, 0x293C
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    sw $ra, 0x14($sp)
    jal LoadPacked
     sw $v0, 0x10($s0)
    jal CourseThingsLoadLargeFile
     sw $v0, 0xC($s0)
    lui $a0, %hi(RaceClockEnd)
    addiu $a0, $a0, %lo(RaceClockEnd)
    sw $v0, 0x4($s0)
    li $v0, 0x23
    sh $v0, 0x8($s0)
    li $v0, 0x68
    sh $v0, 0x0($s0)
    li $v0, 0x48
    sh $v0, 0x2($s0)
    jal TaskSetEnd
     sh $zero, 0x14($s0)
    lui $a0, %hi(RaceClockRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(RaceClockRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004F4A8 RaceClockRun
# WHAT IT DOES: Runs the clock and shows it.
# HOW: It stands still while the race is paused or the rider is over the goal. At half past eight the time is up; a rider at the goal before then, and by 0x4309E, has won. The colon blinks, and from 0x431AC on the color is another. The scene keeps the time for the clock at the goal.
# Entry: the clock. Exit: nothing.
.section .text.RaceClockRun, "ax", @progbits
.globl RaceClockRun
RaceClockRun:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x79($s0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x76($s0)
    bne $v0, $zero, 1f
     lui $v1, 0x8                         # 0x00080000
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    and $v0, $v0, $v1
    bne $v0, $zero, 2f
     lui $v1, 0x4                         # 0x000433C8
    lw $v0, 0x10($s1)
    ori $v1, $v1, 0x33C8
    beq $v0, $v1, 1f
     addiu $v0, $v0, 0x1
    bne $v0, $v1, 1f
     sw $v0, 0x10($s1)
    li $v0, 0x1
    sb $v0, 0x7D($s0)
    li $a0, 0x46
    jal SoundOnceFullEcho
     li $a1, 0x6
1:
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 3f
     nop
2:
    lw $v1, 0x10($s1)
    lui $v0, 0x4                         # 0x0004309E
    ori $v0, $v0, 0x309E
    slt $v0, $v0, $v1
    bne $v0, $zero, 3f
     li $v0, 0x1
    sb $v0, 0x7E($s0)
3:
    lw $v0, 0x10($s1)
    sw $v0, 0x54($s0)
    lw $a0, 0x10($s1)
    lui $v0, 0x8174                      # 0x81742E05
    ori $v0, $v0, 0x2E05
    mult $a0, $v0
    lui $a1, 0xF2B9                      # 0xF2B9D649
    ori $a1, $a1, 0xD649
    sra $v1, $a0, 31
    mfhi $t0
    addu $v0, $t0, $a0
    sra $v0, $v0, 14
    subu $a2, $v0, $v1
    sll $v0, $a2, 6
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 3
    addu $v0, $v0, $a2
    sll $v0, $v0, 4
    subu $a0, $a0, $v0
    mult $a0, $a1
    lhu $v0, 0x14($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x14($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    mfhi $t0
    addu $v1, $t0, $a0
    sra $v1, $v1, 9
    sra $a0, $a0, 31
    subu $a3, $v1, $a0
    li $v1, 0x28
    beql $v0, $v1, 4f
     sh $zero, 0x14($s1)
4:
    lw $v1, 0x10($s1)
    lui $v0, 0x4                         # 0x000431AB
    ori $v0, $v0, 0x31AB
    slt $v0, $v0, $v1
    beq $v0, $zero, 6f
     nop
    lh $v0, 0x14($s1)
    slti $v0, $v0, 0x14
    beq $v0, $zero, 5f
     addiu $a0, $sp, 0x20
    lui $a1, %hi(D_8009E8D4)
    j 8f
     addiu $a1, $a1, %lo(D_8009E8D4)
5:
    lui $a1, %hi(D_8009E8E0)
    j 8f
     addiu $a1, $a1, %lo(D_8009E8E0)
6:
    lh $v0, 0x14($s1)
    slti $v0, $v0, 0x14
    beq $v0, $zero, 7f
     addiu $a0, $sp, 0x20
    lui $a1, %hi(D_8009E8EC)
    j 8f
     addiu $a1, $a1, %lo(D_8009E8EC)
7:
    lui $a1, %hi(D_8009E8F8)
    addiu $a1, $a1, %lo(D_8009E8F8)
8:
    jal sprintf
     nop
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $a0, $sp, 0x20
    li $a1, 0x68
    li $a2, 0x50
    lw $v1, 0xC($s1)
    li $a3, 0xFF
    li $v0, 0x8
    sw $v0, 0x14($sp)
    sw $zero, 0x18($sp)
    jal MarkTextDraw
     sw $v1, 0x10($sp)
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004F69C RaceClockEnd
# WHAT IT DOES: Ends the clock.
# HOW: Gives its picture and the numbers back.
# Entry: the clock. Exit: nothing.
.section .text.RaceClockEnd, "ax", @progbits
.globl RaceClockEnd
RaceClockEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004F6D4 ItemBoxAloneInit
# WHAT IT DOES: Starts the box that shows the item a rider holds, alone.
# HOW: Finds the rider and loads the pictures.
# Entry: the panel, its who already set. Exit: nothing.
.section .text.ItemBoxAloneInit, "ax", @progbits
.globl ItemBoxAloneInit
ItemBoxAloneInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a2, 0x10($s0)
    lw $a1, 0x10($v0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3EF0
    li $v0, -0x10
    sh $v0, 0x0($s0)
    li $v0, -0x60
    sh $v0, 0x2($s0)
    sll $v1, $a2, 1
    addu $v1, $v1, $a2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a1, $a1, $v0
    sw $a1, 0xC($s0)
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x58E0
    jal LoadPacked
     li $a2, 0x2608
    lui $a0, %hi(ItemBoxAloneShow)
    addiu $a0, $a0, %lo(ItemBoxAloneShow)
    jal TaskRunStep
     sw $v0, 0x4($s0)
    lui $a0, %hi(ItemBoxAloneEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(ItemBoxAloneEnd)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004F760 ItemBoxAloneShow
# WHAT IT DOES: Shows the item a rider holds.
# HOW: A new one gets a flash, and the rider's mark for that is cleared.
# Entry: the panel. Exit: nothing.
.section .text.ItemBoxAloneShow, "ax", @progbits
.globl ItemBoxAloneShow
ItemBoxAloneShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    sw $ra, 0x1C($sp)
    lw $v0, 0xC($s0)
    lw $a0, 0x10($s0)
    addu $a3, $s0, $zero
    lbu $v0, 0xBD4($v0)
    addiu $a0, $a0, 0x8
    andi $a0, $a0, 0xFFFF
    addiu $v0, $v0, 0x7
    jal DrawAdd
     sh $v0, 0x8($s0)
    lw $v0, 0xC($s0)
    lbu $v0, 0xBD8($v0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 1f
     li $a2, 0x1
    lh $a0, 0x0($s0)
    lh $a1, 0x2($s0)
    lw $a3, 0x10($s0)
    sw $zero, 0x10($sp)
    addiu $a0, $a0, -0x8
    addiu $a1, $a1, -0x8
    jal BoxFlashMake
     addiu $a3, $a3, 0x8
    lw $v1, 0xC($s0)
    lbu $v0, 0xBD8($v1)
    andi $v0, $v0, 0xFD
    sb $v0, 0xBD8($v1)
1:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004F7F4 ItemBoxAloneEnd
# WHAT IT DOES: Ends the box that shows the item a rider holds.
# HOW: Gives the pictures back.
# Entry: the panel. Exit: nothing.
.section .text.ItemBoxAloneEnd, "ax", @progbits
.globl ItemBoxAloneEnd
ItemBoxAloneEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004F820 GoalClockInit
# WHAT IT DOES: Starts the clock that shows when the rider came to the goal.
# HOW: Loads its picture and the numbers.
# Entry: the clock. Exit: nothing.
.section .text.GoalClockInit, "ax", @progbits
.globl GoalClockInit
GoalClockInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x508
    jal CourseThingsLoadLargeFile
     sw $v0, 0xC($s0)
    lui $a0, %hi(GoalClockEnd)
    addiu $a0, $a0, %lo(GoalClockEnd)
    sw $v0, 0x4($s0)
    li $v0, 0x23
    sh $v0, 0x8($s0)
    li $v0, -0x4C
    sh $v0, 0x0($s0)
    li $v0, -0x30
    sh $v0, 0x2($s0)
    jal TaskSetEnd
     sh $zero, 0x10($s0)
    lui $a0, %hi(GoalClockShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(GoalClockShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004F898 GoalClockShow
# WHAT IT DOES: Shows the time at the goal in hours, minutes and seconds.
# HOW: The scene has kept it; the colon blinks.
# Entry: the clock. Exit: nothing.
.section .text.GoalClockShow, "ax", @progbits
.globl GoalClockShow
GoalClockShow:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a0, 0x54($v0)
    lui $v0, 0x8174                      # 0x81742E05
    ori $v0, $v0, 0x2E05
    mult $a0, $v0
    lui $a1, 0xF2B9                      # 0xF2B9D649
    ori $a1, $a1, 0xD649
    sra $v1, $a0, 31
    mfhi $t0
    addu $v0, $t0, $a0
    sra $v0, $v0, 14
    subu $a2, $v0, $v1
    sll $v0, $a2, 6
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 3
    addu $v0, $v0, $a2
    sll $v0, $v0, 4
    subu $a0, $a0, $v0
    mult $a0, $a1
    lui $a1, 0x38E3                      # 0x38E38E39
    ori $a1, $a1, 0x8E39
    sra $v1, $a0, 31
    mfhi $t0
    addu $v0, $t0, $a0
    sra $v0, $v0, 9
    subu $a3, $v0, $v1
    sll $v0, $a3, 4
    addu $v0, $v0, $a3
    sll $v0, $v0, 3
    subu $v0, $v0, $a3
    sll $v0, $v0, 2
    subu $a0, $a0, $v0
    mult $a0, $a1
    lhu $v0, 0x10($s0)
    sra $a0, $a0, 31
    addiu $v0, $v0, 0x1
    sh $v0, 0x10($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    mfhi $t0
    sra $v1, $t0, 1
    subu $a0, $v1, $a0
    li $v1, 0x28
    beql $v0, $v1, 1f
     sh $zero, 0x10($s0)
1:
    lh $v0, 0x10($s0)
    slti $v0, $v0, 0x14
    beq $v0, $zero, 2f
     sw $a0, 0x10($sp)
    lui $a1, %hi(D_8009E904)
    addiu $a1, $a1, %lo(D_8009E904)
    j 3f
     addiu $a0, $sp, 0x20
2:
    addiu $a0, $sp, 0x20
    lui $a1, %hi(D_8009E914)
    addiu $a1, $a1, %lo(D_8009E914)
3:
    jal sprintf
     nop
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $a0, $sp, 0x20
    li $a1, -0x54
    li $a2, -0x28
    lw $v1, 0xC($s0)
    li $a3, 0xFF
    li $v0, 0x8
    sw $v0, 0x14($sp)
    sw $zero, 0x18($sp)
    jal MarkTextDraw
     sw $v1, 0x10($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004F9E8 GoalClockEnd
# WHAT IT DOES: Ends the clock at the goal.
# HOW: Gives its picture and the numbers back.
# Entry: the clock. Exit: nothing.
.section .text.GoalClockEnd, "ax", @progbits
.globl GoalClockEnd
GoalClockEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
