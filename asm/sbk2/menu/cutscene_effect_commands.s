# A cutscene's commands for effects on an actor, and the empty command every
# track begins with.

.set noreorder
.set noat
.set nomacro

# @routine 860B1C90 CutsceneEffectDispSetup
# WHAT IT DOES: Readies a new EFFECT DISP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneEffectDispSetup, "ax", @progbits
.globl CutsceneEffectDispSetup
CutsceneEffectDispSetup:
    jr $ra
     nop

# @routine 860B1C98 CutsceneEffectDispEdit
# WHAT IT DOES: Would let a cutscene's editor change a EFFECT DISP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectDispEdit, "ax", @progbits
.globl CutsceneEffectDispEdit
CutsceneEffectDispEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1CA0 CutsceneEffectDispStart
# WHAT IT DOES: Shows an effect on an actor.
# HOW: Hands the settings on, the size as 16.16.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneEffectDispStart, "ax", @progbits
.globl CutsceneEffectDispStart
CutsceneEffectDispStart:
    addiu $sp, $sp, -0x38
    sw $ra, 0x30($sp)
    lw $v0, 0x0($a1)
    lh $t1, 0xC($a0)
    lh $a3, 0xE($a0)
    lh $t0, 0x16($v0)
    sw $a0, 0x10($sp)
    lh $v1, 0x10($a0)
    lui $v0, 0x51EB                      # 0x51EB851F
    ori $v0, $v0, 0x851F
    sll $v1, $v1, 16
    mult $v1, $v0
    sra $v1, $v1, 31
    mfhi $t2
    sra $v0, $t2, 5
    subu $v0, $v0, $v1
    sw $v0, 0x14($sp)
    lb $v1, 0x13($a0)
    li $v0, 0x1
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x18($sp)
    lh $v0, 0x14($a0)
    sw $v0, 0x24($sp)
    lh $v0, 0x16($a0)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sw $v0, 0x28($sp)
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    lw $a0, 0xF0($v0)
    addu $a1, $t0, $zero
    jal PuffMakeOn
     addu $a2, $t1, $zero
    lw $ra, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 860B1D44 CutsceneEffectDispLast
# WHAT IT DOES: The fifth routine of the EFFECT DISP command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectDispLast, "ax", @progbits
.globl CutsceneEffectDispLast
CutsceneEffectDispLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1D4C CutsceneEffectFanSetup
# WHAT IT DOES: Readies a new EFFECT FAN event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneEffectFanSetup, "ax", @progbits
.globl CutsceneEffectFanSetup
CutsceneEffectFanSetup:
    jr $ra
     nop

# @routine 860B1D54 CutsceneEffectFanEdit
# WHAT IT DOES: Would let a cutscene's editor change a EFFECT FAN event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectFanEdit, "ax", @progbits
.globl CutsceneEffectFanEdit
CutsceneEffectFanEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1D5C CutsceneEffectFanStart
# WHAT IT DOES: Gives an actor a turning fan that lets go after some frames.
# HOW: Makes the fan's task.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneEffectFanStart, "ax", @progbits
.globl CutsceneEffectFanStart
CutsceneEffectFanStart:
    addiu $sp, $sp, -0x18
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sw $ra, 0x10($sp)
    lh $a1, 0x0($a0)
    jal RocketFanMake
     lw $a0, 0xF0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B1D9C CutsceneEffectFanLast
# WHAT IT DOES: The fifth routine of the EFFECT FAN command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectFanLast, "ax", @progbits
.globl CutsceneEffectFanLast
CutsceneEffectFanLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1DA4 CutsceneEffectRocketSetup
# WHAT IT DOES: Readies a new EFFECT ROCKET event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneEffectRocketSetup, "ax", @progbits
.globl CutsceneEffectRocketSetup
CutsceneEffectRocketSetup:
    jr $ra
     nop

# @routine 860B1DAC CutsceneEffectRocketEdit
# WHAT IT DOES: Would let a cutscene's editor change a EFFECT ROCKET event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectRocketEdit, "ax", @progbits
.globl CutsceneEffectRocketEdit
CutsceneEffectRocketEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1DB4 CutsceneEffectRocketStart
# WHAT IT DOES: Gives an actor a rocket.
# HOW: Makes the rocket's task.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneEffectRocketStart, "ax", @progbits
.globl CutsceneEffectRocketStart
CutsceneEffectRocketStart:
    addiu $sp, $sp, -0x18
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sw $ra, 0x10($sp)
    lh $a1, 0x0($a0)
    jal GrowingMarkShow
     lw $a0, 0xF0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B1DF4 CutsceneEffectRocketLast
# WHAT IT DOES: The fifth routine of the EFFECT ROCKET command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectRocketLast, "ax", @progbits
.globl CutsceneEffectRocketLast
CutsceneEffectRocketLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1DFC CutsceneEffectMlightSetup
# WHAT IT DOES: Readies a new EFFECT MLIGHT event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneEffectMlightSetup, "ax", @progbits
.globl CutsceneEffectMlightSetup
CutsceneEffectMlightSetup:
    jr $ra
     nop

# @routine 860B1E04 CutsceneEffectMlightEdit
# WHAT IT DOES: Would let a cutscene's editor change a EFFECT MLIGHT event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectMlightEdit, "ax", @progbits
.globl CutsceneEffectMlightEdit
CutsceneEffectMlightEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1E0C CutsceneEffectMlightStart
# WHAT IT DOES: Puts a light at a place of an actor: one that stands as the actor does, or one that lies flat and grows.
# HOW: Works out the place in the scene and makes the task for the kind.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneEffectMlightStart, "ax", @progbits
.globl CutsceneEffectMlightStart
CutsceneEffectMlightStart:
    addiu $sp, $sp, -0xA0
    sw $s4, 0x90($sp)
    addu $s4, $a0, $zero
    sw $s3, 0x8C($sp)
    addiu $s3, $sp, 0x10
    addu $a0, $s3, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s5, 0x94($sp)
    addu $s5, $a1, $v0
    sw $s0, 0x80($sp)
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    sw $ra, 0x98($sp)
    sw $s2, 0x88($sp)
    jal memcpy
     sw $s1, 0x84($sp)
    addiu $s1, $sp, 0x30
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s2, $sp, 0x50
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lw $a1, 0x48($s5)
    addu $a0, $s1, $zero
    li $a2, 0x20
    jal memcpy
     addiu $a1, $a1, 0x18
    addiu $a0, $s4, 0x4
    addu $a1, $s1, $zero
    jal PointThroughXform
     addiu $a2, $sp, 0x70
    lh $v1, 0x10($s4)
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 2f
     addu $a0, $s3, $zero
    j 3f
     nop
1:
    addu $a0, $s2, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    lw $v0, 0x70($sp)
    lw $v1, 0x74($sp)
    lw $a0, 0x78($sp)
    sw $v0, 0x64($sp)
    sw $v1, 0x68($sp)
    sw $a0, 0x6C($sp)
    lw $v0, 0x48($s5)
    lw $v0, 0x10($v0)
    lh $a2, 0x0($s4)
    lh $a3, 0x10($s4)
    lhu $a0, 0x16($v0)
    jal LightSpotMake
     addu $a1, $s2, $zero
    j 3f
     nop
2:
    jal TurnZ
     li $a1, 0x1000
    addu $a0, $s3, $zero
    addu $a1, $s1, $zero
    jal XformJoin
     addu $a2, $s2, $zero
    lw $v0, 0x70($sp)
    lw $v1, 0x74($sp)
    lw $a0, 0x78($sp)
    sw $v0, 0x64($sp)
    sw $v1, 0x68($sp)
    sw $a0, 0x6C($sp)
    lw $v0, 0x48($s5)
    lw $v0, 0x10($v0)
    lh $a2, 0x0($s4)
    lhu $a0, 0x16($v0)
    addu $a1, $s2, $zero
    jal GrowingLightMake
     li $a3, 0x4000
3:
    lw $ra, 0x98($sp)
    lw $s5, 0x94($sp)
    lw $s4, 0x90($sp)
    lw $s3, 0x8C($sp)
    lw $s2, 0x88($sp)
    lw $s1, 0x84($sp)
    lw $s0, 0x80($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 860B1F94 CutsceneEffectNothing
# WHAT IT DOES: Does nothing. Nothing is known to reach it.
# HOW: Returns 0.
# Entry: nothing. Exit: 0.
.section .text.CutsceneEffectNothing, "ax", @progbits
.globl CutsceneEffectNothing
CutsceneEffectNothing:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1F9C CutsceneEffectTrickSetup
# WHAT IT DOES: Readies a new EFFECT TRICK event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneEffectTrickSetup, "ax", @progbits
.globl CutsceneEffectTrickSetup
CutsceneEffectTrickSetup:
    jr $ra
     nop

# @routine 860B1FA4 CutsceneEffectTrickEdit
# WHAT IT DOES: Would let a cutscene's editor change a EFFECT TRICK event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectTrickEdit, "ax", @progbits
.globl CutsceneEffectTrickEdit
CutsceneEffectTrickEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1FAC CutsceneEffectTrickStart
# WHAT IT DOES: Starts the trail of a trick behind an actor.
# HOW: Notes the frames and the kind and marks the actor busy.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneEffectTrickStart, "ax", @progbits
.globl CutsceneEffectTrickStart
CutsceneEffectTrickStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    addu $a0, $s2, $zero
    sw $s0, 0x10($sp)
    sll $s0, $a2, 24
    sra $s0, $s0, 24
    sw $ra, 0x1C($sp)
    jal CutsceneActorWork
     addu $a1, $s0, $zero
    lhu $v1, 0x0($s1)
    sh $v1, 0x0($v0)
    lhu $v1, 0x2($s1)
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal CutsceneActorSetBusy
     sh $v1, 0x2($v0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2010 CutsceneEffectTrickStep
# WHAT IT DOES: Goes on with the trail of a trick.
# HOW: Makes one more piece of the trail each frame.
# Entry: the player, the track. Exit: nothing.
.section .text.CutsceneEffectTrickStep, "ax", @progbits
.globl CutsceneEffectTrickStep
CutsceneEffectTrickStep:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sll $a1, $a1, 24
    sw $s1, 0x14($sp)
    sra $s1, $a1, 24
    addu $a1, $s1, $zero
    sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s3, 0x1C($sp)
    addu $s3, $s2, $v0
    sw $ra, 0x20($sp)
    jal CutsceneActorWork
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lh $v0, 0x0($s0)
    blez $v0, 1f
     addu $a0, $s2, $zero
    lw $a0, 0x48($s3)
    jal TrickTrailMake
     lh $a1, 0x2($s0)
    lhu $v0, 0x0($s0)
    addiu $v0, $v0, -0x1
    j 2f
     sh $v0, 0x0($s0)
1:
    jal CutsceneActorSetDone
     addu $a1, $s1, $zero
2:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B20A8 CutsceneEffectLast
# WHAT IT DOES: The fifth routine of EFFECT MLIGHT and EFFECT TRICK: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneEffectLast, "ax", @progbits
.globl CutsceneEffectLast
CutsceneEffectLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B20B0 CutsceneInitTrackSetup
# WHAT IT DOES: Readies a new INIT TRACK event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneInitTrackSetup, "ax", @progbits
.globl CutsceneInitTrackSetup
CutsceneInitTrackSetup:
    jr $ra
     nop

# @routine 860B20B8 CutsceneInitTrackEdit
# WHAT IT DOES: Would let a cutscene's editor change a INIT TRACK event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneInitTrackEdit, "ax", @progbits
.globl CutsceneInitTrackEdit
CutsceneInitTrackEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B20C0 CutsceneInitTrackStart
# WHAT IT DOES: What the first event of every track does: nothing.
# HOW: Empty.
# Entry: the event, the player, the track, none used. Exit: nothing.
.section .text.CutsceneInitTrackStart, "ax", @progbits
.globl CutsceneInitTrackStart
CutsceneInitTrackStart:
    jr $ra
     nop
