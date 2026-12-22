# The title a cutscene may begin with: a picture of six strips and one or two
# lines of small print, faded in, held and faded out.

.set noreorder
.set noat
.set nomacro

# @routine 860B4680 CutsceneTitleLoad
# WHAT IT DOES: Loads the pictures of a title. Nothing is known to reach it.
# HOW: Looks the file up in the table and unpacks it.
# Entry: the title's number. Exit: the pictures, or NULL when there are none.
.section .text.CutsceneTitleLoad, "ax", @progbits
.globl CutsceneTitleLoad
CutsceneTitleLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 24
    sra $a0, $a0, 24
    slti $v0, $a0, 0x10
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    sll $v0, $a0, 4
    lui $a0, %hi(cutscene_titles)
    addu $a0, $a0, $v0
    lw $a0, %lo(cutscene_titles)($a0)
    lui $v1, %hi(cutscene_titles)
    addiu $v1, $v1, %lo(cutscene_titles)
    beq $a0, $zero, 1f
     addu $v0, $v0, $v1
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal LoadPacked
     lw $a2, 0x8($v0)
    j 2f
     nop
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B46E0 CutsceneTitleShow
# WHAT IT DOES: Shows a title over a cutscene.
# HOW: Makes the task when there is a title of that number and time to show it.
# Entry: the view, the title's number, how many frames to hold it. Exit: nothing.
.section .text.CutsceneTitleShow, "ax", @progbits
.globl CutsceneTitleShow
CutsceneTitleShow:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a2, $zero
    sll $a2, $a2, 16
    beq $a2, $zero, 1f
     sw $ra, 0x1C($sp)
    sll $v0, $a1, 24
    sra $v1, $v0, 24
    slti $v0, $v1, 0x10
    beq $v0, $zero, 1f
     sll $v0, $v1, 4
    lui $at, %hi(cutscene_titles)
    addu $at, $at, $v0
    lw $v0, %lo(cutscene_titles)($at)
    beq $v0, $zero, 1f
     li $a1, 0x1
    lui $a0, %hi(CutsceneTitleInit)
    addiu $a0, $a0, %lo(CutsceneTitleInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    addu $v1, $v0, $zero
    beq $v1, $zero, 1f
     li $v0, 0xFF
    sb $zero, 0x0($v1)
    sb $s0, 0x1($v1)
    sh $s1, 0x2($v1)
    sw $s2, 0x4($v1)
    sh $v0, 0xE4($v1)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B477C CutsceneTitleInit
# WHAT IT DOES: Sets a title up: loads its pictures and places them.
# HOW: Six strips one over the other, and one or two more below as the table says.
# Entry: the title. Exit: nothing.
.section .text.CutsceneTitleInit, "ax", @progbits
.globl CutsceneTitleInit
CutsceneTitleInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lb $v0, 0x1($s0)
    lui $v1, %hi(cutscene_titles)
    addiu $v1, $v1, %lo(cutscene_titles)
    sll $v0, $v0, 4
    addu $s1, $v0, $v1
    lw $a0, 0x0($s1)
    lw $a1, 0x4($s1)
    jal LoadPacked
     lw $a2, 0x8($s1)
    addu $a0, $zero, $zero
    li $a2, 0x400
    li $a3, 0xFF
    li $a1, -0x50
    addu $v1, $s0, $zero
    sw $v0, 0x8($s0)
1:
    sh $zero, 0xC($v1)
    sh $a1, 0xE($v1)
    lw $v0, 0x8($s0)
    addiu $a1, $a1, 0x10
    sh $a0, 0x14($v1)
    addiu $a0, $a0, 0x1
    sh $a2, 0x18($v1)
    sh $a2, 0x16($v1)
    sh $zero, 0x1A($v1)
    sh $a3, 0x1C($v1)
    sb $zero, 0x1E($v1)
    sb $zero, 0x1F($v1)
    sb $zero, 0x20($v1)
    sw $v0, 0x10($v1)
    slti $v0, $a0, 0x6
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x18
    lb $a0, 0xC($s1)
    beq $a0, $zero, 2f
     li $v0, 0x1
    beq $a0, $v0, 3f
     li $v0, -0x28
    j 4f
     nop
2:
    lw $v1, 0x8($s0)
    li $v0, -0x20
    sh $v0, 0x9E($s0)
    li $v0, 0x6
    sh $v0, 0xA4($s0)
    li $v0, 0x400
    sh $v0, 0xA8($s0)
    sh $v0, 0xA6($s0)
    li $v0, 0xFF
    sh $zero, 0x9C($s0)
    sh $zero, 0xAA($s0)
    sh $v0, 0xAC($s0)
    sb $zero, 0xAE($s0)
    sb $zero, 0xAF($s0)
    sb $zero, 0xB0($s0)
    j 4f
     sw $v1, 0xA0($s0)
3:
    lw $a1, 0x8($s0)
    lw $a2, 0x8($s0)
    sh $v0, 0x9E($s0)
    li $v0, 0x6
    li $v1, 0x400
    li $a0, 0xFF
    sh $v0, 0xA4($s0)
    li $v0, -0x16
    sh $v0, 0xB6($s0)
    li $v0, 0x7
    sh $zero, 0x9C($s0)
    sh $v1, 0xA8($s0)
    sh $v1, 0xA6($s0)
    sh $zero, 0xAA($s0)
    sh $a0, 0xAC($s0)
    sb $zero, 0xAE($s0)
    sb $zero, 0xAF($s0)
    sb $zero, 0xB0($s0)
    sh $zero, 0xB4($s0)
    sh $v0, 0xBC($s0)
    sh $v1, 0xC0($s0)
    sh $v1, 0xBE($s0)
    sh $zero, 0xC2($s0)
    sh $a0, 0xC4($s0)
    sb $zero, 0xC6($s0)
    sb $zero, 0xC7($s0)
    sb $zero, 0xC8($s0)
    sw $a1, 0xA0($s0)
    sw $a2, 0xB8($s0)
4:
    lui $a0, %hi(CutsceneTitleFree)
    addiu $a0, $a0, %lo(CutsceneTitleFree)
    jal TaskSetEnd
     sh $zero, 0xE4($s0)
    lui $a0, %hi(CutsceneTitleUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CutsceneTitleUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B4914 CutsceneTitleUpdate
# WHAT IT DOES: Fades a title in, holds it, fades it out, and draws it.
# HOW: Its alpha goes up and down by 10 a frame. The task ends when it is out.
# Entry: the title. Exit: nothing.
.section .text.CutsceneTitleUpdate, "ax", @progbits
.globl CutsceneTitleUpdate
CutsceneTitleUpdate:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lb $v0, 0x1($s1)
    lui $v1, %hi(cutscene_titles)
    addiu $v1, $v1, %lo(cutscene_titles)
    lb $a0, 0x0($s1)
    sll $v0, $v0, 4
    addu $v1, $v0, $v1
    li $v0, 0x1
    beq $a0, $v0, 3f
     slti $v0, $a0, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $a0, $zero, 2f
     nop
    j 5f
     nop
1:
    beq $a0, $v0, 4f
     nop
    j 5f
     nop
2:
    lhu $v0, 0xE4($s1)
    addiu $v0, $v0, 0xA
    sh $v0, 0xE4($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0xFF
    bne $v0, $zero, 5f
     li $v0, 0xFF
    sh $v0, 0xE4($s1)
    li $v0, 0x1
    j 5f
     sb $v0, 0x0($s1)
3:
    lhu $v0, 0x2($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x2($s1)
    sll $v0, $v0, 16
    bgez $v0, 5f
     li $v0, 0x2
    j 5f
     sb $v0, 0x0($s1)
4:
    lhu $v0, 0xE4($s1)
    addiu $v0, $v0, -0xA
    sh $v0, 0xE4($s1)
    sll $v0, $v0, 16
    bgtz $v0, 5f
     nop
    jal TaskEnd
     nop
    j 11f
     nop
5:
    lb $v1, 0xC($v1)
    beq $v1, $zero, 6f
     li $v0, 0x1
    beq $v1, $v0, 7f
     addu $a1, $zero, $zero
    j 9f
     addu $s3, $zero, $zero
6:
    lhu $a0, 0x6($s1)
    addu $a1, $zero, $zero
    lhu $v0, 0xE4($s1)
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    addiu $a3, $s1, 0x9C
    j 8f
     sb $v0, 0xB0($s1)
7:
    lhu $a0, 0x6($s1)
    lhu $v0, 0xE4($s1)
    lui $s0, %hi(SheetSpriteDrawScaledFaded)
    addiu $s0, $s0, %lo(SheetSpriteDrawScaledFaded)
    addu $a2, $s0, $zero
    addiu $a3, $s1, 0x9C
    jal DrawAdd
     sb $v0, 0xB0($s1)
    lhu $a0, 0x6($s1)
    addu $a1, $zero, $zero
    lhu $v0, 0xE4($s1)
    addu $a2, $s0, $zero
    addiu $a3, $s1, 0xB4
    sb $v0, 0xC8($s1)
8:
    jal DrawAdd
     addu $s3, $zero, $zero
9:
    li $s2, 0xC
    addu $s0, $s1, $zero
    addu $a1, $zero, $zero
10:
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    lhu $v0, 0xE4($s1)
    addu $a3, $s1, $s2
    addiu $s2, $s2, 0x18
    sb $v0, 0x20($s0)
    lhu $a0, 0x6($s1)
    addiu $s3, $s3, 0x1
    jal DrawAdd
     addiu $s0, $s0, 0x18
    slti $v0, $s3, 0x6
    bne $v0, $zero, 10b
     addu $a1, $zero, $zero
11:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B4ACC CutsceneTitleFree
# WHAT IT DOES: Gives a title's pictures back when its task ends.
# HOW: Frees the sheet.
# Entry: the title. Exit: nothing.
.section .text.CutsceneTitleFree, "ax", @progbits
.globl CutsceneTitleFree
CutsceneTitleFree:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal BlockFree
     lw $a0, 0x8($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
