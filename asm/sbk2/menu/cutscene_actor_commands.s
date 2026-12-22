# A cutscene's commands for its actors: where they stand and go, how they
# turn, grow and fade, and what they do meanwhile. Each command is a few
# settings and a routine that hands them to the actor's mover and figure.
# CHR in the commands' own names is an actor.

.set noreorder
.set noat
.set nomacro

# @routine 860B0A40 CutsceneChrPositionSetup
# WHAT IT DOES: Readies a new CHR POSITION event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrPositionSetup, "ax", @progbits
.globl CutsceneChrPositionSetup
CutsceneChrPositionSetup:
    jr $ra
     nop

# @routine 860B0A48 CutsceneChrPositionEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR POSITION event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrPositionEdit, "ax", @progbits
.globl CutsceneChrPositionEdit
CutsceneChrPositionEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0A50 CutsceneChrPositionStart
# WHAT IT DOES: Puts an actor somewhere at once and sets its motion.
# HOW: Sets the mover, builds its matrix and gives it to the figure.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrPositionStart, "ax", @progbits
.globl CutsceneChrPositionStart
CutsceneChrPositionStart:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0xC($s1)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sw $v0, 0x10($sp)
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    addu $s2, $a1, $v0
    lw $a1, 0x0($s1)
    lw $a2, 0x4($s1)
    lw $a3, 0x8($s1)
    addiu $s0, $s2, 0x4C
    jal ActorPutUpright
     addu $a0, $s0, $zero
    jal ActorShapeMake
     addu $a0, $s0, $zero
    lw $a0, 0x48($s2)
    jal ActorSetPlace
     addiu $a1, $s2, 0x50
    lh $a1, 0xE($s1)
    lh $a2, 0x12($s1)
    lb $a3, 0x11($s1)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    lb $v0, 0x14($s1)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s2)
    lw $a0, 0x48($s2)
    jal ActorSetSignal
     lb $a1, 0x10($s1)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B0B08 CutsceneChrPositionLast
# WHAT IT DOES: The fifth routine of the CHR POSITION command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrPositionLast, "ax", @progbits
.globl CutsceneChrPositionLast
CutsceneChrPositionLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0B10 CutsceneChrMoveSetup
# WHAT IT DOES: Readies a new CHR MOVE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrMoveSetup, "ax", @progbits
.globl CutsceneChrMoveSetup
CutsceneChrMoveSetup:
    jr $ra
     nop

# @routine 860B0B18 CutsceneChrMoveEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMoveEdit, "ax", @progbits
.globl CutsceneChrMoveEdit
CutsceneChrMoveEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0B20 CutsceneChrMoveStart
# WHAT IT DOES: Starts an actor on its way to a place.
# HOW: When the mover says it has to turn about first, a turning motion for that side goes before the event's own.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrMoveStart, "ax", @progbits
.globl CutsceneChrMoveStart
CutsceneChrMoveStart:
    addiu $sp, $sp, -0x50
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s3, 0x44($sp)
    addu $s3, $a1, $v0
    sw $ra, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s2, 0x40($sp)
    jal CutsceneTrackFind
     sw $s0, 0x38($sp)
    lw $v1, 0x8($s1)
    lhu $s4, 0x4($v0)
    sw $v1, 0x10($sp)
    lh $v0, 0xE($s1)
    sw $v0, 0x14($sp)
    lh $v0, 0xC($s1)
    li $s0, 0x1
    sw $zero, 0x1C($sp)
    sw $s0, 0x20($sp)
    sw $v0, 0x18($sp)
    lw $a1, 0x48($s3)
    lw $a2, 0x0($s1)
    lw $a3, 0x4($s1)
    li $s2, -0x1
    jal ActorWalkTo
     addiu $a0, $s3, 0x4C
    addu $v1, $v0, $zero
    beq $v1, $s0, 1f
     li $v0, 0x2
    beq $v1, $v0, 2f
     sll $a0, $s4, 16
    j 3f
     nop
1:
    sll $a0, $s4, 16
    jal ActorFixedNumberFirst
     sra $a0, $a0, 16
    j 3f
     addu $s2, $v0, $zero
2:
    jal ActorFixedNumberSecond
     sra $a0, $a0, 16
    addu $s2, $v0, $zero
3:
    lh $a1, 0x10($s1)
    lh $a2, 0x14($s1)
    lb $a3, 0x13($s1)
    sll $v0, $s2, 16
    sra $v0, $v0, 16
    sw $v0, 0x10($sp)
    lb $v0, 0x16($s1)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s3)
    lw $a0, 0x48($s3)
    jal ActorSetSignal
     lb $a1, 0x12($s1)
    lw $ra, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 860B0C38 CutsceneChrMoveLast
# WHAT IT DOES: The fifth routine of the CHR MOVE command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMoveLast, "ax", @progbits
.globl CutsceneChrMoveLast
CutsceneChrMoveLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0C40 CutsceneChrAnimeSetup
# WHAT IT DOES: Readies a new CHR ANIME event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrAnimeSetup, "ax", @progbits
.globl CutsceneChrAnimeSetup
CutsceneChrAnimeSetup:
    jr $ra
     nop

# @routine 860B0C48 CutsceneChrAnimeEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ANIME event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrAnimeEdit, "ax", @progbits
.globl CutsceneChrAnimeEdit
CutsceneChrAnimeEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0C50 CutsceneChrAnimeStart
# WHAT IT DOES: Stops an actor where it is and gives it a motion.
# HOW: Sets the mover to standing.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrAnimeStart, "ax", @progbits
.globl CutsceneChrAnimeStart
CutsceneChrAnimeStart:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s0, 0x18($sp)
    addu $s0, $a1, $v0
    sw $ra, 0x20($sp)
    sb $zero, 0x4C($s0)
    lh $a1, 0x0($s1)
    lh $a2, 0x4($s1)
    lb $a3, 0x3($s1)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s0)
    lw $a0, 0x48($s0)
    jal ActorSetSignal
     lb $a1, 0x2($s1)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B0CCC CutsceneChrAnimeLast
# WHAT IT DOES: The fifth routine of the CHR ANIME command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrAnimeLast, "ax", @progbits
.globl CutsceneChrAnimeLast
CutsceneChrAnimeLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0CD4 CutsceneChrDispSetup
# WHAT IT DOES: Readies a new CHR DISP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrDispSetup, "ax", @progbits
.globl CutsceneChrDispSetup
CutsceneChrDispSetup:
    jr $ra
     nop

# @routine 860B0CDC CutsceneChrDispEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR DISP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrDispEdit, "ax", @progbits
.globl CutsceneChrDispEdit
CutsceneChrDispEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0CE4 CutsceneChrDispStart
# WHAT IT DOES: Shows or hides an actor.
# HOW: Hands the setting to the figure.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrDispStart, "ax", @progbits
.globl CutsceneChrDispStart
CutsceneChrDispStart:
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
    lb $a1, 0x1($a0)
    jal ActorSetShown
     lw $a0, 0xF0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0D24 CutsceneChrItemSetup
# WHAT IT DOES: Readies a new CHR ITEM event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrItemSetup, "ax", @progbits
.globl CutsceneChrItemSetup
CutsceneChrItemSetup:
    jr $ra
     nop

# @routine 860B0D2C CutsceneChrItemEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ITEM event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrItemEdit, "ax", @progbits
.globl CutsceneChrItemEdit
CutsceneChrItemEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0D34 CutsceneChrItemStart
# WHAT IT DOES: Sets what an actor carries.
# HOW: Hands the setting to the figure.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrItemStart, "ax", @progbits
.globl CutsceneChrItemStart
CutsceneChrItemStart:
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
    lb $a1, 0x1($a0)
    jal ActorShowHeld
     lw $a0, 0xF0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0D74 CutsceneChrTurnSetup
# WHAT IT DOES: Readies a new CHR TURN event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrTurnSetup, "ax", @progbits
.globl CutsceneChrTurnSetup
CutsceneChrTurnSetup:
    jr $ra
     nop

# @routine 860B0D7C CutsceneChrTurnEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR TURN event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrTurnEdit, "ax", @progbits
.globl CutsceneChrTurnEdit
CutsceneChrTurnEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0D84 CutsceneChrTurnStart
# WHAT IT DOES: Turns an actor on the spot.
# HOW: The mover says which way round is shorter; the figure gets the turning motion for that side first.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrTurnStart, "ax", @progbits
.globl CutsceneChrTurnStart
CutsceneChrTurnStart:
    addiu $sp, $sp, -0x30
    sw $s2, 0x20($sp)
    li $s2, -0x1
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $v0
    sw $ra, 0x28($sp)
    jal CutsceneTrackFind
     sw $s0, 0x18($sp)
    lw $a1, 0x48($s1)
    lh $a2, 0x0($s3)
    lhu $s0, 0x4($v0)
    jal ActorTurnTo
     addiu $a0, $s1, 0x4C
    addu $v1, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 1f
     li $v0, 0x2
    beq $v1, $v0, 2f
     sll $a0, $s0, 16
    j 3f
     nop
1:
    sll $a0, $s0, 16
    jal ActorFixedNumberFirst
     sra $a0, $a0, 16
    j 3f
     addu $s2, $v0, $zero
2:
    jal ActorFixedNumberSecond
     sra $a0, $a0, 16
    addu $s2, $v0, $zero
3:
    lh $a1, 0x2($s3)
    lh $a2, 0x4($s3)
    sll $v0, $s2, 16
    sra $v0, $v0, 16
    sw $v0, 0x10($sp)
    lw $a0, 0x48($s1)
    jal ActorPlayChain
     li $a3, -0x1
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B0E5C CutsceneChrMove2Setup
# WHAT IT DOES: Readies a new CHR MOVE2 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrMove2Setup, "ax", @progbits
.globl CutsceneChrMove2Setup
CutsceneChrMove2Setup:
    jr $ra
     nop

# @routine 860B0E64 CutsceneChrMove2Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE2 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMove2Edit, "ax", @progbits
.globl CutsceneChrMove2Edit
CutsceneChrMove2Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0E6C CutsceneChrMove2Start
# WHAT IT DOES: Starts an actor on its way to a place, as CHR MOVE but gathering speed.
# HOW: As CHR MOVE, with the mover's other way of moving.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrMove2Start, "ax", @progbits
.globl CutsceneChrMove2Start
CutsceneChrMove2Start:
    addiu $sp, $sp, -0x40
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s3, 0x34($sp)
    addu $s3, $a1, $v0
    sw $ra, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    jal CutsceneTrackFind
     sw $s0, 0x28($sp)
    lw $v1, 0x8($s1)
    lhu $s4, 0x4($v0)
    sw $v1, 0x10($sp)
    lh $v0, 0xE($s1)
    sw $v0, 0x14($sp)
    lh $v0, 0xC($s1)
    li $s0, 0x1
    sw $s0, 0x1C($sp)
    sw $v0, 0x18($sp)
    lb $v0, 0x16($s1)
    sw $v0, 0x20($sp)
    lw $a1, 0x48($s3)
    lw $a2, 0x0($s1)
    lw $a3, 0x4($s1)
    li $s2, -0x1
    jal ActorWalkTo
     addiu $a0, $s3, 0x4C
    addu $v1, $v0, $zero
    beq $v1, $s0, 1f
     li $v0, 0x2
    beq $v1, $v0, 2f
     sll $a0, $s4, 16
    j 3f
     nop
1:
    sll $a0, $s4, 16
    jal ActorFixedNumberFirst
     sra $a0, $a0, 16
    j 3f
     addu $s2, $v0, $zero
2:
    jal ActorFixedNumberSecond
     sra $a0, $a0, 16
    addu $s2, $v0, $zero
3:
    lh $a1, 0x10($s1)
    lh $a2, 0x14($s1)
    lb $a3, 0x13($s1)
    sll $v0, $s2, 16
    sra $v0, $v0, 16
    sw $v0, 0x10($sp)
    lb $v0, 0x17($s1)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s3)
    lw $a0, 0x48($s3)
    jal ActorSetSignal
     lb $a1, 0x12($s1)
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 860B0F88 CutsceneChrMove2Last
# WHAT IT DOES: The fifth routine of the CHR MOVE2 command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMove2Last, "ax", @progbits
.globl CutsceneChrMove2Last
CutsceneChrMove2Last:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0F90 CutsceneChrZoomSetup
# WHAT IT DOES: Readies a new CHR ZOOM event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrZoomSetup, "ax", @progbits
.globl CutsceneChrZoomSetup
CutsceneChrZoomSetup:
    jr $ra
     nop

# @routine 860B0F98 CutsceneChrZoomEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ZOOM event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrZoomEdit, "ax", @progbits
.globl CutsceneChrZoomEdit
CutsceneChrZoomEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B0FA0 CutsceneChrZoomStart
# WHAT IT DOES: Makes an actor grow or shrink, the same in all directions.
# HOW: Turns percent into 16.16 and sets it for x, y and z.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrZoomStart, "ax", @progbits
.globl CutsceneChrZoomStart
CutsceneChrZoomStart:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    lui $v1, 0x51EB                      # 0x51EB851F
    ori $v1, $v1, 0x851F
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($s2)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $s0, $a2, 4
    sll $v0, $v0, 16
    mult $v0, $v1
    subu $s0, $s0, $a2
    sll $s0, $s0, 2
    addu $s0, $s0, $a2
    sll $s0, $s0, 2
    addu $s0, $s0, $a1
    addiu $s0, $s0, 0xF4
    addu $a0, $s0, $zero
    lh $a2, 0x4($s2)
    sra $v0, $v0, 31
    mfhi $a3
    sra $s1, $a3, 5
    subu $s1, $s1, $v0
    jal ActorGrowX
     addu $a1, $s1, $zero
    lh $a2, 0x4($s2)
    addu $a0, $s0, $zero
    jal ActorGrowY
     addu $a1, $s1, $zero
    lh $a2, 0x4($s2)
    addu $a0, $s0, $zero
    jal ActorGrowZ
     addu $a1, $s1, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B1048 CutsceneChrZoomLast
# WHAT IT DOES: The fifth routine of the CHR ZOOM command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrZoomLast, "ax", @progbits
.globl CutsceneChrZoomLast
CutsceneChrZoomLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1050 CutsceneChrBoardMoveSetup
# WHAT IT DOES: Readies a new CHR BOARD MOVE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrBoardMoveSetup, "ax", @progbits
.globl CutsceneChrBoardMoveSetup
CutsceneChrBoardMoveSetup:
    jr $ra
     nop

# @routine 860B1058 CutsceneChrBoardMoveEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR BOARD MOVE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrBoardMoveEdit, "ax", @progbits
.globl CutsceneChrBoardMoveEdit
CutsceneChrBoardMoveEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1060 CutsceneChrBoardMoveStart
# WHAT IT DOES: Starts an actor on its way to a place on its board.
# HOW: Hands the settings to the mover and the figure.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrBoardMoveStart, "ax", @progbits
.globl CutsceneChrBoardMoveStart
CutsceneChrBoardMoveStart:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x2C($sp)
    sw $ra, 0x30($sp)
    jal CutsceneTrackFind
     addu $s1, $a1, $v0
    lw $v0, 0x8($s0)
    sw $v0, 0x10($sp)
    lh $v0, 0xE($s0)
    sw $v0, 0x14($sp)
    lh $v0, 0xC($s0)
    sw $v0, 0x18($sp)
    lh $v0, 0x10($s0)
    sw $v0, 0x1C($sp)
    lb $v0, 0x16($s0)
    sw $v0, 0x20($sp)
    lb $v0, 0x17($s0)
    sw $v0, 0x24($sp)
    lw $a1, 0x48($s1)
    lw $a2, 0x0($s0)
    lw $a3, 0x4($s0)
    jal ActorWalkAndSlide
     addiu $a0, $s1, 0x4C
    lh $a1, 0x10($s0)
    lh $a2, 0x14($s0)
    lb $a3, 0x13($s0)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    jal ActorPlayChain
     lw $a0, 0x48($s1)
    lw $a0, 0x48($s1)
    jal ActorSetSignal
     lb $a1, 0x12($s0)
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 860B111C CutsceneChrBoardMoveLast
# WHAT IT DOES: The fifth routine of the CHR BOARD MOVE command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrBoardMoveLast, "ax", @progbits
.globl CutsceneChrBoardMoveLast
CutsceneChrBoardMoveLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1124 CutsceneChrTurn2Setup
# WHAT IT DOES: Readies a new CHR TURN2 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrTurn2Setup, "ax", @progbits
.globl CutsceneChrTurn2Setup
CutsceneChrTurn2Setup:
    jr $ra
     nop

# @routine 860B112C CutsceneChrTurn2Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR TURN2 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrTurn2Edit, "ax", @progbits
.globl CutsceneChrTurn2Edit
CutsceneChrTurn2Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1134 CutsceneChrTurn2Start
# WHAT IT DOES: Turns an actor on the spot, with two more settings than CHR TURN.
# HOW: As CHR TURN.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrTurn2Start, "ax", @progbits
.globl CutsceneChrTurn2Start
CutsceneChrTurn2Start:
    addiu $sp, $sp, -0x30
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s2, 0x20($sp)
    addu $s2, $a1, $v0
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    jal CutsceneTrackFind
     sw $s0, 0x18($sp)
    lhu $s3, 0x4($v0)
    lh $v0, 0x6($s1)
    lh $a2, 0x0($s1)
    lh $a3, 0x8($s1)
    sw $v0, 0x10($sp)
    lw $a1, 0x48($s2)
    li $s0, -0x1
    jal ActorTurnInFrames
     addiu $a0, $s2, 0x4C
    addu $v1, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 1f
     li $v0, 0x2
    beq $v1, $v0, 2f
     sll $a0, $s3, 16
    j 3f
     nop
1:
    sll $a0, $s3, 16
    jal ActorFixedNumberFirst
     sra $a0, $a0, 16
    j 3f
     addu $s0, $v0, $zero
2:
    jal ActorFixedNumberSecond
     sra $a0, $a0, 16
    addu $s0, $v0, $zero
3:
    lh $a1, 0x2($s1)
    lh $a2, 0x4($s1)
    sll $v0, $s0, 16
    sra $v0, $v0, 16
    sw $v0, 0x10($sp)
    lw $a0, 0x48($s2)
    jal ActorPlayChain
     li $a3, -0x1
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B1218 CutsceneChrRotateSetup
# WHAT IT DOES: Readies a new CHR ROTATE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrRotateSetup, "ax", @progbits
.globl CutsceneChrRotateSetup
CutsceneChrRotateSetup:
    jr $ra
     nop

# @routine 860B1220 CutsceneChrRotateEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ROTATE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrRotateEdit, "ax", @progbits
.globl CutsceneChrRotateEdit
CutsceneChrRotateEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1228 CutsceneChrRotateStart
# WHAT IT DOES: Takes an actor round the middle of the scene in a circle.
# HOW: Hands the settings to the mover and sets the motion.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrRotateStart, "ax", @progbits
.globl CutsceneChrRotateStart
CutsceneChrRotateStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x14($sp)
    addu $s1, $a1, $v0
    sw $ra, 0x18($sp)
    lh $a1, 0x0($s0)
    lh $a2, 0x6($s0)
    lh $a3, 0x8($s0)
    jal ActorCircle
     addiu $a0, $s1, 0x4C
    lw $a0, 0x48($s1)
    lh $a1, 0x2($s0)
    lh $a2, 0x4($s0)
    jal ActorPlayThen
     li $a3, -0x1
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B129C CutsceneChrRotateLast
# WHAT IT DOES: The fifth routine of the CHR ROTATE command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrRotateLast, "ax", @progbits
.globl CutsceneChrRotateLast
CutsceneChrRotateLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B12A4 CutsceneChrHopSetup
# WHAT IT DOES: Readies a new CHR HOP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrHopSetup, "ax", @progbits
.globl CutsceneChrHopSetup
CutsceneChrHopSetup:
    jr $ra
     nop

# @routine 860B12AC CutsceneChrHopEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR HOP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrHopEdit, "ax", @progbits
.globl CutsceneChrHopEdit
CutsceneChrHopEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B12B4 CutsceneChrHopStart
# WHAT IT DOES: Makes an actor hop.
# HOW: Hands three settings to the mover and sets the motion, once.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrHopStart, "ax", @progbits
.globl CutsceneChrHopStart
CutsceneChrHopStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x14($sp)
    addu $s1, $a1, $v0
    sw $ra, 0x18($sp)
    lw $a1, 0x0($s0)
    lw $a2, 0x4($s0)
    lw $a3, 0x8($s0)
    jal ActorJump
     addiu $a0, $s1, 0x4C
    lw $a0, 0x48($s1)
    lh $a1, 0xC($s0)
    lh $a2, 0xE($s0)
    jal ActorPlayThen
     li $a3, 0x1
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B1328 CutsceneChrBackSetup
# WHAT IT DOES: Readies a new CHR BACK event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrBackSetup, "ax", @progbits
.globl CutsceneChrBackSetup
CutsceneChrBackSetup:
    jr $ra
     nop

# @routine 860B1330 CutsceneChrBackEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR BACK event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrBackEdit, "ax", @progbits
.globl CutsceneChrBackEdit
CutsceneChrBackEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1338 CutsceneChrBackStart
# WHAT IT DOES: Takes an actor to a place without turning it.
# HOW: Hands the settings to the mover and sets the motion.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrBackStart, "ax", @progbits
.globl CutsceneChrBackStart
CutsceneChrBackStart:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s1, 0x1C($sp)
    lh $v0, 0xE($s0)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sw $v0, 0x10($sp)
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    addu $s1, $a1, $v0
    lw $a1, 0x0($s0)
    lw $a2, 0x4($s0)
    lw $a3, 0x8($s0)
    jal ActorWalkBackward
     addiu $a0, $s1, 0x4C
    lh $a1, 0x10($s0)
    lh $a2, 0x14($s0)
    lb $a3, 0x13($s0)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    jal ActorPlayChain
     lw $a0, 0x48($s1)
    lw $a0, 0x48($s1)
    jal ActorSetSignal
     lb $a1, 0x12($s0)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B13C8 CutsceneChrBackLast
# WHAT IT DOES: The fifth routine of the CHR BACK command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrBackLast, "ax", @progbits
.globl CutsceneChrBackLast
CutsceneChrBackLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B13D0 CutsceneChrZoom2Setup
# WHAT IT DOES: Readies a new CHR ZOOM2 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrZoom2Setup, "ax", @progbits
.globl CutsceneChrZoom2Setup
CutsceneChrZoom2Setup:
    jr $ra
     nop

# @routine 860B13D8 CutsceneChrZoom2Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ZOOM2 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrZoom2Edit, "ax", @progbits
.globl CutsceneChrZoom2Edit
CutsceneChrZoom2Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B13E0 CutsceneChrZoom2Start
# WHAT IT DOES: Stretches an actor, with a size of its own for x, y and z.
# HOW: Turns each percent into 16.16 and sets it.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrZoom2Start, "ax", @progbits
.globl CutsceneChrZoom2Start
CutsceneChrZoom2Start:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $a3, 0x0($s3)
    lui $a0, 0x51EB                      # 0x51EB851F
    ori $a0, $a0, 0x851F
    sll $a3, $a3, 16
    mult $a3, $a0
    lw $v1, 0x4($s3)
    mfhi $t1
    sll $v1, $v1, 16
    nop
    mult $v1, $a0
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $s0, $a2, 4
    subu $s0, $s0, $a2
    sll $s0, $s0, 2
    addu $s0, $s0, $a2
    lw $v0, 0x8($s3)
    sll $s0, $s0, 2
    addu $s0, $s0, $a1
    mfhi $t0
    addiu $s0, $s0, 0xF4
    sll $v0, $v0, 16
    mult $v0, $a0
    lh $a2, 0xC($s3)
    sra $a3, $a3, 31
    sra $a1, $t1, 5
    subu $a1, $a1, $a3
    sra $v1, $v1, 31
    addu $a0, $s0, $zero
    sra $s1, $t0, 5
    subu $s1, $s1, $v1
    sra $v0, $v0, 31
    mfhi $t3
    sra $s2, $t3, 5
    nop
    jal ActorGrowX
     subu $s2, $s2, $v0
    lh $a2, 0xC($s3)
    addu $a0, $s0, $zero
    jal ActorGrowY
     addu $a1, $s1, $zero
    lh $a2, 0xC($s3)
    addu $a0, $s0, $zero
    jal ActorGrowZ
     addu $a1, $s2, $zero
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B14CC CutsceneChrZoom2Last
# WHAT IT DOES: The fifth routine of the CHR ZOOM2 command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrZoom2Last, "ax", @progbits
.globl CutsceneChrZoom2Last
CutsceneChrZoom2Last:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B14D4 CutsceneChrUpdownSetup
# WHAT IT DOES: Readies a new CHR UPDOWN event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrUpdownSetup, "ax", @progbits
.globl CutsceneChrUpdownSetup
CutsceneChrUpdownSetup:
    jr $ra
     nop

# @routine 860B14DC CutsceneChrUpdownEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR UPDOWN event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrUpdownEdit, "ax", @progbits
.globl CutsceneChrUpdownEdit
CutsceneChrUpdownEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B14E4 CutsceneChrUpdownStart
# WHAT IT DOES: Takes an actor up or down to a place.
# HOW: Hands the settings to the mover and sets the motion.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrUpdownStart, "ax", @progbits
.globl CutsceneChrUpdownStart
CutsceneChrUpdownStart:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x1C($sp)
    sw $ra, 0x20($sp)
    jal CutsceneTrackFind
     addu $s1, $a1, $v0
    lw $v0, 0x8($s0)
    sw $v0, 0x10($sp)
    lh $v0, 0xE($s0)
    sw $v0, 0x14($sp)
    lw $a1, 0x48($s1)
    lw $a2, 0x0($s0)
    lw $a3, 0x4($s0)
    jal ActorSlideTo
     addiu $a0, $s1, 0x4C
    lh $a1, 0x10($s0)
    lh $a2, 0x14($s0)
    lb $a3, 0x13($s0)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    lb $v0, 0x16($s0)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s1)
    lw $a0, 0x48($s1)
    jal ActorSetSignal
     lb $a1, 0x12($s0)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B1588 CutsceneChrUpdownLast
# WHAT IT DOES: The fifth routine of the CHR UPDOWN command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrUpdownLast, "ax", @progbits
.globl CutsceneChrUpdownLast
CutsceneChrUpdownLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1590 CutsceneChrFaceSetup
# WHAT IT DOES: Readies a new CHR FACE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrFaceSetup, "ax", @progbits
.globl CutsceneChrFaceSetup
CutsceneChrFaceSetup:
    jr $ra
     nop

# @routine 860B1598 CutsceneChrFaceEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR FACE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrFaceEdit, "ax", @progbits
.globl CutsceneChrFaceEdit
CutsceneChrFaceEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B15A0 CutsceneChrFaceStart
# WHAT IT DOES: Gives an actor a face.
# HOW: Hands the setting to the figure.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrFaceStart, "ax", @progbits
.globl CutsceneChrFaceStart
CutsceneChrFaceStart:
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
    lb $a1, 0x0($a0)
    jal ActorSetFace
     lw $a0, 0xF0($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B15E0 CutsceneChrAnime2Setup
# WHAT IT DOES: Readies a new CHR ANIME2 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrAnime2Setup, "ax", @progbits
.globl CutsceneChrAnime2Setup
CutsceneChrAnime2Setup:
    jr $ra
     nop

# @routine 860B15E8 CutsceneChrAnime2Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ANIME2 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrAnime2Edit, "ax", @progbits
.globl CutsceneChrAnime2Edit
CutsceneChrAnime2Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B15F0 CutsceneChrAnime2Start
# WHAT IT DOES: Gives an actor a motion while it goes on moving.
# HOW: As CHR ANIME, but the mover stays under way.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrAnime2Start, "ax", @progbits
.globl CutsceneChrAnime2Start
CutsceneChrAnime2Start:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s0, 0x18($sp)
    addu $s0, $a1, $v0
    li $v0, 0x1
    sw $ra, 0x20($sp)
    sb $v0, 0x4C($s0)
    lh $a1, 0x0($s1)
    lh $a2, 0x4($s1)
    lb $a3, 0x3($s1)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s0)
    lw $a0, 0x48($s0)
    jal ActorSetSignal
     lb $a1, 0x2($s1)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B1670 CutsceneChrAnime2Last
# WHAT IT DOES: The fifth routine of the CHR ANIME2 command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrAnime2Last, "ax", @progbits
.globl CutsceneChrAnime2Last
CutsceneChrAnime2Last:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1678 CutsceneChrMove3Setup
# WHAT IT DOES: Readies a new CHR MOVE3 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrMove3Setup, "ax", @progbits
.globl CutsceneChrMove3Setup
CutsceneChrMove3Setup:
    jr $ra
     nop

# @routine 860B1680 CutsceneChrMove3Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE3 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMove3Edit, "ax", @progbits
.globl CutsceneChrMove3Edit
CutsceneChrMove3Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1688 CutsceneChrMove3Start
# WHAT IT DOES: Starts an actor on its way to a place, with no turning motion first.
# HOW: Hands the settings to the mover and sets the motion.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrMove3Start, "ax", @progbits
.globl CutsceneChrMove3Start
CutsceneChrMove3Start:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x24($sp)
    sw $ra, 0x28($sp)
    jal CutsceneTrackFind
     addu $s1, $a1, $v0
    lw $v0, 0x8($s0)
    sw $v0, 0x10($sp)
    lh $v0, 0xE($s0)
    sw $v0, 0x14($sp)
    lh $v0, 0xC($s0)
    sw $v0, 0x18($sp)
    lw $a1, 0x48($s1)
    lw $a2, 0x0($s0)
    lw $a3, 0x4($s0)
    jal ActorWalkTurning
     addiu $a0, $s1, 0x4C
    lh $a1, 0x10($s0)
    lh $a2, 0x14($s0)
    lb $a3, 0x13($s0)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    lb $v0, 0x16($s0)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s1)
    lw $a0, 0x48($s1)
    jal ActorSetSignal
     lb $a1, 0x12($s0)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B1734 CutsceneChrMove3Last
# WHAT IT DOES: The fifth routine of the CHR MOVE3 command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMove3Last, "ax", @progbits
.globl CutsceneChrMove3Last
CutsceneChrMove3Last:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B173C CutsceneChrModelDispSetup
# WHAT IT DOES: Readies a new CHR MODEL DISP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrModelDispSetup, "ax", @progbits
.globl CutsceneChrModelDispSetup
CutsceneChrModelDispSetup:
    jr $ra
     nop

# @routine 860B1744 CutsceneChrModelDispEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR MODEL DISP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrModelDispEdit, "ax", @progbits
.globl CutsceneChrModelDispEdit
CutsceneChrModelDispEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B174C CutsceneChrModelDispStart
# WHAT IT DOES: Sets or clears the mark of one part of an actor, which says whether it is drawn.
# HOW: The figure keeps a bit for each part.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrModelDispStart, "ax", @progbits
.globl CutsceneChrModelDispStart
CutsceneChrModelDispStart:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lh $v1, 0x2($a3)
    addiu $v0, $v0, 0xA8
    beq $v1, $zero, 1f
     addu $a1, $a1, $v0
    lw $a0, 0x48($a1)
    jal ActorShowPart
     lb $a1, 0x1($a3)
    j 2f
     nop
1:
    lw $a0, 0x48($a1)
    jal ActorHidePart
     lb $a1, 0x1($a3)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B17B0 CutsceneChrMoveSightSetup
# WHAT IT DOES: Readies a new CHR MOVE SIGHT event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrMoveSightSetup, "ax", @progbits
.globl CutsceneChrMoveSightSetup
CutsceneChrMoveSightSetup:
    jr $ra
     nop

# @routine 860B17B8 CutsceneChrMoveSightEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE SIGHT event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMoveSightEdit, "ax", @progbits
.globl CutsceneChrMoveSightEdit
CutsceneChrMoveSightEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B17C0 CutsceneChrMoveSightStart
# WHAT IT DOES: Starts an actor on a way for which the mover also gets a place and two more settings.
# HOW: Copies the place and hands it on.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrMoveSightStart, "ax", @progbits
.globl CutsceneChrMoveSightStart
CutsceneChrMoveSightStart:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s1, 0x2C($sp)
    lw $v0, 0x0($s0)
    sw $v0, 0x18($sp)
    lw $v0, 0x4($s0)
    sw $v0, 0x1C($sp)
    lw $v0, 0x8($s0)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sw $v0, 0x20($sp)
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    lh $a2, 0xE($s0)
    lw $v1, 0x1C($s0)
    addiu $v0, $v0, 0xA8
    addu $s1, $a1, $v0
    sw $v1, 0x10($sp)
    lw $a3, 0x18($s0)
    addiu $a0, $s1, 0x4C
    jal ActorThrow
     addiu $a1, $sp, 0x18
    lw $a0, 0x48($s1)
    lh $a1, 0x10($s0)
    lh $a2, 0x14($s0)
    jal ActorPlayThen
     lb $a3, 0x13($s0)
    lw $a0, 0x48($s1)
    jal ActorSetSignal
     lb $a1, 0x12($s0)
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 860B1860 CutsceneChrMoveSightLast
# WHAT IT DOES: The fifth routine of the CHR MOVE SIGHT command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrMoveSightLast, "ax", @progbits
.globl CutsceneChrMoveSightLast
CutsceneChrMoveSightLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1868 CutsceneChrAlphaSetup
# WHAT IT DOES: Readies a new CHR ALPHA event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrAlphaSetup, "ax", @progbits
.globl CutsceneChrAlphaSetup
CutsceneChrAlphaSetup:
    jr $ra
     nop

# @routine 860B1870 CutsceneChrAlphaEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR ALPHA event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrAlphaEdit, "ax", @progbits
.globl CutsceneChrAlphaEdit
CutsceneChrAlphaEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1878 CutsceneChrAlphaStart
# WHAT IT DOES: Starts an actor fading to another alpha.
# HOW: Sets it at once when there are no frames for it or it has that alpha already, else works out the step and marks the actor busy. The colour is kept too but nothing uses it.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrAlphaStart, "ax", @progbits
.globl CutsceneChrAlphaStart
CutsceneChrAlphaStart:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    addu $a0, $s4, $zero
    sll $a2, $a2, 24
    sw $s3, 0x1C($sp)
    sra $s3, $a2, 24
    addu $a1, $s3, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x18($sp)
    jal CutsceneActorWork
     sw $s0, 0x10($sp)
    lhu $v1, 0x4($s1)
    addu $s0, $v0, $zero
    sll $v0, $s3, 4
    subu $v0, $v0, $s3
    sll $v0, $v0, 2
    addu $v0, $v0, $s3
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    addu $s2, $s4, $v0
    sh $v1, 0x0($s0)
    jal ActorGetAlpha
     lw $a0, 0x48($s2)
    lh $v1, 0x0($s0)
    beq $v1, $zero, 1f
     andi $v0, $v0, 0xFF
    lbu $v1, 0x3($s1)
    bne $v1, $v0, 2f
     nop
1:
    lw $a0, 0x48($s2)
    jal ActorSetAlpha
     lbu $a1, 0x3($s1)
    j 5f
     nop
2:
    lbu $v0, 0x0($s1)
    sll $v0, $v0, 16
    sw $v0, 0x14($s0)
    lbu $v0, 0x1($s1)
    sll $v0, $v0, 16
    sw $v0, 0x18($s0)
    lbu $v0, 0x2($s1)
    sll $v0, $v0, 16
    sw $v0, 0x1C($s0)
    lbu $v0, 0x3($s1)
    sll $v0, $v0, 16
    sw $v0, 0x20($s0)
    jal ActorGetAlpha
     lw $a0, 0x48($s2)
    andi $v0, $v0, 0xFF
    lw $v1, 0x20($s0)
    lh $a0, 0x0($s0)
    sll $v0, $v0, 16
    subu $v1, $v1, $v0
    div $zero, $v1, $a0
    bne $a0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 4f
     nop
    break 6
4:
    mflo $v1
    addu $a1, $s3, $zero
    sw $v0, 0x10($s0)
    addu $a0, $s4, $zero
    jal CutsceneActorSetBusy
     sw $v1, 0x24($s0)
5:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B19B8 CutsceneChrAlphaStep
# WHAT IT DOES: Goes on with an actor's fading.
# HOW: Sets the alpha, then steps it; past the end no frames are left, and the next call ends it.
# Entry: the player, the track. Exit: nothing.
.section .text.CutsceneChrAlphaStep, "ax", @progbits
.globl CutsceneChrAlphaStep
CutsceneChrAlphaStep:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sll $a1, $a1, 24
    sw $s1, 0x14($sp)
    sra $s1, $a1, 24
    addu $a1, $s1, $zero
    sw $ra, 0x1C($sp)
    jal CutsceneActorWork
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sll $v0, $v0, 2
    lh $v1, 0x0($s0)
    addiu $v0, $v0, 0xA8
    blez $v1, 3f
     addu $v0, $s2, $v0
    lw $a0, 0x48($v0)
    jal ActorSetAlpha
     lbu $a1, 0x11($s0)
    lhu $v0, 0x0($s0)
    lw $a0, 0x10($s0)
    lw $v1, 0x24($s0)
    lw $a1, 0x24($s0)
    addiu $v0, $v0, -0x1
    addu $a0, $a0, $v1
    sh $v0, 0x0($s0)
    blez $a1, 1f
     sw $a0, 0x10($s0)
    lw $v0, 0x20($s0)
    j 2f
     slt $v0, $v0, $a0
1:
    bgezl $a1, 4f
     sh $zero, 0x0($s0)
    lw $v0, 0x20($s0)
    slt $v0, $a0, $v0
2:
    beq $v0, $zero, 4f
     nop
    j 4f
     sh $zero, 0x0($s0)
3:
    addu $a0, $s2, $zero
    jal CutsceneActorSetDone
     addu $a1, $s1, $zero
4:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B1A88 CutsceneChrAlphaLast
# WHAT IT DOES: The fifth routine of the CHR ALPHA command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrAlphaLast, "ax", @progbits
.globl CutsceneChrAlphaLast
CutsceneChrAlphaLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1A90 CutsceneChrPosition2Setup
# WHAT IT DOES: Readies a new CHR POSITION2 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrPosition2Setup, "ax", @progbits
.globl CutsceneChrPosition2Setup
CutsceneChrPosition2Setup:
    jr $ra
     nop

# @routine 860B1A98 CutsceneChrPosition2Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR POSITION2 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrPosition2Edit, "ax", @progbits
.globl CutsceneChrPosition2Edit
CutsceneChrPosition2Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1AA0 CutsceneChrPosition2Start
# WHAT IT DOES: Puts an actor somewhere at once, with two more turns than CHR POSITION.
# HOW: As CHR POSITION.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrPosition2Start, "ax", @progbits
.globl CutsceneChrPosition2Start
CutsceneChrPosition2Start:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0xC($s1)
    sw $v0, 0x10($sp)
    lh $v0, 0x16($s1)
    sw $v0, 0x14($sp)
    lh $v0, 0x18($s1)
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sw $v0, 0x18($sp)
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    addu $s2, $a1, $v0
    lw $a1, 0x0($s1)
    lw $a2, 0x4($s1)
    lw $a3, 0x8($s1)
    addiu $s0, $s2, 0x4C
    jal ActorPut
     addu $a0, $s0, $zero
    jal ActorShapeMake
     addu $a0, $s0, $zero
    lw $a0, 0x48($s2)
    jal ActorSetPlace
     addiu $a1, $s2, 0x50
    lh $a1, 0xE($s1)
    lh $a2, 0x12($s1)
    lb $a3, 0x11($s1)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    lb $v0, 0x14($s1)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     lw $a0, 0x48($s2)
    lw $a0, 0x48($s2)
    jal ActorSetSignal
     lb $a1, 0x10($s1)
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B1B68 CutsceneChrPosition2Last
# WHAT IT DOES: The fifth routine of the CHR POSITION2 command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrPosition2Last, "ax", @progbits
.globl CutsceneChrPosition2Last
CutsceneChrPosition2Last:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1B70 CutsceneChrTurn3Setup
# WHAT IT DOES: Readies a new CHR TURN3 event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrTurn3Setup, "ax", @progbits
.globl CutsceneChrTurn3Setup
CutsceneChrTurn3Setup:
    jr $ra
     nop

# @routine 860B1B78 CutsceneChrTurn3Edit
# WHAT IT DOES: Would let a cutscene's editor change a CHR TURN3 event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrTurn3Edit, "ax", @progbits
.globl CutsceneChrTurn3Edit
CutsceneChrTurn3Edit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1B80 CutsceneChrTurn3Start
# WHAT IT DOES: Turns an actor on the spot, with three more settings than CHR TURN and no turning motion.
# HOW: Hands the settings to the mover and sets the motion.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrTurn3Start, "ax", @progbits
.globl CutsceneChrTurn3Start
CutsceneChrTurn3Start:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sll $a0, $a2, 24
    sra $a0, $a0, 24
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s1, 0x1C($sp)
    sw $ra, 0x20($sp)
    jal CutsceneTrackFind
     addu $s1, $a1, $v0
    lh $v0, 0x6($s0)
    lh $a2, 0x0($s0)
    lh $a3, 0x8($s0)
    sw $v0, 0x10($sp)
    lh $v0, 0xA($s0)
    sw $v0, 0x14($sp)
    lw $a1, 0x48($s1)
    jal ActorSpin
     addiu $a0, $s1, 0x4C
    lh $a1, 0x2($s0)
    lh $a2, 0x4($s0)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    lw $a0, 0x48($s1)
    jal ActorPlayChain
     li $a3, -0x1
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B1C10 CutsceneChrTurn3Last
# WHAT IT DOES: The fifth routine of the CHR TURN3 command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrTurn3Last, "ax", @progbits
.globl CutsceneChrTurn3Last
CutsceneChrTurn3Last:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1C18 CutsceneChrKagedispSetup
# WHAT IT DOES: Readies a new CHR KAGEDISP event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneChrKagedispSetup, "ax", @progbits
.globl CutsceneChrKagedispSetup
CutsceneChrKagedispSetup:
    jr $ra
     nop

# @routine 860B1C20 CutsceneChrKagedispEdit
# WHAT IT DOES: Would let a cutscene's editor change a CHR KAGEDISP event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneChrKagedispEdit, "ax", @progbits
.globl CutsceneChrKagedispEdit
CutsceneChrKagedispEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B1C28 CutsceneChrKagedispStart
# WHAT IT DOES: Switches an actor's shadow (kage) on or off.
# HOW: Two routines of the figure, one for each.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneChrKagedispStart, "ax", @progbits
.globl CutsceneChrKagedispStart
CutsceneChrKagedispStart:
    addiu $sp, $sp, -0x18
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lh $v1, 0x0($a0)
    addiu $v0, $v0, 0xA8
    beq $v1, $zero, 1f
     addu $a1, $a1, $v0
    lw $a0, 0x48($a1)
    jal ActorShowShadow
     nop
    j 2f
     nop
1:
    jal ActorHideShadow
     lw $a0, 0x48($a1)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
