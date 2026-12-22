# The items that lie about on a course, free for whoever comes first.

.set noreorder
.set noat
.set nomacro

# @routine 80044D1C LyingItemsLoad
# WHAT IT DOES: Starts the loading of the lying items: their pictures and the list of this course.
# HOW: Both are packed in the cartridge; the lists stand in a table.
# Entry: the task, its set filled in. Exit: nothing.
.section .text.LyingItemsLoad, "ax", @progbits
.globl LyingItemsLoad
LyingItemsLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3EF0
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x58E0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x2608
    lh $v1, 0x14($s0)
    sw $v0, 0xC($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(lying_item_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(lying_item_files)($a0)
    lui $a1, %hi(lying_item_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(lying_item_files+0x4)($a1)
    lui $a2, %hi(lying_item_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(lying_item_files+0x8)($a2)
    lui $a0, %hi(LyingItemsFree)
    addiu $a0, $a0, %lo(LyingItemsFree)
    sw $v0, 0x10($s0)
    jal TaskSetEnd
     sw $zero, 0x0($s0)
    lui $a0, %hi(LyingItemsSetOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LyingItemsSetOut)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80044DB0 LyingItemsSetOut
# WHAT IT DOES: Sets out the lying items once their list is loaded.
# HOW: Counts it, shows all of them and makes a matrix for each place.
# Entry: the task. Exit: nothing.
.section .text.LyingItemsSetOut, "ax", @progbits
.globl LyingItemsSetOut
LyingItemsSetOut:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lw $v0, 0x44($v0)
    lw $v1, 0x10($s0)
    addiu $v0, $v0, 0xF80
    sw $v0, 0x4($s0)
    lw $v0, 0x0($v1)
    addu $v1, $v1, $v0
    sw $v1, 0x8($s0)
    lw $v1, 0x8($s0)
    sh $zero, 0x16($s0)
    lb $v0, 0x0($v1)
    bltz $v0, 2f
     nop
1:
    lhu $v0, 0x16($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x16($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 12
    addu $v0, $v0, $v1
    lb $v0, 0x0($v0)
    bgez $v0, 1b
     nop
2:
    lh $a0, 0x16($s0)
    jal TaskGetBlock
     sll $a0, $a0, 6
    lh $v1, 0x16($s0)
    addu $s1, $zero, $zero
    blez $v1, 4f
     sw $v0, 0x0($s0)
    li $s3, 0x1
    lui $s2, %hi(ground_pull_x)
    addiu $s2, $s2, %lo(ground_pull_x)
3:
    lw $v0, 0x8($s0)
    sll $a1, $s1, 4
    addu $v0, $a1, $v0
    sb $s3, 0x0($v0)
    lw $v0, 0x8($s0)
    addu $a0, $s2, $zero
    li $a2, 0xC
    addu $a1, $a1, $v0
    jal memcpy
     addiu $a1, $a1, 0x4
    lw $v0, 0x0($s0)
    addiu $a0, $s2, -0x14
    sll $a1, $s1, 6
    jal MatrixFromXform
     addu $a1, $v0, $a1
    lh $v0, 0x16($s0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     nop
4:
    lui $a0, %hi(LyingItemsRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LyingItemsRun)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80044EC4 LyingItemsRun
# WHAT IT DOES: Gives a lying item to the rider who touches it.
# HOW: A shot comes three times, or nine in mode 3; one that is taken stays away.
# Entry: the task. Exit: what the rider holds.
.section .text.LyingItemsRun, "ax", @progbits
.globl LyingItemsRun
LyingItemsRun:
    addiu $sp, $sp, -0x38
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lh $v1, 0x16($s2)
    addu $s0, $zero, $zero
    blez $v1, 6f
     addu $s4, $v0, $zero
    li $s3, 0x3
    li $s5, 0x9
    addu $s1, $zero, $zero
1:
    lw $v0, 0x8($s2)
    addu $a0, $s1, $v0
    lb $v0, 0x0($a0)
    beq $v0, $zero, 5f
     li $a1, -0x1
    addiu $a0, $a0, 0x4
    jal TouchFindRider
     lui $a2, 0x10                        # 0x00100000
    addu $a0, $v0, $zero
    beq $a0, $zero, 5f
     nop
    lbu $v0, 0xBD9($a0)
    bne $v0, $zero, 5f
     nop
    lw $v0, 0x8($s2)
    addu $v1, $s1, $v0
    lb $v0, 0x1($v1)
    bne $v0, $zero, 3f
     nop
    lhu $v0, 0x2($v1)
    sb $s3, 0xBD3($a0)
    sb $v0, 0xBD2($a0)
    lbu $v0, 0x7A($s4)
    beql $v0, $s3, 2f
     sb $s5, 0xBD3($a0)
2:
    lbu $v0, 0xBD8($a0)
    j 4f
     ori $v0, $v0, 0x1
3:
    lbu $v0, 0xBD8($a0)
    lhu $v1, 0x2($v1)
    ori $v0, $v0, 0x2
    sb $v1, 0xBD4($a0)
4:
    sb $v0, 0xBD8($a0)
    lw $v0, 0x8($s2)
    addu $v0, $s1, $v0
    sb $zero, 0x0($v0)
    lw $a0, 0x8($s2)
    li $a1, 0x8
    addu $a0, $a0, $s1
    jal SoundAt
     addiu $a0, $a0, 0x4
5:
    lh $v0, 0x16($s2)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x10
    addu $s0, $zero, $zero
6:
    andi $a0, $s0, 0xFFFF
7:
    li $a1, 0x4
    lui $a2, %hi(LyingItemsDraw)
    addiu $a2, $a2, %lo(LyingItemsDraw)
    jal DrawAdd
     addu $a3, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     andi $a0, $s0, 0xFFFF
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80045010 LyingItemsFree
# WHAT IT DOES: Gives back the memory of the lying items.
# HOW: Frees the matrices, the pictures and the list.
# Entry: the task. Exit: nothing.
.section .text.LyingItemsFree, "ax", @progbits
.globl LyingItemsFree
LyingItemsFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0xC($s0)
    sw $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80045054 LyingItemsDraw
# WHAT IT DOES: Draws the lying items one view can see.
# HOW: Pictures 0 to 6 are the shots, the items follow; a picture is loaded only when it differs from the last one.
# Entry: the task. Exit: nothing.
.section .text.LyingItemsDraw, "ax", @progbits
.globl LyingItemsDraw
LyingItemsDraw:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    addiu $sp, $sp, -0x48
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $s3, 0x34($sp)
    li $s3, -0x1
    lui $v0, 0xDE00                      # 0xDE000000
    sw $s2, 0x30($sp)
    sw $ra, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s0, 0x28($sp)
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
    lh $a0, 0x16($s1)
    li $v0, -0x1
    addiu $v1, $v1, 0x8
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    blez $a0, 12f
     addu $s2, $zero, $zero
    lui $s6, 0xE600                      # 0xE6000000
    lui $s5, 0x700                       # 0x07000000
    lui $s4, 0xE700                      # 0xE7000000
1:
    lw $a0, 0x8($s1)
    sll $s0, $s2, 4
    addu $a0, $a0, $s0
    jal PlaceTooFar
     addiu $a0, $a0, 0x4
    bne $v0, $zero, 11f
     nop
    lw $v0, 0x8($s1)
    addu $a1, $s0, $v0
    lb $v0, 0x0($a1)
    beq $v0, $zero, 11f
     nop
    lb $v0, 0x1($a1)
    bne $v0, $zero, 2f
     nop
    j 3f
     lh $s0, 0x2($a1)
2:
    lh $v0, 0x2($a1)
    addiu $s0, $v0, 0x7
3:
    beq $s0, $s3, 10f
     andi $a1, $s0, 0xFFFF
    lw $a0, 0xC($s1)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0x708                       # 0x07080200
    lui $v0, 0xFD50                      # 0xFD500000
    ori $a0, $a0, 0x200
    sw $v0, 0x0($v1)
    lw $a1, 0x10($sp)
    li $a2, 0x800
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($v1)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    sw $a0, 0xC($v1)
    sw $s6, 0x10($v1)
    sw $zero, 0x14($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($v1)
    lhu $a1, 0x18($sp)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v1, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    srl $a0, $a1, 4
    beq $a0, $zero, 4f
     addu $a3, $v0, $zero
    addiu $a2, $a0, 0x7FF
4:
    lhu $v0, 0x1A($sp)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 5f
     li $v1, 0x7FF
5:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 8f
     or $a1, $v0, $s5
    div $zero, $a2, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 7f
     nop
    break 6
7:
    mflo $v0
    nop
    nop
    j 9f
     andi $v0, $v0, 0xFFF
8:
    andi $v0, $a2, 0xFFF
9:
    or $v0, $a1, $v0
    lui $v1, 0x8                         # 0x00080200
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    ori $v1, $v1, 0x200
    lui $a2, 0xF500                      # 0xF5000100
    sw $v0, 0x4($a3)
    sw $s4, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v0, 0x18($sp)
    ori $a2, $a2, 0x100
    lui $a3, 0x703                       # 0x07030000
    sw $v1, 0xC($a1)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    ori $a3, $a3, 0xC000
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x14($a1)
    lw $v1, 0x14($sp)
    addu $s3, $s0, $zero
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $a2, 0x28($a1)
    sw $s5, 0x2C($a1)
    sw $s6, 0x30($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a3, 0x3C($a1)
    sw $s4, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
10:
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x0($s1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040000
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sll $v0, $s2, 6
    addu $a0, $a0, $v0
    sw $a0, 0x4($v1)
    lw $a0, 0x4($s1)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
11:
    lh $v0, 0x16($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     nop
12:
    lw $ra, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80045434 LyingItemsMake
# WHAT IT DOES: Puts a set of lying items on the course.
# HOW: Makes their task.
# Entry: which set. Exit: nothing.
.section .text.LyingItemsMake, "ax", @progbits
.globl LyingItemsMake
LyingItemsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(LyingItemsLoad)
    addiu $a0, $a0, %lo(LyingItemsLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xD3
    bnel $v0, $zero, 1f
     sh $s0, 0x14($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
