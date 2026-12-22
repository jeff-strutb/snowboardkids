# A cutscene's commands for the camera.

.set noreorder
.set noat
.set nomacro

# @routine 860B08C0 CutsceneCameraResetSetup
# WHAT IT DOES: Readies a new CAMERA RESET event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneCameraResetSetup, "ax", @progbits
.globl CutsceneCameraResetSetup
CutsceneCameraResetSetup:
    jr $ra
     nop

# @routine 860B08C8 CutsceneCameraResetEdit
# WHAT IT DOES: Would let a cutscene's editor change a CAMERA RESET event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneCameraResetEdit, "ax", @progbits
.globl CutsceneCameraResetEdit
CutsceneCameraResetEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B08D0 CutsceneCameraResetStart
# WHAT IT DOES: Puts the camera somewhere at once.
# HOW: Hands the settings to the camera.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneCameraResetStart, "ax", @progbits
.globl CutsceneCameraResetStart
CutsceneCameraResetStart:
    addiu $sp, $sp, -0x20
    addu $v1, $a0, $zero
    sw $ra, 0x18($sp)
    lw $v0, 0x8($v1)
    lh $t0, 0x0($v1)
    lh $a2, 0x2($v1)
    sw $v0, 0x10($sp)
    lw $v0, 0xC($v1)
    sw $v0, 0x14($sp)
    lw $a0, 0xC($a1)
    lw $a3, 0x4($v1)
    jal CutsceneCameraReset
     addu $a1, $t0, $zero
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B0910 CutsceneCameraMoveSetup
# WHAT IT DOES: Readies a new CAMERA MOVE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneCameraMoveSetup, "ax", @progbits
.globl CutsceneCameraMoveSetup
CutsceneCameraMoveSetup:
    jr $ra
     nop

# @routine 860B0918 CutsceneCameraMoveEdit
# WHAT IT DOES: Would let a cutscene's editor change a CAMERA MOVE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneCameraMoveEdit, "ax", @progbits
.globl CutsceneCameraMoveEdit
CutsceneCameraMoveEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0920 CutsceneCameraMoveStart
# WHAT IT DOES: Starts moving the camera to a new place and turn.
# HOW: Sets each of the five values on its way, in the same number of frames.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneCameraMoveStart, "ax", @progbits
.globl CutsceneCameraMoveStart
CutsceneCameraMoveStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $ra, 0x18($sp)
    lw $a0, 0xC($s1)
    lh $a1, 0x0($s0)
    jal CutsceneCameraTurn
     lh $a2, 0xC($s0)
    lw $a0, 0xC($s1)
    lh $a1, 0x2($s0)
    jal CutsceneCameraTilt
     lh $a2, 0xC($s0)
    lw $a0, 0xC($s1)
    lw $a1, 0x10($s0)
    jal CutsceneCameraMoveX
     lh $a2, 0xC($s0)
    lw $a0, 0xC($s1)
    lw $a1, 0x4($s0)
    jal CutsceneCameraMoveY
     lh $a2, 0xC($s0)
    lw $a0, 0xC($s1)
    lw $a1, 0x8($s0)
    jal CutsceneCameraMoveZ
     lh $a2, 0xC($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B099C CutsceneCameraMoveLast
# WHAT IT DOES: The fifth routine of the CAMERA MOVE command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneCameraMoveLast, "ax", @progbits
.globl CutsceneCameraMoveLast
CutsceneCameraMoveLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B09A4 CutsceneCameraJishinSetup
# WHAT IT DOES: Readies a new CAMERA JISHIN event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneCameraJishinSetup, "ax", @progbits
.globl CutsceneCameraJishinSetup
CutsceneCameraJishinSetup:
    jr $ra
     nop

# @routine 860B09AC CutsceneCameraJishinEdit
# WHAT IT DOES: Would let a cutscene's editor change a CAMERA JISHIN event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneCameraJishinEdit, "ax", @progbits
.globl CutsceneCameraJishinEdit
CutsceneCameraJishinEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B09B4 CutsceneCameraJishinStart
# WHAT IT DOES: Shakes the camera as in an earthquake (jishin).
# HOW: The setting counts in steps of 0.64.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneCameraJishinStart, "ax", @progbits
.globl CutsceneCameraJishinStart
CutsceneCameraJishinStart:
    addiu $sp, $sp, -0x18
    addu $a2, $a0, $zero
    sw $ra, 0x10($sp)
    lh $v1, 0x0($a2)
    lw $a0, 0xC($a1)
    lh $a2, 0x2($a2)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $a1, $v0, 10
    jal CutsceneCameraShake
     subu $a1, $a1, $v0
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B09F4 CutsceneCameraRotateSetup
# WHAT IT DOES: Readies a new CAMERA ROTATE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneCameraRotateSetup, "ax", @progbits
.globl CutsceneCameraRotateSetup
CutsceneCameraRotateSetup:
    jr $ra
     nop

# @routine 860B09FC CutsceneCameraRotateEdit
# WHAT IT DOES: Would let a cutscene's editor change a CAMERA ROTATE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneCameraRotateEdit, "ax", @progbits
.globl CutsceneCameraRotateEdit
CutsceneCameraRotateEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0A04 CutsceneCameraRotateStart
# WHAT IT DOES: Turns the camera on at an even speed.
# HOW: Hands the settings to the camera.
# Entry: the event, the player. Exit: nothing.
.section .text.CutsceneCameraRotateStart, "ax", @progbits
.globl CutsceneCameraRotateStart
CutsceneCameraRotateStart:
    addiu $sp, $sp, -0x18
    addu $v0, $a0, $zero
    sw $ra, 0x10($sp)
    lw $a0, 0xC($a1)
    lh $a1, 0x0($v0)
    jal CutsceneCameraRotate
     lh $a2, 0x2($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0A2C CutsceneCameraRotateLast
# WHAT IT DOES: The fifth routine of the CAMERA ROTATE command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneCameraRotateLast, "ax", @progbits
.globl CutsceneCameraRotateLast
CutsceneCameraRotateLast:
    jr $ra
     addu $v0, $zero, $zero
