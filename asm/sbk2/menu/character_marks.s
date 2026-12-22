# The screen where the players choose who they ride as: what it shows beside the
# scene itself. Each player's mark on the rider he points at, the riders, the
# background and the small signs.

.set noreorder
.set noat
.set nomacro

# @routine 830B00C0 CharacterMarksRank
# WHAT IT DOES: Gives the players who point at the same rider their turns, so that their marks lie beside one another.
# HOW: For each player the ones at his rider are gathered and put in the order of the turns they had; then they are counted anew from 1.
# Entry: nothing. Exit: nothing; ChoiceScene.rank.
.section .text.CharacterMarksRank, "ax", @progbits
.globl CharacterMarksRank
CharacterMarksRank:
    addiu $sp, $sp, -0x40
    sw $ra, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $t8, 0x8($v1)
    addu $t6, $zero, $zero
    andi $v1, $t8, 0xFF
    beq $v1, $zero, 12f
     addu $t4, $v0, $zero
    addiu $t5, $sp, 0x10
    li $t9, 0x63
    addu $t7, $t4, $zero
1:
    addu $t1, $zero, $zero
    beq $v1, $zero, 4f
     addu $a2, $zero, $zero
    addu $t2, $t7, $zero
    andi $t0, $t8, 0xFF
    addu $a3, $t5, $zero
    addu $a1, $t4, $zero
    addu $a0, $t5, $zero
2:
    lhu $v1, 0x592($t2)
    lhu $v0, 0x592($a1)
    bnel $v1, $v0, 3f
     sb $t9, 0x0($a3)
    sb $a2, 0x0($a0)
    addiu $a0, $a0, 0x1
    addiu $t1, $t1, 0x1
3:
    addiu $a3, $a3, 0x1
    addiu $a1, $a1, 0x2
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $t0
    bne $v0, $zero, 2b
     addu $s0, $t1, $zero
4:
    andi $v1, $s0, 0xFF
    addiu $v0, $v1, -0x1
    blez $v0, 9f
     addu $a2, $zero, $zero
    addiu $t1, $a2, 0x1
5:
    slt $v0, $t1, $v1
    beql $v0, $zero, 8f
     addiu $a2, $a2, 0x1
    addu $t2, $t5, $a2
    andi $t3, $s0, 0xFF
    addu $a1, $t1, $t5
6:
    lbu $a3, 0x0($t2)
    lbu $t0, 0x0($a1)
    addu $v0, $a3, $t4
    addu $v1, $t0, $t4
    lbu $a0, 0x5A2($v0)
    lbu $v0, 0x5A2($v1)
    sltu $v0, $v0, $a0
    beq $v0, $zero, 7f
     addiu $t1, $t1, 0x1
    sb $a3, 0x0($a1)
    sb $t0, 0x0($t2)
7:
    slt $v0, $t1, $t3
    bne $v0, $zero, 6b
     addiu $a1, $a1, 0x1
    addiu $a2, $a2, 0x1
8:
    andi $v1, $s0, 0xFF
    addiu $v0, $v1, -0x1
    slt $v0, $a2, $v0
    bnel $v0, $zero, 5b
     addiu $t1, $a2, 0x1
9:
    andi $a0, $s0, 0xFF
    blez $a0, 11f
     addu $a2, $zero, $zero
10:
    addu $v0, $t5, $a2
    lbu $v1, 0x0($v0)
    addiu $v0, $a2, 0x1
    addu $a2, $v0, $zero
    slt $v0, $a2, $a0
    addu $v1, $t4, $v1
    bne $v0, $zero, 10b
     sb $a2, 0x5A2($v1)
11:
    addiu $t6, $t6, 0x1
    andi $v1, $t8, 0xFF
    slt $v0, $t6, $v1
    bne $v0, $zero, 1b
     addiu $t7, $t7, 0x2
12:
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 830B0218 CharacterMarkPlace
# WHAT IT DOES: Puts a player's mark at the rider he points at.
# HOW: The marks at one rider lie two by two; of three the last lies one lower. The picture shows whose mark it is.
# Entry: the mark, the player. Exit: nothing; its place and picture.
.section .text.CharacterMarkPlace, "ax", @progbits
.globl CharacterMarkPlace
CharacterMarkPlace:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x24($sp)
    sw $ra, 0x28($sp)
    jal SceneMemory
     addu $s1, $a1, $zero
    addu $t0, $v0, $zero
    andi $v1, $s1, 0xFF
    sll $v0, $v1, 1
    addu $a0, $v0, $t0
    lhu $v0, 0x592($a0)
    sll $v0, $v0, 2
    lui $at, %hi(character_mark_places)
    addu $at, $at, $v0
    lhu $v0, %lo(character_mark_places)($at)
    sh $v0, 0x0($s0)
    lhu $v0, 0x592($a0)
    sll $v0, $v0, 2
    lui $at, %hi(character_mark_places+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(character_mark_places+0x2)($at)
    addu $v1, $t0, $v1
    sh $v0, 0x2($s0)
    lbu $v0, 0x5A2($v1)
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 1f
     nop
    lhu $v0, 0x0($s0)
    addiu $v0, $v0, 0x10
    sh $v0, 0x0($s0)
1:
    lbu $v0, 0x5A2($v1)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 2f
     nop
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, 0x10
    sh $v0, 0x2($s0)
2:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addu $a1, $zero, $zero
    blez $v0, 5f
     addu $v1, $zero, $zero
    lhu $a3, 0x592($a0)
    addu $a2, $v0, $zero
    addu $a0, $t0, $zero
3:
    lhu $v0, 0x592($a0)
    beql $a3, $v0, 4f
     addiu $a1, $a1, 0x1
4:
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a2
    bne $v0, $zero, 3b
     addiu $a0, $a0, 0x2
5:
    andi $v0, $s1, 0xFF
    addu $a0, $t0, $v0
    lbu $v1, 0x5A2($a0)
    andi $v0, $a1, 0xFF
    xori $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    xori $v1, $v1, 0x3
    sltiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 6f
     addiu $a1, $a1, -0x1
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, 0x10
    sh $v0, 0x2($s0)
6:
    lbu $v1, 0x5A2($a0)
    andi $v0, $a1, 0xFF
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    lui $at, %hi(character_mark_pictures)
    addu $at, $at, $v0
    lhu $v0, %lo(character_mark_pictures)($at)
    andi $v1, $s1, 0xFF
    addu $v0, $v0, $v1
    sh $v0, 0x8($s0)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 830B0368 CharacterModelStart
# WHAT IT DOES: Makes one of the riders to be chosen, at his place in the row.
# HOW: Of the hidden riders one is not there at all until he is found, and two are a dark shape. Everybody looks to the middle of the screen;
#   some places and sizes are set right by hand.
# Entry: the task, with the rider's number. Exit: nothing.
.section .text.CharacterModelStart, "ax", @progbits
.globl CharacterModelStart
CharacterModelStart:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lhu $v1, 0x24($s0)
    addiu $a0, $v1, 0x32
    lhu $v1, 0x24($s0)
    addu $a1, $v0, $zero
    li $v0, 0x6
    bne $v1, $v0, 1f
     sb $zero, 0x28($s0)
    lb $v1, 0x5B2($a1)
    li $v0, -0x1
    bne $v1, $v0, 1f
     li $v0, 0x2
    sb $v0, 0x28($s0)
1:
    lhu $v1, 0x24($s0)
    li $v0, 0x7
    bne $v1, $v0, 3f
     li $v0, 0x8
    lb $v1, 0x5AE($a1)
    li $v0, -0x1
    bne $v1, $v0, 2f
     li $v0, 0x1
    sb $v0, 0x28($s0)
    li $a0, 0xF
2:
    lhu $v1, 0x24($s0)
    li $v0, 0x8
3:
    bne $v1, $v0, 4f
     li $v0, -0x1
    lb $v1, 0x5AD($a1)
    bne $v1, $v0, 4f
     li $v0, 0x1
    sb $v0, 0x28($s0)
    li $a0, 0xF
4:
    jal ActorMakePlain
     andi $a0, $a0, 0xFFFF
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x0($s0)
    lhu $v0, 0x24($s0)
    lhu $v1, 0x24($s0)
    sll $v0, $v0, 2
    lui $at, %hi(character_places)
    addu $at, $at, $v0
    lh $v0, %lo(character_places)($at)
    sll $v1, $v1, 2
    sll $v0, $v0, 16
    sw $v0, 0x18($s0)
    lui $v0, %hi(character_places+0x2)
    addu $v0, $v0, $v1
    lh $v0, %lo(character_places+0x2)($v0)
    lui $v1, 0xFF90                      # 0xFF900000
    sll $v0, $v0, 16
    bne $v0, $v1, 5f
     sw $v0, 0x20($s0)
    lui $v0, 0xFFE8                      # 0xFFE80000
    sw $v0, 0x1C($s0)
5:
    lw $a0, 0x18($s0)
    jal DirectionOfLine
     lw $a1, 0x20($s0)
    addu $a0, $s1, $zero
    jal TurnY
     andi $a1, $v0, 0xFFFF
    lbu $v1, 0x28($s0)
    li $v0, 0x2
    beq $v1, $v0, 6f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetShadowHeight
     lw $a1, 0x1C($s0)
    jal ActorUseFlatShadow
     lw $a0, 0x0($s0)
6:
    lhu $v1, 0x24($s0)
    bne $v1, $zero, 7f
     li $v0, 0x4
    addu $a0, $s1, $zero
    jal TurnX
     li $a1, 0x100
    j 10f
     nop
7:
    bnel $v1, $v0, 8f
     li $v0, 0x7
    lw $v0, 0x20($s0)
    j 9f
     addiu $v0, $v0, -0x10
8:
    bne $v1, $v0, 10f
     nop
    lbu $v0, 0x28($s0)
    bne $v0, $zero, 11f
     li $v0, 0x90
    lw $v0, 0x20($s0)
    lui $v1, 0x4                         # 0x00040000
    addu $v0, $v0, $v1
9:
    sw $v0, 0x20($s0)
10:
    lbu $v0, 0x28($s0)
    bne $v0, $zero, 11f
     li $v0, 0x90
    j 12f
     sh $zero, 0x26($s0)
11:
    sh $v0, 0x26($s0)
12:
    lhu $v1, 0x24($s0)
    sltiu $v0, $v1, 0x7
    bne $v0, $zero, 14f
     nop
    lbu $v0, 0x28($s0)
    beq $v0, $zero, 14f
     li $v0, 0x8
    bne $v1, $v0, 13f
     addiu $a0, $s0, 0x4
    li $a1, 0x1000
    li $a2, 0x1000
    jal TurnScale
     li $a3, 0x1000
    lw $v0, 0x18($s0)
    lui $v1, 0x8                         # 0x00080000
    addu $v0, $v0, $v1
    j 14f
     sw $v0, 0x18($s0)
13:
    li $a1, 0x800
    li $a2, 0x800
    jal TurnScale
     li $a3, 0x800
14:
    lui $a0, %hi(CharacterModelEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(CharacterModelEnd)
    lui $a0, %hi(CharacterModelFirstFrame)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterModelFirstFrame)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 830B0598 CharacterModelFirstFrame
# WHAT IT DOES: One frame between the making of a rider and his first motion.
# HOW: Rider 6 clears a mark of the scene.
# Entry: the task. Exit: nothing.
.section .text.CharacterModelFirstFrame, "ax", @progbits
.globl CharacterModelFirstFrame
CharacterModelFirstFrame:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v1, 0x24($s0)
    addu $a0, $v0, $zero
    li $v0, 0x6
    beql $v1, $v0, 1f
     sb $zero, 0x5B3($a0)
1:
    lui $a0, %hi(CharacterModelBegin)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterModelBegin)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B05DC CharacterModelBegin
# WHAT IT DOES: Places a rider and starts the motion he waits in.
# HOW: One who is not there has a place but no motion.
# Entry: the task. Exit: nothing.
.section .text.CharacterModelBegin, "ax", @progbits
.globl CharacterModelBegin
CharacterModelBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lbu $v1, 0x28($s0)
    li $v0, 0x2
    beq $v1, $v0, 1f
     nop
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x26($s0)
    jal ActorDraw
     lw $a0, 0x0($s0)
1:
    lui $a0, %hi(CharacterModelWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterModelWait)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0638 CharacterModelWait
# WHAT IT DOES: A rider waits to be chosen.
# HOW: Runs his motion; when a player has chosen him, he goes on to CharacterModelChosen.
# Entry: the task. Exit: nothing.
.section .text.CharacterModelWait, "ax", @progbits
.globl CharacterModelWait
CharacterModelWait:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lbu $v1, 0x28($s0)
    addu $s1, $v0, $zero
    li $v0, 0x2
    beq $v1, $v0, 1f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
    jal ActorDraw
     lw $a0, 0x0($s0)
1:
    lbu $v0, 0x28($s0)
    bne $v0, $zero, 4f
     nop
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    blez $v0, 4f
     addu $a0, $zero, $zero
    addu $v0, $v1, $a0
2:
    lbu $v1, 0x9($v0)
    lhu $v0, 0x24($s0)
    bne $v1, $v0, 3f
     addu $v0, $s1, $a0
    lbu $v0, 0x59A($v0)
    xori $v1, $v0, 0x1
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     nop
    lui $a0, %hi(CharacterModelChosen)
    addiu $a0, $a0, %lo(CharacterModelChosen)
    jal TaskSetStep
     sb $zero, 0x29($s0)
    j 4f
     nop
3:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    bne $v0, $zero, 2b
     addu $v0, $v1, $a0
4:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 830B0720 CharacterModelChosen
# WHAT IT DOES: A chosen rider shows it for as long as somebody has him.
# HOW: The motion he stands in goes on for a number of frames that differs from rider to rider, then come the one for the chosen and the one he
#   stays in. When no player has him any more he goes back.
# Entry: the task. Exit: nothing.
.section .text.CharacterModelChosen, "ax", @progbits
.globl CharacterModelChosen
CharacterModelChosen:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lw $a0, 0x0($s0)
    jal ActorStep
     addu $s1, $v0, $zero
    lhu $v1, 0x24($s0)
    lbu $a0, 0x29($s0)
    lui $at, %hi(character_mark_repeats)
    addu $at, $at, $v1
    lbu $v1, %lo(character_mark_repeats)($at)
    sltu $v1, $a0, $v1
    beq $v1, $zero, 3f
     addiu $v1, $a0, 0x1
    lhu $v0, 0x24($s0)
    sb $v1, 0x29($s0)
    lui $at, %hi(character_mark_repeats)
    addu $at, $at, $v0
    lbu $v0, %lo(character_mark_repeats)($at)
    andi $v1, $v1, 0xFF
    bne $v1, $v0, 4f
     li $a1, 0x1
    lw $a0, 0x0($s0)
    li $v0, 0x1
    jal ActorPlay
     sh $v0, 0x26($s0)
    lhu $a0, 0x24($s0)
    sltiu $v1, $a0, 0x4
    xori $v0, $a0, 0x6
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 1f
     li $v0, 0x4
    lw $a0, 0x0($s0)
    jal ActorSetFace
     addu $a1, $zero, $zero
    j 4f
     nop
1:
    bne $a0, $v0, 2f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetFace
     li $a1, 0x4
    j 4f
     nop
2:
    lw $a0, 0x0($s0)
    jal ActorSetFace
     li $a1, -0x1
    j 4f
     nop
3:
    beq $v0, $zero, 4f
     li $a1, 0x2
    lw $a0, 0x0($s0)
    li $v0, 0x2
    jal ActorPlay
     sh $v0, 0x26($s0)
4:
    lw $a0, 0x0($s0)
    jal ActorDraw
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    blez $v1, 8f
     addu $a0, $zero, $zero
    addu $a3, $v0, $zero
    lhu $a2, 0x24($s0)
    addu $a1, $v1, $zero
    addu $v0, $a3, $a0
5:
    lbu $v0, 0x9($v0)
    bnel $v0, $a2, 6f
     addiu $a0, $a0, 0x1
    addu $v0, $s1, $a0
    lbu $v0, 0x59A($v0)
    xori $v1, $v0, 0x1
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 7f
     nop
    addiu $a0, $a0, 0x1
6:
    slt $v0, $a0, $a1
    bne $v0, $zero, 5b
     addu $v0, $a3, $a0
7:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
8:
    lbu $v0, 0x8($v0)
    bne $a0, $v0, 12f
     li $a1, 0x3
    lw $a0, 0x0($s0)
    li $v0, 0x3
    jal ActorPlay
     sh $v0, 0x26($s0)
    lhu $v1, 0x24($s0)
    li $v0, 0x6
    bne $v1, $v0, 9f
     li $v0, 0x7
    lw $a0, 0x0($s0)
    j 11f
     li $a1, 0x2
9:
    bne $v1, $v0, 10f
     li $a1, -0x1
    lw $a0, 0x0($s0)
    j 11f
     addu $a1, $zero, $zero
10:
    lw $a0, 0x0($s0)
11:
    jal ActorSetFace
     nop
    lui $a0, %hi(CharacterModelGoBack)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterModelGoBack)
12:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 830B08FC CharacterModelGoBack
# WHAT IT DOES: A rider given up by his player goes back to waiting.
# HOW: When the motion has ended he stands again.
# Entry: the task. Exit: nothing.
.section .text.CharacterModelGoBack, "ax", @progbits
.globl CharacterModelGoBack
CharacterModelGoBack:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    jal ActorStep
     lw $a0, 0x0($s1)
    lw $a0, 0x0($s1)
    jal ActorDraw
     addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addu $a1, $zero, $zero
    lw $a0, 0x0($s1)
    jal ActorPlay
     sh $zero, 0x26($s1)
    lw $a0, 0x0($s1)
    jal ActorSetFace
     li $a1, -0x1
    lui $a0, %hi(CharacterModelWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterModelWait)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 830B0964 CharacterModelEnd
# WHAT IT DOES: Gives a rider's model back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CharacterModelEnd, "ax", @progbits
.globl CharacterModelEnd
CharacterModelEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0980 CharacterMarksStart
# WHAT IT DOES: Makes the players' marks.
# HOW: Loads their pictures and puts each at the rider its player points at.
# Entry: the task. Exit: nothing.
.section .text.CharacterMarksStart, "ax", @progbits
.globl CharacterMarksStart
CharacterMarksStart:
    addiu $sp, $sp, -0x30
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    jal LoadPacked
     li $a2, 0x1B48
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x8($v1)
    addu $s1, $zero, $zero
    blez $v1, 2f
     addu $s3, $v0, $zero
    li $s4, 0xFF
    addu $s0, $s2, $zero
1:
    addu $a0, $s0, $zero
    andi $a1, $s1, 0xFF
    addu $v0, $s2, $s1
    sw $s3, 0x4($s0)
    sh $s4, 0xA($s0)
    sb $zero, 0xD($s0)
    sb $zero, 0xC($s0)
    jal CharacterMarkPlace
     sb $zero, 0x40($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
2:
    lui $a0, %hi(CharacterMarksEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(CharacterMarksEnd)
    lui $a0, %hi(CharacterMarksUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterMarksUpdate)
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 830B0A54 CharacterMarksUpdate
# WHAT IT DOES: Moves and draws the players' marks.
# HOW: The mark of one who still chooses fades out and in again in BLINK_FRAMES frames; that of one in PLAYER_MARKED changes its colours by the
#   scene's counter; any other stays as it is.
# Entry: the task. Exit: nothing.
.section .text.CharacterMarksUpdate, "ax", @progbits
.globl CharacterMarksUpdate
CharacterMarksUpdate:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    jal CharacterMarksRank
     addu $s2, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 8f
     addu $s3, $zero, $zero
    li $s4, 0xFF
    addu $s1, $s0, $zero
1:
    addu $a0, $s0, $zero
    jal CharacterMarkPlace
     andi $a1, $s3, 0xFF
    lbu $v1, 0x59A($s2)
    li $v0, 0xA
    bne $v1, $v0, 2f
     nop
    sh $s4, 0xA($s0)
    sb $zero, 0x40($s1)
    lbu $v0, 0x5C1($s2)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 6f
     sb $zero, 0xD($s0)
    j 6f
     sb $s4, 0xD($s0)
2:
    bnel $v1, $zero, 5f
     sb $zero, 0x40($s1)
    lbu $v1, 0x40($s1)
    lui $v0, 0x8888                      # 0x88888889
    ori $v0, $v0, 0x8889
    multu $v1, $v0
    mfhi $t0
    srl $a0, $t0, 4
    sll $v0, $a0, 4
    subu $v0, $v0, $a0
    sll $v0, $v0, 1
    subu $v1, $v1, $v0
    sb $v1, 0x40($s1)
    andi $v1, $v1, 0xFF
    sltiu $v1, $v1, 0xF
    beq $v1, $zero, 3f
     nop
    lhu $v0, 0xA($s0)
    j 4f
     addiu $v0, $v0, -0x8
3:
    lhu $v0, 0xA($s0)
    addiu $v0, $v0, 0x8
4:
    sh $v0, 0xA($s0)
    lbu $v0, 0x40($s1)
    addiu $v0, $v0, 0x1
    j 6f
     sb $v0, 0x40($s1)
5:
    sh $s4, 0xA($s0)
6:
    lbu $v1, 0x59A($s2)
    li $v0, 0x2
    bne $v1, $v0, 7f
     li $a0, 0x8
    sb $zero, 0x5C1($s2)
    sb $zero, 0xD($s0)
    sb $zero, 0x40($s1)
    sh $s4, 0xA($s0)
7:
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $s0, $s0, 0x10
    addiu $s1, $s1, 0x1
    lbu $v0, 0x8($v0)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1
8:
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 830B0BC0 CharacterMarksEnd
# WHAT IT DOES: Gives the pictures of the players' marks back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CharacterMarksEnd, "ax", @progbits
.globl CharacterMarksEnd
CharacterMarksEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0BEC PlaceFinderStart
# WHAT IT DOES: Makes a cross that can be moved over the screen and the numbers of its place. Nothing is known to reach it.
# HOW: The numbers written are 7 more than the corner of the cross.
# Entry: the task. Exit: nothing.
.section .text.PlaceFinderStart, "ax", @progbits
.globl PlaceFinderStart
PlaceFinderStart:
    addiu $sp, $sp, -0x18
    li $v0, -0x7
    sw $ra, 0x10($sp)
    sh $v0, 0x0($a0)
    lhu $v1, 0x0($a0)
    sh $v0, 0x2($a0)
    lhu $a1, 0x2($a0)
    li $v0, -0x78
    sh $v0, 0x4($a0)
    li $v0, -0x68
    sh $v0, 0x6($a0)
    addiu $v0, $a0, 0x1C
    sw $v0, 0xC($a0)
    lui $v0, %hi(D_830B115C)
    addiu $v0, $v0, %lo(D_830B115C)
    sh $zero, 0x8($a0)
    sh $zero, 0x14($a0)
    sw $v0, 0x18($a0)
    sh $v1, 0x10($a0)
    sh $a1, 0x12($a0)
    lui $a0, %hi(PlaceFinderUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PlaceFinderUpdate)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0C54 PlaceFinderUpdate
# WHAT IT DOES: Moves the cross with the first controller's cross of buttons and writes where it is.
# HOW: One dot in each frame a button is held.
# Entry: the task. Exit: nothing.
.section .text.PlaceFinderUpdate, "ax", @progbits
.globl PlaceFinderUpdate
PlaceFinderUpdate:
    addiu $sp, $sp, -0x20
    lui $v1, %hi(pads_held)
    addiu $v1, $v1, %lo(pads_held)
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x800
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    lhu $v0, 0x2($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x2($s1)
1:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x400
    beq $v0, $zero, 2f
     nop
    lhu $v0, 0x2($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x2($s1)
2:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x100
    beq $v0, $zero, 3f
     nop
    lhu $v0, 0x0($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($s1)
3:
    lw $v0, 0x0($v1)
    andi $v0, $v0, 0x200
    beq $v0, $zero, 4f
     addiu $a0, $s1, 0x1C
    lhu $v0, 0x0($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x0($s1)
4:
    lh $a2, 0x0($s1)
    lh $a3, 0x2($s1)
    lui $a1, %hi(D_830B11F0)
    addiu $a1, $a1, %lo(D_830B11F0)
    addiu $a2, $a2, 0x7
    jal sprintf
     addiu $a3, $a3, 0x7
    addu $a0, $zero, $zero
    li $a1, 0x7
    lui $s0, %hi(SmallLettersDraw)
    addiu $s0, $s0, %lo(SmallLettersDraw)
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s1, 0x4
    addu $a0, $zero, $zero
    li $a1, 0x7
    lhu $v0, 0x0($s1)
    lhu $v1, 0x2($s1)
    addu $a2, $s0, $zero
    addiu $a3, $s1, 0x10
    sh $v0, 0x10($s1)
    jal DrawAdd
     sh $v1, 0x12($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 830B0D4C CharacterBackgroundEnd
# WHAT IT DOES: Gives the background's file back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CharacterBackgroundEnd, "ax", @progbits
.globl CharacterBackgroundEnd
CharacterBackgroundEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x2C($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0D78 CharacterBackgroundLoad
# WHAT IT DOES: Loads the background.
# HOW: The next frame sets it up.
# Entry: the task. Exit: nothing.
.section .text.CharacterBackgroundLoad, "ax", @progbits
.globl CharacterBackgroundLoad
CharacterBackgroundLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5280
    lui $a2, 0x1                         # 0x00013FF0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x2C60
    sw $ra, 0x14($sp)
    jal LoadPacked
     ori $a2, $a2, 0x3FF0
    lui $a0, %hi(CharacterBackgroundEnd)
    addiu $a0, $a0, %lo(CharacterBackgroundEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s0)
    lui $a0, %hi(CharacterBackgroundSetUp)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterBackgroundSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0DD0 CharacterBackgroundSetUp
# WHAT IT DOES: Sets the background up from its file.
# HOW: The frames after draw it.
# Entry: the task. Exit: nothing.
.section .text.CharacterBackgroundSetUp, "ax", @progbits
.globl CharacterBackgroundSetUp
CharacterBackgroundSetUp:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal TileMapInit
     lw $a1, 0x2C($a0)
    lui $a0, %hi(CharacterBackgroundDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterBackgroundDraw)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0DF8 CharacterBackgroundDraw
# WHAT IT DOES: Draws the background.
# HOW: Puts it on the list of its own view.
# Entry: the task. Exit: nothing.
.section .text.CharacterBackgroundDraw, "ax", @progbits
.globl CharacterBackgroundDraw
CharacterBackgroundDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    li $a0, 0x9
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0E24 CharacterReadySignStart
# WHAT IT DOES: Makes the sign shown while the first player is ready.
# HOW: It is drawn in the same frame.
# Entry: the task. Exit: nothing.
.section .text.CharacterReadySignStart, "ax", @progbits
.globl CharacterReadySignStart
CharacterReadySignStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    jal LoadPacked
     li $a2, 0x1B48
    lui $a0, %hi(CharacterReadySignEnd)
    addiu $a0, $a0, %lo(CharacterReadySignEnd)
    li $v1, -0x2C
    sh $v1, 0x0($s0)
    li $v1, -0x14
    sh $v1, 0x2($s0)
    li $v1, 0xD
    sh $v1, 0x8($s0)
    jal TaskSetEnd
     sw $v0, 0x4($s0)
    lui $a0, %hi(CharacterReadySignDraw)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CharacterReadySignDraw)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0E94 CharacterReadySignDraw
# WHAT IT DOES: Draws the sign, and ends when the first player is no longer ready.
# HOW: Looks at his state in each frame.
# Entry: the task. Exit: nothing.
.section .text.CharacterReadySignDraw, "ax", @progbits
.globl CharacterReadySignDraw
CharacterReadySignDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x59A($v0)
    li $v0, 0x3
    bne $v1, $v0, 1f
     li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    j 2f
     nop
1:
    jal TaskEnd
     nop
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0EEC CharacterReadySignEnd
# WHAT IT DOES: Gives the sign's picture back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CharacterReadySignEnd, "ax", @progbits
.globl CharacterReadySignEnd
CharacterReadySignEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0F18 CharacterAskedSignStart
# WHAT IT DOES: Makes the sign shown while the first player is in PLAYER_ASKED.
# HOW: It is drawn in the same frame.
# Entry: the task. Exit: nothing.
.section .text.CharacterAskedSignStart, "ax", @progbits
.globl CharacterAskedSignStart
CharacterAskedSignStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    jal LoadPacked
     li $a2, 0x1B48
    lui $a0, %hi(CharacterAskedSignEnd)
    addiu $a0, $a0, %lo(CharacterAskedSignEnd)
    li $v1, -0x4C
    sh $v1, 0x0($s0)
    li $v1, -0x8
    sh $v1, 0x2($s0)
    li $v1, 0xC
    sh $v1, 0x8($s0)
    jal TaskSetEnd
     sw $v0, 0x4($s0)
    lui $a0, %hi(CharacterAskedSignDraw)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CharacterAskedSignDraw)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0F88 CharacterAskedSignDraw
# WHAT IT DOES: Draws the sign, and ends when the first player has left that state.
# HOW: Looks at his state in each frame.
# Entry: the task. Exit: nothing.
.section .text.CharacterAskedSignDraw, "ax", @progbits
.globl CharacterAskedSignDraw
CharacterAskedSignDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x59A($v0)
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    j 2f
     nop
1:
    jal TaskEnd
     nop
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B0FE0 CharacterAskedSignEnd
# WHAT IT DOES: Gives that sign's picture back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CharacterAskedSignEnd, "ax", @progbits
.globl CharacterAskedSignEnd
CharacterAskedSignEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B100C CharacterSceneryStart
# WHAT IT DOES: Makes the piece of scenery that belongs to this screen.
# HOW: Loads its two files and puts it at its place, turned a little.
# Entry: the task. Exit: nothing.
.section .text.CharacterSceneryStart, "ax", @progbits
.globl CharacterSceneryStart
CharacterSceneryStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x1E                        # 0x001E0000
    addiu $a0, $a0, -0x3F30
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x3DA0
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal LoadPlain
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x2C60
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x37C0
    jal LoadPlain
     addu $s2, $v0, $zero
    lui $a0, %hi(CharacterSceneryEnd)
    addiu $a0, $a0, %lo(CharacterSceneryEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    li $a1, 0x1F50
    lui $v0, %hi(character_mark_lists)
    addiu $v0, $v0, %lo(character_mark_lists)
    sw $v0, 0x20($a0)
    lui $v0, 0x2C                        # 0x002C0000
    sw $v0, 0x14($a0)
    lui $v0, 0xFF9F                      # 0xFF9F0000
    sw $v0, 0x1C($a0)
    lui $v0, 0xFFF4                      # 0xFFF40000
    sw $s2, 0x24($a0)
    sw $s1, 0x28($a0)
    sw $zero, 0x2C($a0)
    jal TurnZ
     sw $v0, 0x18($a0)
    lui $a0, %hi(CharacterSceneryDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CharacterSceneryDraw)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 830B10D4 CharacterSceneryDraw
# WHAT IT DOES: Draws the piece of scenery.
# HOW: In the first view.
# Entry: the task. Exit: nothing.
.section .text.CharacterSceneryDraw, "ax", @progbits
.globl CharacterSceneryDraw
CharacterSceneryDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $zero, $zero
    jal FullModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 830B1104 CharacterSceneryEnd
# WHAT IT DOES: Gives the files of the piece of scenery back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CharacterSceneryEnd, "ax", @progbits
.globl CharacterSceneryEnd
CharacterSceneryEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
