# The thief: it rises from the rider who sends it, comes down on the target,
# takes some coins and brings them home.

.set noreorder
.set noat
.set nomacro

# @routine 80043718 CoinThiefAnimateOnce
# WHAT IT DOES: Moves the thief's picture on, to the end of a list.
# HOW: The last step stays.
# Entry: its work, the list. Exit: 1 in the frame the last picture comes, else 0.
.section .text.CoinThiefAnimateOnce, "ax", @progbits
.globl CoinThiefAnimateOnce
CoinThiefAnimateOnce:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lhu $v0, 0x42($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x42($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     addu $s1, $a1, $zero
    lh $v0, 0x40($s0)
    lw $a1, 0x0($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    lb $a2, 0x1($v0)
    jal WorldPictureSetFrame
     addiu $a0, $s0, 0x4
    lh $v0, 0x40($s0)
    lhu $a0, 0x40($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    lbu $v1, 0x0($v0)
    addiu $v0, $a0, 0x1
    sh $v0, 0x40($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    addu $v0, $v0, $s1
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    sh $v1, 0x42($s0)
    lb $v0, 0x0($v0)
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    sh $a0, 0x40($s0)
    j 2f
     li $v0, 0x1
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800437C4 CoinThiefAnimateRound
# WHAT IT DOES: Moves the thief's picture on, round and round a list.
# HOW: Starts the list again after its last step.
# Entry: its work, the list. Exit: nothing.
.section .text.CoinThiefAnimateRound, "ax", @progbits
.globl CoinThiefAnimateRound
CoinThiefAnimateRound:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lhu $v0, 0x42($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x42($s0)
    sll $v0, $v0, 16
    bne $v0, $zero, 1f
     addu $s1, $a1, $zero
    lh $v0, 0x40($s0)
    lw $a1, 0x0($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    lb $a2, 0x1($v0)
    jal WorldPictureSetFrame
     addiu $a0, $s0, 0x4
    lh $v1, 0x40($s0)
    lhu $v0, 0x40($s0)
    sll $v1, $v1, 1
    addu $v1, $v1, $s1
    lbu $v1, 0x0($v1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x40($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    addu $v0, $v0, $s1
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    sh $v1, 0x42($s0)
    lb $v0, 0x0($v0)
    beql $v0, $zero, 1f
     sh $zero, 0x40($s0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80043860 CoinThiefInit
# WHAT IT DOES: Starts the thief.
# HOW: Loads its sheet.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefInit, "ax", @progbits
.globl CoinThiefInit
CoinThiefInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(CoinThiefFree)
    addiu $a0, $a0, %lo(CoinThiefFree)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(CoinThiefWait)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CoinThiefWait)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800438A0 CoinThiefWait
# WHAT IT DOES: Waits, then lets the thief come up.
# HOW: Counts its delay down; it starts 0x30 units over its sender.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefWait, "ax", @progbits
.globl CoinThiefWait
CoinThiefWait:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $v1, 0x42($s0)
    addu $a1, $v0, $zero
    bne $v1, $zero, 1f
     addu $a0, $v1, $zero
    li $v0, 0x1
    sh $v0, 0x42($s0)
    sh $zero, 0x46($s0)
    lw $v1, 0x44($a1)
    addu $a0, $s0, $zero
    lui $v0, 0x30                        # 0x00300000
    sw $v0, 0x30($a0)
    li $v0, 0x1
    lui $a1, %hi(coin_thief_appear_steps)
    addiu $a1, $a1, %lo(coin_thief_appear_steps)
    sw $zero, 0x2C($a0)
    sw $zero, 0x34($a0)
    sh $zero, 0x40($a0)
    sw $v0, 0x4C($a0)
    addiu $v1, $v1, 0xF40
    jal CoinThiefAnimateOnce
     sw $v1, 0x4($a0)
    lui $a0, %hi(CoinThiefAppear)
    jal TaskRunStep
     addiu $a0, $a0, %lo(CoinThiefAppear)
    j 2f
     nop
1:
    lbu $v0, 0x76($a1)
    bne $v0, $zero, 2f
     addiu $v0, $a0, -0x1
    sh $v0, 0x42($s0)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004393C CoinThiefAppear
# WHAT IT DOES: Lets the thief appear over its sender.
# HOW: Shows its first list once; its sound is heard once.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefAppear, "ax", @progbits
.globl CoinThiefAppear
CoinThiefAppear:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lui $a1, %hi(coin_thief_appear_steps)
    addiu $a1, $a1, %lo(coin_thief_appear_steps)
    jal CoinThiefAnimateOnce
     addu $a0, $s1, $zero
    beq $v0, $zero, 1f
     li $v0, 0x1
    lui $a0, %hi(CoinThiefFlyUp)
    addiu $a0, $a0, %lo(CoinThiefFlyUp)
    sw $zero, 0x38($s1)
    sh $zero, 0x40($s1)
    jal TaskSetStep
     sh $v0, 0x42($s1)
1:
    lw $a1, 0x24($s1)
    addiu $a0, $s1, 0x2C
    addiu $s0, $s1, 0x8
    addu $a2, $s0, $zero
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    lw $v0, 0x4C($s1)
    beq $v0, $zero, 2f
     addu $a0, $s0, $zero
    sw $zero, 0x4C($s1)
    jal SoundAt
     li $a1, 0x12
2:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
3:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800439F4 CoinThiefFlyUp
# WHAT IT DOES: Lets the thief fly up.
# HOW: Faster and faster, to 0x60 units over its sender.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefFlyUp, "ax", @progbits
.globl CoinThiefFlyUp
CoinThiefFlyUp:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lui $a1, %hi(coin_thief_fly_steps)
    addiu $a1, $a1, %lo(coin_thief_fly_steps)
    jal CoinThiefAnimateRound
     addu $a0, $s1, $zero
    lw $v0, 0x38($s1)
    lw $a0, 0x30($s1)
    ori $v1, $zero, 0x8000
    addu $v0, $v0, $v1
    addu $a0, $a0, $v0
    sw $v0, 0x38($s1)
    lui $v0, 0x60                        # 0x00600000
    slt $v0, $v0, $a0
    beq $v0, $zero, 1f
     sw $a0, 0x30($s1)
    lui $a0, %hi(CoinThiefSwoop)
    addiu $a0, $a0, %lo(CoinThiefSwoop)
    li $v0, 0x1
    sh $zero, 0x48($s1)
    sh $zero, 0x40($s1)
    jal TaskSetStep
     sh $v0, 0x42($s1)
1:
    lw $a1, 0x24($s1)
    addiu $a0, $s1, 0x2C
    addu $s0, $zero, $zero
    addiu $a2, $s1, 0x8
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80043AB4 CoinThiefSwoop
# WHAT IT DOES: Lets the thief swoop down on the target and up again.
# HOW: Its height is 0x70 units less a sine; in the middle it takes the coins, and gives them to its sender when it is up again.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefSwoop, "ax", @progbits
.globl CoinThiefSwoop
CoinThiefSwoop:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 4f
     nop
    lhu $v0, 0x48($s1)
    addiu $v0, $v0, 0x80
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0x48($s1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 8
    lh $a0, 0x48($s1)
    lui $v0, 0x70                        # 0x00700000
    subu $v0, $v0, $v1
    sw $v0, 0x30($s1)
    slti $v0, $a0, 0x800
    beq $v0, $zero, 1f
     li $v0, 0x800
    lui $a1, %hi(coin_thief_swoop_steps)
    addiu $a1, $a1, %lo(coin_thief_swoop_steps)
    j 3f
     addu $a0, $s1, $zero
1:
    bne $a0, $v0, 2f
     addu $a0, $s1, $zero
    lw $a0, 0x28($s1)
    li $v0, 0x1
    sh $zero, 0x40($s1)
    jal PurseCountCoins
     sh $v0, 0x42($s1)
    lw $a0, 0x28($s1)
    subu $a1, $zero, $v0
    jal PurseAddCoins
     sw $v0, 0x3C($s1)
    addu $a0, $s1, $zero
2:
    lui $a1, %hi(coin_thief_carry_steps)
    addiu $a1, $a1, %lo(coin_thief_carry_steps)
3:
    jal CoinThiefAnimateRound
     nop
    lh $v1, 0x48($s1)
    li $v0, 0xC00
    bne $v1, $v0, 4f
     li $v0, 0x1
    lw $a0, 0x24($s1)
    lw $a1, 0x3C($s1)
    sh $zero, 0x40($s1)
    jal PurseAddCoins
     sh $v0, 0x42($s1)
    lui $a0, %hi(CoinThiefLinger)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinThiefLinger)
4:
    lw $a1, 0x28($s1)
    addiu $a0, $s1, 0x2C
    addiu $s0, $s1, 0x8
    addu $a2, $s0, $zero
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    lh $v1, 0x48($s1)
    li $v0, 0x80
    bnel $v1, $v0, 5f
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
    jal SoundAt
     li $a1, 0x1C
    addu $s0, $zero, $zero
5:
    addu $a0, $s0, $zero
6:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 6b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80043C00 CoinThiefLinger
# WHAT IT DOES: Lets the thief stay a moment over the target.
# HOW: Shows a list once, then its sound again.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefLinger, "ax", @progbits
.globl CoinThiefLinger
CoinThiefLinger:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lui $a1, %hi(coin_thief_linger_steps)
    addiu $a1, $a1, %lo(coin_thief_linger_steps)
    jal CoinThiefAnimateOnce
     addu $a0, $s1, $zero
    beq $v0, $zero, 1f
     addiu $a0, $s1, 0x8
    li $a1, 0x12
    li $v0, 0x1
    sh $zero, 0x40($s1)
    jal SoundAt
     sh $v0, 0x42($s1)
    lui $a0, %hi(CoinThiefVanish)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinThiefVanish)
1:
    lw $a1, 0x28($s1)
    addiu $a0, $s1, 0x2C
    addu $s0, $zero, $zero
    addiu $a2, $s1, 0x8
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80043CA4 CoinThiefVanish
# WHAT IT DOES: Lets the thief vanish.
# HOW: Shows its last list once and ends.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefVanish, "ax", @progbits
.globl CoinThiefVanish
CoinThiefVanish:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 1f
     nop
    lui $a1, %hi(coin_thief_vanish_steps)
    addiu $a1, $a1, %lo(coin_thief_vanish_steps)
    jal CoinThiefAnimateOnce
     addu $a0, $s1, $zero
    beq $v0, $zero, 1f
     nop
    jal TaskEnd
     nop
1:
    lw $a1, 0x28($s1)
    addiu $a0, $s1, 0x2C
    addu $s0, $zero, $zero
    addiu $a2, $s1, 0x8
    jal PointThroughXform
     addiu $a1, $a1, 0x9F0
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80043D30 CoinThiefFree
# WHAT IT DOES: Gives the thief's sheet back when it ends.
# HOW: One block.
# Entry: its work. Exit: nothing.
.section .text.CoinThiefFree, "ax", @progbits
.globl CoinThiefFree
CoinThiefFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80043D5C CoinThiefSend
# WHAT IT DOES: Sends a thief from one rider to another.
# HOW: A task of kind 0.
# Entry: who sends it, the target, how many frames it waits. Exit: nothing.
.section .text.CoinThiefSend, "ax", @progbits
.globl CoinThiefSend
CoinThiefSend:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    lui $a0, %hi(CoinThiefInit)
    addiu $a0, $a0, %lo(CoinThiefInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x1C($sp)
    jal TaskStart
     li $a3, 0xDC
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x24($v0)
    sw $s1, 0x28($v0)
    sh $s2, 0x42($v0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
