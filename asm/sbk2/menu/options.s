# The options screen, reached from the title: three switches for the
# rules of the battle mode, and the way out.

.set noreorder
.set noat
.set nomacro

# @routine 80037270 OptionsInit
# WHAT IT DOES: Starts the options screen.
# HOW: Sets up its view, loads the pictures and letters, starts its four tasks and its music.
# Entry: nothing. Exit: nothing.
.section .text.OptionsInit, "ax", @progbits
.globl OptionsInit
OptionsInit:
    addiu $sp, $sp, -0x28
    li $a0, 0x1F0
    sw $ra, 0x24($sp)
    jal SceneGetMemory
     sw $s0, 0x20($sp)
    li $a0, 0x14
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    addu $s0, $v0, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s0, $zero
    li $a1, 0x8
    li $a2, 0xF
    jal MenuViewFullScreen
     li $a3, 0x1
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x6920
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x63A0
    jal LoadPacked
     li $a2, 0xBB8
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x1D8($s0)
    li $a0, 0x3
    addiu $v1, $s0, 0x3
    sw $v0, 0x1DC($s0)
    sh $zero, 0x1E0($s0)
    sh $zero, 0x1E2($s0)
    sb $zero, 0x1EC($s0)
1:
    sb $zero, 0x1E4($v1)
    addiu $a0, $a0, -0x1
    bgez $a0, 1b
     addiu $v1, $v1, -0x1
    lui $a0, %hi(OptionsTitleInit)
    addiu $a0, $a0, %lo(OptionsTitleInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(OptionsSwitchesInit)
    addiu $a0, $a0, %lo(OptionsSwitchesInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(OptionsRowNamesInit)
    addiu $a0, $a0, %lo(OptionsRowNamesInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(OptionsFrameInit)
    addiu $a0, $a0, %lo(OptionsFrameInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    jal SongPlay
     li $a0, 0x6
    lui $a0, %hi(OptionsWaitFade)
    jal SceneSetStep
     addiu $a0, $a0, %lo(OptionsWaitFade)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800373B0 OptionsWaitFade
# WHAT IT DOES: Waits until the screen has faded in.
# HOW: Asks the fade.
# Entry: nothing. Exit: nothing.
.section .text.OptionsWaitFade, "ax", @progbits
.globl OptionsWaitFade
OptionsWaitFade:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(OptionsRun)
    jal SceneSetStep
     addiu $a0, $a0, %lo(OptionsRun)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800373E0 OptionsRun
# WHAT IT DOES: Runs the options screen.
# HOW: Up and down change the row, left, right and A its switch, B leaves at once and A or START on the
#      last row after 17 frames. When the laps can no longer be chosen they go back to three. The row's
#      glow rises for 16 frames and falls for 16.
# Entry: nothing. Exit: nothing.
.section .text.OptionsRun, "ax", @progbits
.globl OptionsRun
OptionsRun:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lhu $v1, 0x1E2($s0)
    beq $v1, $zero, 1f
     addu $s1, $zero, $zero
    li $v0, 0x1
    beq $v1, $v0, 17f
     li $v1, 0x11
    j 18f
     andi $v0, $s1, 0xFF
1:
    lui $v0, 0x1                         # 0x00010800
    lbu $a0, 0x1EC($s0)
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     andi $a1, $a0, 0xFF
    beq $a0, $zero, 3f
     addiu $v0, $a0, -0x1
    j 3f
     sb $v0, 0x1EC($s0)
2:
    lui $v0, 0x2                         # 0x00020400
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 3f
     andi $v1, $a0, 0xFF
    li $v0, 0x3
    beq $v1, $v0, 3f
     addiu $v0, $a0, 0x1
    sb $v0, 0x1EC($s0)
3:
    lbu $v1, 0x1EC($s0)
    beq $a1, $v1, 4f
     addu $v0, $v1, $s0
    sb $zero, 0x1E4($v0)
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    j 18f
     andi $v0, $s1, 0xFF
4:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x9000
    beq $v0, $zero, 5f
     andi $v1, $v1, 0xFF
    li $v0, 0x3
    bne $v1, $v0, 5f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    li $v0, 0x1
    j 10f
     sh $v0, 0x1E2($s0)
5:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0xC                         # 0x000C8300
    ori $v0, $v0, 0x8300
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     li $v0, 0x3
    lbu $v1, 0x1EC($s0)
    beq $v1, $v0, 11f
     addu $a0, $zero, $zero
    bne $v1, $zero, 6f
     li $v0, 0x1
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x1F($v1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    j 8f
     sb $v0, 0x1F($v1)
6:
    bne $v1, $v0, 7f
     li $v0, 0x2
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x20($v1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    j 8f
     sb $v0, 0x20($v1)
7:
    bne $v1, $v0, 8f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x21($v0)
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x1
    sb $v1, 0x21($v0)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v0, 0x21($a0)
    bne $v0, $zero, 8f
     li $v1, 0x3
    sb $v1, 0x22($a0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $v1, 0x19($v0)
8:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    j 11f
     addu $a0, $zero, $zero
9:
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 11f
     addu $a0, $zero, $zero
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    li $s1, 0x1
10:
    addu $a0, $zero, $zero
11:
    li $a1, 0x20
    addu $v1, $s0, $zero
12:
    lbu $v0, 0x1EC($s0)
    bnel $a0, $v0, 15f
     sb $zero, 0x1E4($v1)
    lbu $v0, 0x1E4($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x1E4($v1)
    lbu $v0, 0x1EC($s0)
    addu $v0, $s0, $v0
    lbu $v0, 0x1E4($v0)
    sltiu $v0, $v0, 0x11
    beq $v0, $zero, 13f
     nop
    lbu $v0, 0x1E8($v1)
    j 14f
     addiu $v0, $v0, 0xE
13:
    lbu $v0, 0x1E8($v1)
    addiu $v0, $v0, -0xE
14:
    sb $v0, 0x1E8($v1)
    lbu $v0, 0x1EC($s0)
    addu $v0, $s0, $v0
    lbu $v0, 0x1E4($v0)
    bnel $v0, $a1, 16f
     addiu $a0, $a0, 0x1
    sb $zero, 0x1E4($v1)
15:
    sb $zero, 0x1E8($v1)
    addiu $a0, $a0, 0x1
16:
    slti $v0, $a0, 0x4
    bne $v0, $zero, 12b
     addiu $v1, $v1, 0x1
    j 18f
     andi $v0, $s1, 0xFF
17:
    lhu $v0, 0x1E0($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x1E0($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 18f
     andi $v0, $s1, 0xFF
    sh $zero, 0x1E0($s0)
    li $s1, 0x1
    andi $v0, $s1, 0xFF
18:
    beq $v0, $zero, 19f
     nop
    jal SongFadeOut
     li $a0, 0x20
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(OptionsClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(OptionsClose)
19:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037688 OptionsClose
# WHAT IT DOES: Ends the options screen once it has faded out.
# HOW: Gives up the view, the pictures and the letters.
# Entry: nothing. Exit: nothing.
.section .text.OptionsClose, "ax", @progbits
.globl OptionsClose
OptionsClose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 1f
     nop
    jal ViewRemove
     addu $a0, $s0, $zero
    lw $a0, 0x1D8($s0)
    jal BlockFree
     nop
    lw $a0, 0x1DC($s0)
    jal BlockFree
     sw $v0, 0x1D8($s0)
    lui $a0, %hi(OptionsTellOver)
    addiu $a0, $a0, %lo(OptionsTellOver)
    jal SceneEnd
     sw $v0, 0x1DC($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800376EC OptionsTellOver
# WHAT IT DOES: Tells the scene that asked for the options that they are over.
# HOW: Hands 1 to the parent.
# Entry: nothing. Exit: nothing.
.section .text.OptionsTellOver, "ax", @progbits
.globl OptionsTellOver
OptionsTellOver:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
