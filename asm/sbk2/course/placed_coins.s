# The coins that float in rows over a course.

.set noreorder
.set noat
.set nomacro

# @routine 80047750 PlacedCoinsLoad
# WHAT IT DOES: Starts the loading of the coins: their pictures and the list of this course.
# HOW: Both are packed in the cartridge; the lists stand in a table.
# Entry: the task, its set filled in. Exit: nothing.
.section .text.PlacedCoinsLoad, "ax", @progbits
.globl PlacedCoinsLoad
PlacedCoinsLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x388
    lh $v1, 0x14($s0)
    sw $v0, 0xC($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(coin_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(coin_files)($a0)
    lui $a1, %hi(coin_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(coin_files+0x4)($a1)
    lui $a2, %hi(coin_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(coin_files+0x8)($a2)
    lui $a0, %hi(PlacedCoinsFree)
    addiu $a0, $a0, %lo(PlacedCoinsFree)
    sw $v0, 0x10($s0)
    jal TaskSetEnd
     sw $zero, 0x0($s0)
    lui $a0, %hi(PlacedCoinsSetOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PlacedCoinsSetOut)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800477E4 PlacedCoinsSetOut
# WHAT IT DOES: Sets out the coins once their list is loaded.
# HOW: Counts it, shows all of them and makes a matrix for each place.
# Entry: the task. Exit: nothing.
.section .text.PlacedCoinsSetOut, "ax", @progbits
.globl PlacedCoinsSetOut
PlacedCoinsSetOut:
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
    addiu $v0, $v0, 0x80
    sw $v0, 0x4($s0)
    lw $v0, 0x0($v1)
    addu $v1, $v1, $v0
    sw $v1, 0x8($s0)
    lw $v1, 0x8($s0)
    sh $zero, 0x18($s0)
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
    lui $a0, %hi(PlacedCoinsRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PlacedCoinsRun)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800478FC PlacedCoinsRun
# WHAT IT DOES: Spins the coins and gives 100 to the rider who touches one.
# HOW: The spin goes on every second frame. A taken coin stays away for 30 frames and then until no view has it in sight.
# Entry: the task. Exit: nothing.
.section .text.PlacedCoinsRun, "ax", @progbits
.globl PlacedCoinsRun
PlacedCoinsRun:
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    addiu $sp, $sp, -0x40
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     sw $s0, 0x20($sp)
    lhu $v0, 0x18($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x18($s1)
1:
    lh $v0, 0x18($s1)
    slti $v0, $v0, 0x6
    beql $v0, $zero, 2f
     sh $zero, 0x18($s1)
2:
    lh $v0, 0x16($s1)
    blez $v0, 7f
     addu $s0, $zero, $zero
    li $s5, 0x1
    li $s4, 0x1E
    addu $s3, $zero, $zero
3:
    lw $v0, 0x8($s1)
    addu $a0, $s3, $v0
    lb $v0, 0x0($a0)
    bnel $v0, $zero, 5f
     addiu $a0, $a0, 0x4
    lh $v0, 0x2($a0)
    beq $v0, $zero, 4f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    j 6f
     sh $v0, 0x2($a0)
4:
    lb $v0, 0x1($a0)
    beql $v0, $zero, 6f
     sb $s5, 0x0($a0)
    j 6f
     nop
5:
    li $a1, -0x1
    jal TouchFindRider
     lui $a2, 0x10                        # 0x00100000
    addu $s2, $v0, $zero
    beq $s2, $zero, 6f
     li $a1, 0x7
    lw $a0, 0x8($s1)
    addu $a0, $a0, $s3
    jal SoundAt
     addiu $a0, $a0, 0x4
    lw $v0, 0x8($s1)
    addu $v0, $s3, $v0
    sb $zero, 0x0($v0)
    lw $v0, 0x8($s1)
    addu $a0, $s2, $zero
    li $a1, 0x64
    addu $v0, $s3, $v0
    jal PurseAddCoins
     sh $s4, 0x2($v0)
6:
    lw $v0, 0x8($s1)
    li $v1, 0x2
    addu $v0, $s3, $v0
    sb $v1, 0x1($v0)
    lh $v0, 0x16($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     addiu $s3, $s3, 0x10
7:
    addu $s0, $zero, $zero
    andi $a0, $s0, 0xFFFF
8:
    li $a1, 0x4
    lui $a2, %hi(PlacedCoinsDraw)
    addiu $a2, $a2, %lo(PlacedCoinsDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 8b
     andi $a0, $s0, 0xFFFF
    lw $ra, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80047A64 PlacedCoinsFree
# WHAT IT DOES: Gives back the memory of the coins.
# HOW: Frees the matrices, the pictures and the list.
# Entry: the task. Exit: nothing.
.section .text.PlacedCoinsFree, "ax", @progbits
.globl PlacedCoinsFree
PlacedCoinsFree:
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

# @routine 80047AA8 PlacedCoinsDraw
# WHAT IT DOES: Draws the coins one view can see.
# HOW: All show the same picture, loaded once. Notes for each coin whether this view has it in sight, taken or not.
# Entry: the task. Exit: nothing.
.section .text.PlacedCoinsDraw, "ax", @progbits
.globl PlacedCoinsDraw
PlacedCoinsDraw:
    addiu $sp, $sp, -0x40
    sw $s2, 0x30($sp)
    addu $s2, $a0, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $ra, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
    lw $a0, 0xC($s2)
    lhu $a1, 0x18($s2)
    li $v0, -0x1
    addiu $v1, $v1, 0x8
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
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
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($v1)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    sw $a0, 0xC($v1)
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
    beq $a0, $zero, 1f
     addu $a3, $v0, $zero
    addiu $a2, $a0, 0x7FF
1:
    lhu $v0, 0x1A($sp)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 2f
     li $v1, 0x7FF
2:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    lui $v1, 0x700                       # 0x07000000
    beq $a0, $zero, 5f
     or $a1, $v0, $v1
    div $zero, $a2, $a0
    bne $a0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 4f
     nop
    break 6
4:
    mflo $v0
    nop
    nop
    j 6f
     andi $v0, $v0, 0xFFF
5:
    andi $v0, $a2, 0xFFF
6:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v0, 0x4($a3)
    lui $a3, 0xE700                      # 0xE7000000
    sw $a3, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v0, 0x18($sp)
    lui $t0, 0xF500                      # 0xF5000100
    ori $t0, $t0, 0x100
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
    lhu $v0, 0x18($sp)
    lhu $v1, 0x1A($sp)
    lui $a2, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x18($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lw $v1, 0x14($sp)
    ori $a2, $a2, 0xC000
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $t0, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a2, 0x3C($a1)
    sw $a3, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lh $v1, 0x16($s2)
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
    addiu $a1, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $a1, %lo(draw_list_end)($at)
    blez $v1, 10f
     addu $s1, $zero, $zero
    li $s4, 0x1
    lui $s3, 0xDA38                      # 0xDA380003
    ori $s3, $s3, 0x3
7:
    lw $a0, 0x8($s2)
    sll $s0, $s1, 4
    addu $a0, $a0, $s0
    jal PlaceTooFar
     addiu $a0, $a0, 0x4
    bne $v0, $zero, 8f
     nop
    lw $v0, 0x8($s2)
    addu $v0, $s0, $v0
    sb $s4, 0x1($v0)
    lw $v0, 0x8($s2)
    addu $v0, $s0, $v0
    lb $v0, 0x0($v0)
    beq $v0, $zero, 9f
     lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $s3, 0x0($v1)
    lw $a0, 0x0($s2)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040000
    sw $v0, 0xC($v1)
    sll $v0, $s1, 6
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    addu $a0, $a0, $v0
    sw $a0, 0x4($v1)
    lw $a0, 0x4($s2)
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
    j 9f
     sw $a0, 0x14($v1)
8:
    lw $v1, 0x8($s2)
    addu $v1, $s0, $v1
    lbu $v0, 0x1($v1)
    andi $v0, $v0, 0x1
    sb $v0, 0x1($v1)
9:
    lh $v0, 0x16($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 7b
     nop
10:
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80047E7C PlacedCoinsMake
# WHAT IT DOES: Puts a set of coins on the course.
# HOW: Makes their task.
# Entry: which set. Exit: nothing.
.section .text.PlacedCoinsMake, "ax", @progbits
.globl PlacedCoinsMake
PlacedCoinsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(PlacedCoinsLoad)
    addiu $a0, $a0, %lo(PlacedCoinsLoad)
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
