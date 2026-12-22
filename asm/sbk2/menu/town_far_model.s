# A model that stands outside the ring of the town and moves by itself.

.set noreorder
.set noat
.set nomacro

# @routine 80019B70 TownFarModelStart
# WHAT IT DOES: Makes the model that stands outside the town.
# HOW: Model 19.
# Entry: the task's work. Exit: nothing.
.section .text.TownFarModelStart, "ax", @progbits
.globl TownFarModelStart
TownFarModelStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    li $a0, 0x13
    jal ActorMakePlain
     addu $a1, $v0, $zero
    lui $a0, %hi(TownFarModelEnd)
    addiu $a0, $a0, %lo(TownFarModelEnd)
    jal TaskSetEnd
     sw $v0, 0x20($s0)
    lui $a0, %hi(TownFarModelWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownFarModelWait)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019BBC TownFarModelWait
# WHAT IT DOES: Holds the model until the town is there.
# HOW: Waits for its count to run out.
# Entry: the task's work. Exit: nothing.
.section .text.TownFarModelWait, "ax", @progbits
.globl TownFarModelWait
TownFarModelWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v0, 0x429($v0)
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(TownFarModelReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownFarModelReady)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019BF0 TownFarModelReady
# WHAT IT DOES: Puts the model in its place.
# HOW: Not turned, far out and high up, with its first motion.
# Entry: the task's work. Exit: nothing.
.section .text.TownFarModelReady, "ax", @progbits
.globl TownFarModelReady
TownFarModelReady:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x20($s0)
    addu $a1, $s0, $zero
    lui $v0, 0x83                        # 0x00830000
    sw $v0, 0x14($s0)
    lui $v0, 0x34                        # 0x00340000
    sw $v0, 0x18($s0)
    lui $v0, 0xFF7D                      # 0xFF7D0000
    jal ActorSetPlace
     sw $v0, 0x1C($s0)
    lw $a0, 0x20($s0)
    jal ActorPlay
     addu $a1, $zero, $zero
    lw $a0, 0x20($s0)
    jal ActorDraw
     nop
    lui $a0, %hi(TownFarModelEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(TownFarModelEnd)
    lui $a0, %hi(TownFarModelUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownFarModelUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019C7C TownFarModelUpdate
# WHAT IT DOES: Moves the model.
# HOW: Goes on with its motion each frame.
# Entry: the task's work. Exit: nothing.
.section .text.TownFarModelUpdate, "ax", @progbits
.globl TownFarModelUpdate
TownFarModelUpdate:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a0, 0x20($s0)
    jal ActorStep
     nop
    jal ActorDraw
     lw $a0, 0x20($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019CB4 TownFarModelEnd
# WHAT IT DOES: Gives the model back.
# HOW: Frees it when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TownFarModelEnd, "ax", @progbits
.globl TownFarModelEnd
TownFarModelEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x20($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
