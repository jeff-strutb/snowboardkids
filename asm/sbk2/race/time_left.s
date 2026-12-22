# The time that runs down in the games of shooting and of tricks.

.set noreorder
.set noat
.set nomacro

# @routine 8004EE24 TimeLeftInit
# WHAT IT DOES: Starts the panel with the time that runs down.
# HOW: 90 seconds for tricks, 150 for shooting.
# Entry: the panel. Exit: nothing.
.section .text.TimeLeftInit, "ax", @progbits
.globl TimeLeftInit
TimeLeftInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x7A($v0)
    li $v0, 0x6
    bne $v1, $v0, 1f
     li $v0, 0x1194
    li $v0, 0xA8C
1:
    sh $v0, 0x10($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    jal LoadPacked
     li $a2, 0x508
    jal CourseThingsLoadLargeFile
     sw $v0, 0xC($s0)
    lui $a0, %hi(TimeLeftEnd)
    addiu $a0, $a0, %lo(TimeLeftEnd)
    sw $v0, 0x4($s0)
    li $v0, 0x23
    sh $v0, 0x8($s0)
    li $v0, 0x68
    sh $v0, 0x0($s0)
    li $v0, 0x48
    jal TaskSetEnd
     sh $v0, 0x2($s0)
    lui $a0, %hi(TimeLeftRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TimeLeftRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004EEB4 TimeLeftRun
# WHAT IT DOES: Runs the time down and shows it as minutes, seconds and hundredths.
# HOW: It stands still while the race is paused or the rider is over the goal. The last thirty seconds have another color. At nothing it marks the scene.
# Entry: the panel. Exit: nothing.
.section .text.TimeLeftRun, "ax", @progbits
.globl TimeLeftRun
TimeLeftRun:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    sw $ra, 0x3C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lbu $v0, 0x79($a0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x76($a0)
    bne $v0, $zero, 1f
     nop
    lw $v0, 0x10($a0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bne $v0, $zero, 1f
     nop
    lh $v0, 0x10($s0)
    beq $v0, $zero, 1f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x10($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     li $v0, 0x1
    sb $v0, 0x7D($a0)
1:
    lhu $v1, 0x10($s0)
    lui $v0, 0x91A2                      # 0x91A2B3C5
    ori $v0, $v0, 0xB3C5
    sll $v1, $v1, 16
    sra $a1, $v1, 16
    mult $a1, $v0
    lui $a2, 0x8888                      # 0x88888889
    ori $a2, $a2, 0x8889
    sra $v1, $v1, 31
    mfhi $t1
    addu $v0, $t1, $a1
    sra $v0, $v0, 10
    subu $v0, $v0, $v1
    sll $v0, $v0, 16
    sra $t0, $v0, 16
    sll $v1, $t0, 3
    subu $v1, $v1, $t0
    sll $v1, $v1, 5
    addu $v1, $v1, $t0
    sll $v1, $v1, 3
    subu $v1, $a1, $v1
    mult $v1, $a2
    sra $a0, $v1, 31
    mfhi $t1
    addu $v0, $t1, $v1
    sra $v0, $v0, 4
    subu $a3, $v0, $a0
    sll $v0, $a3, 4
    subu $v0, $v0, $a3
    sll $v0, $v0, 1
    subu $v1, $v1, $v0
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    mult $v0, $a2
    slti $a1, $a1, 0x384
    mfhi $t1
    addu $v1, $t1, $v0
    sra $v1, $v1, 4
    sra $v0, $v0, 31
    beq $a1, $zero, 2f
     subu $v1, $v1, $v0
    sw $v1, 0x10($sp)
    lui $a1, %hi(D_8009E8AC)
    addiu $a1, $a1, %lo(D_8009E8AC)
    j 3f
     addiu $a0, $sp, 0x20
2:
    sw $v1, 0x10($sp)
    addiu $a0, $sp, 0x20
    lui $a1, %hi(D_8009E8C0)
    addiu $a1, $a1, %lo(D_8009E8C0)
3:
    jal sprintf
     addu $a2, $t0, $zero
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $a0, $sp, 0x20
    li $a1, 0x48
    li $a2, 0x50
    lw $v1, 0xC($s0)
    li $a3, 0xFF
    li $v0, 0x8
    sw $v0, 0x14($sp)
    sw $zero, 0x18($sp)
    jal MarkTextDraw
     sw $v1, 0x10($sp)
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004F04C TimeLeftEnd
# WHAT IT DOES: Ends the panel with the time that runs down.
# HOW: Gives its picture and the numbers back.
# Entry: the panel. Exit: nothing.
.section .text.TimeLeftEnd, "ax", @progbits
.globl TimeLeftEnd
TimeLeftEnd:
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
