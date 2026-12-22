# How many play: a number from one to the count of pads that are plugged in. What
# stands on the screen is drawn by an overlay's tasks.

.set noreorder
.set noat
.set nomacro

# @routine 80022130 PlayerCountInit
# WHAT IT DOES: Opens the question how many players there are.
# HOW: Copies the overlay in that draws it, counts the pads and proposes the number of the last time, as far as there are pads for it.
# Entry: nothing. Exit: nothing.
.section .text.PlayerCountInit, "ax", @progbits
.globl PlayerCountInit
PlayerCountInit:
    addiu $sp, $sp, -0x30
    li $a0, 0x1E8
    sw $ra, 0x2C($sp)
    jal SceneGetMemory
     sw $s0, 0x28($sp)
    lui $a0, 0x1E                        # 0x001E0000
    addiu $a0, $a0, -0x4860
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x3F30
    lui $a2, %hi(CountNumberStart)
    addiu $a2, $a2, %lo(CountNumberStart)
    lui $a3, %hi(CountNumberStart)
    addiu $a3, $a3, %lo(CountNumberStart)
    lui $v1, %hi(count_number_frames)
    addiu $v1, $v1, %lo(count_number_frames)
    sw $v1, 0x10($sp)
    lui $v1, %hi(count_number_frames)
    addiu $v1, $v1, %lo(count_number_frames)
    sw $v1, 0x14($sp)
    lui $v1, %hi(player_count_data_end)
    addiu $v1, $v1, %lo(player_count_data_end)
    sw $v1, 0x18($sp)
    lui $v1, %hi(player_count_data_end)
    addiu $v1, $v1, %lo(player_count_data_end)
    sw $v1, 0x1C($sp)
    lui $v1, %hi(player_count_data_end)
    addiu $v1, $v1, %lo(player_count_data_end)
    addu $s0, $v0, $zero
    jal RomLoadOverlay
     sw $v1, 0x20($sp)
    li $a0, 0x14
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $v1, $zero, $zero
    sh $zero, 0x1E0($s0)
    sb $zero, 0x1E5($s0)
    sb $zero, 0x1E4($s0)
    sb $zero, 0x1E6($s0)
1:
    lui $v0, %hi(pads_present)
    lbu $v0, %lo(pads_present)($v0)
    srav $v0, $v0, $v1
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     addiu $v1, $v1, 0x1
    lbu $v0, 0x1E4($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x1E4($s0)
2:
    slti $v0, $v1, 0x4
    bne $v0, $zero, 1b
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    beq $v0, $zero, 3f
     addiu $v0, $v0, -0x1
    j 4f
     sh $v0, 0x1E2($s0)
3:
    sh $zero, 0x1E2($s0)
4:
    lhu $v0, 0x1E2($s0)
    lbu $v1, 0x1E4($s0)
    addiu $v0, $v0, 0x1
    slt $v0, $v1, $v0
    beq $v0, $zero, 5f
     addiu $v0, $v1, -0x1
    sh $v0, 0x1E2($s0)
5:
    addu $a0, $s0, $zero
    li $a1, 0x8
    li $a2, 0xA
    jal MenuViewFullScreen
     li $a3, 0x1
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x6EF0
    lui $a1, 0x43                        # 0x00430000
    addiu $a1, $a1, -0xE30
    jal LoadPacked
     ori $a2, $zero, 0xEEE8
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    jal LoadPacked
     sw $v0, 0x1D8($s0)
    lui $a0, %hi(CountCornersStart)
    addiu $a0, $a0, %lo(CountCornersStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sw $v0, 0x1DC($s0)
    lui $a0, %hi(CountAskedSignStart)
    addiu $a0, $a0, %lo(CountAskedSignStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(PlayerCountFiguresEnter)
    jal SceneSetStep
     addiu $a0, $a0, %lo(PlayerCountFiguresEnter)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80022304 PlayerCountFiguresEnter
# WHAT IT DOES: Brings the four figures in while the picture fades in.
# HOW: One after the other at every second step of the fade, then the rest of the tasks, and the player may choose.
# Entry: nothing. Exit: nothing.
.section .text.PlayerCountFiguresEnter, "ax", @progbits
.globl PlayerCountFiguresEnter
PlayerCountFiguresEnter:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal ViewFadeLeft
     addu $a0, $s0, $zero
    addu $a0, $v0, $zero
    bne $a0, $zero, 1f
     nop
    lui $a0, %hi(PlayerCountChoose)
    addiu $a0, $a0, %lo(PlayerCountChoose)
    jal SceneSetStep
     sh $zero, 0x1E0($s0)
    lui $a0, %hi(CountLineStart)
    addiu $a0, $a0, %lo(CountLineStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(CountSignStart)
    addiu $a0, $a0, %lo(CountSignStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    j 2f
     nop
1:
    lhu $v1, 0x1E0($s0)
    sltiu $v0, $v1, 0x4
    beq $v0, $zero, 2f
     sll $v1, $v1, 1
    li $v0, 0xC
    subu $v0, $v0, $v1
    bne $a0, $v0, 2f
     addu $a1, $zero, $zero
    lui $a0, %hi(CountNumberStart)
    addiu $a0, $a0, %lo(CountNumberStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lhu $v1, 0x1E0($s0)
    sb $v1, 0x2B($v0)
    lhu $v0, 0x1E0($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x1E0($s0)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800223CC PlayerCountChoose
# WHAT IT DOES: Runs the choice of the number of players.
# HOW: By state: the number, a short wait, and the question whether it is right. Going back is asked about too.
# Entry: nothing. Exit: nothing.
.section .text.PlayerCountChoose, "ax", @progbits
.globl PlayerCountChoose
PlayerCountChoose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x1E6($s0)
    li $v0, 0x1
    beq $v1, $v0, 6f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 12f
     nop
1:
    beq $v1, $v0, 7f
     li $v0, 0xA
    beq $v1, $v0, 9f
     nop
    j 12f
     nop
2:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 3f
     lui $v0, 0x4                         # 0x00040000
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    li $v0, 0xA
    j 12f
     sb $v0, 0x1E6($s0)
3:
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     nop
    lbu $v0, 0x1E4($s0)
    lhu $v1, 0x1E2($s0)
    addiu $v0, $v0, -0x1
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     addiu $v0, $v1, 0x1
    sh $v0, 0x1E2($s0)
    j 8f
     li $a0, 0x2B
4:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    and $v0, $v0, $v1
    beq $v0, $zero, 5f
     nop
    lhu $v0, 0x1E2($s0)
    beq $v0, $zero, 5f
     addiu $v0, $v0, -0x1
    sh $v0, 0x1E2($s0)
    j 8f
     li $a0, 0x2B
5:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 12f
     li $a0, 0x2C
    addu $a1, $zero, $zero
    li $v0, 0x1
    sb $v0, 0x1E6($s0)
    jal ChannelPlayFullLowEcho
     sh $zero, 0x1E0($s0)
    j 12f
     nop
6:
    lhu $v0, 0x1E0($s0)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0x1E0($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 12f
     li $v0, 0x2
    sh $zero, 0x1E0($s0)
    j 12f
     sb $v0, 0x1E6($s0)
7:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    bne $v0, $zero, 10f
     andi $v0, $v1, 0x8000
    beq $v0, $zero, 12f
     li $v0, 0x1
    sb $v0, 0x1E5($s0)
    li $a0, 0x2D
8:
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    j 12f
     nop
9:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 11f
     andi $v0, $v1, 0x8000
10:
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    j 12f
     sb $zero, 0x1E6($s0)
11:
    beq $v0, $zero, 12f
     li $v0, 0x63
    sb $v0, 0x1E5($s0)
12:
    lbu $v0, 0x1E5($s0)
    beq $v0, $zero, 15f
     nop
    jal SongFadeOut
     li $a0, 0xA
    lbu $v1, 0x1E5($s0)
    li $v0, 0x63
    bne $v1, $v0, 13f
     addu $a0, $s0, $zero
    li $a1, 0xFF
    j 14f
     li $a2, 0x8
13:
    li $a1, 0xFF
    li $a2, 0x10
14:
    jal ViewFade
     nop
    lui $a0, %hi(PlayerCountClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(PlayerCountClose)
15:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800225C8 PlayerCountClose
# WHAT IT DOES: Closes the scene once it is dark.
# HOW: Ends its tasks at once, since their code is in an overlay, gives the files back and writes the number down.
# Entry: nothing. Exit: nothing.
.section .text.PlayerCountClose, "ax", @progbits
.globl PlayerCountClose
PlayerCountClose:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s0, $v0, $zero
    jal ViewFadeLeft
     addu $a0, $s0, $zero
    bne $v0, $zero, 3f
     nop
    jal TaskEndAll
     nop
    jal ViewRemove
     addu $a0, $s0, $zero
    lw $a0, 0x1D8($s0)
    jal BlockFree
     nop
    lw $a0, 0x1DC($s0)
    jal BlockFree
     sw $v0, 0x1D8($s0)
    lbu $v1, 0x1E5($s0)
    sw $v0, 0x1DC($s0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(PlayerCountReturnOn)
    jal SceneEnd
     addiu $a0, $a0, %lo(PlayerCountReturnOn)
    lbu $v0, 0x1E3($s0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x8($v1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    blez $v0, 3f
     addu $a0, $zero, $zero
1:
    lui $v0, %hi(default_riders_of_players)
    addu $v0, $v0, $a0
    lbu $v0, %lo(default_riders_of_players)($v0)
    addu $v1, $v1, $a0
    sb $v0, 0x9($v1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    beq $v0, $zero, 3f
     nop
    j 1b
     nop
2:
    lui $a0, %hi(PlayerCountReturnBack)
    jal SceneEnd
     addiu $a0, $a0, %lo(PlayerCountReturnBack)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800226B0 PlayerCountReturnOn
# WHAT IT DOES: Tells the scene before that the number is chosen.
# HOW: Its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.PlayerCountReturnOn, "ax", @progbits
.globl PlayerCountReturnOn
PlayerCountReturnOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800226CC PlayerCountReturnBack
# WHAT IT DOES: Tells the scene before that the player went back.
# HOW: Its result is 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.PlayerCountReturnBack, "ax", @progbits
.globl PlayerCountReturnBack
PlayerCountReturnBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
