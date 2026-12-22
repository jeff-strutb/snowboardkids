# A fan on an actor's back in a cutscene: it grows, turns, and after some
# frames lets go, flies up and drops.

.set noreorder
.set noat
.set nomacro

# @routine 860B4CD0 RocketFanInit
# WHAT IT DOES: Sets a fan up: loads its two parts, which share shapes and pictures.
# HOW: It begins at a sixteenth of its size.
# Entry: the fan. Exit: nothing.
.section .text.RocketFanInit, "ax", @progbits
.globl RocketFanInit
RocketFanInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x20                        # 0x00200000
    addiu $a0, $a0, -0x4B20
    lui $a1, 0x20                        # 0x00200000
    addiu $a1, $a1, -0x4750
    lui $v0, %hi(rocket_fan_body_lists)
    addiu $v0, $v0, %lo(rocket_fan_body_lists)
    sw $ra, 0x14($sp)
    jal LoadPlain
     sw $v0, 0x20($s0)
    lui $a0, 0x4D                        # 0x004D0000
    addiu $a0, $a0, -0x6190
    lui $a1, 0x4D                        # 0x004D0000
    addiu $a1, $a1, -0x5BC0
    li $a2, 0xA10
    jal LoadPacked
     sw $v0, 0x24($s0)
    lw $v1, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $a1, 0x28($s0)
    lui $a0, %hi(RocketFanFree)
    addiu $a0, $a0, %lo(RocketFanFree)
    lui $v0, %hi(rocket_fan_blade_lists)
    addiu $v0, $v0, %lo(rocket_fan_blade_lists)
    sw $v0, 0x5C($s0)
    li $v0, 0x200
    sw $zero, 0x2C($s0)
    sw $zero, 0x68($s0)
    sh $v0, 0x84($s0)
    sw $v1, 0x60($s0)
    jal TaskSetEnd
     sw $a1, 0x64($s0)
    lui $a0, %hi(RocketFanCarried)
    jal TaskRunStep
     addiu $a0, $a0, %lo(RocketFanCarried)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B4D74 RocketFanCarried
# WHAT IT DOES: A fan on an actor's back: grows to its full size and turns, until its frames are over.
# HOW: Follows the figure's part and puts the blades on the body.
# Entry: the fan. Exit: nothing.
.section .text.RocketFanCarried, "ax", @progbits
.globl RocketFanCarried
RocketFanCarried:
    addiu $sp, $sp, -0x50
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x48($sp)
    sw $s0, 0x40($sp)
    lhu $a1, 0x80($s1)
    lui $s0, %hi(turn_scratch)
    addiu $s0, $s0, %lo(turn_scratch)
    jal TurnY
     addu $a0, $s0, $zero
    lw $v0, 0x78($s1)
    lw $a1, 0x0($v0)
    addu $a0, $s0, $zero
    addu $a2, $s1, $zero
    jal XformJoin
     addiu $a1, $a1, 0x3C0
    lh $a1, 0x84($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lhu $v0, 0x82($s1)
    addiu $a0, $sp, 0x10
    addiu $v0, $v0, 0x300
    andi $a1, $v0, 0xFFFF
    jal TurnZ
     sh $v0, 0x82($s1)
    lui $v0, 0xB                         # 0x000BB333
    ori $v0, $v0, 0xB333
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addiu $s0, $s1, 0x3C
    addu $a2, $s0, $zero
    sw $v0, 0x28($sp)
    lui $v0, 0xFFEA                      # 0xFFEA0000
    sw $zero, 0x24($sp)
    jal XformJoin
     sw $v0, 0x2C($sp)
    addu $a0, $zero, $zero
    jal ModelShow
     addu $a1, $s1, $zero
    addu $a0, $zero, $zero
    jal ModelShow
     addu $a1, $s0, $zero
    lh $v0, 0x86($s1)
    beq $v0, $zero, 1f
     addu $v1, $v0, $zero
    lh $v0, 0x84($s1)
    addiu $v1, $v1, -0x1
    sh $v1, 0x86($s1)
    li $v1, 0x2000
    beq $v0, $v1, 2f
     addu $a0, $v0, $zero
    addiu $v0, $a0, 0x200
    j 2f
     sh $v0, 0x84($s1)
1:
    lui $v0, 0x4                         # 0x00040000
    lui $a0, %hi(RocketFanLoose)
    addiu $a0, $a0, %lo(RocketFanLoose)
    jal TaskSetStep
     sw $v0, 0x7C($s1)
2:
    lw $ra, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 860B4E7C RocketFanLoose
# WHAT IT DOES: A fan that has let go: goes up, slows and falls, and ends when it falls fast enough.
# HOW: Its speed goes down by the same amount each frame.
# Entry: the fan. Exit: nothing.
.section .text.RocketFanLoose, "ax", @progbits
.globl RocketFanLoose
RocketFanLoose:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s0, 0x30($sp)
    lw $v0, 0x7C($s1)
    li $v1, -0x8000
    addu $v0, $v0, $v1
    lui $v1, 0xFFF8                      # 0xFFF80000
    slt $v1, $v1, $v0
    bne $v1, $zero, 1f
     sw $v0, 0x7C($s1)
    jal TaskEnd
     nop
1:
    lw $v0, 0x18($s1)
    lw $v1, 0x7C($s1)
    lhu $a1, 0x82($s1)
    addiu $a0, $sp, 0x10
    addu $v0, $v0, $v1
    jal TurnZ
     sw $v0, 0x18($s1)
    lui $v0, 0xB                         # 0x000BB333
    ori $v0, $v0, 0xB333
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    sw $v0, 0x28($sp)
    lui $v0, 0xFFEA                      # 0xFFEA0000
    addiu $s0, $s1, 0x3C
    addu $a2, $s0, $zero
    sw $zero, 0x24($sp)
    jal XformJoin
     sw $v0, 0x2C($sp)
    addu $a0, $zero, $zero
    jal ModelShow
     addu $a1, $s1, $zero
    addu $a0, $zero, $zero
    jal ModelShow
     addu $a1, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 860B4F28 RocketFanFree
# WHAT IT DOES: Gives a fan's shapes and pictures back when its task ends.
# HOW: Frees both.
# Entry: the fan. Exit: nothing.
.section .text.RocketFanFree, "ax", @progbits
.globl RocketFanFree
RocketFanFree:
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

# @routine 860B4F60 RocketFanMake
# WHAT IT DOES: Puts a fan on a figure's back.
# HOW: Makes its task.
# Entry: the figure, how many frames it stays. Exit: nothing.
.section .text.RocketFanMake, "ax", @progbits
.globl RocketFanMake
RocketFanMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(RocketFanInit)
    addiu $a0, $a0, %lo(RocketFanInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0x64
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x78($v0)
    sh $zero, 0x80($v0)
    sh $s1, 0x86($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
