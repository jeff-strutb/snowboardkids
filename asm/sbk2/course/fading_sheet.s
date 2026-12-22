# A sheet of light whose picture runs along it: it fades in at one of two gates,
# stays a while and fades out.

.set noreorder
.set noat
.set nomacro

# @routine 8A0BB494 LightSheetSetUp
# WHAT IT DOES: Sets up the sheet of light.
# HOW: Loads its files; its picture runs 8 a frame along x. It starts unseen.
# Entry: the sheet, its place set. Exit: nothing.
.section .text.LightSheetSetUp, "ax", @progbits
.globl LightSheetSetUp
LightSheetSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadPlainFile
     li $a0, 0x8
    li $a0, 0x8
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    li $a0, 0x8
    sw $v0, 0x28($s0)
    jal CourseLoadSecondFile
     sw $zero, 0x2C($s0)
    lui $a0, %hi(LightSheetEnd)
    addiu $a0, $a0, %lo(LightSheetEnd)
    sw $v0, 0x3C($s0)
    lui $v0, %hi(light_sheet_lists)
    addiu $v0, $v0, %lo(light_sheet_lists)
    sw $v0, 0x20($s0)
    li $v0, 0x8
    sh $zero, 0x4C($s0)
    sh $v0, 0x48($s0)
    sh $zero, 0x4A($s0)
    sh $zero, 0x44($s0)
    sh $zero, 0x46($s0)
    jal TaskSetEnd
     sh $zero, 0x50($s0)
    lui $a0, %hi(LightSheetFadeIn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LightSheetFadeIn)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BB51C LightSheetShow
# WHAT IT DOES: Moves the sheet's picture on and draws the sheet in the four views.
# HOW: Each list the model has goes to the drawing list of its kind.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetShow, "ax", @progbits
.globl LightSheetShow
LightSheetShow:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lhu $v0, 0x44($s0)
    lhu $a0, 0x48($s0)
    lhu $v1, 0x46($s0)
    lhu $a1, 0x4A($s0)
    addu $v0, $v0, $a0
    sh $v0, 0x44($s0)
    lbu $v0, 0x45($s0)
    addu $v1, $v1, $a1
    sh $v1, 0x46($s0)
    lbu $v1, 0x47($s0)
    addu $s1, $zero, $zero
    sw $zero, 0x30($s0)
    sh $v0, 0x44($s0)
    sh $v1, 0x46($s0)
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(LightSheetDrawSolid)
    addiu $a2, $a2, %lo(LightSheetDrawSolid)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(LightSheetDrawEdges)
    addiu $a2, $a2, %lo(LightSheetDrawEdges)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beql $v0, $zero, 4f
     addiu $s1, $s1, 0x1
    andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(LightSheetDrawClear)
    addiu $a2, $a2, %lo(LightSheetDrawClear)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
4:
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8A0BB5FC LightSheetFadeIn
# WHAT IT DOES: Fades the sheet in.
# HOW: 0x10 a frame up to 0xC0, then it stays for 64 frames.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetFadeIn, "ax", @progbits
.globl LightSheetFadeIn
LightSheetFadeIn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x50($s0)
    addiu $v0, $v0, 0x10
    sh $v0, 0x50($s0)
1:
    lh $v1, 0x50($s0)
    li $v0, 0xC0
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(LightSheetStay)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LightSheetStay)
    li $v0, 0x40
    sh $v0, 0x52($s0)
2:
    jal LightSheetShow
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BB664 LightSheetStay
# WHAT IT DOES: Keeps the sheet for its time.
# HOW: Counts down, then lets it fade.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetStay, "ax", @progbits
.globl LightSheetStay
LightSheetStay:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x52($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x52($s0)
1:
    lh $v0, 0x52($s0)
    bne $v0, $zero, 2f
     nop
    lui $a0, %hi(LightSheetFadeOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LightSheetFadeOut)
2:
    jal LightSheetShow
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BB6C0 LightSheetFadeOut
# WHAT IT DOES: Fades the sheet out and ends it.
# HOW: 0x10 a frame down to 0.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetFadeOut, "ax", @progbits
.globl LightSheetFadeOut
LightSheetFadeOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x50($s0)
    addiu $v0, $v0, -0x10
    sh $v0, 0x50($s0)
1:
    lh $v0, 0x50($s0)
    bne $v0, $zero, 2f
     nop
    jal TaskEnd
     nop
2:
    jal LightSheetShow
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BB718 LightSheetEnd
# WHAT IT DOES: Ends the sheet.
# HOW: Gives its three files back.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetEnd, "ax", @progbits
.globl LightSheetEnd
LightSheetEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x3C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x3C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BB75C LightSheetPictureLoad
# WHAT IT DOES: Loads the sheet's picture where it has run to, and its strength.
# HOW: The picture repeats by its sides, which are powers of 2 and are found by counting their low zero bits. The tile's size is set twice, the second time with the way it has run.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetPictureLoad, "ax", @progbits
.globl LightSheetPictureLoad
LightSheetPictureLoad:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, 0xE300                      # 0xE3001001
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a0, $a0, 0x1001
    lui $v0, 0xE700                      # 0xE7000000
    sw $ra, 0x24($sp)
    sw $v0, 0x0($v1)
    ori $v0, $zero, 0x8000
    sw $zero, 0x4($v1)
    sw $a0, 0x8($v1)
    sw $v0, 0xC($v1)
    lw $a0, 0x3C($s0)
    lhu $a1, 0x4C($s0)
    li $v0, -0x1
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    addiu $v1, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lhu $v1, 0x18($sp)
    addu $a3, $zero, $zero
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $a3, $a3, 0x1
    slti $v0, $a3, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $a2, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    lui $v0, 0xFD50                      # 0xFD500000
    andi $v1, $a2, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a1, 0x10($sp)
    lui $t2, 0x700                       # 0x07000000
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $a3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $t2
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v1, 0xC($a0)
    li $v1, 0x800
    sw $v0, 0x18($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    sw $zero, 0x14($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($a0)
    lhu $t0, 0x18($sp)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a1, $t0, 4
    beq $a1, $zero, 5f
     addu $t1, $v0, $zero
    addiu $v1, $a1, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $t0, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $a0, $v0, -0x1
    slti $v0, $a0, 0x800
    beql $v0, $zero, 6f
     li $a0, 0x7FF
6:
    andi $v0, $a0, 0xFFF
    sll $v0, $v0, 12
    beq $a1, $zero, 9f
     or $a0, $v0, $t2
    div $zero, $v1, $a1
    bne $a1, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a1, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 10f
     andi $v0, $v0, 0xFFF
9:
    andi $v0, $v1, 0xFFF
10:
    or $v0, $a0, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $t2, 0xE700                      # 0xE7000000
    andi $a0, $a2, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($t1)
    andi $v0, $a3, 0xF
    sll $v0, $v0, 4
    sw $t2, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    or $a0, $a0, $v0
    lui $v0, 0xF540                      # 0xF5400000
    sw $a0, 0xC($a1)
    lui $a0, 0xF200                      # 0xF2000000
    sw $a0, 0x10($a1)
    srl $v1, $v1, 1
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lhu $v1, 0x18($sp)
    lui $t1, 0xF500                      # 0xF5000000
    lhu $v0, 0x1A($sp)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a1)
    lhu $v0, 0x44($s0)
    ori $t1, $t1, 0x100
    lhu $v1, 0x46($s0)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lhu $v0, 0x18($sp)
    lh $a2, 0x44($s0)
    lhu $v1, 0x1A($sp)
    lh $a3, 0x46($s0)
    lui $t0, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x20($a1)
    addu $v0, $v0, $a2
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addu $v1, $v1, $a3
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x1C($a1)
    lw $v1, 0x14($sp)
    ori $t0, $t0, 0xC000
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
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x28($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x34($a1)
    addiu $v0, $a1, 0x40
    sw $zero, 0x2C($a1)
    sw $t1, 0x30($a1)
    sw $v1, 0x24($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x40($a1)
    addiu $v0, $a1, 0x50
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x58
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xFB00                      # 0xFB000000
    sw $zero, 0x3C($a1)
    sw $t0, 0x44($a1)
    sw $t2, 0x48($a1)
    sw $zero, 0x4C($a1)
    sw $v0, 0x50($a1)
    lbu $v0, 0x51($s0)
    li $v1, -0x100
    or $v0, $v0, $v1
    sw $v0, 0x54($a1)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8A0BBB0C LightSheetDrawSolid
# WHAT IT DOES: Draws the solid part of the sheet.
# HOW: Loads its picture, then draws the model's list in that way.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetDrawSolid, "ax", @progbits
.globl LightSheetDrawSolid
LightSheetDrawSolid:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LightSheetPictureLoad
     addu $s0, $a0, $zero
    jal FullModelDrawFirst
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BBB38 LightSheetDrawEdges
# WHAT IT DOES: Draws the edges of the sheet.
# HOW: Loads its picture, then draws the model's list in that way.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetDrawEdges, "ax", @progbits
.globl LightSheetDrawEdges
LightSheetDrawEdges:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LightSheetPictureLoad
     addu $s0, $a0, $zero
    jal FullModelDrawSecond
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BBB64 LightSheetDrawClear
# WHAT IT DOES: Draws the see-through part of the sheet.
# HOW: Loads its picture, then draws the model's list in that way.
# Entry: the sheet. Exit: nothing.
.section .text.LightSheetDrawClear, "ax", @progbits
.globl LightSheetDrawClear
LightSheetDrawClear:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LightSheetPictureLoad
     addu $s0, $a0, $zero
    jal FullModelDrawThird
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8A0BBB90 LightSheetMake
# WHAT IT DOES: Makes a sheet of light at one of the two gates.
# HOW: The gates' places are written here.
# Entry: the gate, 0 or another number for the second. Exit: nothing.
.section .text.LightSheetMake, "ax", @progbits
.globl LightSheetMake
LightSheetMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(LightSheetSetUp)
    addiu $a0, $a0, %lo(LightSheetSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xD2
    sw $ra, 0x18($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 3f
     sll $v0, $s1, 16
    bne $v0, $zero, 1f
     addu $a0, $s0, $zero
    jal TurnY
     li $a1, 0x98A
    lui $v0, 0x130F                      # 0x130F588E
    ori $v0, $v0, 0x588E
    lui $v1, 0xDB7                       # 0x0DB72F2C
    ori $v1, $v1, 0x2F2C
    sw $v0, 0x14($s0)
    j 2f
     lui $v0, 0x393                       # 0x03930000
1:
    jal TurnY
     addu $a1, $zero, $zero
    lui $v1, 0x3045                      # 0x30458CB2
    ori $v1, $v1, 0x8CB2
    lui $v0, 0x3000                      # 0x30000000
    sw $zero, 0x14($s0)
2:
    sw $v0, 0x18($s0)
    sw $v1, 0x1C($s0)
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
