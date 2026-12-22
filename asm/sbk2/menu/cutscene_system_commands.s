# A cutscene's commands for the screen as a whole: showing the figures,
# fading, flashing, waiting, the curtain.

.set noreorder
.set noat
.set nomacro

# @routine 860B2260 CutsceneSysDispSetup
# WHAT IT DOES: Readies a new SYS DISP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysDispSetup, "ax", @progbits
.globl CutsceneSysDispSetup
CutsceneSysDispSetup:
    jr $ra
     nop

# @routine 860B2268 CutsceneSysDispEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS DISP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysDispEdit, "ax", @progbits
.globl CutsceneSysDispEdit
CutsceneSysDispEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2270 CutsceneSysDispStart
# WHAT IT DOES: Sets the display switch of a cutscene.
# HOW: The player hands it to the set and all figures each frame.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneSysDispStart, "ax", @progbits
.globl CutsceneSysDispStart
CutsceneSysDispStart:
    lbu $v0, 0x0($a0)
    jr $ra
     sb $v0, 0xFF5($a1)

# @routine 860B227C CutsceneSysFadeInSetup
# WHAT IT DOES: Readies a new SYS FADE IN event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysFadeInSetup, "ax", @progbits
.globl CutsceneSysFadeInSetup
CutsceneSysFadeInSetup:
    jr $ra
     nop

# @routine 860B2284 CutsceneSysFadeInEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS FADE IN event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFadeInEdit, "ax", @progbits
.globl CutsceneSysFadeInEdit
CutsceneSysFadeInEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B228C CutsceneSysFadeInStart
# WHAT IT DOES: Fades the picture in from black or white.
# HOW: Sets the view's cover colour and lets it go to 0.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneSysFadeInStart, "ax", @progbits
.globl CutsceneSysFadeInStart
CutsceneSysFadeInStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lb $v0, 0x2($s1)
    addu $s0, $a1, $zero
    lui $a1, %hi(cutscene_fade_levels)
    addu $a1, $a1, $v0
    lbu $a1, %lo(cutscene_fade_levels)($a1)
    lw $a0, 0x0($s0)
    addu $a2, $a1, $zero
    jal ViewSetFadeColour
     addu $a3, $a1, $zero
    lw $a0, 0x0($s0)
    lbu $a2, 0x1($s1)
    jal ViewFade
     addu $a1, $zero, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B22E8 CutsceneSysFadeInLast
# WHAT IT DOES: The fifth routine of the SYS FADE IN command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFadeInLast, "ax", @progbits
.globl CutsceneSysFadeInLast
CutsceneSysFadeInLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B22F0 CutsceneSysFadeOutSetup
# WHAT IT DOES: Readies a new SYS FADE OUT event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysFadeOutSetup, "ax", @progbits
.globl CutsceneSysFadeOutSetup
CutsceneSysFadeOutSetup:
    jr $ra
     nop

# @routine 860B22F8 CutsceneSysFadeOutEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS FADE OUT event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFadeOutEdit, "ax", @progbits
.globl CutsceneSysFadeOutEdit
CutsceneSysFadeOutEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2300 CutsceneSysFadeOutStart
# WHAT IT DOES: Fades the picture out to black or white.
# HOW: Sets the view's cover colour and lets it go to full.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneSysFadeOutStart, "ax", @progbits
.globl CutsceneSysFadeOutStart
CutsceneSysFadeOutStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lbu $v0, 0x2($s1)
    addu $s0, $a1, $zero
    lui $a1, %hi(cutscene_fade_levels)
    addu $a1, $a1, $v0
    lbu $a1, %lo(cutscene_fade_levels)($a1)
    lw $a0, 0x0($s0)
    addu $a2, $a1, $zero
    jal ViewSetFadeColour
     addu $a3, $a1, $zero
    lw $a0, 0x0($s0)
    lbu $a2, 0x1($s1)
    jal ViewFade
     li $a1, 0xFF
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B235C CutsceneSysFadeOutLast
# WHAT IT DOES: The fifth routine of the SYS FADE OUT command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFadeOutLast, "ax", @progbits
.globl CutsceneSysFadeOutLast
CutsceneSysFadeOutLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2364 CutsceneSysFlashSetup
# WHAT IT DOES: Readies a new SYS FLASH event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysFlashSetup, "ax", @progbits
.globl CutsceneSysFlashSetup
CutsceneSysFlashSetup:
    jr $ra
     nop

# @routine 860B236C CutsceneSysFlashEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS FLASH event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFlashEdit, "ax", @progbits
.globl CutsceneSysFlashEdit
CutsceneSysFlashEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2374 CutsceneSysFlashStart
# WHAT IT DOES: Starts a flash of two colours in turn.
# HOW: Copies the settings and marks the track busy.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneSysFlashStart, "ax", @progbits
.globl CutsceneSysFlashStart
CutsceneSysFlashStart:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    addu $a0, $s3, $zero
    sw $s1, 0x14($sp)
    sll $s1, $a2, 24
    sra $s1, $s1, 24
    addu $a1, $s1, $zero
    sw $ra, 0x20($sp)
    jal CutsceneActorWork
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    addiu $a0, $s0, 0x2
    addiu $a1, $s2, 0x2
    lhu $v1, 0x0($s2)
    li $a2, 0x4
    li $v0, 0xFF
    sb $v0, 0xA($s0)
    jal memcpy
     sh $v1, 0x0($s0)
    addiu $a0, $s0, 0x6
    addiu $a1, $s2, 0x6
    jal memcpy
     li $a2, 0x4
    addu $a0, $s3, $zero
    jal CutsceneActorSetBusy
     addu $a1, $s1, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B2404 CutsceneSysFlashStep
# WHAT IT DOES: Goes on with a flash.
# HOW: Covers the picture with one colour and changes to the other for the next frame. When the second is black the cover is left off in its frames.
# Entry: the player, the track. Exit: nothing.
.section .text.CutsceneSysFlashStep, "ax", @progbits
.globl CutsceneSysFlashStep
CutsceneSysFlashStep:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sll $a1, $a1, 24
    sw $s3, 0x1C($sp)
    sra $s3, $a1, 24
    addu $a1, $s3, $zero
    sw $ra, 0x20($sp)
    sw $s1, 0x14($sp)
    jal CutsceneActorWork
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lh $v0, 0x0($s0)
    blez $v0, 2f
     li $s1, 0xFF
    lbu $v0, 0xA($s0)
    lw $a0, 0x0($s2)
    andi $v0, $v0, 0x1
    sll $v0, $v0, 2
    addu $v0, $s0, $v0
    lbu $a1, 0x2($v0)
    lbu $a2, 0x3($v0)
    jal ViewSetFadeColour
     lbu $a3, 0x4($v0)
    lbu $v0, 0xA($s0)
    beql $v0, $zero, 1f
     sb $s1, 0xA($s0)
    lhu $v0, 0x6($s0)
    bne $v0, $zero, 1f
     sb $zero, 0xA($s0)
    lbu $v0, 0x8($s0)
    sltu $v0, $zero, $v0
    subu $s1, $zero, $v0
1:
    lw $a0, 0x0($s2)
    andi $a1, $s1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    lhu $v0, 0x0($s0)
    addiu $v0, $v0, -0x1
    j 3f
     sh $v0, 0x0($s0)
2:
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s2, $zero
    jal CutsceneActorSetDone
     addu $a1, $s3, $zero
3:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B24E0 CutsceneSysFlashLast
# WHAT IT DOES: The fifth routine of the SYS FLASH command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFlashLast, "ax", @progbits
.globl CutsceneSysFlashLast
CutsceneSysFlashLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B24E8 CutsceneSysIntmodeSetup
# WHAT IT DOES: Readies a new SYS INTMODE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysIntmodeSetup, "ax", @progbits
.globl CutsceneSysIntmodeSetup
CutsceneSysIntmodeSetup:
    jr $ra
     nop

# @routine 860B24F0 CutsceneSysIntmodeEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS INTMODE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysIntmodeEdit, "ax", @progbits
.globl CutsceneSysIntmodeEdit
CutsceneSysIntmodeEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B24F8 CutsceneSysIntmodeStart
# WHAT IT DOES: Sets a mode of the picture through PictureRateSet.
# HOW: Hands the setting on.
# Entry: the event. Exit: nothing.
.section .text.CutsceneSysIntmodeStart, "ax", @progbits
.globl CutsceneSysIntmodeStart
CutsceneSysIntmodeStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal PictureRateSet
     lb $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B2514 CutsceneSysWipeColorSetup
# WHAT IT DOES: Readies a new SYS WIPE COLOR event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysWipeColorSetup, "ax", @progbits
.globl CutsceneSysWipeColorSetup
CutsceneSysWipeColorSetup:
    jr $ra
     nop

# @routine 860B251C CutsceneSysWipeColorEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS WIPE COLOR event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysWipeColorEdit, "ax", @progbits
.globl CutsceneSysWipeColorEdit
CutsceneSysWipeColorEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2524 CutsceneSysWipeColorStart
# WHAT IT DOES: Sets the colour of the wipe.
# HOW: Hands it on.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneSysWipeColorStart, "ax", @progbits
.globl CutsceneSysWipeColorStart
CutsceneSysWipeColorStart:
    addiu $sp, $sp, -0x18
    addu $v0, $a0, $zero
    addiu $a0, $a1, 0xFF8
    sw $ra, 0x10($sp)
    lbu $a1, 0x0($v0)
    lbu $a2, 0x1($v0)
    jal IrisSetColor
     lbu $a3, 0x2($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B2550 CutsceneWaitForA
# WHAT IT DOES: A task: lets the cutscene go on when A is held, and ends itself. Nothing is known to reach it.
# HOW: Clears the player's mark for waiting.
# Entry: the task's work. Exit: nothing.
.section .text.CutsceneWaitForA, "ax", @progbits
.globl CutsceneWaitForA
CutsceneWaitForA:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $a0, 0x0($a0)
    lb $v0, 0xFF7($a0)
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(pads_held)
    lw $v0, %lo(pads_held)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 1f
     nop
    jal TaskEnd
     sb $zero, 0xFF7($a0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B2590 CutsceneSysWaitSetup
# WHAT IT DOES: Readies a new SYS WAIT event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysWaitSetup, "ax", @progbits
.globl CutsceneSysWaitSetup
CutsceneSysWaitSetup:
    jr $ra
     nop

# @routine 860B2598 CutsceneSysWaitEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS WAIT event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysWaitEdit, "ax", @progbits
.globl CutsceneSysWaitEdit
CutsceneSysWaitEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B25A0 CutsceneSysWaitStart
# WHAT IT DOES: Stops a cutscene until a task lets it go on.
# HOW: Makes the task and marks the player as waiting.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneSysWaitStart, "ax", @progbits
.globl CutsceneSysWaitStart
CutsceneSysWaitStart:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(NoteWindowOpen)
    addiu $a0, $a0, %lo(NoteWindowOpen)
    li $a1, 0x1
    addu $a2, $zero, $zero
    li $a3, 0x64
    sw $ra, 0x1C($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     nop
    jal CutscenePlayerWait
     addu $a0, $s1, $zero
    sw $s1, 0x0($s0)
    lhu $v0, 0x0($s2)
    sh $v0, 0xE($s0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B260C CutsceneSysCurtainSetup
# WHAT IT DOES: Readies a new SYS CURTAIN event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysCurtainSetup, "ax", @progbits
.globl CutsceneSysCurtainSetup
CutsceneSysCurtainSetup:
    jr $ra
     nop

# @routine 860B2614 CutsceneSysCurtainEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS CURTAIN event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysCurtainEdit, "ax", @progbits
.globl CutsceneSysCurtainEdit
CutsceneSysCurtainEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B261C CutsceneSysCurtainStart
# WHAT IT DOES: Starts to open or close the curtain: the black above and below the picture.
# HOW: Sets it at once when there are no frames for it or nothing to do, else works out the step and marks the track busy.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneSysCurtainStart, "ax", @progbits
.globl CutsceneSysCurtainStart
CutsceneSysCurtainStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    addu $a0, $s0, $zero
    sll $a2, $a2, 24
    sw $s2, 0x18($sp)
    sra $s2, $a2, 24
    sw $ra, 0x1C($sp)
    jal CutsceneActorWork
     addu $a1, $s2, $zero
    lw $v1, 0x0($s1)
    lui $a0, 0x51EB                      # 0x51EB851F
    ori $a0, $a0, 0x851F
    sll $v1, $v1, 16
    mult $v1, $a0
    addu $a1, $v0, $zero
    sra $v1, $v1, 31
    mfhi $a3
    sra $v0, $a3, 5
    subu $a0, $v0, $v1
    sw $a0, 0x0($a1)
    lhu $v1, 0x4($s1)
    beql $v1, $zero, 4f
     sw $a0, 0x1220($s0)
    lw $v0, 0x1220($s0)
    subu $v0, $a0, $v0
    div $zero, $v0, $v1
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mflo $v0
    sw $v0, 0x4($a1)
    lhu $v0, 0x4($s1)
    lw $v1, 0x4($a1)
    beq $v1, $zero, 3f
     sh $v0, 0x8($a1)
    addu $a0, $s0, $zero
    jal CutsceneActorSetBusy
     addu $a1, $s2, $zero
    j 4f
     nop
3:
    lw $v0, 0x0($a1)
    sw $v0, 0x1220($s0)
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2700 CutsceneSysCurtainStep
# WHAT IT DOES: Goes on with the curtain.
# HOW: Steps it and ends when it is past its place.
# Entry: the player, the track. Exit: nothing.
.section .text.CutsceneSysCurtainStep, "ax", @progbits
.globl CutsceneSysCurtainStep
CutsceneSysCurtainStep:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sll $a1, $a1, 24
    sw $s1, 0x14($sp)
    sra $s1, $a1, 24
    sw $ra, 0x18($sp)
    jal CutsceneActorWork
     addu $a1, $s1, $zero
    addu $a0, $v0, $zero
    lw $v1, 0x1220($s0)
    lw $v0, 0x4($a0)
    addu $v1, $v1, $v0
    sw $v1, 0x1220($s0)
    lw $v0, 0x4($a0)
    blez $v0, 1f
     nop
    lw $a0, 0x0($a0)
    j 2f
     slt $v0, $a0, $v1
1:
    lw $a0, 0x0($a0)
    slt $v0, $v1, $a0
2:
    beq $v0, $zero, 3f
     nop
    sw $a0, 0x1220($s0)
    addu $a0, $s0, $zero
    jal CutsceneActorSetDone
     addu $a1, $s1, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2784 CutsceneSysCurtainLast
# WHAT IT DOES: The fifth routine of the SYS CURTAIN command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysCurtainLast, "ax", @progbits
.globl CutsceneSysCurtainLast
CutsceneSysCurtainLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B278C CutsceneSysFilterSetup
# WHAT IT DOES: Readies a new SYS FILTER event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSysFilterSetup, "ax", @progbits
.globl CutsceneSysFilterSetup
CutsceneSysFilterSetup:
    jr $ra
     nop

# @routine 860B2794 CutsceneSysFilterEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS FILTER event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFilterEdit, "ax", @progbits
.globl CutsceneSysFilterEdit
CutsceneSysFilterEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B279C CutsceneSysFilterStart
# WHAT IT DOES: Covers the picture with a colour, thin or thick.
# HOW: Sets the view's cover colour and lets its alpha go to the one wanted.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneSysFilterStart, "ax", @progbits
.globl CutsceneSysFilterStart
CutsceneSysFilterStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x18($sp)
    lw $a0, 0x0($s1)
    lbu $a1, 0x4($s0)
    lbu $a2, 0x5($s0)
    jal ViewSetFadeColour
     lbu $a3, 0x6($s0)
    lw $a0, 0x0($s1)
    lbu $a1, 0x3($s0)
    jal ViewFade
     lbu $a2, 0x1($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B27EC CutsceneSysFilterLast
# WHAT IT DOES: The fifth routine of the SYS FILTER command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSysFilterLast, "ax", @progbits
.globl CutsceneSysFilterLast
CutsceneSysFilterLast:
    jr $ra
     addu $v0, $zero, $zero
