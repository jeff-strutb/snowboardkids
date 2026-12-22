# The actors: every figure and thing that is shown outside a race, in a menu
# or a scene. One record of a kind, its parts, their motion, its face, what it
# holds, its shadow.

.set noreorder
.set noat
.set nomacro

# @routine 800014F0 ActorEndTask
# WHAT IT DOES: Tells an actor's own task to end. Nothing is known to reach it.
# HOW: Sets the mark the task looks at.
# Entry: the actor. Exit: nothing.
.section .text.ActorEndTask, "ax", @progbits
.globl ActorEndTask
ActorEndTask:
    li $v0, 0x1
    jr $ra
     sb $v0, 0x3C($a0)

# @routine 800014FC ActorSetShadowHeight
# WHAT IT DOES: Sets the height an actor's flat shadow lies at.
# HOW: Stores it.
# Entry: the actor, the height. Exit: nothing.
.section .text.ActorSetShadowHeight, "ax", @progbits
.globl ActorSetShadowHeight
ActorSetShadowHeight:
    jr $ra
     sw $a1, 0x158($a0)

# @routine 80001504 ActorUseUsualShadow
# WHAT IT DOES: Gives an actor its usual shadow. Nothing is known to reach it.
# HOW: Clears the mark for the other one.
# Entry: the actor. Exit: nothing.
.section .text.ActorUseUsualShadow, "ax", @progbits
.globl ActorUseUsualShadow
ActorUseUsualShadow:
    jr $ra
     sb $zero, 0x15C($a0)

# @routine 8000150C ActorUseFlatShadow
# WHAT IT DOES: Gives an actor a shadow that stays on the ground at a height of its own.
# HOW: Sets the mark.
# Entry: the actor. Exit: nothing.
.section .text.ActorUseFlatShadow, "ax", @progbits
.globl ActorUseFlatShadow
ActorUseFlatShadow:
    li $v0, 0x1
    jr $ra
     sb $v0, 0x15C($a0)

# @routine 80001518 ActorHideShadow
# WHAT IT DOES: Takes an actor's shadow away.
# HOW: Sets the mark.
# Entry: the actor. Exit: nothing.
.section .text.ActorHideShadow, "ax", @progbits
.globl ActorHideShadow
ActorHideShadow:
    li $v0, 0x1
    jr $ra
     sb $v0, 0x97($a0)

# @routine 80001524 ActorShowShadow
# WHAT IT DOES: Gives an actor its shadow back.
# HOW: Clears the mark.
# Entry: the actor. Exit: nothing.
.section .text.ActorShowShadow, "ax", @progbits
.globl ActorShowShadow
ActorShowShadow:
    jr $ra
     sb $zero, 0x97($a0)

# @routine 8000152C ActorSetAlpha
# WHAT IT DOES: Sets how solid an actor is.
# HOW: Stores it; only a kind that is drawn see-through shows it, and every shadow.
# Entry: the actor, 0 to 255. Exit: nothing.
.section .text.ActorSetAlpha, "ax", @progbits
.globl ActorSetAlpha
ActorSetAlpha:
    jr $ra
     sb $a1, 0x96($a0)

# @routine 80001534 ActorGetAlpha
# WHAT IT DOES: Tells how solid an actor is.
# HOW: Reads it.
# Entry: the actor. Exit: 0 to 255.
.section .text.ActorGetAlpha, "ax", @progbits
.globl ActorGetAlpha
ActorGetAlpha:
    jr $ra
     lbu $v0, 0x96($a0)

# @routine 8000153C ActorSetPlace
# WHAT IT DOES: Puts an actor somewhere.
# HOW: Copies turn and place, if there is an actor.
# Entry: the actor or NULL, where. Exit: nothing.
.section .text.ActorSetPlace, "ax", @progbits
.globl ActorSetPlace
ActorSetPlace:
    addiu $sp, $sp, -0x18
    beq $a0, $zero, 1f
     sw $ra, 0x10($sp)
    addiu $a0, $a0, 0x18
    jal memcpy
     li $a2, 0x20
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80001560 ActorKindCount
# WHAT IT DOES: Tells how many kinds of actor there are. Nothing is known to reach it.
# HOW: Reads the count.
# Entry: nothing. Exit: 117.
.section .text.ActorKindCount, "ax", @progbits
.globl ActorKindCount
ActorKindCount:
    lui $v0, %hi(actor_kind_count)
    jr $ra
     lw $v0, %lo(actor_kind_count)($v0)

# @routine 8000156C ActorGetPlace
# WHAT IT DOES: Tells where an actor is. Nothing is known to reach it.
# HOW: Gives the record in the actor.
# Entry: the actor. Exit: its turn and place.
.section .text.ActorGetPlace, "ax", @progbits
.globl ActorGetPlace
ActorGetPlace:
    jr $ra
     addiu $v0, $a0, 0x18

# @routine 80001574 ActorKindMotionCount
# WHAT IT DOES: Tells how many motions a kind of actor has. Nothing is known to reach it.
# HOW: Reads the table.
# Entry: the kind. Exit: the count.
.section .text.ActorKindMotionCount, "ax", @progbits
.globl ActorKindMotionCount
ActorKindMotionCount:
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $at, %hi(actor_kinds+0x22)
    addu $at, $at, $v0
    jr $ra
     lh $v0, %lo(actor_kinds+0x22)($at)

# @routine 800015A0 ActorKindPartCount
# WHAT IT DOES: Tells how many parts a kind of actor has. Nothing is known to reach it.
# HOW: Reads the table.
# Entry: the kind. Exit: the count.
.section .text.ActorKindPartCount, "ax", @progbits
.globl ActorKindPartCount
ActorKindPartCount:
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $at, %hi(actor_kinds+0x20)
    addu $at, $at, $v0
    jr $ra
     lb $v0, %lo(actor_kinds+0x20)($at)

# @routine 800015CC ActorSetSignal
# WHAT IT DOES: Tells an actor's own task what to do.
# HOW: Stores the signal; its meaning is up to the kind.
# Entry: the actor, the signal. Exit: nothing.
.section .text.ActorSetSignal, "ax", @progbits
.globl ActorSetSignal
ActorSetSignal:
    jr $ra
     sb $a1, 0x3D($a0)

# @routine 800015D4 ActorSignal
# WHAT IT DOES: Tells what an actor's own task was told. Nothing is known to reach it.
# HOW: Reads the signal.
# Entry: the actor. Exit: the signal.
.section .text.ActorSignal, "ax", @progbits
.globl ActorSignal
ActorSignal:
    jr $ra
     lb $v0, 0x3D($a0)

# @routine 800015DC ActorFixedNumberFirst
# WHAT IT DOES: Gives a fixed number the scenes ask for; what it stands for is not known.
# HOW: A constant.
# Entry: nothing. Exit: 0x98.
.section .text.ActorFixedNumberFirst, "ax", @progbits
.globl ActorFixedNumberFirst
ActorFixedNumberFirst:
    jr $ra
     li $v0, 0x98

# @routine 800015E4 ActorFixedNumberSecond
# WHAT IT DOES: Gives a second fixed number the scenes ask for; what it stands for is not known.
# HOW: A constant.
# Entry: nothing. Exit: 0x9B.
.section .text.ActorFixedNumberSecond, "ax", @progbits
.globl ActorFixedNumberSecond
ActorFixedNumberSecond:
    jr $ra
     li $v0, 0x9B

# @routine 800015EC ActorFixedSixFirst
# WHAT IT DOES: Gives a fixed number. Nothing is known to reach it.
# HOW: A constant.
# Entry: nothing. Exit: 6.
.section .text.ActorFixedSixFirst, "ax", @progbits
.globl ActorFixedSixFirst
ActorFixedSixFirst:
    jr $ra
     li $v0, 0x6

# @routine 800015F4 ActorFixedSixSecond
# WHAT IT DOES: Gives a second fixed number. Nothing is known to reach it.
# HOW: A constant.
# Entry: nothing. Exit: 6.
.section .text.ActorFixedSixSecond, "ax", @progbits
.globl ActorFixedSixSecond
ActorFixedSixSecond:
    jr $ra
     li $v0, 0x6

# @routine 800015FC ActorSetVisible
# WHAT IT DOES: Lets an actor be seen at all, or not.
# HOW: Stores the mark; an actor is drawn when this one and that of ActorSetShown are set.
# Entry: the actor, 1 or 0. Exit: nothing.
.section .text.ActorSetVisible, "ax", @progbits
.globl ActorSetVisible
ActorSetVisible:
    jr $ra
     sb $a1, 0x88($a0)

# @routine 80001604 ActorSetShown
# WHAT IT DOES: Shows an actor or hides it.
# HOW: Stores the mark.
# Entry: the actor, 1 or 0. Exit: nothing.
.section .text.ActorSetShown, "ax", @progbits
.globl ActorSetShown
ActorSetShown:
    jr $ra
     sb $a1, 0x3F($a0)

# @routine 8000160C ActorShowHeld
# WHAT IT DOES: Shows what an actor holds, or hides it.
# HOW: Stores the mark, if the actor holds anything.
# Entry: the actor, 1 or 0. Exit: nothing.
.section .text.ActorShowHeld, "ax", @progbits
.globl ActorShowHeld
ActorShowHeld:
    lh $v1, 0x4C($a0)
    li $v0, -0x1
    bnel $v1, $v0, 1f
     sb $a1, 0x4E($a0)
1:
    jr $ra
     nop

# @routine 80001624 HeldThingCount
# WHAT IT DOES: Tells how many things there are to hold. Nothing is known to reach it.
# HOW: Reads the count.
# Entry: nothing. Exit: 19.
.section .text.HeldThingCount, "ax", @progbits
.globl HeldThingCount
HeldThingCount:
    lui $v0, %hi(held_kind_count)
    jr $ra
     lw $v0, %lo(held_kind_count)($v0)

# @routine 80001630 ActorSetShadowSize
# WHAT IT DOES: Sets how large an actor's shadow is. Nothing is known to reach it.
# HOW: Stores it.
# Entry: the actor, the size; 5 is a rider's, 0 none. Exit: nothing.
.section .text.ActorSetShadowSize, "ax", @progbits
.globl ActorSetShadowSize
ActorSetShadowSize:
    jr $ra
     sb $a1, 0x4F($a0)

# @routine 80001638 ActorLastMotionFrames
# WHAT IT DOES: Tells how long the last motion took. Nothing is known to reach it.
# HOW: Reads what ActorStepShare counted.
# Entry: the actor. Exit: frames.
.section .text.ActorLastMotionFrames, "ax", @progbits
.globl ActorLastMotionFrames
ActorLastMotionFrames:
    jr $ra
     lh $v0, 0x8A($a0)

# @routine 80001640 ActorSetLowFlag
# WHAT IT DOES: Sets the lowest flag of an actor; what it is for is not known.
# HOW: Sets the bit.
# Entry: the actor. Exit: nothing.
.section .text.ActorSetLowFlag, "ax", @progbits
.globl ActorSetLowFlag
ActorSetLowFlag:
    lbu $v0, 0x89($a0)
    ori $v0, $v0, 0x1
    jr $ra
     sb $v0, 0x89($a0)

# @routine 80001650 ActorClearLowFlag
# WHAT IT DOES: Clears that flag.
# HOW: Clears the bit.
# Entry: the actor. Exit: nothing.
.section .text.ActorClearLowFlag, "ax", @progbits
.globl ActorClearLowFlag
ActorClearLowFlag:
    lbu $v0, 0x89($a0)
    andi $v0, $v0, 0xFE
    jr $ra
     sb $v0, 0x89($a0)

# @routine 80001660 ActorGetFace
# WHAT IT DOES: Tells which face an actor makes.
# HOW: Reads it.
# Entry: the actor. Exit: the face, -1 for the usual one.
.section .text.ActorGetFace, "ax", @progbits
.globl ActorGetFace
ActorGetFace:
    jr $ra
     lb $v0, 0x94($a0)

# @routine 80001668 ActorFaceCount
# WHAT IT DOES: Tells how many faces an actor can make.
# HOW: Reads its set of faces.
# Entry: the actor. Exit: the count, 0 without a set.
.section .text.ActorFaceCount, "ax", @progbits
.globl ActorFaceCount
ActorFaceCount:
    lw $v0, 0x9C($a0)
    bne $v0, $zero, 1f
     nop
    j 2f
     addu $v0, $zero, $zero
1:
    lb $v0, 0x13($v0)
2:
    jr $ra
     nop

# @routine 80001688 ActorSetFace
# WHAT IT DOES: Changes an actor's face.
# HOW: Stores it, if it has such a one.
# Entry: the actor, the face; -1 is the usual one. Exit: nothing.
.section .text.ActorSetFace, "ax", @progbits
.globl ActorSetFace
ActorSetFace:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $s2, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal ActorFaceCount
     addu $s2, $s0, $zero
    sll $s0, $s0, 24
    sra $s0, $s0, 24
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    slt $s0, $s0, $v0
    bnel $s0, $zero, 1f
     sb $s2, 0x94($s1)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800016E0 ActorShowPart
# WHAT IT DOES: Shows one part of an actor.
# HOW: Sets its bit.
# Entry: the actor, the part. Exit: nothing.
.section .text.ActorShowPart, "ax", @progbits
.globl ActorShowPart
ActorShowPart:
    lw $v1, 0x110($a0)
    li $v0, 0x1
    sllv $v0, $v0, $a1
    or $v1, $v1, $v0
    jr $ra
     sw $v1, 0x110($a0)

# @routine 800016F8 ActorHidePart
# WHAT IT DOES: Hides one part of an actor.
# HOW: Clears its bit.
# Entry: the actor, the part. Exit: nothing.
.section .text.ActorHidePart, "ax", @progbits
.globl ActorHidePart
ActorHidePart:
    li $v0, 0x1
    lw $v1, 0x110($a0)
    sllv $v0, $v0, $a1
    nor $v0, $zero, $v0
    and $v1, $v1, $v0
    jr $ra
     sw $v1, 0x110($a0)

# @routine 80001714 ActorFaceFile
# WHAT IT DOES: Finds or loads one file of a kind's faces.
# HOW: Each clothing of a rider has a set of its own, in a table with the kind.
# Entry: the kind, the clothing, which of the three. Exit: the file, or NULL when there is none.
.section .text.ActorFaceFile, "ax", @progbits
.globl ActorFaceFile
ActorFaceFile:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $v1, %hi(actor_kinds)
    addiu $v1, $v1, %lo(actor_kinds)
    addu $v0, $v0, $v1
    sw $ra, 0x10($sp)
    lw $a0, 0x44($v0)
    beq $a0, $zero, 5f
     sll $v1, $a1, 16
    lb $v0, 0x48($v0)
    sra $v1, $v1, 16
    slt $v0, $v1, $v0
    beq $v0, $zero, 5f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $a0, $v0
    beq $v1, $zero, 5f
     sll $v0, $a2, 16
    sra $a0, $v0, 16
    li $v0, 0x1
    beq $a0, $v0, 3f
     slti $v0, $a0, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $a0, $zero, 2f
     addu $v0, $zero, $zero
    j 6f
     nop
1:
    beq $a0, $v0, 4f
     addu $v0, $zero, $zero
    j 6f
     nop
2:
    lw $a0, 0x0($v1)
    jal LoadPlain
     lw $a1, 0x4($v1)
    j 6f
     nop
3:
    lw $a0, 0x8($v1)
    lw $a1, 0xC($v1)
    jal LoadPacked
     lhu $a2, 0x10($v1)
    j 6f
     nop
4:
    j 6f
     lw $v0, 0x14($v1)
5:
    addu $v0, $zero, $zero
6:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800017F4 ActorIsSeen
# WHAT IT DOES: Tells whether an actor is seen.
# HOW: There is one and both its marks are set.
# Entry: the actor or NULL. Exit: 1 or 0.
.section .text.ActorIsSeen, "ax", @progbits
.globl ActorIsSeen
ActorIsSeen:
    beq $a0, $zero, 1f
     addu $v0, $zero, $zero
    lb $v1, 0x88($a0)
    beq $v1, $zero, 1f
     nop
    lb $v0, 0x3F($a0)
    sltu $v0, $zero, $v0
1:
    jr $ra
     nop

# @routine 80001818 ActorLoadExtra
# WHAT IT DOES: Loads an actor's third file, the pictures of what it does besides its model.
# HOW: Takes it from the table of kinds; only a few have one.
# Entry: the actor. Exit: the file, or NULL.
.section .text.ActorLoadExtra, "ax", @progbits
.globl ActorLoadExtra
ActorLoadExtra:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xC($a0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    lui $v0, %hi(actor_kinds)
    addiu $v0, $v0, %lo(actor_kinds)
    addu $v1, $v1, $v0
    lw $a0, 0x34($v1)
    beq $a0, $zero, 1f
     addu $v0, $zero, $zero
    lw $a1, 0x38($v1)
    jal LoadPacked
     lw $a2, 0x3C($v1)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80001868 ActorLoadLists
# WHAT IT DOES: Loads the display lists of an actor's kind.
# HOW: Takes them from the table of kinds.
# Entry: the actor. Exit: the file.
.section .text.ActorLoadLists, "ax", @progbits
.globl ActorLoadLists
ActorLoadLists:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xC($a0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    lui $v0, %hi(actor_kinds)
    addiu $v0, $v0, %lo(actor_kinds)
    addu $v1, $v1, $v0
    lw $a0, 0x8($v1)
    jal LoadPlain
     lw $a1, 0xC($v1)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800018AC ActorLoadTextures
# WHAT IT DOES: Loads the textures of an actor's kind.
# HOW: Takes them from the table of kinds.
# Entry: the actor. Exit: the file.
.section .text.ActorLoadTextures, "ax", @progbits
.globl ActorLoadTextures
ActorLoadTextures:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xC($a0)
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    lui $v0, %hi(actor_kinds)
    addiu $v0, $v0, %lo(actor_kinds)
    addu $v1, $v1, $v0
    lw $a0, 0x10($v1)
    lw $a1, 0x14($v1)
    jal LoadPacked
     lw $a2, 0x18($v1)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800018F4 ActorHasBoard
# WHAT IT DOES: Tells whether an actor has a board.
# HOW: Looks whether the board's part has a model.
# Entry: the actor. Exit: 1 or 0.
.section .text.ActorHasBoard, "ax", @progbits
.globl ActorHasBoard
ActorHasBoard:
    lw $v0, 0x0($a0)
    lw $v0, 0x3E0($v0)
    jr $ra
     sltu $v0, $zero, $v0

# @routine 80001904 ActorKindUsesRider
# WHAT IT DOES: Tells whether a kind of actor takes a rider's model.
# HOW: Looks whether it has none of its own.
# Entry: the kind. Exit: 1 or 0.
.section .text.ActorKindUsesRider, "ax", @progbits
.globl ActorKindUsesRider
ActorKindUsesRider:
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $at, %hi(actor_kinds+0x8)
    addu $at, $at, $v0
    lw $v0, %lo(actor_kinds+0x8)($at)
    jr $ra
     sltiu $v0, $v0, 0x1

# @routine 80001934 ActorKindName
# WHAT IT DOES: Tells the name of a kind of actor.
# HOW: The table starts each kind with it.
# Entry: the kind, or -1. Exit: the name, spaces for -1.
.section .text.ActorKindName, "ax", @progbits
.globl ActorKindName
ActorKindName:
    li $v0, -0x1
    bne $a0, $v0, 1f
     sll $v0, $a0, 2
    lui $v0, %hi(actor_no_name)
    j 2f
     addiu $v0, $v0, %lo(actor_no_name)
1:
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $v1, %hi(actor_kinds)
    addiu $v1, $v1, %lo(actor_kinds)
    addu $v0, $v0, $v1
2:
    jr $ra
     nop

# @routine 80001970 ActorStopMotion
# WHAT IT DOES: Stops an actor's motion.
# HOW: Forgets the motion, the last one and all that were to follow.
# Entry: the actor. Exit: nothing.
.section .text.ActorStopMotion, "ax", @progbits
.globl ActorStopMotion
ActorStopMotion:
    li $v0, -0x1
    sh $v0, 0x14($a0)
    sh $v0, 0x16($a0)
    sh $v0, 0x3A($a0)
    sh $v0, 0x38($a0)
    jr $ra
     sh $v0, 0x8E($a0)

# @routine 8000198C ActorMakePlain
# WHAT IT DOES: Makes an actor in its first clothing, without a board and holding nothing.
# HOW: Hands on to ActorMake.
# Entry: the kind, the view. Exit: the actor.
.section .text.ActorMakePlain, "ax", @progbits
.globl ActorMakePlain
ActorMakePlain:
    addiu $sp, $sp, -0x20
    li $v0, -0x1
    addu $a2, $zero, $zero
    li $a3, -0x1
    sw $ra, 0x18($sp)
    sw $v0, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800019B8 ActorMake
# WHAT IT DOES: Makes an actor.
# HOW: Allocates the record and sets it up.
# Entry: the kind, the view, the clothing, the board, its colours, what it holds; -1 for none. Exit: the actor, or NULL.
.section .text.ActorMake, "ax", @progbits
.globl ActorMake
ActorMake:
    addiu $sp, $sp, -0x40
    sw $s2, 0x28($sp)
    lw $s2, 0x50($sp)
    sw $s3, 0x2C($sp)
    lw $s3, 0x54($sp)
    sw $s5, 0x34($sp)
    addu $s5, $a0, $zero
    sw $s6, 0x38($sp)
    addu $s6, $a1, $zero
    sw $s4, 0x30($sp)
    addu $s4, $a2, $zero
    sw $s1, 0x24($sp)
    addu $s1, $a3, $zero
    li $a0, 0x160
    sw $ra, 0x3C($sp)
    jal TaskGetBlock
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addu $a0, $s0, $zero
    sll $v0, $s1, 24
    sra $v0, $v0, 24
    sw $v0, 0x10($sp)
    sll $v0, $s2, 24
    sra $v0, $v0, 24
    sw $v0, 0x14($sp)
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    sll $a3, $s4, 24
    addu $a1, $s5, $zero
    addu $a2, $s6, $zero
    sra $a3, $a3, 24
    jal ActorOpen
     sw $v0, 0x18($sp)
1:
    addu $v0, $s0, $zero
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

# @routine 80001A6C ActorOpen
# WHAT IT DOES: Sets an actor up: loads its model, motions, board, what it holds, its faces and its shadow, and starts its own task.
# HOW: Always makes room for 32 parts. A kind without a model takes that of a rider in the wanted clothing; its motions are its own file or a rider's set. Parts 16 and 17 are the board and the held thing.
# Entry: the actor, the kind, the view, the clothing, the board, its colours, what it holds; -1 for none. Exit: nothing.
.section .text.ActorOpen, "ax", @progbits
.globl ActorOpen
ActorOpen:
    addiu $sp, $sp, -0x68
    sw $s2, 0x48($sp)
    addu $s2, $a0, $zero
    sw $s7, 0x5C($sp)
    addu $s7, $a1, $zero
    li $a0, 0x780
    sw $fp, 0x60($sp)
    addu $fp, $a3, $zero
    lbu $t0, 0x7B($sp)
    sll $v0, $s7, 2
    addu $v0, $v0, $s7
    sb $t0, 0x1F($sp)
    lbu $t0, 0x7F($sp)
    sll $v0, $v0, 2
    subu $v0, $v0, $s7
    sb $t0, 0x27($sp)
    lhu $t0, 0x82($sp)
    sll $v0, $v0, 2
    lui $v1, %hi(actor_kinds)
    addiu $v1, $v1, %lo(actor_kinds)
    sw $s3, 0x4C($sp)
    addu $s3, $v0, $v1
    sw $ra, 0x64($sp)
    sw $s6, 0x58($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    sw $a2, 0x14($sp)
    jal TaskGetBlock
     sh $t0, 0x2E($sp)
    addiu $a0, $s2, 0xF0
    sw $v0, 0x0($s2)
    li $v0, -0x1
    sh $s7, 0xC($s2)
    sh $v0, 0x14($s2)
    sh $v0, 0x16($s2)
    lbu $v1, 0x20($s3)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sh $v0, 0x3A($s2)
    sh $v0, 0x38($s2)
    sh $v0, 0x8E($s2)
    sb $zero, 0x89($s2)
    sw $zero, 0x40($s2)
    sw $zero, 0x44($s2)
    sw $zero, 0x48($s2)
    sb $zero, 0x95($s2)
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    jal memcpy
     sh $v1, 0xE($s2)
    li $v0, -0x1
    sw $v0, 0x110($s2)
    li $v0, 0xFF
    sb $v0, 0x96($s2)
    lhu $t0, 0x2E($sp)
    addu $s1, $zero, $zero
    addu $v1, $zero, $zero
    sb $zero, 0x97($s2)
    sh $t0, 0x4C($s2)
1:
    lw $v0, 0x0($s2)
    addiu $s1, $s1, 0x1
    addu $v0, $v1, $v0
    sw $zero, 0x2C($v0)
    sw $zero, 0x28($v0)
    sw $zero, 0x24($v0)
    sw $zero, 0x20($v0)
    slti $v0, $s1, 0x20
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x3C
    lw $a0, 0x8($s3)
    beq $a0, $zero, 3f
     li $v0, -0x1
    lw $a1, 0xC($s3)
    jal LoadPlain
     addu $s1, $zero, $zero
    lw $a0, 0x10($s3)
    lw $a1, 0x14($s3)
    lw $a2, 0x18($s3)
    jal LoadPacked
     addu $s6, $v0, $zero
    lb $v1, 0x20($s3)
    blez $v1, 5f
     addu $s5, $v0, $zero
    addu $s0, $zero, $zero
2:
    lw $v1, 0x0($s2)
    lw $v0, 0x1C($s3)
    sll $a0, $s1, 4
    addu $v1, $s0, $v1
    addu $v0, $v0, $a0
    sw $v0, 0x20($v1)
    lw $v0, 0x0($s2)
    addu $v0, $s0, $v0
    sw $s6, 0x24($v0)
    lw $v0, 0x0($s2)
    addu $v0, $s0, $v0
    sw $s5, 0x28($v0)
    lw $a0, 0x0($s2)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $a0, $s0, $a0
    lb $v0, 0x20($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x3C
    j 5f
     nop
3:
    lb $a0, 0x21($s3)
    beq $a0, $v0, 5f
     nop
    sll $s4, $fp, 24
    sra $s0, $s4, 24
    jal RiderModelsLoad
     addu $a1, $s0, $zero
    lb $a0, 0x21($s3)
    addu $s6, $v0, $zero
    jal RiderPicturesLoad
     addu $a1, $s0, $zero
    lb $v1, 0x20($s3)
    addu $s1, $zero, $zero
    blez $v1, 5f
     addu $s5, $v0, $zero
    addu $s0, $zero, $zero
4:
    lb $a0, 0x21($s3)
    jal RiderPlainListsFind
     sra $a1, $s4, 24
    lw $v1, 0x0($s2)
    sll $a0, $s1, 4
    addu $v0, $v0, $a0
    addu $v1, $s0, $v1
    sw $v0, 0x20($v1)
    lw $v0, 0x0($s2)
    addu $v0, $s0, $v0
    sw $s6, 0x24($v0)
    lw $v0, 0x0($s2)
    addu $v0, $s0, $v0
    sw $s5, 0x28($v0)
    lw $a0, 0x0($s2)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $a0, $s0, $a0
    lb $v0, 0x20($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 4b
     addiu $s0, $s0, 0x3C
5:
    lh $v0, 0x22($s3)
    beq $v0, $zero, 7f
     li $v0, -0x1
    lb $v1, 0x30($s3)
    bne $v1, $v0, 6f
     nop
    lw $a0, 0x24($s3)
    lw $a1, 0x28($s3)
    jal LoadPacked
     lw $a2, 0x2C($s3)
    j 8f
     li $a0, 0x980
6:
    jal SoundOnceFullLowEcho
     addu $a0, $zero, $zero
    j 10f
     nop
7:
    lb $a0, 0x30($s3)
    beql $a0, $v0, 9f
     sw $zero, 0x8($s2)
    jal RiderMotionsLoad
     nop
    li $a0, 0x980
8:
    jal TaskGetBlock
     sw $v0, 0x8($s2)
    j 10f
     sw $v0, 0x4($s2)
9:
    sw $zero, 0x4($s2)
10:
    lbu $t0, 0x1F($sp)
    li $s4, -0x1
    sll $v0, $t0, 24
    sra $s0, $v0, 24
    beq $s0, $s4, 11f
     nop
    jal BoardListsFind
     addu $a0, $s0, $zero
    lw $v1, 0x0($s2)
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x3E0($v1)
    lw $v1, 0x0($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x3E4($v1)
    lbu $t0, 0x27($sp)
    lw $v1, 0x0($s2)
    sll $a0, $t0, 24
    sra $a0, $a0, 24
    jal BoardPaintLoad
     sw $v0, 0x3E8($v1)
    lw $v1, 0x0($s2)
    sw $v0, 0x3EC($v1)
    lw $a0, 0x0($s2)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addiu $a0, $a0, 0x3C0
11:
    lhu $t0, 0x2E($sp)
    sll $v0, $t0, 16
    sra $v1, $v0, 16
    beq $v1, $s4, 12f
     nop
    lui $v0, %hi(held_kind_count)
    lw $v0, %lo(held_kind_count)($v0)
    slt $v0, $v1, $v0
    beq $v0, $zero, 12f
     sll $s0, $v1, 1
    addu $s0, $s0, $v1
    sll $s0, $s0, 3
    lui $v0, %hi(held_kinds)
    addiu $v0, $v0, %lo(held_kinds)
    addu $s0, $s0, $v0
    lw $v1, 0x0($s2)
    lw $v0, 0x14($s0)
    sw $v0, 0x41C($v1)
    lw $a0, 0x0($s0)
    jal LoadPlain
     lw $a1, 0x4($s0)
    lw $v1, 0x0($s2)
    sw $v0, 0x420($v1)
    lw $a0, 0x8($s0)
    lw $a1, 0xC($s0)
    jal LoadPacked
     lw $a2, 0x10($s0)
    lw $v1, 0x0($s2)
    sw $v0, 0x424($v1)
    lw $v0, 0x0($s2)
    sw $zero, 0x428($v0)
    lw $a0, 0x0($s2)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addiu $a0, $a0, 0x3FC
12:
    lw $a0, 0x40($s3)
    beq $a0, $zero, 13f
     addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    bnel $v0, $zero, 13f
     sw $s2, 0x0($v0)
13:
    jal TaskGetBlock
     li $a0, 0x3C
    sw $v0, 0x98($s2)
    sw $zero, 0xA0($s2)
    sw $zero, 0x2C($v0)
    sw $zero, 0x28($v0)
    sw $zero, 0x24($v0)
    li $v0, -0x1
    sb $v0, 0x94($s2)
    sw $zero, 0x9C($s2)
    lw $a0, 0x44($s3)
    beq $a0, $zero, 14f
     sll $v1, $fp, 24
    lb $v0, 0x48($s3)
    sra $v1, $v1, 24
    slt $v0, $v1, $v0
    beq $v0, $zero, 14f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $a0, $v0
    sw $v0, 0x9C($s2)
14:
    sll $s1, $s7, 16
    sra $s1, $s1, 16
    addu $a0, $s1, $zero
    sll $s0, $fp, 24
    sra $s0, $s0, 24
    addu $a1, $s0, $zero
    jal ActorFaceFile
     addu $a2, $zero, $zero
    addu $a0, $s1, $zero
    lw $v1, 0x98($s2)
    addu $a1, $s0, $zero
    li $a2, 0x1
    jal ActorFaceFile
     sw $v0, 0x24($v1)
    addu $a0, $s1, $zero
    lw $v1, 0x98($s2)
    addu $a1, $s0, $zero
    li $a2, 0x2
    jal ActorFaceFile
     sw $v0, 0x28($v1)
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    li $a2, 0x2
    jal ActorFaceFile
     sw $v0, 0xA0($s2)
    lw $v1, 0x98($s2)
    addiu $a0, $s2, 0x18
    sw $v0, 0x20($v1)
    lw $t0, 0x14($sp)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sw $t0, 0x10($s2)
    li $v0, 0x1
    sb $zero, 0x3C($s2)
    sb $v0, 0x3F($s2)
    sb $v0, 0x88($s2)
    sb $zero, 0x4E($s2)
    lbu $v0, 0x31($s3)
    addiu $a0, $s2, 0xA4
    addu $a1, $zero, $zero
    sb $zero, 0x3D($s2)
    jal SpriteOpen
     sb $v0, 0x4F($s2)
    jal FlashSheetLoad
     nop
    jal FlashCornersLoad
     sw $v0, 0x114($s2)
    addu $a0, $s2, $zero
    jal ActorLoadExtra
     sw $v0, 0x118($s2)
    lui $a0, 0x64                        # 0x00640000
    addiu $a0, $a0, 0x6850
    lui $a1, 0x64                        # 0x00640000
    addiu $a1, $a1, 0x6910
    li $a2, 0x238
    sw $v0, 0x11C($s2)
    sb $zero, 0x15C($s2)
    jal LoadPacked
     sw $zero, 0x158($s2)
    sw $v0, 0x120($s2)
    lw $v1, 0x120($s2)
    lui $v0, %hi(actor_flat_shadow_corners)
    addiu $v0, $v0, %lo(actor_flat_shadow_corners)
    sw $v0, 0x124($s2)
    li $v0, 0x50
    sb $v0, 0x13A($s2)
    sh $zero, 0x154($s2)
    sh $zero, 0x156($s2)
    sh $zero, 0x138($s2)
    sb $zero, 0x13B($s2)
    sw $v1, 0x134($s2)
    lw $ra, 0x64($sp)
    lw $fp, 0x60($sp)
    lw $s7, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80002014 ActorFree
# WHAT IT DOES: Ends an actor.
# HOW: Gives back all it holds and then the record.
# Entry: the actor. Exit: NULL, to be stored in its place.
.section .text.ActorFree, "ax", @progbits
.globl ActorFree
ActorFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ActorClose
     addu $s0, $a0, $zero
    jal BlockFree
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80002040 ActorClose
# WHAT IT DOES: Gives back all that an actor holds.
# HOW: Tells its own task to end and frees every file; all parts share the first one's.
# Entry: the actor or NULL. Exit: the actor.
.section .text.ActorClose, "ax", @progbits
.globl ActorClose
ActorClose:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    beq $s1, $zero, 1f
     sw $s0, 0x10($sp)
    lw $a0, 0x120($s1)
    li $v0, 0x1
    jal BlockFree
     sb $v0, 0x3C($s1)
    lw $a0, 0x11C($s1)
    jal BlockFree
     sw $v0, 0x120($s1)
    lw $a0, 0x118($s1)
    jal FlashCornersFree
     sw $v0, 0x11C($s1)
    lw $a0, 0x114($s1)
    jal FlashSheetFree
     sw $v0, 0x118($s1)
    addiu $a0, $s1, 0xA4
    jal SpriteClose
     sw $v0, 0x114($s1)
    lw $s0, 0x98($s1)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    jal BlockFree
     lw $a0, 0x98($s1)
    lw $s0, 0x0($s1)
    sw $v0, 0x98($s1)
    jal BlockFree
     lw $a0, 0x420($s0)
    lw $a0, 0x424($s0)
    jal BlockFree
     sw $v0, 0x420($s0)
    sw $v0, 0x424($s0)
    lw $s0, 0x0($s1)
    jal BlockFree
     lw $a0, 0x3E4($s0)
    lw $a0, 0x3E8($s0)
    jal BlockFree
     sw $v0, 0x3E4($s0)
    lw $a0, 0x3EC($s0)
    jal BlockFree
     sw $v0, 0x3E8($s0)
    sw $v0, 0x3EC($s0)
    jal BlockFree
     lw $a0, 0x4($s1)
    lw $a0, 0x8($s1)
    jal BlockFree
     sw $v0, 0x4($s1)
    lw $v1, 0x0($s1)
    sw $v0, 0x8($s1)
    jal BlockFree
     lw $a0, 0x24($v1)
    lw $v1, 0x0($s1)
    sw $v0, 0x24($v1)
    lw $v0, 0x0($s1)
    jal BlockFree
     lw $a0, 0x28($v0)
    lw $v1, 0x0($s1)
    sw $v0, 0x28($v1)
    jal BlockFree
     lw $a0, 0x0($s1)
    sw $v0, 0x0($s1)
    j 2f
     addu $v0, $s1, $zero
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80002170 ActorDrawPart
# WHAT IT DOES: Draws one part of an actor. Nothing is known to reach it.
# HOW: Asks for it in the actor's view, if there is such a part.
# Entry: the actor, the part. Exit: nothing.
.section .text.ActorDrawPart, "ax", @progbits
.globl ActorDrawPart
ActorDrawPart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lh $v0, 0xE($a0)
    sll $a1, $a1, 16
    sra $a2, $a1, 16
    slt $v0, $a2, $v0
    beq $v0, $zero, 1f
     sll $a1, $a2, 4
    lw $v0, 0x10($a0)
    subu $a1, $a1, $a2
    lw $v1, 0x0($a0)
    lhu $a0, 0x16($v0)
    sll $a1, $a1, 2
    jal ModelShow
     addu $a1, $v1, $a1
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800021B8 ActorPlay
# WHAT IT DOES: Gives an actor a motion that goes on for ever.
# HOW: Hands on to ActorPlayChain with nothing before or after it.
# Entry: the actor, the motion. Exit: nothing.
.section .text.ActorPlay, "ax", @progbits
.globl ActorPlay
ActorPlay:
    addiu $sp, $sp, -0x20
    li $v0, -0x1
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    li $a2, -0x1
    li $a3, -0x1
    sw $ra, 0x18($sp)
    jal ActorPlayChain
     sw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800021E8 ActorPlayThen
# WHAT IT DOES: Gives an actor a motion for some times, and another to go on with.
# HOW: Hands on to ActorPlayChain.
# Entry: the actor, the motion, the next, how often. Exit: nothing.
.section .text.ActorPlayThen, "ax", @progbits
.globl ActorPlayThen
ActorPlayThen:
    addiu $sp, $sp, -0x20
    li $v0, -0x1
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sll $a3, $a3, 24
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sra $a3, $a3, 24
    sw $ra, 0x18($sp)
    jal ActorPlayChain
     sw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80002220 ActorPlayChain
# WHAT IT DOES: Gives an actor a motion with one that leads into it and one that follows.
# HOW: Hands on to ActorStartMotion with the mark set.
# Entry: the actor, the motion, the next, how often, the way into it. Exit: nothing.
.section .text.ActorPlayChain, "ax", @progbits
.globl ActorPlayChain
ActorPlayChain:
    addiu $sp, $sp, -0x20
    lh $v1, 0x32($sp)
    li $v0, 0x1
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sll $a3, $a3, 24
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sra $a3, $a3, 24
    sw $ra, 0x18($sp)
    sw $v0, 0x14($sp)
    jal ActorStartMotion
     sw $v1, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80002260 ActorStartMotion
# WHAT IT DOES: Starts a motion, unless it is the one the actor is in.
# HOW: A motion the actor does not have becomes the first one, or none. With a way into it that one is played first, which counts as one time more. Sets every part's joint to the first key and steps once.
# Entry: the actor, the motion, the next, how often (-1 for ever), the way into it, what goes into the second flag. Exit: nothing.
.section .text.ActorStartMotion, "ax", @progbits
.globl ActorStartMotion
ActorStartMotion:
    addiu $sp, $sp, -0x38
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    lw $t3, 0x48($sp)
    lw $a0, 0x4C($sp)
    addu $t1, $a2, $zero
    addu $t4, $a1, $zero
    sw $ra, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lbu $v0, 0x89($s2)
    lh $v1, 0xC($s2)
    addu $t5, $a3, $zero
    addu $t2, $t3, $zero
    andi $t0, $v0, 0xFD
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(actor_kinds)
    addiu $v1, $v1, %lo(actor_kinds)
    addu $v1, $v0, $v1
    sll $a0, $a0, 24
    beq $a0, $zero, 1f
     sb $t0, 0x89($s2)
    ori $v0, $t0, 0x2
    sb $v0, 0x89($s2)
1:
    lw $v0, 0x8($s2)
    beq $v0, $zero, 11f
     sll $v0, $a1, 16
    lh $v1, 0x22($v1)
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    subu $v0, $zero, $v0
    and $a1, $a1, $v0
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     addu $t0, $a1, $zero
    li $t1, -0x1
2:
    sll $v0, $t3, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    beql $v0, $zero, 3f
     li $t2, -0x1
3:
    lh $v0, 0x3A($s2)
    li $a0, -0x1
    bnel $v0, $a0, 4f
     addu $t4, $t2, $zero
4:
    lh $v1, 0x16($s2)
    sll $v0, $t4, 16
    sra $v0, $v0, 16
    xor $v1, $v1, $v0
    sltu $v1, $zero, $v1
    sll $v0, $t2, 16
    sra $v0, $v0, 16
    nor $v0, $zero, $v0
    sltu $v0, $zero, $v0
    or $v1, $v1, $v0
    beq $v1, $zero, 11f
     nop
    lhu $v0, 0x16($s2)
    sb $zero, 0x95($s2)
    sh $zero, 0x8C($s2)
    sh $t0, 0x16($s2)
    sh $v0, 0x14($s2)
    sll $v0, $a3, 24
    sra $v0, $v0, 24
    bnel $v0, $a0, 5f
     sh $t1, 0x38($s2)
    sll $v1, $a1, 16
    sra $v1, $v1, 16
    sll $v0, $t1, 16
    sra $v0, $v0, 16
    bnel $v1, $v0, 5f
     sh $t1, 0x38($s2)
    li $v0, -0x1
    sh $v0, 0x38($s2)
    j 6f
     sh $v0, 0x8E($s2)
5:
    sh $t1, 0x8E($s2)
6:
    sh $t2, 0x3A($s2)
    lh $v0, 0x3A($s2)
    li $a0, -0x1
    sb $t5, 0x3E($s2)
    bne $v0, $a0, 7f
     sw $zero, 0x90($s2)
    j 8f
     addu $a1, $t0, $zero
7:
    lb $v0, 0x3E($s2)
    addu $a1, $t2, $zero
    beq $v0, $a0, 8f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x1
    sb $v0, 0x3E($s2)
8:
    lw $a0, 0x8($s2)
    sll $s1, $a1, 16
    sra $a1, $s1, 16
    jal MotionBoneCount
     addu $s0, $zero, $zero
    addu $s3, $v0, $zero
    blez $s3, 10f
     nop
    addu $s4, $s1, $zero
    addu $s1, $zero, $zero
9:
    lw $a0, 0x8($s2)
    sra $a1, $s4, 16
    sll $a2, $s0, 16
    lw $a3, 0x4($s2)
    addiu $s0, $s0, 0x1
    sra $a2, $a2, 16
    jal MotionStart
     addu $a3, $a3, $s1
    slt $v0, $s0, $s3
    bne $v0, $zero, 9b
     addiu $s1, $s1, 0x4C
10:
    jal ActorStep
     addu $a0, $s2, $zero
11:
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80002468 ActorStep
# WHAT IT DOES: Moves an actor on by a frame.
# HOW: Hands on to ActorStepShare.
# Entry: the actor. Exit: how many rounds the motion has made if one just ended, or 0.
.section .text.ActorStep, "ax", @progbits
.globl ActorStep
ActorStep:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorStepShare
     li $a1, -0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80002484 ActorStepShare
# WHAT IT DOES: Moves an actor on by a frame, or part of the way to the motion's first key.
# HOW: Steps every joint and notes which are at the end. When all are, the motion has made a round: it counts down and the next one starts. A motion that leads into another is played in its place until then. The end of one part marks those behind it too.
# Entry: the actor, -1 for a frame or the share of the way out of 512. Exit: how many rounds the motion has made if one just ended, or 0.
.section .text.ActorStepShare, "ax", @progbits
.globl ActorStepShare
ActorStepShare:
    addiu $sp, $sp, -0x80
    sw $s1, 0x5C($sp)
    addu $s1, $a0, $zero
    addiu $a0, $sp, 0x10
    sw $s5, 0x6C($sp)
    addu $s5, $a1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $ra, 0x7C($sp)
    sw $fp, 0x78($sp)
    sw $s7, 0x74($sp)
    sw $s6, 0x70($sp)
    sw $s4, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s2, 0x60($sp)
    jal memcpy
     sw $s0, 0x58($sp)
    addu $s7, $zero, $zero
    addu $s4, $zero, $zero
    lw $v0, 0x8($s1)
    lhu $a1, 0x16($s1)
    beq $v0, $zero, 1f
     addu $s6, $zero, $zero
    sll $v0, $a1, 16
    sra $v0, $v0, 16
    li $a0, -0x1
    bne $v0, $a0, 2f
     nop
1:
    j 18f
     addu $v0, $zero, $zero
2:
    lhu $v0, 0x8C($s1)
    lb $v1, 0x3E($s1)
    addiu $v0, $v0, 0x1
    beq $v1, $zero, 9f
     sh $v0, 0x8C($s1)
    lh $v0, 0x3A($s1)
    beq $v0, $a0, 3f
     addu $v1, $v0, $zero
    j 4f
     addu $a1, $v1, $zero
3:
    lhu $a1, 0x16($s1)
4:
    lw $a0, 0x8($s1)
    sll $s2, $a1, 16
    jal MotionBoneCount
     sra $a1, $s2, 16
    addu $s3, $v0, $zero
    slti $v0, $s3, 0x20
    beql $v0, $zero, 5f
     li $s3, 0x1F
5:
    sll $v0, $s5, 16
    sra $v0, $v0, 16
    li $v1, -0x1
    bne $v0, $v1, 7f
     nop
    blez $s3, 11f
     addu $s0, $zero, $zero
    addu $s5, $s2, $zero
    li $fp, 0x1
    addu $s2, $zero, $zero
6:
    lw $a0, 0x8($s1)
    sra $a1, $s5, 16
    lw $a3, 0x4($s1)
    sll $a2, $s0, 16
    sra $a2, $a2, 16
    jal MotionStepRepeat
     addu $a3, $a3, $s2
    or $s4, $s4, $v0
    sllv $v0, $fp, $s0
    or $s6, $s6, $v0
    lw $v0, 0x90($s1)
    sllv $v1, $s4, $s0
    addiu $s0, $s0, 0x1
    or $v0, $v0, $v1
    sw $v0, 0x90($s1)
    slt $v0, $s0, $s3
    bne $v0, $zero, 6b
     addiu $s2, $s2, 0x4C
    j 11f
     nop
7:
    blez $s3, 11f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
8:
    lw $a0, 0x4($s1)
    andi $a1, $s5, 0xFFFF
    addiu $s0, $s0, 0x1
    jal MotionPart
     addu $a0, $a0, $s2
    slt $v0, $s0, $s3
    bne $v0, $zero, 8b
     addiu $s2, $s2, 0x4C
    j 11f
     nop
9:
    lh $v0, 0x38($s1)
    beq $v0, $a0, 11f
     nop
    lhu $v0, 0x38($s1)
    lw $a0, 0x8($s1)
    lhu $v1, 0x16($s1)
    sh $v0, 0x16($s1)
    lh $a1, 0x16($s1)
    addu $s0, $zero, $zero
    li $v0, -0x1
    sb $v0, 0x3E($s1)
    li $v0, -0x1
    sh $v0, 0x38($s1)
    jal MotionBoneCount
     sh $v1, 0x14($s1)
    addu $s3, $v0, $zero
    slt $v0, $s7, $s3
    beq $v0, $zero, 11f
     nop
    addu $s2, $zero, $zero
10:
    lw $a0, 0x8($s1)
    lh $a1, 0x16($s1)
    sll $a2, $s0, 16
    lw $a3, 0x4($s1)
    sra $a2, $a2, 16
    addiu $s0, $s0, 0x1
    jal MotionStart
     addu $a3, $a3, $s2
    slt $v0, $s0, $s3
    bne $v0, $zero, 10b
     addiu $s2, $s2, 0x4C
11:
    lw $v0, 0x90($s1)
    and $v0, $v0, $s6
    bne $v0, $s6, 12f
     nop
    li $s7, 0x1
    sw $zero, 0x90($s1)
12:
    beql $s7, $zero, 18f
     addu $v0, $s7, $zero
    lbu $v0, 0x95($s1)
    lb $a0, 0x3E($s1)
    addiu $v0, $v0, 0x1
    sll $v1, $v0, 24
    sra $s7, $v1, 24
    sb $v0, 0x95($s1)
    blez $a0, 13f
     addu $v0, $a0, $zero
    addiu $v0, $v0, -0x1
    sb $v0, 0x3E($s1)
13:
    lh $a0, 0x16($s1)
    lh $v1, 0x8E($s1)
    li $v0, -0x1
    beq $a0, $v1, 15f
     sh $v0, 0x3A($s1)
    lh $v0, 0x14($s1)
    beq $a0, $v0, 14f
     nop
    lhu $v0, 0x8C($s1)
    sh $v0, 0x8A($s1)
14:
    lh $v1, 0x16($s1)
    lh $v0, 0x8E($s1)
    bnel $v1, $v0, 17f
     sh $zero, 0x8C($s1)
15:
    lh $v1, 0x16($s1)
    lh $v0, 0x14($s1)
    bnel $v1, $v0, 17f
     sh $zero, 0x8C($s1)
    lh $v1, 0x8C($s1)
    lh $v0, 0x8A($s1)
    beq $v0, $v1, 16f
     addu $a0, $v1, $zero
    sh $a0, 0x8A($s1)
16:
    sh $zero, 0x8C($s1)
17:
    addu $v0, $s7, $zero
18:
    lw $ra, 0x7C($sp)
    lw $fp, 0x78($sp)
    lw $s7, 0x74($sp)
    lw $s6, 0x70($sp)
    lw $s5, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80002750 ActorDraw
# WHAT IT DOES: Draws an actor: its parts, its face and its shadow.
# HOW: Hangs each part on its parent as the motion's list says; without a motion all lie where the actor is. The head takes the face that is set, the held thing is left out unless shown. The shadow is a picture at a height of its own, or ActorShadowDraw draws it in the view.
# Entry: the actor. Exit: nothing.
.section .text.ActorDraw, "ax", @progbits
.globl ActorDraw
ActorDraw:
    addiu $sp, $sp, -0x60
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0xF0
    sw $ra, 0x5C($sp)
    sw $s6, 0x58($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    lh $v0, 0xC($s0)
    addiu $a1, $s0, 0x18
    addiu $a2, $sp, 0x10
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    lui $v0, %hi(actor_kinds)
    addiu $v0, $v0, %lo(actor_kinds)
    jal XformJoin
     addu $s6, $v1, $v0
    lw $a0, 0x8($s0)
    beq $a0, $zero, 5f
     li $v0, -0x1
    lh $a1, 0x16($s0)
    beq $a1, $v0, 23f
     nop
    jal MotionLinksFind
     nop
    lw $a0, 0x8($s0)
    lh $a1, 0x16($s0)
    jal MotionBoneCount
     addu $s1, $v0, $zero
    addu $s3, $v0, $zero
    slti $v0, $s3, 0x20
    beql $v0, $zero, 1f
     li $s3, 0x1F
1:
    blez $s3, 7f
     addu $s2, $zero, $zero
    li $s4, 0xFF
2:
    lbu $a2, 0x1($s1)
    bne $a2, $s4, 3f
     sll $a1, $a2, 4
    lbu $v1, 0x0($s1)
    addiu $a1, $sp, 0x10
    lw $a0, 0x4($s0)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $a0, $a0, $v0
    addiu $a0, $a0, 0x20
    sll $a2, $v1, 4
    lw $v0, 0x0($s0)
    subu $a2, $a2, $v1
    j 4f
     sll $a2, $a2, 2
3:
    lbu $v1, 0x0($s1)
    lw $a0, 0x4($s0)
    subu $a1, $a1, $a2
    sll $a1, $a1, 2
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $a0, $a0, $v0
    addiu $a0, $a0, 0x20
    lw $v0, 0x0($s0)
    sll $a2, $v1, 4
    subu $a2, $a2, $v1
    sll $a2, $a2, 2
    addu $a1, $v0, $a1
4:
    jal XformJoin
     addu $a2, $v0, $a2
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $s3
    bne $v0, $zero, 2b
     addiu $s1, $s1, 0x2
    j 7f
     nop
5:
    li $s3, 0x20
    addu $s2, $zero, $zero
    addu $s1, $zero, $zero
6:
    lw $a0, 0x0($s0)
    addiu $a1, $sp, 0x10
    li $a2, 0x20
    jal memcpy
     addu $a0, $s1, $a0
    lw $v1, 0x0($s0)
    lw $a0, 0x44($s0)
    addu $v1, $s1, $v1
    lw $v0, 0x18($v1)
    addiu $s2, $s2, 0x1
    addu $v0, $v0, $a0
    sw $v0, 0x18($v1)
    slt $v0, $s2, $s3
    bne $v0, $zero, 6b
     addiu $s1, $s1, 0x3C
7:
    lb $v0, 0x88($s0)
    beq $v0, $zero, 23f
     nop
    lb $v0, 0x3F($s0)
    beq $v0, $zero, 23f
     nop
    blez $s3, 16f
     addu $s2, $zero, $zero
    li $s5, 0x1
    addu $s4, $zero, $zero
8:
    lw $v0, 0x0($s0)
    addu $a1, $v0, $s4
    lw $v0, 0x20($a1)
    beq $v0, $zero, 13f
     li $s1, 0x1
    li $v0, 0x8
    beq $s2, $v0, 9f
     li $v0, 0x11
    bne $s2, $v0, 10f
     nop
    lb $v0, 0x4E($s0)
    j 10f
     sltu $s1, $zero, $v0
9:
    lb $v1, 0x94($s0)
    li $v0, -0x1
    beq $v1, $v0, 10f
     nop
    lw $v0, 0x9C($s0)
    beq $v0, $zero, 10f
     sll $v1, $v1, 4
    lw $v0, 0xA0($s0)
    lw $a0, 0x98($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x20($a0)
    lw $a0, 0x98($s0)
    jal memcpy
     li $a2, 0x20
    lw $a1, 0x98($s0)
10:
    beq $s1, $zero, 13f
     sllv $v1, $s5, $s2
    lw $v0, 0x110($s0)
    and $v0, $v0, $v1
    beql $v0, $zero, 14f
     addiu $s4, $s4, 0x3C
    lb $v0, 0x49($s6)
    beq $v0, $zero, 11f
     nop
    beq $v0, $s5, 12f
     nop
11:
    lw $v0, 0x10($s0)
    lhu $a0, 0x16($v0)
    jal ModelShow
     addiu $s4, $s4, 0x3C
    j 15f
     addiu $s2, $s2, 0x1
12:
    lbu $v0, 0x96($s0)
    sb $v0, 0x3B($a1)
    lw $v0, 0x10($s0)
    jal FadedModelShow
     lhu $a0, 0x16($v0)
13:
    addiu $s4, $s4, 0x3C
14:
    addiu $s2, $s2, 0x1
15:
    slt $v0, $s2, $s3
    bne $v0, $zero, 8b
     nop
16:
    lb $v0, 0x97($s0)
    bne $v0, $zero, 23f
     nop
    lb $v0, 0x15C($s0)
    beq $v0, $zero, 22f
     lui $v1, 0x6666                      # 0x66666667
    lb $v0, 0x4F($s0)
    ori $v1, $v1, 0x6667
    sll $v0, $v0, 13
    mult $v0, $v1
    lw $a0, 0x0($s0)
    sra $v0, $v0, 31
    mfhi $t0
    sra $v1, $t0, 1
    nop
    beq $a0, $zero, 17f
     subu $s2, $v1, $v0
    jal ActorHasBoard
     addu $a0, $s0, $zero
    bne $v0, $zero, 18f
     addiu $a0, $s0, 0x128
    lw $a1, 0x0($s0)
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x14
    lw $v0, 0x0($s0)
    lh $a0, 0x0($v0)
    lh $a1, 0x6($v0)
    jal LengthOfLine
     lh $a2, 0xC($v0)
    lw $v1, 0x0($s0)
    lh $a0, 0x4($v1)
    lh $a1, 0xA($v1)
    j 19f
     lh $a2, 0x10($v1)
17:
    addiu $a0, $s0, 0x128
18:
    addiu $a1, $s0, 0x2C
    jal memcpy
     li $a2, 0xC
    lh $a0, 0x18($s0)
    lh $a1, 0x1E($s0)
    jal LengthOfLine
     lh $a2, 0x24($s0)
    lh $a0, 0x1C($s0)
    lh $a1, 0x22($s0)
    lh $a2, 0x28($s0)
19:
    jal LengthOfLine
     addu $s1, $v0, $zero
    addu $a0, $v0, $zero
    mult $s1, $s2
    mflo $v1
    lw $v0, 0x158($s0)
    nop
    bgez $v1, 20f
     sw $v0, 0x12C($s0)
    addiu $v1, $v1, 0x1FFF
20:
    nop
    mult $a0, $s2
    mflo $a0
    sra $v0, $v1, 13
    nop
    bgez $a0, 21f
     sw $v0, 0x14C($s0)
    addiu $a0, $a0, 0x1FFF
21:
    lw $v1, 0x10($s0)
    sra $v0, $a0, 13
    sw $v0, 0x150($s0)
    lhu $a0, 0x16($v1)
    jal BillboardAddFaded
     addiu $a1, $s0, 0x124
    j 23f
     nop
22:
    lw $v0, 0x10($s0)
    li $a1, 0x1
    lhu $a0, 0x16($v0)
    lui $a2, %hi(ActorShadowDraw)
    addiu $a2, $a2, %lo(ActorShadowDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
23:
    lw $ra, 0x5C($sp)
    lw $s6, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80002B50 ActorDrawModel
# WHAT IT DOES: Draws a model that belongs to an actor.
# HOW: Asks for it in the actor's view, if the actor is seen.
# Entry: the actor or NULL, the model. Exit: nothing.
.section .text.ActorDrawModel, "ax", @progbits
.globl ActorDrawModel
ActorDrawModel:
    addiu $sp, $sp, -0x18
    beq $a0, $zero, 1f
     sw $ra, 0x10($sp)
    lb $v0, 0x88($a0)
    beq $v0, $zero, 1f
     nop
    lb $v0, 0x3F($a0)
    beq $v0, $zero, 1f
     nop
    lw $v0, 0x10($a0)
    jal ModelShow
     lhu $a0, 0x16($v0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80002B8C ActorBoardlessNumberFirst
# WHAT IT DOES: Tells a number for an actor that takes a rider's model and has no board; what it stands for is not known. Nothing is known to reach it.
# HOW: Asks for both.
# Entry: the actor. Exit: 0x90, or 0 for any other.
.section .text.ActorBoardlessNumberFirst, "ax", @progbits
.globl ActorBoardlessNumberFirst
ActorBoardlessNumberFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal ActorKindUsesRider
     lh $a0, 0xC($s0)
    beq $v0, $zero, 1f
     addu $v0, $zero, $zero
    jal ActorHasBoard
     addu $a0, $s0, $zero
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    li $v0, 0x90
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80002BD0 ActorBoardlessNumberSecond
# WHAT IT DOES: Tells the number that goes with that of ActorBoardlessNumberFirst. Nothing is known to reach it.
# HOW: Asks for the same.
# Entry: the actor. Exit: 0x90, or 8 for any other.
.section .text.ActorBoardlessNumberSecond, "ax", @progbits
.globl ActorBoardlessNumberSecond
ActorBoardlessNumberSecond:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal ActorKindUsesRider
     lh $a0, 0xC($s0)
    beq $v0, $zero, 1f
     li $v0, 0x8
    jal ActorHasBoard
     addu $a0, $s0, $zero
    bne $v0, $zero, 1f
     li $v0, 0x8
    li $v0, 0x90
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80002C14 PictureInfoFill
# WHAT IT DOES: Notes a picture of a file in a record: its dots, colours and size. Nothing is known to reach it.
# HOW: Looks it up and copies the four.
# Entry: the record, the file, the picture. Exit: nothing.
.section .text.PictureInfoFill, "ax", @progbits
.globl PictureInfoFill
PictureInfoFill:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    addu $a0, $a1, $zero
    andi $a1, $a2, 0xFFFF
    sw $ra, 0x24($sp)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lw $v0, 0x10($sp)
    sw $v0, 0x24($s0)
    lw $v0, 0x14($sp)
    sw $v0, 0x28($s0)
    lhu $v0, 0x18($sp)
    sb $v0, 0x2C($s0)
    lhu $v0, 0x1A($sp)
    sb $v0, 0x2D($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
