# What the riders shout. Each of the nine has a voice of his own, and a table
# for each occasion says which sound it is. It comes from where he is, on a
# channel of his own.

.set noreorder
.set noat
.set nomacro

# @routine 80059ADC VoiceOneOfThree
# WHAT IT DOES: Has a rider shout one of three things, by lot.
# HOW: Three tables; riders without a voice stay silent.
# Entry: the rider. Exit: nothing.
.section .text.VoiceOneOfThree, "ax", @progbits
.globl VoiceOneOfThree
VoiceOneOfThree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBB9($s0)
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 6f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    lui $v1, 0xAAAA                      # 0xAAAAAAAB
    ori $v1, $v1, 0xAAAB
    multu $v0, $v1
    mfhi $t0
    srl $a0, $t0, 1
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    subu $v0, $v0, $v1
    andi $v1, $v0, 0xFF
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 6f
     nop
1:
    beq $v1, $v0, 4f
     addiu $a0, $s0, 0x434
    j 6f
     nop
2:
    lbu $v0, 0xBB9($s0)
    lbu $a3, 0xBB8($s0)
    sll $v0, $v0, 1
    lui $a1, %hi(voice_first_of_three)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voice_first_of_three)($a1)
    j 5f
     addiu $a0, $s0, 0x434
3:
    lbu $v0, 0xBB9($s0)
    lbu $a3, 0xBB8($s0)
    sll $v0, $v0, 1
    lui $a1, %hi(voice_second_of_three)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voice_second_of_three)($a1)
    j 5f
     addiu $a0, $s0, 0x434
4:
    lbu $v0, 0xBB9($s0)
    lbu $a3, 0xBB8($s0)
    sll $v0, $v0, 1
    lui $a1, %hi(voice_third_of_three)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voice_third_of_three)($a1)
5:
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059BD4 VoiceWhenFreeFourth
# WHAT IT DOES: Has a rider shout on the fourth occasion.
# HOW: Only when nothing is happening to him.
# Entry: the rider. Exit: nothing.
.section .text.VoiceWhenFreeFourth, "ax", @progbits
.globl VoiceWhenFreeFourth
VoiceWhenFreeFourth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0xBB9($a0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    bne $v0, $zero, 1f
     sll $v0, $v1, 1
    lbu $a3, 0xBB8($a0)
    addiu $a0, $a0, 0x434
    lui $a1, %hi(voices_fourth)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_fourth)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059C24 VoiceShotHit
# WHAT IT DOES: Has a rider shout because his shot hit.
# HOW: Only when nothing is happening to him. He pulls a face for 15 frames too.
# Entry: the rider. Exit: nothing.
.section .text.VoiceShotHit, "ax", @progbits
.globl VoiceShotHit
VoiceShotHit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v1, 0xBB9($s0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($s0)
    bne $v0, $zero, 1f
     addiu $a0, $s0, 0x434
    sll $v0, $v1, 1
    lbu $a3, 0xBB8($s0)
    lui $a1, %hi(voice_shot_hit)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voice_shot_hit)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
    addu $a0, $s0, $zero
    li $a1, 0x1
    jal RiderFaceSet
     li $a2, 0xF
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059C90 VoiceFastHelper
# WHAT IT DOES: Has a rider shout as the fast helper takes hold of him.
# HOW: Only when nothing is happening to him.
# Entry: the rider. Exit: nothing.
.section .text.VoiceFastHelper, "ax", @progbits
.globl VoiceFastHelper
VoiceFastHelper:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0xBB9($a0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    bne $v0, $zero, 1f
     sll $v0, $v1, 1
    lbu $a3, 0xBB8($a0)
    addiu $a0, $a0, 0x434
    lui $a1, %hi(voice_fast_helper)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voice_fast_helper)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059CE0 VoiceWhenFreeSeventh
# WHAT IT DOES: Has a rider shout on the seventh occasion.
# HOW: Only when nothing is happening to him.
# Entry: the rider. Exit: nothing.
.section .text.VoiceWhenFreeSeventh, "ax", @progbits
.globl VoiceWhenFreeSeventh
VoiceWhenFreeSeventh:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0xBB9($a0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     nop
    lw $v0, 0xB88($a0)
    bne $v0, $zero, 1f
     sll $v0, $v1, 1
    lbu $a3, 0xBB8($a0)
    addiu $a0, $a0, 0x434
    lui $a1, %hi(voices_seventh)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_seventh)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059D30 VoiceOneOfTwo
# WHAT IT DOES: Has a rider shout one of two things, by lot.
# HOW: Two tables.
# Entry: the rider. Exit: nothing.
.section .text.VoiceOneOfTwo, "ax", @progbits
.globl VoiceOneOfTwo
VoiceOneOfTwo:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBB9($s0)
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 3f
     nop
    jal RandomNext
     nop
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     addiu $a0, $s0, 0x434
    lbu $v0, 0xBB9($s0)
    lbu $a3, 0xBB8($s0)
    sll $v0, $v0, 1
    lui $a1, %hi(voices_eighth)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_eighth)($a1)
    j 2f
     li $a2, 0x5
1:
    lbu $v0, 0xBB9($s0)
    lbu $a3, 0xBB8($s0)
    sll $v0, $v0, 1
    lui $a1, %hi(voices_ninth)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_ninth)($a1)
    li $a2, 0x5
2:
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059DB8 VoiceTenth
# WHAT IT DOES: Has a rider shout on the tenth occasion.
# HOW: One table; riders without a voice stay silent.
# Entry: the rider. Exit: nothing.
.section .text.VoiceTenth, "ax", @progbits
.globl VoiceTenth
VoiceTenth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0xBB9($a0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     sll $v0, $v1, 1
    lbu $a3, 0xBB8($a0)
    addiu $a0, $a0, 0x434
    lui $a1, %hi(voices_tenth)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_tenth)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059DFC VoiceEleventh
# WHAT IT DOES: Has a rider shout on the eleventh occasion.
# HOW: One table; riders without a voice stay silent.
# Entry: the rider. Exit: nothing.
.section .text.VoiceEleventh, "ax", @progbits
.globl VoiceEleventh
VoiceEleventh:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0xBB9($a0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     sll $v0, $v1, 1
    lbu $a3, 0xBB8($a0)
    addiu $a0, $a0, 0x434
    lui $a1, %hi(voices_eleventh)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_eleventh)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80059E40 VoiceTwelfth
# WHAT IT DOES: Has a rider shout on the twelfth occasion.
# HOW: One table; riders without a voice stay silent.
# Entry: the rider. Exit: nothing.
.section .text.VoiceTwelfth, "ax", @progbits
.globl VoiceTwelfth
VoiceTwelfth:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0xBB9($a0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 1f
     sll $v0, $v1, 1
    lbu $a3, 0xBB8($a0)
    addiu $a0, $a0, 0x434
    lui $a1, %hi(voices_twelfth)
    addu $a1, $a1, $v0
    lhu $a1, %lo(voices_twelfth)($a1)
    li $a2, 0x5
    jal SoundAtWithPriority
     addiu $a3, $a3, 0x4
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
