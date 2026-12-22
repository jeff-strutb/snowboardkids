# What a rider wears for a time: the fan and the rocket. Each grows on the rider's back, runs with a counter of the rider and falls
# off when that is spent.

.set noreorder
.set noat
.set nomacro

# @routine 80043018 WornFanInit
# WHAT IT DOES: Starts the fan.
# HOW: Loads the body and the blades, which share their files; it grows from 0x200.
# Entry: its work. Exit: nothing.
.section .text.WornFanInit, "ax", @progbits
.globl WornFanInit
WornFanInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(worn_fan_body_lists)
    addiu $v0, $v0, %lo(worn_fan_body_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lw $v1, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $a1, 0x28($s0)
    lui $a0, %hi(WornFanFree)
    addiu $a0, $a0, %lo(WornFanFree)
    lui $v0, %hi(worn_fan_blade_lists)
    addiu $v0, $v0, %lo(worn_fan_blade_lists)
    sw $v0, 0x5C($s0)
    li $v0, 0x200
    sw $zero, 0x2C($s0)
    sw $zero, 0x68($s0)
    sh $v0, 0x84($s0)
    sw $v1, 0x60($s0)
    jal TaskSetEnd
     sw $a1, 0x64($s0)
    lui $a0, %hi(WornFanCarry)
    jal TaskRunStep
     addiu $a0, $a0, %lo(WornFanCarry)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004309C WornFanCarry
# WHAT IT DOES: Keeps the fan on the rider's back.
# HOW: Follows a part of the figure and turns the blades by 0x300 a frame. helper_time is its time, which the goal ends; on one board it never runs out. When it is spent back_helper is cleared and the fan falls.
# Entry: its work. Exit: nothing.
.section .text.WornFanCarry, "ax", @progbits
.globl WornFanCarry
WornFanCarry:
    addiu $sp, $sp, -0x58
    sw $s1, 0x4C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x54($sp)
    sw $s2, 0x50($sp)
    jal SceneMemory
     sw $s0, 0x48($sp)
    lhu $a1, 0x80($s1)
    lui $s0, %hi(turn_scratch)
    addiu $s0, $s0, %lo(turn_scratch)
    addu $a0, $s0, $zero
    jal TurnY
     addu $s2, $v0, $zero
    lw $a1, 0x78($s1)
    addu $a0, $s0, $zero
    addu $a2, $s1, $zero
    jal XformJoin
     addiu $a1, $a1, 0x3F8
    lh $a1, 0x84($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lhu $v0, 0x82($s1)
    addu $s0, $zero, $zero
    addiu $a0, $sp, 0x10
    addiu $v0, $v0, 0x300
    andi $a1, $v0, 0xFFFF
    jal TurnZ
     sh $v0, 0x82($s1)
    lui $v0, 0xB                         # 0x000BB333
    ori $v0, $v0, 0xB333
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addiu $a2, $s1, 0x3C
    sw $v0, 0x28($sp)
    lui $v0, 0xFFEA                      # 0xFFEA0000
    sw $zero, 0x24($sp)
    jal XformJoin
     sw $v0, 0x2C($sp)
    addu $a0, $s0, $zero
1:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lw $a0, 0x78($s1)
    lw $v0, 0xB84($a0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bnel $v0, $zero, 2f
     sh $zero, 0xB9A($a0)
2:
    lw $v1, 0x78($s1)
    lh $v0, 0xB9A($v1)
    beq $v0, $zero, 4f
     addu $a0, $v0, $zero
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 5f
     addiu $v0, $a0, -0x1
    sh $v0, 0xB9A($v1)
    lw $a0, 0x78($s1)
    lh $v0, 0xB9A($a0)
    bne $v0, $zero, 3f
     addu $a1, $v0, $zero
    lbu $v1, 0xBBB($a0)
    li $v0, 0x10
    bne $v1, $v0, 3f
     addiu $v0, $a1, 0x1
    sh $v0, 0xB9A($a0)
3:
    lh $v1, 0x84($s1)
    li $v0, 0x2000
    beq $v1, $v0, 5f
     addu $a0, $v1, $zero
    addiu $v0, $a0, 0x200
    j 5f
     sh $v0, 0x84($s1)
4:
    lui $a0, %hi(WornFanFallOff)
    addiu $a0, $a0, %lo(WornFanFallOff)
    lui $v0, 0x4                         # 0x00040000
    sb $zero, 0xBD0($v1)
    jal TaskSetStep
     sw $v0, 0x7C($s1)
5:
    lw $ra, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8004320C WornFanFallOff
# WHAT IT DOES: Lets the fan fall off.
# HOW: Up a little first, then down, faster and faster, until its speed is 8 units a frame. The blades stand still.
# Entry: its work. Exit: nothing.
.section .text.WornFanFallOff, "ax", @progbits
.globl WornFanFallOff
WornFanFallOff:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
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
    addiu $a2, $s1, 0x3C
    sw $zero, 0x24($sp)
    jal XformJoin
     sw $v0, 0x2C($sp)
    addu $s0, $zero, $zero
2:
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800432D8 WornFanFree
# WHAT IT DOES: Gives the fan's files back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.WornFanFree, "ax", @progbits
.globl WornFanFree
WornFanFree:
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

# @routine 80043310 WornFanMake
# WHAT IT DOES: Puts a fan on a rider's back.
# HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
# Entry: the rider. Exit: its work, or NULL.
.section .text.WornFanMake, "ax", @progbits
.globl WornFanMake
WornFanMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(WornFanInit)
    addiu $a0, $a0, %lo(WornFanInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     addu $v0, $v1, $zero
    sw $s0, 0x78($v1)
    sh $zero, 0x80($v1)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 1f
     li $v0, 0x1000
    sh $v0, 0x80($v1)
1:
    addu $v0, $v1, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80043374 WornRocketInit
# WHAT IT DOES: Starts the rocket.
# HOW: Loads the body and the flame, which share their files; it grows from 0x200.
# Entry: its work. Exit: nothing.
.section .text.WornRocketInit, "ax", @progbits
.globl WornRocketInit
WornRocketInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v0, %hi(worn_rocket_lists)
    addiu $v0, $v0, %lo(worn_rocket_lists)
    jal CommonLoadPlainFile
     sw $v0, 0x20($s0)
    jal CommonLoadPackedFile
     sw $v0, 0x24($s0)
    lw $v1, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $a1, 0x28($s0)
    lui $a0, %hi(WornRocketFree)
    addiu $a0, $a0, %lo(WornRocketFree)
    li $v0, 0x200
    sw $zero, 0x2C($s0)
    sw $zero, 0x68($s0)
    sh $v0, 0x82($s0)
    sw $v1, 0x60($s0)
    jal TaskSetEnd
     sw $a1, 0x64($s0)
    lui $a0, %hi(WornRocketCarry)
    jal TaskRunStep
     addiu $a0, $a0, %lo(WornRocketCarry)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800433EC WornRocketCarry
# WHAT IT DOES: Keeps the rocket on the rider's back.
# HOW: As the fan, but its time starts when it is at full size, where its flame comes on (2 more in back_helper) in one of two pictures. With 3 in ground_kind at least 60 frames are left.
# Entry: its work. Exit: nothing.
.section .text.WornRocketCarry, "ax", @progbits
.globl WornRocketCarry
WornRocketCarry:
    addiu $sp, $sp, -0x60
    sw $s1, 0x4C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    jal SceneMemory
     sw $s0, 0x48($sp)
    lhu $a1, 0x80($s1)
    lui $s0, %hi(turn_scratch)
    addiu $s0, $s0, %lo(turn_scratch)
    addu $a0, $s0, $zero
    jal TurnY
     addu $s3, $v0, $zero
    lw $a1, 0x78($s1)
    addu $a0, $s0, $zero
    addu $a2, $s1, $zero
    jal XformJoin
     addiu $a1, $a1, 0x3F8
    lh $a1, 0x82($s1)
    addu $a0, $s1, $zero
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lui $a3, 0x9                         # 0x0009CCCC
    ori $a3, $a3, 0xCCCC
    lui $v1, 0xFFE4                      # 0xFFE44CCD
    ori $v1, $v1, 0x4CCD
    lui $v0, %hi(ground_pull_x)
    addiu $v0, $v0, %lo(ground_pull_x)
    addiu $a0, $v0, -0x14
    addu $a1, $s1, $zero
    sw $zero, 0x0($v0)
    lui $at, %hi(ground_pull_y)
    sw $a3, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $v1, %lo(ground_pull_z)($at)
    jal XformJoin
     addiu $a2, $s1, 0x3C
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(worn_rocket_flame_odd)
    addiu $v0, $v0, %lo(worn_rocket_flame_odd)
    j 2f
     sw $v0, 0x5C($s1)
1:
    lui $v0, %hi(worn_rocket_flame_even)
    addiu $v0, $v0, %lo(worn_rocket_flame_even)
    sw $v0, 0x5C($s1)
2:
    addu $s0, $zero, $zero
    li $s2, 0x2000
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    lh $v0, 0x82($s1)
    bnel $v0, $s2, 4f
     addiu $s0, $s0, 0x1
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
4:
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $a0, 0x78($s1)
    lbu $v1, 0xBC9($a0)
    li $v0, 0x3
    bne $v1, $v0, 5f
     nop
    lh $v0, 0xB9A($a0)
    beq $v0, $zero, 5f
     slti $v0, $v0, 0x3C
    beq $v0, $zero, 5f
     li $v0, 0x3C
    sh $v0, 0xB9A($a0)
    lw $a0, 0x78($s1)
5:
    lw $v0, 0xB84($a0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bnel $v0, $zero, 6f
     sh $zero, 0xB9A($a0)
6:
    lw $a1, 0x78($s1)
    lh $v0, 0xB9A($a1)
    beq $v0, $zero, 8f
     addu $a0, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 9f
     li $a2, 0x2000
    lh $v0, 0x82($s1)
    bne $v0, $a2, 7f
     addu $v1, $v0, $zero
    addiu $v0, $a0, -0x1
    sh $v0, 0xB9A($a1)
    lw $a0, 0x78($s1)
    lh $v0, 0xB9A($a0)
    bne $v0, $zero, 9f
     addu $a1, $v0, $zero
    lbu $v1, 0xBBB($a0)
    li $v0, 0x11
    bne $v1, $v0, 9f
     addiu $v0, $a1, 0x1
    j 9f
     sh $v0, 0xB9A($a0)
7:
    addiu $v0, $v1, 0x200
    sh $v0, 0x82($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bne $v0, $a2, 9f
     nop
    lw $v1, 0x78($s1)
    lbu $v0, 0xBD0($v1)
    addiu $v0, $v0, 0x2
    j 9f
     sb $v0, 0xBD0($v1)
8:
    lui $a0, %hi(WornRocketFallOff)
    addiu $a0, $a0, %lo(WornRocketFallOff)
    lui $v0, 0x4                         # 0x00040000
    sb $zero, 0xBD0($a1)
    jal TaskSetStep
     sw $v0, 0x7C($s1)
9:
    lw $ra, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 800435F0 WornRocketFallOff
# WHAT IT DOES: Lets the rocket fall off.
# HOW: Up a little first, then down, faster and faster, until its speed is 8 units a frame.
# Entry: its work. Exit: nothing.
.section .text.WornRocketFallOff, "ax", @progbits
.globl WornRocketFallOff
WornRocketFallOff:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 2f
     addu $s0, $zero, $zero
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
    addu $v0, $v0, $v1
    sw $v0, 0x18($s1)
    addu $s0, $zero, $zero
2:
    addu $a0, $s0, $zero
3:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004367C WornRocketFree
# WHAT IT DOES: Gives the rocket's files back when it ends.
# HOW: The lists and the textures.
# Entry: its work. Exit: nothing.
.section .text.WornRocketFree, "ax", @progbits
.globl WornRocketFree
WornRocketFree:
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

# @routine 800436B4 WornRocketMake
# WHAT IT DOES: Puts a rocket on a rider's back.
# HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
# Entry: the rider. Exit: its work, or NULL.
.section .text.WornRocketMake, "ax", @progbits
.globl WornRocketMake
WornRocketMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(WornRocketInit)
    addiu $a0, $a0, %lo(WornRocketInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xC8
    addu $v1, $v0, $zero
    beq $v1, $zero, 2f
     addu $v0, $v1, $zero
    sw $s0, 0x78($v1)
    sh $zero, 0x80($v1)
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beq $v0, $zero, 1f
     li $v0, 0x1000
    sh $v0, 0x80($v1)
1:
    addu $v0, $v1, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
