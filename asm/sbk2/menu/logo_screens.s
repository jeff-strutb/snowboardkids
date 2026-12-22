# The two logos shown one after the other when the game starts. The second one
# has six letters that come up one by one.

.set noreorder
.set noat
.set nomacro

# @routine 8000D490 LogoFadeOut
# WHAT IT DOES: Fades the logo out to black.
# HOW: Sets where the view's fade goes and its step.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoFadeOut, "ax", @progbits
.globl LogoFadeOut
LogoFadeOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addiu $s0, $a0, 0x8
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0xF
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D4D4 LogoFadeIn
# WHAT IT DOES: Fades the logo in from black.
# HOW: Sets where the view's fade goes and its step.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoFadeIn, "ax", @progbits
.globl LogoFadeIn
LogoFadeIn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addiu $s0, $a0, 0x8
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0xF
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D518 LogoReady
# WHAT IT DOES: Makes the logos and the letters ready.
# HOW: The letters' places come from a table; they are black.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoReady, "ax", @progbits
.globl LogoReady
LogoReady:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a1, 0x1E0($s0)
    jal TileMapInit
     addiu $a0, $s0, 0x1EC
    lw $a1, 0x1E4($s0)
    jal TileMapInit
     addiu $a0, $s0, 0x218
    addu $a2, $zero, $zero
    li $a3, 0x400
    li $t0, 0xFF
    addu $a1, $s0, $zero
    addu $a0, $zero, $zero
    addu $v1, $s0, $zero
    sh $zero, 0x1FC($s0)
    sh $zero, 0x1FE($s0)
    sh $zero, 0x228($s0)
    sh $zero, 0x22A($s0)
1:
    lui $v0, %hi(logo_letter_places)
    addu $v0, $v0, $a0
    lhu $v0, %lo(logo_letter_places)($v0)
    sh $v0, 0x244($v1)
    lui $v0, %hi(logo_letter_places+0x2)
    addu $v0, $v0, $a0
    lhu $v0, %lo(logo_letter_places+0x2)($v0)
    sh $v0, 0x246($v1)
    lw $v0, 0x1E8($s0)
    sw $v0, 0x248($v1)
    lui $v0, %hi(logo_letter_places+0x4)
    addu $v0, $v0, $a0
    lhu $v0, %lo(logo_letter_places+0x4)($v0)
    addiu $a2, $a2, 0x1
    addiu $a0, $a0, 0x8
    sh $a3, 0x24E($v1)
    sh $a3, 0x250($v1)
    sh $zero, 0x252($v1)
    sh $t0, 0x254($v1)
    sb $zero, 0x256($v1)
    sb $zero, 0x257($v1)
    sb $zero, 0x258($v1)
    sh $v0, 0x24C($v1)
    sw $zero, 0x2D4($a1)
    addiu $a1, $a1, 0x4
    slti $v0, $a2, 0x6
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x18
    li $v0, 0x1
    sb $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D5F0 LogoFirstBegin
# WHAT IT DOES: Begins the first logo.
# HOW: Fades in and sets the time.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoFirstBegin, "ax", @progbits
.globl LogoFirstBegin
LogoFirstBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LogoFadeIn
     addu $s0, $a0, $zero
    li $v0, 0x64
    sh $v0, 0x2($s0)
    li $v0, 0x2
    sb $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D624 LogoFirstShow
# WHAT IT DOES: Shows the first logo for its time.
# HOW: Fades out in the last frames.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoFirstShow, "ax", @progbits
.globl LogoFirstShow
LogoFirstShow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x2($s0)
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0xF
    bne $v1, $v0, 1f
     nop
    jal LogoFadeOut
     nop
    j 2f
     nop
1:
    bne $v1, $zero, 2f
     nop
    jal LogoFadeIn
     addu $a0, $s0, $zero
    li $v0, 0x3
    sb $v0, 0x0($s0)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D68C LogoSecondBegin
# WHAT IT DOES: Begins the second logo.
# HOW: Fades in and sets the time.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoSecondBegin, "ax", @progbits
.globl LogoSecondBegin
LogoSecondBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal LogoFadeIn
     addu $s0, $a0, $zero
    li $v0, 0x64
    sh $v0, 0x2($s0)
    li $v0, 0x4
    sb $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D6C0 LogoSecondShow
# WHAT IT DOES: Shows the second logo without its letters, then starts the first one.
# HOW: Counts the time down to 80.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoSecondShow, "ax", @progbits
.globl LogoSecondShow
LogoSecondShow:
    lhu $v0, 0x2($a0)
    li $v1, 0x50
    addiu $v0, $v0, -0x1
    sh $v0, 0x2($a0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $v1, 1f
     li $v1, 0x5
    lbu $v0, 0x1($a0)
    sb $v1, 0x0($a0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x1($a0)
1:
    jr $ra
     nop

# @routine 8000D6F8 LogoLettersCome
# WHAT IT DOES: Starts the other letters.
# HOW: One every six frames, from 75 to 51; at 40 the letters are done.
# Entry: the scene's memory. Exit: nothing.
# @table 8009DDE0 LogoLettersCome_table
.section .text.LogoLettersCome, "ax", @progbits
.globl LogoLettersCome
LogoLettersCome:
    lhu $v0, 0x2($a0)
    addiu $v1, $v0, -0x1
    addiu $v0, $v0, -0x29
    sll $v0, $v0, 16
    sh $v1, 0x2($a0)
    sra $v1, $v0, 16
    sltiu $v0, $v1, 0x24
    beq $v0, $zero, 3f
     sll $v0, $v1, 2
    lui $at, %hi(LogoLettersCome_table)
    addu $at, $at, $v0
    lw $v0, %lo(LogoLettersCome_table)($at)
    jr $v0
     nop
1:
    lbu $v0, 0x1($a0)
    addiu $v0, $v0, 0x1
    j 3f
     sb $v0, 0x1($a0)
2:
    li $v0, 0x6
    sb $v0, 0x0($a0)
3:
    jr $ra
     nop
.section .rodata.LogoLettersCome_table, "a", @progbits
LogoLettersCome_table:
    .word 2b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 1b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 1b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 1b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 1b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 3b
    .word 1b

# @routine 8000D750 LogoSecondEnd
# WHAT IT DOES: Shows the second logo to its end.
# HOW: Fades out in the last frames.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoSecondEnd, "ax", @progbits
.globl LogoSecondEnd
LogoSecondEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lhu $v0, 0x2($a0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x2($a0)
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0xF
    bne $v1, $v0, 1f
     nop
    jal LogoFadeOut
     nop
    j 2f
     nop
1:
    bne $v1, $zero, 2f
     li $v0, 0x7
    sb $v0, 0x0($a0)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D7A0 LogoSceneClose
# WHAT IT DOES: Ends the logos' scene.
# HOW: Gives the files back and closes the view.
# Entry: the scene's memory. Exit: nothing.
.section .text.LogoSceneClose, "ax", @progbits
.globl LogoSceneClose
LogoSceneClose:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x1E0($s0)
    lw $a0, 0x1E4($s0)
    jal BlockFree
     sw $v0, 0x1E0($s0)
    lw $a0, 0x1E8($s0)
    jal BlockFree
     sw $v0, 0x1E4($s0)
    addiu $a0, $s0, 0x8
    jal ViewRemove
     sw $v0, 0x1E8($s0)
    lui $a0, %hi(LogoSceneLeave)
    jal SceneEnd
     addiu $a0, $a0, %lo(LogoSceneLeave)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D7F8 LogoSceneStart
# WHAT IT DOES: The logos' scene, its first frame.
# HOW: Goes on to LogoSceneOpen in the next one.
# Entry: nothing. Exit: nothing.
.section .text.LogoSceneStart, "ax", @progbits
.globl LogoSceneStart
LogoSceneStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(LogoSceneOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(LogoSceneOpen)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000D818 LogoSceneOpen
# WHAT IT DOES: Opens the logos' scene.
# HOW: Loads the three files and opens one view over the whole screen, black at once.
# Entry: nothing. Exit: nothing.
.section .text.LogoSceneOpen, "ax", @progbits
.globl LogoSceneOpen
LogoSceneOpen:
    addiu $sp, $sp, -0x50
    li $a0, 0x2F0
    sw $ra, 0x48($sp)
    sw $s1, 0x44($sp)
    jal SceneGetMemory
     sw $s0, 0x40($sp)
    lui $a0, 0x68                        # 0x00680000
    addiu $a0, $a0, -0x54F0
    lui $a1, 0x68                        # 0x00680000
    addiu $a1, $a1, -0x4150
    li $a2, 0x6350
    addu $s0, $v0, $zero
    sb $zero, 0x0($s0)
    sh $zero, 0x2($s0)
    jal LoadPacked
     sb $zero, 0x1($s0)
    lui $a0, 0x68                        # 0x00680000
    addiu $a0, $a0, -0x4150
    lui $a1, 0x68                        # 0x00680000
    addiu $a1, $a1, -0x2480
    li $a2, 0x4320
    jal LoadPacked
     sw $v0, 0x1E0($s0)
    lui $a0, 0x68                        # 0x00680000
    addiu $a0, $a0, -0x2480
    lui $a1, 0x68                        # 0x00680000
    addiu $a1, $a1, -0x17A0
    li $a2, 0x1A68
    jal LoadPacked
     sw $v0, 0x1E4($s0)
    addiu $s1, $s0, 0x8
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xA
    sw $v0, 0x1E8($s0)
    jal ViewAdd
     sw $zero, 0x10($sp)
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    nop
    mfc1 $a1, $f0
    addu $a0, $s1, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $v0, -0x78
    sw $v0, 0x10($sp)
    li $v0, 0x9F
    sw $v0, 0x14($sp)
    li $v0, 0x77
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    addu $a0, $s1, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x100                       # 0x01000000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xE2($s0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s1, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    lui $a0, %hi(LogoSceneUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(LogoSceneUpdate)
    lw $ra, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8000D974 LogoSceneUpdate
# WHAT IT DOES: Runs the logos' scene and draws it.
# HOW: Each step has a routine of its own. The letters that have come up grow brighter until they are at full light.
# Entry: nothing. Exit: nothing.
# @table 8009DE70 LogoSceneUpdate_table
.section .text.LogoSceneUpdate, "ax", @progbits
.globl LogoSceneUpdate
LogoSceneUpdate:
    addiu $sp, $sp, -0x40
    sw $ra, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s1, $v0, $zero
    lb $v1, 0x0($s1)
    sltiu $v0, $v1, 0x8
    beq $v0, $zero, 8f
     sll $v0, $v1, 2
    lui $at, %hi(LogoSceneUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(LogoSceneUpdate_table)($at)
    jr $v0
     nop
1:
    jal LogoReady
     addu $a0, $s1, $zero
    j 9f
     nop
2:
    jal LogoFirstBegin
     addu $a0, $s1, $zero
    j 9f
     nop
3:
    jal LogoFirstShow
     addu $a0, $s1, $zero
    j 9f
     nop
4:
    jal LogoSecondBegin
     addu $a0, $s1, $zero
    j 9f
     nop
5:
    jal LogoSecondShow
     addu $a0, $s1, $zero
    j 9f
     nop
6:
    jal LogoLettersCome
     addu $a0, $s1, $zero
    j 9f
     nop
7:
    jal LogoSecondEnd
     addu $a0, $s1, $zero
    j 9f
     nop
8:
    jal LogoSceneClose
     addu $a0, $s1, $zero
    j 13f
     nop
9:
    lb $v1, 0x0($s1)
    li $v0, 0x2
    bne $v1, $v0, 10f
     slti $v0, $v1, 0x2
    addu $a0, $zero, $zero
    li $a1, 0x4
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addiu $a3, $s1, 0x1EC
    j 13f
     nop
10:
    bne $v0, $zero, 13f
     slti $v0, $v1, 0x7
    beq $v0, $zero, 13f
     slti $v0, $v1, 0x4
    bne $v0, $zero, 13f
     addu $a0, $zero, $zero
    li $a1, 0x4
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addiu $a3, $s1, 0x218
    lb $v0, 0x1($s1)
    blez $v0, 13f
     addu $s2, $zero, $zero
    lui $s7, 0x33                        # 0x00330000
    lui $s5, 0xFF                        # 0x00FFFFFF
    ori $s5, $s5, 0xFFFF
    lui $s6, 0xFF                        # 0x00FF0000
    li $s4, 0x244
    addu $s3, $s1, $zero
    addu $s0, $s1, $zero
11:
    lw $v0, 0x2D4($s0)
    addu $v0, $v0, $s7
    sw $v0, 0x2D4($s0)
    slt $v0, $s5, $v0
    bnel $v0, $zero, 12f
     sw $s6, 0x2D4($s0)
12:
    addu $a0, $zero, $zero
    li $a1, 0x3
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    addu $a3, $s1, $s4
    lh $v0, 0x2D4($s0)
    addiu $s4, $s4, 0x18
    addiu $s0, $s0, 0x4
    jal DrawAdd
     sb $v0, 0x258($s3)
    lb $v0, 0x1($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 11b
     addiu $s3, $s3, 0x18
13:
    lw $ra, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.LogoSceneUpdate_table, "a", @progbits
LogoSceneUpdate_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b

# @routine 8000DB4C LogoSceneLeave
# WHAT IT DOES: Tells the scene that started the logos that they are over.
# HOW: Leaves it the result 1.
# Entry: nothing. Exit: nothing.
.section .text.LogoSceneLeave, "ax", @progbits
.globl LogoSceneLeave
LogoSceneLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
