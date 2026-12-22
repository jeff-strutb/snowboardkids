# The signs over the town's doors: a sheet that opens with the house's name when
# the walker stands at the door, and an arrow at the two ways out of the town.

.set noreorder
.set noat
.set nomacro

# @routine 80036250 DoorSignsInit
# WHAT IT DOES: Starts watching the doors.
# HOW: No sign is up.
# Entry: the watch. Exit: nothing.
.section .text.DoorSignsInit, "ax", @progbits
.globl DoorSignsInit
DoorSignsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sb $zero, 0x0($a0)
    lui $a0, %hi(DoorSignsWatch)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DoorSignsWatch)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80036274 DoorSignsWatch
# WHAT IT DOES: Puts a sign up when the walker comes to a door.
# HOW: Doors 0 to 9 get a sign with a name, the two ways out an arrow. The next one waits until he has
#      left the door.
# Entry: the watch. Exit: nothing.
.section .text.DoorSignsWatch, "ax", @progbits
.globl DoorSignsWatch
DoorSignsWatch:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x424($s0)
    beql $v0, $zero, 4f
     sb $zero, 0x0($s1)
    lbu $v0, 0x0($s1)
    bne $v0, $zero, 4f
     nop
    lbu $v0, 0x425($s0)
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 1f
     addu $a1, $zero, $zero
    lui $a0, %hi(DoorSignInit)
    addiu $a0, $a0, %lo(DoorSignInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    addu $v1, $v0, $zero
    beq $v1, $zero, 3f
     li $v0, 0x1
    lbu $v0, 0x425($s0)
    j 2f
     sb $v0, 0x73($v1)
1:
    lui $a0, %hi(TownExitArrowInit)
    addiu $a0, $a0, %lo(TownExitArrowInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    addu $v1, $v0, $zero
    beq $v1, $zero, 3f
     li $v0, 0x1
    lbu $v0, 0x425($s0)
    sb $v0, 0x10($v1)
2:
    li $v0, 0x1
3:
    sb $v0, 0x0($s1)
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036328 DoorSignInit
# WHAT IT DOES: Starts a door's sign.
# HOW: Loads its four parts and the letters. The sign begins at a sixteenth of its size.
# Entry: the sign. Exit: nothing.
.section .text.DoorSignInit, "ax", @progbits
.globl DoorSignInit
DoorSignInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x5770
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x4ED0
    li $a2, 0x3108
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    li $a0, 0x1
    jal LettersLoad
     addu $s1, $v0, $zero
    lui $a0, %hi(DoorSignEnd)
    addiu $a0, $a0, %lo(DoorSignEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    addu $a0, $zero, $zero
    li $a2, 0xFF
    li $a1, 0x400
    addu $v1, $s0, $zero
    li $v0, 0x2CC
    sh $v0, 0x6E($s0)
    sh $v0, 0x70($s0)
    li $v0, 0x4000
    sh $v0, 0x6A($s0)
    sh $v0, 0x6C($s0)
    li $v0, 0xFF
    sb $zero, 0x72($s0)
    sh $zero, 0x64($s0)
    sh $zero, 0x66($s0)
    sh $v0, 0x68($s0)
1:
    sh $zero, 0x0($v1)
    sh $zero, 0x2($v1)
    sh $a0, 0x8($v1)
    sb $zero, 0x13($v1)
    sb $zero, 0x12($v1)
    sh $zero, 0xE($v1)
    sh $a2, 0x10($v1)
    sh $a1, 0xA($v1)
    sh $a1, 0xC($v1)
    sw $s1, 0x4($v1)
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x4
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x14
    lui $a0, %hi(DoorSignRun)
    addiu $a0, $a0, %lo(DoorSignRun)
    li $v1, 0xFF
    li $v0, 0x5
    sw $s2, 0x58($s0)
    sh $v1, 0x5C($s0)
    sb $v0, 0x60($s0)
    jal TaskSetStep
     sh $v1, 0x5E($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036424 DoorSignRun
# WHAT IT DOES: Runs and draws a door's sign.
# HOW: It grows past its size, settles at it, then trembles by a dot and changes its pictures every eight
#      frames. When the walker leaves the door it shrinks away. It hangs where the door's place is on the
#      screen, and the name is written over it from the sixth frame on.
# Entry: the sign. Exit: nothing.
# @table 8009E490 DoorSignRun_table
.section .text.DoorSignRun, "ax", @progbits
.globl DoorSignRun
DoorSignRun:
    addiu $sp, $sp, -0x58
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    lbu $v1, 0x72($s1)
    addu $s6, $v0, $zero
    sw $zero, 0x24($sp)
    sw $zero, 0x20($sp)
    sh $zero, 0x2A($sp)
    sh $zero, 0x28($sp)
    lbu $a0, 0x72($s1)
    sltiu $v1, $v1, 0x5
    sltiu $v0, $a0, 0x7
    beq $v0, $zero, 10f
     addu $s5, $v1, $zero
    sll $v0, $a0, 2
    lui $at, %hi(DoorSignRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(DoorSignRun_table)($at)
    jr $v0
     nop
1:
    lhu $a1, 0x6A($s1)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    addiu $v1, $a1, -0x300
    sll $v1, $v1, 16
    sra $v0, $v1, 16
    mult $v0, $a0
    lhu $v0, 0x64($s1)
    sra $v1, $v1, 31
    addiu $v0, $v0, 0x1
    sh $v0, 0x64($s1)
    mfhi $t2
    sra $v0, $t2, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 3
    subu $v1, $v1, $v0
    sll $v0, $v1, 16
    beq $v0, $zero, 2f
     li $v0, 0x300
    subu $v0, $a1, $v1
    j 6f
     sh $v0, 0x6A($s1)
2:
    sh $v0, 0x6A($s1)
    j 5f
     li $v0, 0x1
3:
    lui $a0, 0x6666                      # 0x66666667
    lhu $a1, 0x6A($s1)
    ori $a0, $a0, 0x6667
    li $v1, 0x400
    subu $v1, $v1, $a1
    sll $v1, $v1, 16
    sra $v0, $v1, 16
    mult $v0, $a0
    sra $v1, $v1, 31
    mfhi $t2
    sra $v0, $t2, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 3
    sll $v0, $v0, 19
    beq $v0, $zero, 4f
     addu $v0, $a1, $v1
    j 6f
     sh $v0, 0x6A($s1)
4:
    li $v0, 0x400
    sh $v0, 0x6A($s1)
    li $v0, 0xFF
    sh $v0, 0x68($s1)
    li $v0, 0x2
5:
    sb $v0, 0x72($s1)
6:
    lhu $v0, 0x6A($s1)
    j 10f
     sh $v0, 0x6C($s1)
7:
    lhu $v0, 0x66($s1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0xF
    sh $v0, 0x66($s1)
    sltiu $v0, $v0, 0x8
    bne $v0, $zero, 10f
     li $v0, -0x1
    sh $v0, 0x28($sp)
    j 10f
     sh $v0, 0x2A($sp)
8:
    lhu $a0, 0x6A($s1)
    lui $a1, 0x6666                      # 0x66666667
    ori $a1, $a1, 0x6667
    sll $v1, $a0, 16
    sra $v0, $v1, 16
    mult $v0, $a1
    sra $v1, $v1, 31
    mfhi $t2
    sra $v0, $t2, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 1
    addu $a0, $a0, $v1
    sh $a0, 0x6A($s1)
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    slti $a0, $a0, 0x4000
    bne $a0, $zero, 10f
     li $v0, 0x6
    j 10f
     sb $v0, 0x72($s1)
9:
    jal TaskEnd
     nop
10:
    lbu $v1, 0x72($s1)
    li $v0, 0x6
    beq $v1, $v0, 20f
     nop
    lbu $v0, 0x73($s1)
    sll $v0, $v0, 3
    lui $at, %hi(door_sign_places)
    addu $at, $at, $v0
    lw $v0, %lo(door_sign_places)($at)
    sw $v0, 0x10($sp)
    lbu $v0, 0x73($s1)
    sll $v0, $v0, 3
    lui $at, %hi(door_sign_places+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(door_sign_places+0x4)($at)
    sw $v0, 0x18($sp)
    lbu $v1, 0x425($s6)
    li $v0, 0x8
    bne $v1, $v0, 11f
     lui $v0, 0x48                        # 0x00480000
    lui $v0, 0x40                        # 0x00400000
11:
    sw $v0, 0x14($sp)
    addiu $a0, $sp, 0x20
    addiu $a1, $sp, 0x24
    jal ScreenPlaceFind
     addiu $a2, $sp, 0x10
    addu $s2, $zero, $zero
    addu $s0, $s1, $zero
    lui $v0, %hi(door_sign_corners)
    addiu $v0, $v0, %lo(door_sign_corners)
    addiu $s4, $v0, 0x2
    addu $s3, $v0, $zero
12:
    lh $v1, 0x0($s3)
    lh $v0, 0x6A($s1)
    sll $v1, $v1, 10
    div $zero, $v1, $v0
    bne $v0, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $v0, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 14f
     nop
    break 6
14:
    mflo $v1
    lh $a0, 0x0($s4)
    lh $v0, 0x6C($s1)
    sll $a0, $a0, 10
    div $zero, $a0, $v0
    bne $v0, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $v0, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 16f
     nop
    break 6
16:
    mflo $a0
    lw $v0, 0x20($sp)
    lhu $a1, 0x2A($sp)
    addu $v1, $v1, $v0
    lhu $v0, 0x28($sp)
    lw $a2, 0x24($sp)
    addiu $a1, $a1, -0x78
    addiu $v0, $v0, -0xA0
    addu $v1, $v1, $v0
    addu $a0, $a0, $a2
    addu $a0, $a0, $a1
    sh $v1, 0x0($s0)
    sh $a0, 0x2($s0)
    lhu $v0, 0x6A($s1)
    sh $v0, 0xA($s0)
    lhu $v0, 0x6C($s1)
    sh $v0, 0xC($s0)
    lbu $v0, 0x69($s1)
    sh $v0, 0x10($s0)
    lbu $v1, 0x72($s1)
    li $v0, 0x2
    bne $v1, $v0, 17f
     li $a0, 0x8
    sh $s2, 0x8($s0)
    sb $zero, 0x12($s0)
    lhu $v0, 0x66($s1)
    sltiu $v0, $v0, 0x9
    bne $v0, $zero, 18f
     andi $a1, $s5, 0xFF
    addiu $v0, $s2, 0x4
    sh $v0, 0x8($s0)
    li $a0, 0x8
17:
    andi $a1, $s5, 0xFF
18:
    lui $a2, %hi(SheetSpriteDrawScaledLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s0, $s0, 0x14
    addiu $s4, $s4, 0x4
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 12b
     addiu $s3, $s3, 0x4
    lhu $v0, 0x64($s1)
    sltiu $v0, $v0, 0x6
    bne $v0, $zero, 19f
     addiu $a0, $sp, 0x28
    lbu $v0, 0x73($s1)
    sll $v0, $v0, 2
    lui $a2, %hi(door_sign_names)
    addu $a2, $a2, $v0
    lw $a2, %lo(door_sign_names)($a2)
    addiu $a1, $sp, 0x2A
    jal DoorSignTextShift
     sw $a2, 0x54($s1)
    li $a0, 0x8
    addiu $a1, $s5, 0x1
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    addiu $a3, $s1, 0x50
    lw $t0, 0x20($sp)
    lhu $v0, 0x28($sp)
    lw $t1, 0x24($sp)
    lhu $v1, 0x2A($sp)
    addiu $v0, $v0, 0xA0
    subu $t0, $t0, $v0
    addiu $v1, $v1, 0x88
    subu $t1, $t1, $v1
    sh $t0, 0x50($s1)
    jal DrawAdd
     sh $t1, 0x52($s1)
19:
    lbu $v0, 0x424($s6)
    bne $v0, $zero, 20f
     li $v0, 0x5
    sb $v0, 0x72($s1)
    sh $zero, 0x64($s1)
20:
    lw $ra, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58
.section .rodata.DoorSignRun_table, "a", @progbits
DoorSignRun_table:
    .word 1b
    .word 3b
    .word 7b
    .word 10b
    .word 10b
    .word 8b
    .word 9b

# @routine 80036848 DoorSignEnd
# WHAT IT DOES: Ends a door's sign.
# HOW: Gives the parts and the letters back.
# Entry: the sign. Exit: nothing.
.section .text.DoorSignEnd, "ax", @progbits
.globl DoorSignEnd
DoorSignEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x58($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x58($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80036880 TownExitArrowInit
# WHAT IT DOES: Starts the arrow at a way out of the town.
# HOW: The one at the second way out is turned over.
# Entry: the arrow. Exit: nothing.
.section .text.TownExitArrowInit, "ax", @progbits
.globl TownExitArrowInit
TownExitArrowInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x5770
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x4ED0
    li $a2, 0x3108
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s0, 0x10($sp)
    lui $a0, %hi(TownExitArrowEnd)
    addiu $a0, $a0, %lo(TownExitArrowEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    lbu $v1, 0x10($s1)
    li $v0, 0x8
    sh $v0, 0x8($s1)
    li $v0, 0xFF
    sh $v0, 0xA($s1)
    li $v0, 0xB
    sh $zero, 0x0($s1)
    sh $zero, 0x2($s1)
    sw $s0, 0x4($s1)
    bne $v1, $v0, 1f
     sb $zero, 0xD($s1)
    li $v0, 0x1
    j 2f
     sb $v0, 0xC($s1)
1:
    sb $zero, 0xC($s1)
2:
    lui $a0, %hi(TownExitArrowDraw)
    addiu $a0, $a0, %lo(TownExitArrowDraw)
    sb $zero, 0x11($s1)
    jal TaskSetStep
     sb $zero, 0x12($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036920 TownExitArrowDraw
# WHAT IT DOES: Draws the arrow at a way out.
# HOW: It goes through four pictures, eight frames each, and ends when the walker leaves.
# Entry: the arrow. Exit: nothing.
.section .text.TownExitArrowDraw, "ax", @progbits
.globl TownExitArrowDraw
TownExitArrowDraw:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0x10($s0)
    sll $v1, $v1, 3
    lui $at, %hi(door_sign_places)
    addu $at, $at, $v1
    lw $v1, %lo(door_sign_places)($at)
    addiu $a0, $sp, 0x20
    sw $v1, 0x10($sp)
    lbu $v1, 0x10($s0)
    addiu $a1, $sp, 0x24
    addiu $a2, $sp, 0x10
    sll $v1, $v1, 3
    lui $a3, %hi(door_sign_places+0x4)
    addu $a3, $a3, $v1
    lw $a3, %lo(door_sign_places+0x4)($a3)
    addu $s1, $v0, $zero
    lui $v1, 0x4B                        # 0x004B0000
    sw $v1, 0x14($sp)
    jal ScreenPlaceFind
     sw $a3, 0x18($sp)
    lw $v0, 0x20($sp)
    lw $a0, 0x24($sp)
    lbu $v1, 0x12($s0)
    addiu $v0, $v0, -0xA0
    addiu $a0, $a0, -0x78
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x7
    sh $v0, 0x0($s0)
    sh $a0, 0x2($s0)
    bne $v1, $zero, 1f
     sb $v1, 0x12($s0)
    lbu $v0, 0x11($s0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3
    sb $v0, 0x11($s0)
1:
    lbu $v0, 0x11($s0)
    addiu $v0, $v0, 0x8
    sh $v0, 0x8($s0)
    lbu $v0, 0x424($s1)
    bne $v0, $zero, 2f
     li $a0, 0x8
    jal TaskEnd
     nop
    j 3f
     nop
2:
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80036A10 TownExitArrowEnd
# WHAT IT DOES: Ends the arrow.
# HOW: Gives its pictures back.
# Entry: the arrow. Exit: nothing.
.section .text.TownExitArrowEnd, "ax", @progbits
.globl TownExitArrowEnd
TownExitArrowEnd:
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

# @routine 80036A3C TownExitWatchInit
# WHAT IT DOES: Starts watching the two ways out of the town.
# HOW: They are doors 10 and 11.
# Entry: the watch. Exit: nothing.
.section .text.TownExitWatchInit, "ax", @progbits
.globl TownExitWatchInit
TownExitWatchInit:
    addiu $sp, $sp, -0x18
    li $v0, 0xA
    sw $ra, 0x10($sp)
    sb $v0, 0x0($a0)
    sb $zero, 0x1($a0)
    lui $a0, %hi(TownExitWatchRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownExitWatchRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80036A68 TownExitWatchRun
# WHAT IT DOES: Tells the town that the walker stands at a way out.
# HOW: He does when he is far enough from the middle and far enough round to one side.
# Entry: the watch. Exit: nothing.
.section .text.TownExitWatchRun, "ax", @progbits
.globl TownExitWatchRun
TownExitWatchRun:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lw $v1, 0x3F8($a0)
    lui $v0, 0x40                        # 0x00400000
    slt $v0, $v0, $v1
    beq $v0, $zero, 3f
     nop
    lh $v0, 0x3F4($a0)
    addu $v1, $v0, $zero
    slti $v0, $v0, 0x1001
    beql $v0, $zero, 1f
     addiu $v1, $v1, -0x2000
1:
    sll $v0, $v1, 16
    sra $v1, $v0, 16
    slti $v0, $v1, 0x821
    bne $v0, $zero, 2f
     slti $v0, $v1, -0x844
    li $v0, 0x1
    sb $v0, 0x424($a0)
    lbu $v0, 0x0($s0)
    j 3f
     sb $v0, 0x425($a0)
2:
    beq $v0, $zero, 3f
     li $v0, 0x1
    sb $v0, 0x424($a0)
    lbu $v0, 0x0($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x425($a0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80036AF8 DoorSignTextShift
# WHAT IT DOES: Finds how far a text is to be moved to stand in the middle of a sign.
# HOW: Adds up the letters' widths for each line and takes the widest; a line is 16 dots high. The room
#      is 160 by 56 dots.
# Entry: where to put the two distances, the text. Exit: both are written.
.section .text.DoorSignTextShift, "ax", @progbits
.globl DoorSignTextShift
DoorSignTextShift:
    addiu $sp, $sp, -0x10
    addu $t3, $zero, $zero
    lhu $t1, 0x0($a2)
    addu $t2, $zero, $zero
    ori $v0, $zero, 0xFFFF
    andi $v1, $t1, 0xFFFF
    beq $v1, $v0, 6f
     addu $t0, $zero, $zero
    ori $t7, $zero, 0xFFFD
    ori $t6, $zero, 0xFFFE
    ori $t5, $zero, 0xFFFC
    ori $t4, $zero, 0xFFFF
    andi $a3, $t1, 0xFFFF
1:
    bne $a3, $t7, 2f
     xori $v1, $a3, 0xFFFE
    andi $v0, $t2, 0xFF
    addu $v0, $sp, $v0
    sb $t0, 0x0($v0)
    addu $t0, $zero, $zero
    j 5f
     addiu $t2, $t2, 0x1
2:
    sltiu $v1, $v1, 0x1
    xori $v0, $a3, 0xFFFB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     nop
    j 5f
     addiu $t0, $t0, 0x4
3:
    bne $a3, $t5, 4f
     srl $v0, $t1, 12
    j 5f
     addiu $a2, $a2, 0x2
4:
    bnel $v0, $zero, 5f
     addu $t0, $v0, $t0
    addiu $t0, $t0, 0xC
5:
    addiu $a2, $a2, 0x2
    lhu $t1, 0x0($a2)
    bne $t1, $t4, 1b
     andi $a3, $t1, 0xFFFF
6:
    andi $v1, $t2, 0xFF
    addu $v0, $sp, $v1
    addiu $v1, $v1, 0x1
    beq $v1, $zero, 9f
     sb $t0, 0x0($v0)
    addu $a3, $sp, $zero
    addu $v1, $v1, $sp
7:
    lbu $a2, 0x0($a3)
    sltu $v0, $t3, $a2
    bnel $v0, $zero, 8f
     addu $t3, $a2, $zero
8:
    addiu $a3, $a3, 0x1
    slt $v0, $a3, $v1
    bne $v0, $zero, 7b
     nop
9:
    li $v0, 0xA0
    subu $v0, $v0, $t3
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    li $v1, 0x50
    subu $v1, $v1, $v0
    andi $v0, $t2, 0xFF
    addiu $v0, $v0, 0x1
    sll $v0, $v0, 4
    sh $v1, 0x0($a0)
    li $v1, 0x38
    subu $v1, $v1, $v0
    sra $v1, $v1, 1
    li $v0, 0x1C
    subu $v0, $v0, $v1
    sh $v0, 0x0($a1)
    jr $ra
     addiu $sp, $sp, 0x10
