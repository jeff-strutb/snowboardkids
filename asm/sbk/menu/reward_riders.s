# The riders in the reward scene: the player's in front, four others in a row.

.set noreorder
.set noat
.set nomacro

# @routine 80053DFC RewardFrontRiderUpdate
# WHAT IT DOES: Runs the front rider once the fade is over.
# HOW: Moves the figure on and draws it.
# Entry: the rider, not used. Exit: nothing.
.section .text.RewardFrontRiderUpdate, "ax", @progbits
.globl RewardFrontRiderUpdate
RewardFrontRiderUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal FigurePlayLoop
     move $a0, $zero
    jal FigureShowAgain
     move $a0, $zero
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053E28 RewardFrontRiderAwaitLight
# WHAT IT DOES: Keeps the front rider still during the fade, then lets it call
#   out and move.
# HOW: While the screen is dark at all it is drawn another way.
# Entry: the rider. Exit: nothing.
.section .text.RewardFrontRiderAwaitLight, "ax", @progbits
.globl RewardFrontRiderAwaitLight
RewardFrontRiderAwaitLight:
    lui $t6, %hi(screen_dark)
    lh $t6, %lo(screen_dark)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 2f
     move $a2, $a0
    lbu $t7, 0x18($a0)
    li $a1, 0x32
    beq $t7, $zero, 1f
     nop
    lhu $t8, 0x10($a0)
    lui $a0, %hi(reward_front_voices)
    sll $t9, $t8, 1
    addu $a0, $a0, $t9
    lh $a0, %lo(reward_front_voices)($a0)
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
    sb $zero, 0x18($a2)
1:
    move $a0, $zero
    jal FigurePlayLoop
     sw $a2, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $a1, %hi(RewardFrontRiderUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RewardFrontRiderUpdate)
    jal FigureShowAgain
     move $a0, $zero
    b 3f
     lw $ra, 0x14($sp)
2:
    jal FigureShow
     move $a0, $zero
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053EBC RewardFrontRiderInit
# WHAT IT DOES: Starts the front rider.
# HOW: Figure 0 gets its character and its motion, at the middle and unturned.
# Entry: the rider. Exit: nothing.
.section .text.RewardFrontRiderInit, "ax", @progbits
.globl RewardFrontRiderInit
RewardFrontRiderInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    move $a2, $a0
    sb $t6, 0x18($a0)
    lhu $a1, 0x10($a2)
    sw $a2, 0x18($sp)
    jal FigureInit
     move $a0, $zero
    lw $t7, 0x18($sp)
    lui $a1, %hi(reward_front_motions)
    lhu $t8, 0x10($t7)
    move $a0, $zero
    addu $a1, $a1, $t8
    lbu $a1, %lo(reward_front_motions)($a1)
    jal FigureStartMotion
     nop
    jal FigurePlayLoop
     move $a0, $zero
    move $a0, $zero
    move $a1, $zero
    move $a2, $zero
    jal FigurePlace
     move $a3, $zero
    move $a0, $zero
    move $a1, $zero
    move $a2, $zero
    jal FigureTurn
     move $a3, $zero
    lw $a0, 0x18($sp)
    lui $a1, %hi(RewardFrontRiderAwaitLight)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RewardFrontRiderAwaitLight)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053F50 RewardRowRiderUpdate
# WHAT IT DOES: Runs a rider of the row.
# HOW: Each starts to move fifteen frames after the one before.
# Entry: the rider. Exit: nothing.
.section .text.RewardRowRiderUpdate, "ax", @progbits
.globl RewardRowRiderUpdate
RewardRowRiderUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x1C($a0)
    move $a2, $a0
    bne $v0, $zero, 1f
     addiu $t6, $v0, -0x1
    lw $a0, 0x18($a0)
    jal FigurePlayLoop
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    b 2f
     lw $a0, 0x18($a2)
1:
    sh $t6, 0x1C($a2)
    lw $a0, 0x18($a2)
2:
    jal FigureShowInView
     li $a1, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053FA0 RewardRowRiderInit
# WHAT IT DOES: Starts a rider of the row.
# HOW: Its figure's number says where it stands and how long it waits; it is
#   turned by half.
# Entry: the rider. Exit: nothing.
.section .text.RewardRowRiderInit, "ax", @progbits
.globl RewardRowRiderInit
RewardRowRiderInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    lw $a0, 0x18($a0)
    lhu $a1, 0x10($s0)
    sll $t6, $a0, 4
    subu $t6, $t6, $a0
    jal FigureInit
     sh $t6, 0x1C($s0)
    lhu $t7, 0x10($s0)
    lui $a1, %hi(reward_row_motions)
    addu $a1, $a1, $t7
    lbu $a1, %lo(reward_row_motions)($a1)
    lw $a0, 0x18($s0)
    jal FigureStartMotion
     nop
    lw $a0, 0x18($s0)
    jal FigurePlayLoop
     nop
    lw $a0, 0x18($s0)
    lui $a1, %hi(reward_row_places)
    sll $t8, $a0, 2
    addu $a1, $a1, $t8
    lw $a1, %lo(reward_row_places)($a1)
    lui $a2, 0xFFB5                      # 0xFFB50000
    jal FigurePlace
     lui $a3, 0xA0                        # 0x00A00000
    lw $a0, 0x18($s0)
    move $a1, $zero
    li $a2, 0x800
    jal FigureTurn
     move $a3, $zero
    lui $a1, %hi(RewardRowRiderUpdate)
    addiu $a1, $a1, %lo(RewardRowRiderUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80054044 RewardRowRiderMake
# WHAT IT DOES: Makes a rider of the row.
# HOW: Leaves the rest to its first frame.
# Entry: the figure's number, 1 to 4; the character. Exit: nothing.
.section .text.RewardRowRiderMake, "ax", @progbits
.globl RewardRowRiderMake
RewardRowRiderMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    move $a3, $a1
    lui $a0, %hi(RewardRowRiderInit)
    addiu $a0, $a0, %lo(RewardRowRiderInit)
    move $a1, $zero
    jal ObjectMakeWithArg
     li $a2, 0x64
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    sw $t6, 0x18($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
