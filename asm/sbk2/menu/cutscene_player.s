# The player of cutscenes. A cutscene is a script of 16 tracks, each with an
# actor. Every frame the player starts the events that are due, goes on with
# the ones that take longer, and moves the actors and the camera.

.set noreorder
.set noat
.set nomacro

# @routine 860B29F0 CutscenePlayerWait
# WHAT IT DOES: Stops a cutscene's time until something lets it go on.
# HOW: Sets the mark for waiting.
# Entry: the player. Exit: nothing.
.section .text.CutscenePlayerWait, "ax", @progbits
.globl CutscenePlayerWait
CutscenePlayerWait:
    li $v0, 0x1
    jr $ra
     sb $v0, 0xFF7($a0)

# @routine 860B29FC CutscenePlayerGoOnWithA
# WHAT IT DOES: Lets a waiting cutscene go on when A is held. Nothing is known to reach it.
# HOW: Clears the mark for waiting.
# Entry: the player. Exit: nothing.
.section .text.CutscenePlayerGoOnWithA, "ax", @progbits
.globl CutscenePlayerGoOnWithA
CutscenePlayerGoOnWithA:
    lb $v0, 0xFF7($a0)
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(pads_held)
    lw $v0, %lo(pads_held)($v0)
    andi $v0, $v0, 0x8000
    bnel $v0, $zero, 1f
     sb $zero, 0xFF7($a0)
1:
    jr $ra
     nop

# @routine 860B2A24 CutsceneActorSetBusy
# WHAT IT DOES: Marks a track as busy: its command's step is called every frame.
# HOW: Sets the mark of its actor.
# Entry: the player, the track. Exit: nothing.
.section .text.CutsceneActorSetBusy, "ax", @progbits
.globl CutsceneActorSetBusy
CutsceneActorSetBusy:
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $v0, $a1, 4
    subu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $a0, $a0, $v0
    li $v0, 0x1
    jr $ra
     sb $v0, 0xEC($a0)

# @routine 860B2A50 CutsceneActorSetDone
# WHAT IT DOES: Marks a track's command as done.
# HOW: Clears the mark of its actor.
# Entry: the player, the track. Exit: nothing.
.section .text.CutsceneActorSetDone, "ax", @progbits
.globl CutsceneActorSetDone
CutsceneActorSetDone:
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $v0, $a1, 4
    subu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $a0, $a0, $v0
    jr $ra
     sb $zero, 0xEC($a0)

# @routine 860B2A78 CutsceneActorWork
# WHAT IT DOES: Finds the memory a track's command may use while it goes on.
# HOW: It is the first part of the track's actor.
# Entry: the player, the track. Exit: the memory.
.section .text.CutsceneActorWork, "ax", @progbits
.globl CutsceneActorWork
CutsceneActorWork:
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $v0, $a1, 4
    subu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    jr $ra
     addu $v0, $a0, $v0

# @routine 860B2AA0 CutscenePlayerInit
# WHAT IT DOES: Makes what a cutscene needs: the set, a figure for each track that has one, the camera, the wipe.
# HOW: Which set and figures is in the script. A model that ActorKindUsesRider names gets four more settings from its track.
# Entry: the player, its view, two more views. Exit: nothing.
.section .text.CutscenePlayerInit, "ax", @progbits
.globl CutscenePlayerInit
CutscenePlayerInit:
    addiu $sp, $sp, -0x48
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $s4, 0x30($sp)
    addu $s4, $a1, $zero
    sw $s7, 0x3C($sp)
    addu $s7, $a2, $zero
    sw $fp, 0x40($sp)
    addu $fp, $a3, $zero
    sw $ra, 0x44($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal CutsceneScriptSet
     sw $s0, 0x20($sp)
    addiu $s0, $s3, 0x10
    addu $a0, $s0, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    jal PlaceOpen
     addu $a2, $s4, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal PlaceShow
     addu $s6, $v0, $zero
    addu $s2, $zero, $zero
    li $s5, 0xA8
    addu $s1, $s3, $zero
1:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s2, $v0
    beq $v0, $zero, 6f
     nop
    jal CutsceneTrackFind
     addu $a0, $s2, $zero
    addu $s0, $v0, $zero
    lhu $v0, 0x4($s0)
    sh $v0, 0xE8($s1)
    lh $a0, 0x4($s0)
    li $v0, -0x1
    beql $a0, $v0, 4f
     sw $zero, 0xF0($s1)
    jal ActorKindUsesRider
     nop
    beq $v0, $zero, 2f
     addu $a1, $s4, $zero
    lb $v0, 0x8($s0)
    lh $a0, 0x4($s0)
    lb $a2, 0x6($s0)
    lb $a3, 0x7($s0)
    sw $v0, 0x10($sp)
    lb $v0, 0x9($s0)
    jal ActorMake
     sw $v0, 0x14($sp)
    j 3f
     nop
2:
    lh $a0, 0x4($s0)
    jal ActorMakePlain
     addu $a1, $s4, $zero
3:
    beq $s6, $zero, 4f
     sw $v0, 0xF0($s1)
    lw $a0, 0xF0($s1)
    jal ActorUseFlatShadow
     nop
    j 5f
     addu $a0, $s3, $s5
4:
    addu $a0, $s3, $s5
5:
    jal ActorMotionClear
     addiu $a0, $a0, 0x4C
    addiu $s5, $s5, 0xF4
    addiu $s1, $s1, 0xF4
    j 1b
     addiu $s2, $s2, 0x1
6:
    lhu $a0, 0xDA($s4)
    jal CutsceneCameraMake
     nop
    beq $s6, $zero, 7f
     sw $v0, 0xC($s3)
    addu $a0, $s3, $zero
    addu $a1, $zero, $zero
    ori $a2, $zero, 0x8000
    li $a3, 0x1
    lui $v0, 0x1                         # 0x00010000
    jal PictureRowsMake
     sw $v0, 0x10($sp)
    lw $a0, 0xC($s3)
    jal CutsceneCameraLock
     li $a1, 0x1
7:
    addiu $s0, $s3, 0xFF8
    addu $a0, $s0, $zero
    lhu $a3, 0xDA($s4)
    li $a1, 0x2
    li $a2, 0xC
    li $v0, 0x2
    sw $zero, 0x10($sp)
    sw $v0, 0x14($sp)
    jal IrisOpen
     sw $zero, 0x18($sp)
    jal IrisTurnOff
     addu $a0, $s0, $zero
    lui $v0, 0x1                         # 0x00010000
    sw $s7, 0x1218($s3)
    sw $fp, 0x121C($s3)
    sw $v0, 0x1220($s3)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 860B2C78 CutscenePlayerFree
# WHAT IT DOES: Gives back what a cutscene needed.
# HOW: The wipe, the camera, the figures, the set.
# Entry: the player. Exit: nothing.
.section .text.CutscenePlayerFree, "ax", @progbits
.globl CutscenePlayerFree
CutscenePlayerFree:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    addiu $a0, $s2, 0xFF8
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal IrisClose
     sw $s0, 0x10($sp)
    lw $a0, 0xC($s2)
    addu $s1, $zero, $zero
    jal CutsceneCameraFree
     addu $s0, $s2, $zero
1:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s1, $v0
    beq $v0, $zero, 3f
     nop
    lw $a0, 0xF0($s0)
    beql $a0, $zero, 2f
     addiu $s0, $s0, 0xF4
    jal ActorFree
     nop
    sw $v0, 0xF0($s0)
    addiu $s0, $s0, 0xF4
2:
    j 1b
     addiu $s1, $s1, 0x1
3:
    jal PlaceClose
     addiu $a0, $s2, 0x10
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2D04 CutsceneFiguresDisplayOff
# WHAT IT DOES: Clears the display switch of all figures.
# HOW: Goes through the tracks that have one.
# Entry: the player. Exit: nothing.
.section .text.CutsceneFiguresDisplayOff, "ax", @progbits
.globl CutsceneFiguresDisplayOff
CutsceneFiguresDisplayOff:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
1:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s1, $v0
    beq $v0, $zero, 3f
     nop
    lw $a0, 0xF0($s0)
    beql $a0, $zero, 2f
     addiu $s0, $s0, 0xF4
    jal ActorSetVisible
     addu $a1, $zero, $zero
    addiu $s0, $s0, 0xF4
2:
    j 1b
     addiu $s1, $s1, 0x1
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2D68 CutsceneFiguresDisplayOn
# WHAT IT DOES: Sets the display switch of all figures.
# HOW: Goes through the tracks that have one.
# Entry: the player. Exit: nothing.
.section .text.CutsceneFiguresDisplayOn, "ax", @progbits
.globl CutsceneFiguresDisplayOn
CutsceneFiguresDisplayOn:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
1:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s1, $v0
    beq $v0, $zero, 3f
     nop
    lw $a0, 0xF0($s0)
    beql $a0, $zero, 2f
     addiu $s0, $s0, 0xF4
    jal ActorSetVisible
     li $a1, 0x1
    addiu $s0, $s0, 0xF4
2:
    j 1b
     addiu $s1, $s1, 0x1
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2DCC CutsceneFiguresReset
# WHAT IT DOES: Puts all figures in the middle of the scene with their first motion. Nothing is known to reach it.
# HOW: Gives each the matrix without turn or place, and motion 0.
# Entry: the player. Exit: nothing.
.section .text.CutsceneFiguresReset, "ax", @progbits
.globl CutsceneFiguresReset
CutsceneFiguresReset:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
1:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s1, $v0
    beq $v0, $zero, 3f
     nop
    jal CutsceneTrackFind
     addu $a0, $s1, $zero
    lw $a0, 0xF0($s0)
    beql $a0, $zero, 2f
     addiu $s0, $s0, 0xF4
    lui $a1, %hi(identity_matrix)
    jal ActorSetPlace
     addiu $a1, $a1, %lo(identity_matrix)
    lw $a0, 0xF0($s0)
    jal ActorPlay
     addu $a1, $zero, $zero
    addiu $s0, $s0, 0xF4
2:
    j 1b
     addiu $s1, $s1, 0x1
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B2E48 CutsceneFiguresPlace
# WHAT IT DOES: Gives all figures their full size and puts them where their movers are.
# HOW: Sets each mover to size 1.0 at once and builds its matrix.
# Entry: the player. Exit: nothing.
.section .text.CutsceneFiguresPlace, "ax", @progbits
.globl CutsceneFiguresPlace
CutsceneFiguresPlace:
    addiu $sp, $sp, -0x30
    sw $s6, 0x28($sp)
    addu $s6, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sw $s5, 0x24($sp)
    addu $s5, $s6, $zero
    sw $s4, 0x20($sp)
    addu $s4, $zero, $zero
    sw $ra, 0x2C($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
1:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s2, $v0
    beq $v0, $zero, 3f
     nop
    jal CutsceneTrackFind
     addu $a0, $s2, $zero
    lw $s3, 0xF0($s5)
    beq $s3, $zero, 2f
     addiu $s1, $s4, 0xA8
    addu $s1, $s6, $s1
    addiu $s0, $s1, 0x4C
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    jal ActorGrowX
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    jal ActorGrowY
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    jal ActorGrowZ
     addu $a2, $zero, $zero
    jal ActorShapeMake
     addu $a0, $s0, $zero
    addu $a0, $s3, $zero
    jal ActorSetPlace
     addiu $a1, $s1, 0x50
2:
    addiu $s5, $s5, 0xF4
    addiu $s4, $s4, 0xF4
    j 1b
     addiu $s2, $s2, 0x1
3:
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B2F2C CutscenePlayerStart
# WHAT IT DOES: Sets the player to the start of a cutscene.
# HOW: Clears the time and every actor's command, puts the figures in their first state and readies the text that shows the frame.
# Entry: the player, the view, two things only kept, the frame to come to first, whether to show the frame's number. Exit: nothing.
.section .text.CutscenePlayerStart, "ax", @progbits
.globl CutscenePlayerStart
CutscenePlayerStart:
    addiu $sp, $sp, -0x30
    lhu $v0, 0x42($sp)
    sw $s5, 0x24($sp)
    lbu $s5, 0x47($sp)
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $zero, $zero
    sw $s4, 0x20($sp)
    li $s4, 0xFF
    sw $s3, 0x1C($sp)
    li $s3, -0x1
    sw $s0, 0x10($sp)
    addu $s0, $s1, $zero
    sw $ra, 0x28($sp)
    sw $a1, 0x0($s1)
    sw $a2, 0x4($s1)
    sw $a3, 0x8($s1)
    sh $zero, 0x98($s1)
    jal CutsceneScriptLength
     sh $v0, 0x9A($s1)
    sh $v0, 0x9C($s1)
1:
    jal CutsceneTrackFind
     addu $a0, $s2, $zero
    lhu $v0, 0x4($v0)
    lw $v1, 0xF0($s0)
    sb $s4, 0xEA($s0)
    sb $s4, 0xEB($s0)
    sb $zero, 0xEC($s0)
    sb $zero, 0xED($s0)
    beq $v1, $zero, 2f
     sh $v0, 0xE8($s0)
    sh $s3, 0x14($v1)
    lw $v0, 0xF0($s0)
    sh $s3, 0x16($v0)
    lw $a0, 0xF0($s0)
    jal ActorSetShown
     li $a1, 0x1
    lw $a0, 0xF0($s0)
    jal ActorShowHeld
     addu $a1, $zero, $zero
    lw $a0, 0xF0($s0)
    jal ActorSetFace
     li $a1, -0x1
    lw $a0, 0xF0($s0)
    jal ActorStopMotion
     nop
2:
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x10
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0xF4
    addu $a0, $s1, $zero
    li $v0, -0x90
    sh $v0, 0xFE8($s1)
    li $v0, 0x68
    sh $v0, 0xFEA($s1)
    addiu $v0, $s1, 0xA0
    sh $zero, 0xFEC($s1)
    sw $v0, 0xFF0($s1)
    sb $s5, 0xFF4($s1)
    sb $zero, 0xFF5($s1)
    jal CutsceneFiguresDisplayOn
     sb $zero, 0xFF7($s1)
    jal CutsceneFiguresPlace
     addu $a0, $s1, $zero
    jal IrisTurnOff
     addiu $a0, $s1, 0xFF8
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B305C CutscenePlayerUpdate
# WHAT IT DOES: Runs a cutscene for one frame.
# HOW: Plays the script up to the frame it should be at, then moves the figures, the set, the camera and the curtain. When it has to catch up, sounds, effects and waits of the frames gone by are left out. While something waits, the time stands still.
# Entry: the player. Exit: 1 while the cutscene goes on, 0 at its end.
.section .text.CutscenePlayerUpdate, "ax", @progbits
.globl CutscenePlayerUpdate
CutscenePlayerUpdate:
    addiu $sp, $sp, -0x40
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lb $v0, 0xFF4($s3)
    beq $v0, $zero, 7f
     nop
    lhu $a2, 0x98($s3)
    lui $a1, %hi(D_860BAE00)
    addiu $a1, $a1, %lo(D_860BAE00)
    jal sprintf
     addiu $a0, $s3, 0xA0
    lw $v0, 0x0($s3)
    li $a1, 0x6
    lhu $a0, 0x16($v0)
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    jal DrawAdd
     addiu $a3, $s3, 0xFE8
    j 7f
     nop
1:
    addu $s0, $zero, $zero
    li $s6, 0xA8
    addu $s5, $s3, $zero
2:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s2, $v0
    beq $v0, $zero, 6f
     addu $v0, $s3, $s6
    lw $s1, 0xF0($s5)
    lhu $a1, 0x98($s3)
    addiu $s4, $v0, 0x4C
    jal CutsceneTrackEventAt
     andi $a0, $s2, 0xFF
    andi $a0, $v0, 0xFFFF
    ori $v0, $zero, 0xFFFF
    beql $a0, $v0, 5f
     addu $a0, $s3, $zero
    jal CutsceneEventFind
     nop
    lhu $v1, 0x98($s3)
    lhu $a0, 0x9A($s3)
    li $a2, 0x1
    sltu $v1, $v1, $a0
    beq $v1, $zero, 3f
     addu $a1, $v0, $zero
    lbu $v0, 0x3E($a1)
    addiu $v0, $v0, -0x4
    sltiu $v0, $v0, 0x2
    bnel $v0, $zero, 3f
     addu $a2, $zero, $zero
    lhu $v1, 0x3E($a1)
    li $v0, 0x801
    beql $v1, $v0, 3f
     addu $a2, $zero, $zero
3:
    beq $a2, $zero, 4f
     addu $a0, $a1, $zero
    addu $a1, $s3, $zero
    jal CutsceneEventStart
     sra $a2, $s0, 24
4:
    addu $a0, $s3, $zero
5:
    jal CutsceneActorStep
     sra $a1, $s0, 24
    addu $a0, $s4, $zero
    jal ActorMotionRun
     addu $a1, $s1, $zero
    lui $v0, 0x100                       # 0x01000000
    addu $s0, $s0, $v0
    addiu $s6, $s6, 0xF4
    addiu $s5, $s5, 0xF4
    j 2b
     addiu $s2, $s2, 0x1
6:
    lhu $v0, 0x98($s3)
    lw $a0, 0xC($s3)
    addiu $v0, $v0, 0x1
    jal CutsceneCameraUpdate
     sh $v0, 0x98($s3)
7:
    lhu $v1, 0x98($s3)
    lhu $v0, 0x9A($s3)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 8f
     nop
    lb $v0, 0xFF7($s3)
    beq $v0, $zero, 1b
     addu $s2, $zero, $zero
8:
    lw $a0, 0xC($s3)
    jal CutsceneCameraApply
     nop
    lb $v0, 0xFF7($s3)
    bne $v0, $zero, 9f
     addu $s2, $zero, $zero
    lhu $v0, 0x9A($s3)
    addiu $v0, $v0, 0x1
    sh $v0, 0x9A($s3)
9:
    li $s6, 0xA8
    addu $s5, $s3, $zero
10:
    jal CutsceneScriptTracks
     nop
    andi $v0, $v0, 0xFF
    slt $v0, $s2, $v0
    beq $v0, $zero, 16f
     addiu $a0, $s3, 0x10
    lw $s1, 0xF0($s5)
    addu $s0, $s3, $s6
    beq $s1, $zero, 14f
     addiu $s4, $s0, 0x4C
    jal ActorShapeMake
     addu $a0, $s4, $zero
    addu $a0, $s1, $zero
    jal ActorSetPlace
     addiu $a1, $s0, 0x50
    lb $v0, 0xFF5($s3)
    beq $v0, $zero, 11f
     li $a1, 0x1
    j 12f
     addu $a0, $s1, $zero
11:
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
12:
    jal ActorSetVisible
     nop
    jal ActorDraw
     addu $a0, $s1, $zero
    lh $a1, 0x8E($s4)
    beq $a1, $zero, 13f
     nop
    jal ActorStepShare
     addu $a0, $s1, $zero
    j 15f
     addiu $s6, $s6, 0xF4
13:
    jal ActorStep
     addu $a0, $s1, $zero
14:
    addiu $s6, $s6, 0xF4
15:
    addiu $s5, $s5, 0xF4
    j 10b
     addiu $s2, $s2, 0x1
16:
    lw $v0, 0x1220($s3)
    lb $a1, 0xFF5($s3)
    sll $s0, $v0, 4
    subu $s0, $s0, $v0
    sll $s0, $s0, 3
    sra $s1, $s0, 16
    subu $s1, $zero, $s1
    subu $s0, $s0, $v0
    jal PlaceShow
     sra $s0, $s0, 16
    sll $s1, $s1, 16
    sra $s1, $s1, 16
    li $s2, 0x9F
    sw $s1, 0x10($sp)
    sw $s2, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0x0($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    sw $s1, 0x10($sp)
    sw $s2, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0x1218($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    sw $s1, 0x10($sp)
    sw $s2, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0x121C($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    lhu $v1, 0x98($s3)
    lhu $v0, 0x9C($s3)
    sltu $v0, $v0, $v1
    xori $v0, $v0, 0x1
    lw $ra, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40
