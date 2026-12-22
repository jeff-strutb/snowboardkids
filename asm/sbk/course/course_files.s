# What a race is loaded with: the course's own files, then the riders'.

.set noreorder
.set noat
.set nomacro

# @routine 80043950 CourseLoadFiles
# WHAT IT DOES: Loads the files of the race's course and those every course uses.
# HOW: The course's model is read as it is into a block that must not move; its
#   pictures and its ground are unpacked, and GroundInit finds the ground's tables. One
#   more packed file goes with every course but 7. Then the files for what stands on a
#   course.
# Entry: nothing; the course is in course. Exit: nothing.
# @table 800E11A0 CourseLoadFiles_table
.section .text.CourseLoadFiles, "ax", @progbits
.globl CourseLoadFiles
CourseLoadFiles:
    lui $t6, %hi(course)
    lhu $t6, %lo(course)($t6)
    addiu $sp, $sp, -0x28
    sltiu $at, $t6, 0xA
    beq $at, $zero, 11f
     sw $ra, 0x14($sp)
    sll $t6, $t6, 2
    lui $at, %hi(CourseLoadFiles_table)
    addu $at, $at, $t6
    lw $t6, %lo(CourseLoadFiles_table)($at)
    nop
    jr $t6
     nop
1:
    lui $t7, 0xF                         # 0x000F0000
    lui $t8, 0xE                         # 0x000E0000
    addiu $t8, $t8, 0x35C0
    addiu $t7, $t7, -0x3660
    subu $a0, $t7, $t8
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $at, %hi(loaded_blocks+0x10)
    sh $v0, %lo(loaded_blocks+0x10)($at)
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0xE                         # 0x000E0000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, 0x35C0
    jal CartRead
     move $a1, $v0
    lui $a0, 0x16                        # 0x00160000
    lui $a1, 0x17                        # 0x00170000
    addiu $a1, $a1, 0x1480
    addiu $a0, $a0, 0x3410
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x22                        # 0x00220000
    lui $a1, 0x22                        # 0x00220000
    addiu $a1, $a1, 0x2500
    addiu $a0, $a0, -0x2630
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3B60
    addiu $a0, $a0, -0x3F10
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
2:
    lui $t9, 0xF                         # 0x000F0000
    lui $t0, 0xF                         # 0x000F0000
    addiu $t0, $t0, -0x3660
    addiu $t9, $t9, 0x6160
    subu $a0, $t9, $t0
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $at, %hi(loaded_blocks+0x10)
    sh $v0, %lo(loaded_blocks+0x10)($at)
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0xF                         # 0x000F0000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, -0x3660
    jal CartRead
     move $a1, $v0
    lui $a0, 0x17                        # 0x00170000
    lui $a1, 0x18                        # 0x00180000
    addiu $a1, $a1, -0x2DE0
    addiu $a0, $a0, 0x1480
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x22                        # 0x00220000
    lui $a1, 0x22                        # 0x00220000
    addiu $a1, $a1, 0x74A0
    addiu $a0, $a0, 0x2500
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x37F0
    addiu $a0, $a0, -0x3B60
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
3:
    lui $t1, 0x10                        # 0x00100000
    lui $t2, 0xF                         # 0x000F0000
    addiu $t2, $t2, 0x6160
    addiu $t1, $t1, -0x1260
    subu $a0, $t1, $t2
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $at, %hi(loaded_blocks+0x10)
    sh $v0, %lo(loaded_blocks+0x10)($at)
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0xF                         # 0x000F0000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, 0x6160
    jal CartRead
     move $a1, $v0
    lui $a0, 0x18                        # 0x00180000
    lui $a1, 0x18                        # 0x00180000
    addiu $a1, $a1, 0x6910
    addiu $a0, $a0, -0x2DE0
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x22                        # 0x00220000
    lui $a1, 0x23                        # 0x00230000
    addiu $a1, $a1, -0x51B0
    addiu $a0, $a0, 0x74A0
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3300
    addiu $a0, $a0, -0x37F0
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
4:
    lui $t3, 0x11                        # 0x00110000
    lui $t4, 0x10                        # 0x00100000
    addiu $t4, $t4, -0x1260
    addiu $t3, $t3, -0x5550
    subu $a0, $t3, $t4
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x10                        # 0x00100000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, -0x1260
    jal CartRead
     move $a1, $v0
    lui $a0, 0x18                        # 0x00180000
    lui $a1, 0x19                        # 0x00190000
    addiu $a1, $a1, 0x7490
    addiu $a0, $a0, 0x6910
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x23                        # 0x00230000
    lui $a1, 0x23                        # 0x00230000
    addiu $a1, $a1, 0x8E0
    addiu $a0, $a0, -0x51B0
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x26F0
    addiu $a0, $a0, -0x3300
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
5:
    lui $t5, 0x12                        # 0x00120000
    lui $t6, 0x11                        # 0x00110000
    addiu $t6, $t6, -0x5550
    addiu $t5, $t5, -0x7990
    subu $a0, $t5, $t6
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x11                        # 0x00110000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, -0x5550
    jal CartRead
     move $a1, $v0
    lui $a0, 0x19                        # 0x00190000
    lui $a1, 0x1A                        # 0x001A0000
    addiu $a1, $a1, 0x5620
    addiu $a0, $a0, 0x7490
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x23                        # 0x00230000
    lui $a1, 0x23                        # 0x00230000
    addiu $a1, $a1, 0x49E0
    addiu $a0, $a0, 0x8E0
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x2380
    addiu $a0, $a0, -0x26F0
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
6:
    lui $t7, 0x12                        # 0x00120000
    lui $t8, 0x12                        # 0x00120000
    addiu $t8, $t8, -0x7990
    addiu $t7, $t7, 0x5C90
    subu $a0, $t7, $t8
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x12                        # 0x00120000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, -0x7990
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1A                        # 0x001A0000
    lui $a1, 0x1B                        # 0x001B0000
    addiu $a1, $a1, 0x3160
    addiu $a0, $a0, 0x5620
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x23                        # 0x00230000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, -0x5830
    addiu $a0, $a0, 0x49E0
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x1FA0
    addiu $a0, $a0, -0x2380
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
7:
    lui $t9, 0x13                        # 0x00130000
    lui $t0, 0x12                        # 0x00120000
    addiu $t0, $t0, 0x5C90
    addiu $t9, $t9, 0x1A90
    subu $a0, $t9, $t0
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x12                        # 0x00120000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, 0x5C90
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1B                        # 0x001B0000
    lui $a1, 0x1C                        # 0x001C0000
    addiu $a1, $a1, 0x24B0
    addiu $a0, $a0, 0x3160
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, -0x1630
    addiu $a0, $a0, -0x5830
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x1160
    addiu $a0, $a0, -0x1FA0
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
8:
    lui $t1, 0x14                        # 0x00140000
    lui $t2, 0x13                        # 0x00130000
    addiu $t2, $t2, 0x1A90
    addiu $t1, $t1, -0x7B50
    subu $a0, $t1, $t2
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x13                        # 0x00130000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, 0x1A90
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1C                        # 0x001C0000
    lui $a1, 0x1D                        # 0x001D0000
    addiu $a1, $a1, -0x69D0
    addiu $a0, $a0, 0x24B0
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, -0x340
    addiu $a0, $a0, -0x1630
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    b 11f
     nop
9:
    lui $t3, 0x14                        # 0x00140000
    lui $t4, 0x14                        # 0x00140000
    addiu $t4, $t4, -0x7B50
    addiu $t3, $t3, -0xC50
    subu $a0, $t3, $t4
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x14                        # 0x00140000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, -0x7B50
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1D                        # 0x001D0000
    lui $a1, 0x1D                        # 0x001D0000
    addiu $a1, $a1, 0x3070
    addiu $a0, $a0, -0x69D0
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, 0x1160
    addiu $a0, $a0, -0x340
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0xE30
    addiu $a0, $a0, -0x1160
    jal FileLoadPacked
     li $a2, 0x1D
    b 11f
     nop
10:
    lui $t5, 0x14                        # 0x00140000
    lui $t6, 0x14                        # 0x00140000
    addiu $t6, $t6, -0xC50
    addiu $t5, $t5, 0x5380
    subu $a0, $t5, $t6
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x10($v1)
    lh $a0, 0x10($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x14                        # 0x00140000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, -0xC50
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1D                        # 0x001D0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x7D50
    addiu $a0, $a0, 0x3070
    jal FileLoadPacked
     li $a2, 0x9
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, 0x27D0
    addiu $a0, $a0, 0x1160
    jal FileLoadPacked
     li $a2, 0x1B
    jal GroundInit
     nop
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0xAD0
    addiu $a0, $a0, -0xE30
    jal FileLoadPacked
     li $a2, 0x1D
11:
    lui $t7, 0x15                        # 0x00150000
    lui $t8, 0x14                        # 0x00140000
    addiu $t8, $t8, 0x7910
    addiu $t7, $t7, -0x4BB0
    subu $a0, $t7, $t8
    jal MemoryTake
     sw $a0, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x14($v1)
    lh $a0, 0x14($v1)
    jal MemoryFix
     nop
    lui $a0, %hi(course_things_model_block)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     nop
    lui $a0, 0x14                        # 0x00140000
    lw $a2, 0x1C($sp)
    addiu $a0, $a0, 0x7910
    jal CartRead
     move $a1, $v0
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x3130
    addiu $a0, $a0, -0x7D50
    jal FileLoadPacked
     li $a2, 0xB
    lui $a0, 0x1E                        # 0x001E0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, -0x3F10
    addiu $a0, $a0, 0x74E0
    jal FileLoadPacked
     li $a2, 0x1C
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, -0x4630
    addiu $a0, $a0, -0x50D0
    jal FileLoadPacked
     li $a2, 0x2A
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop
.section .rodata.CourseLoadFiles_table, "a", @progbits
CourseLoadFiles_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b

# @routine 800440F4 CourseLoadRiders
# WHAT IT DOES: Loads the boards and each rider that takes part.
# HOW: The models are read as they are, the pictures and motions unpacked. A
#   rider's files are found by who he is, character, in three tables.
# Entry: nothing; the riders are set. Exit: nothing.
.section .text.CourseLoadRiders, "ax", @progbits
.globl CourseLoadRiders
CourseLoadRiders:
    addiu $sp, $sp, -0x38
    sw $s1, 0x18($sp)
    lui $s1, 0x15                        # 0x00150000
    lui $t6, 0x15                        # 0x00150000
    addiu $s1, $s1, -0x4BB0
    sw $s0, 0x14($sp)
    addiu $t6, $t6, 0x2A0
    sw $ra, 0x34($sp)
    subu $s0, $t6, $s1
    sw $s7, 0x30($sp)
    sw $s6, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    jal MemoryTake
     move $a0, $s0
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x18($v1)
    lh $a0, 0x18($v1)
    jal MemoryAddress
     nop
    move $a0, $s1
    move $a1, $v0
    jal CartRead
     move $a2, $s0
    lui $a0, 0x1F                        # 0x001F0000
    lui $a1, 0x1F                        # 0x001F0000
    addiu $a1, $a1, 0x1A90
    addiu $a0, $a0, -0xAD0
    jal FileLoadPacked
     li $a2, 0xD
    lui $s0, %hi(riders)
    lui $s6, %hi(rider_motion_rom_files)
    lui $s5, %hi(rider_picture_rom_files)
    lui $s4, %hi(rider_model_rom_files)
    addiu $s4, $s4, %lo(rider_model_rom_files)
    addiu $s5, $s5, %lo(rider_picture_rom_files)
    addiu $s6, $s6, %lo(rider_motion_rom_files)
    addiu $s0, $s0, %lo(riders)
    move $s1, $zero
    li $s7, 0x4
1:
    lb $t7, 0x13($s0)
    sll $t3, $s1, 1
    beq $t7, $zero, 2f
     lui $t4, %hi(loaded_blocks)
    lbu $t9, 0x10($s0)
    addiu $t4, $t4, %lo(loaded_blocks)
    sll $t0, $t9, 3
    addu $v0, $s4, $t0
    lw $t1, 0x4($v0)
    lw $t2, 0x0($v0)
    addu $s3, $t3, $t4
    subu $s2, $t1, $t2
    jal MemoryTake
     move $a0, $s2
    sh $v0, 0x1C($s3)
    lh $a0, 0x1C($s3)
    jal MemoryAddress
     nop
    lbu $t6, 0x10($s0)
    move $a1, $v0
    sll $t7, $t6, 3
    addu $t8, $s4, $t7
    lw $a0, 0x0($t8)
    jal CartRead
     move $a2, $s2
    lbu $t0, 0x10($s0)
    addiu $a2, $s1, 0x12
    sll $t1, $t0, 3
    addu $v0, $s5, $t1
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal FileLoadPacked
     nop
    lbu $t3, 0x10($s0)
    addiu $a2, $s1, 0x16
    sll $t4, $t3, 3
    addu $v0, $s6, $t4
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal FileLoadPacked
     nop
2:
    addiu $s1, $s1, 0x1
    bne $s1, $s7, 1b
     addiu $s0, $s0, 0x60C
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x24                        # 0x00240000
    addiu $a1, $a1, 0x5A80
    addiu $a0, $a0, 0x3270
    jal FileLoadPacked
     li $a2, 0x1E
    lw $ra, 0x34($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    lw $s6, 0x2C($sp)
    lw $s7, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38
