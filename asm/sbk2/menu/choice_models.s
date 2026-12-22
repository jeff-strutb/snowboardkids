# The models on the screen where riders and boards are chosen: each player's
# board, which turns in its window and slides out for the next one, and each
# player's rider, who comes in when the board is taken.

.set noreorder
.set noat
.set nomacro

# @routine 80023E30 ChoiceBoardInit
# WHAT IT DOES: Puts a player's board on show: the task's first run.
# HOW: Tilts it, sets it a little back from the middle, loads its shapes, pictures and colors and takes over the light of the player's window.
# Entry: the task, with its player. Exit: nothing.
.section .text.ChoiceBoardInit, "ax", @progbits
.globl ChoiceBoardInit
ChoiceBoardInit:
    addiu $sp, $sp, -0x70
    sw $s2, 0x58($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s5, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    addiu $s4, $s2, 0x5C
    addu $a0, $s4, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s5, $v0, $zero
    addiu $s3, $s2, 0x3C
    addu $a0, $s3, $zero
    addu $a1, $s4, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s0, $sp, 0x30
    addu $a0, $s0, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s1, $sp, 0x10
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addu $a0, $s1, $zero
    li $a1, 0x1000
    jal TurnYX
     li $a2, 0x800
    addu $a0, $s0, $zero
    jal TurnZ
     li $a1, 0x1F00
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal XformJoin
     addu $a2, $s3, $zero
    jal Sine
     li $a0, 0x1800
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 9
    subu $v0, $zero, $v1
    bltzl $v0, 1f
     addiu $v0, $v0, 0x1FFF
1:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x70($s2)
    jal Cosine
     li $a0, 0x1800
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 9
    subu $v0, $zero, $v1
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FFF
2:
    addiu $a0, $sp, 0x24
    addiu $a1, $s2, 0x70
    li $a2, 0xC
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    jal memcpy
     sw $v0, 0x78($s2)
    addu $a0, $s3, $zero
    addu $a1, $s4, $zero
    jal XformJoin
     addu $a2, $s1, $zero
    lbu $a1, 0xA1($s2)
    addu $a0, $s1, $zero
    addu $a2, $s2, $zero
    sll $a1, $a1, 5
    addiu $a1, $a1, 0x17F8
    jal XformJoin
     addu $a1, $s5, $a1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0xA1($s2)
    addu $v0, $v0, $v1
    lbu $s0, 0xD($v0)
    sb $s0, 0xA2($s2)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $s0, $v0
    lbu $s1, 0x30($v0)
    addu $a0, $s0, $zero
    jal BoardListsFind
     addiu $s1, $s1, -0x1
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    andi $a0, $s1, 0xFF
    jal BoardPaintLoad
     sw $v0, 0x28($s2)
    lbu $v1, 0xA1($s2)
    sw $v0, 0x2C($s2)
    li $v0, 0xFF
    sb $v0, 0x34($s2)
    sb $v0, 0x35($s2)
    sb $v0, 0x36($s2)
    li $v0, 0x80
    sb $v0, 0x38($s2)
    sb $v0, 0x39($s2)
    sb $v0, 0x3A($s2)
    addu $v1, $s5, $v1
    lbu $v0, 0x18C8($v1)
    lui $a0, %hi(ChoiceBoardEnd)
    addiu $a0, $a0, %lo(ChoiceBoardEnd)
    jal TaskSetEnd
     sb $v0, 0xA0($s2)
    lui $a0, %hi(ChoiceBoardShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceBoardShow)
    lw $ra, 0x68($sp)
    lw $s5, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80024048 ChoiceBoardShow
# WHAT IT DOES: Shows a player's board while it is being chosen.
# HOW: Follows the light of the window; it turns by the board's angle on the last entry and by the rider's elsewhere. When the kind or the board has moved on it gives its files back and gets the new board: slid in after a move, in place otherwise.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBoardShow, "ax", @progbits
.globl ChoiceBoardShow
ChoiceBoardShow:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0xA1($s0)
    addu $s1, $v0, $zero
    lbu $v0, 0xA0($s0)
    addu $v1, $s1, $v1
    lbu $v1, 0x18C8($v1)
    beq $v0, $v1, 1f
     addu $a0, $s0, $zero
    lbu $a1, 0xA1($s0)
    jal ChoiceBoardSetLight
     sb $v1, 0xA0($s0)
1:
    lbu $v0, 0xA1($s0)
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    addu $v0, $s1, $v0
    lbu $v1, 0x18A8($v0)
    li $a2, 0x20
    lbu $a3, 0x18B0($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    jal memcpy
     addu $s2, $a3, $v0
    addiu $a0, $sp, 0x24
    addiu $a1, $s0, 0x70
    jal memcpy
     li $a2, 0xC
    lbu $a0, 0xA1($s0)
    lbu $v0, 0x18CC($s1)
    addu $v1, $s1, $a0
    lbu $v1, 0x18D2($v1)
    addiu $v0, $v0, -0x1
    bne $v1, $v0, 2f
     sll $v0, $a0, 1
    addu $a0, $v0, $s1
    lhu $v1, 0x1898($a0)
    li $v0, 0x1
    beq $v1, $v0, 2f
     nop
    lhu $a1, 0x1888($a0)
    j 3f
     addiu $a0, $s0, 0x5C
2:
    lbu $v0, 0xA1($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    lhu $v0, 0x1880($v0)
    addiu $a0, $s0, 0x5C
    li $a1, 0x2000
    subu $a1, $a1, $v0
    andi $a1, $a1, 0xFFFF
3:
    jal TurnY
     nop
    addiu $a0, $s0, 0x3C
    addiu $a1, $s0, 0x5C
    jal XformJoin
     addiu $a2, $sp, 0x10
    lbu $a1, 0xA1($s0)
    addiu $a0, $sp, 0x10
    addu $a2, $s0, $zero
    sll $a1, $a1, 5
    addiu $a1, $a1, 0x17F8
    jal XformJoin
     addu $a1, $s1, $a1
    lbu $a0, 0xA1($s0)
    sll $v0, $a0, 1
    addu $v0, $v0, $s1
    lhu $v0, 0x1898($v0)
    xori $v1, $v0, 0x4
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x9
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 4f
     andi $v0, $s2, 0xFF
    lw $a0, 0x24($s0)
    jal BlockFree
     nop
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lui $a0, %hi(ChoiceBoardReplace)
    j 5f
     addiu $a0, $a0, %lo(ChoiceBoardReplace)
4:
    lbu $v1, 0xA2($s0)
    beq $v0, $v1, 6f
     nop
    lw $a0, 0x24($s0)
    jal BlockFree
     sb $s2, 0xA2($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lui $a0, %hi(ChoiceBoardReload)
    addiu $a0, $a0, %lo(ChoiceBoardReload)
5:
    jal TaskSetStep
     sw $v0, 0x2C($s0)
    j 7f
     nop
6:
    jal LitSingleShow
     addu $a1, $s0, $zero
7:
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80024220 ChoiceBoardReload
# WHAT IT DOES: Gets the files of another board that stands in the same place.
# HOW: Loads them by the board's number and by the color it is owned in.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBoardReload, "ax", @progbits
.globl ChoiceBoardReload
ChoiceBoardReload:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lbu $a0, 0xA2($s0)
    addu $v0, $a0, $v0
    lbu $s1, 0x30($v0)
    jal BoardListsFind
     addiu $s1, $s1, -0x1
    lbu $a0, 0xA2($s0)
    jal BoardModelLoad
     sw $v0, 0x20($s0)
    lbu $a0, 0xA2($s0)
    jal BoardPicturesLoad
     sw $v0, 0x24($s0)
    andi $a0, $s1, 0xFF
    jal BoardPaintLoad
     sw $v0, 0x28($s0)
    lui $a0, %hi(ChoiceBoardShow)
    addiu $a0, $a0, %lo(ChoiceBoardShow)
    jal TaskSetStep
     sw $v0, 0x2C($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024298 ChoiceBoardReplace
# WHAT IT DOES: Gets the board that has been moved to and sets it beside the window, ready to slide in.
# HOW: Takes the player's stage, but its x from the table, on the side the move came from.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBoardReplace, "ax", @progbits
.globl ChoiceBoardReplace
ChoiceBoardReplace:
    addiu $sp, $sp, -0x48
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addiu $s4, $s1, 0x7C
    addu $a0, $s4, $zero
    lbu $a1, 0xA1($s1)
    li $a2, 0x20
    addu $s3, $v0, $zero
    sll $a1, $a1, 5
    addu $a1, $a1, $s3
    jal memcpy
     addiu $a1, $a1, 0x17F8
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0xA1($s1)
    lbu $v0, 0x8($v0)
    addu $v1, $s3, $v1
    lbu $v1, 0x18C0($v1)
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(choice_slide_ends)
    addu $v1, $v1, $v0
    lw $v1, %lo(choice_slide_ends)($v1)
    lbu $v0, 0xA1($s1)
    addu $v0, $s3, $v0
    sw $v1, 0x90($s1)
    sw $v1, 0x9C($s1)
    lbu $v1, 0x18A8($v0)
    lbu $s0, 0x18B0($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $s0, $s0, $v0
    sb $s0, 0xA2($s1)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    andi $v1, $s0, 0xFF
    addu $v0, $v0, $v1
    lbu $s2, 0x30($v0)
    andi $s0, $s0, 0xFF
    addu $a0, $s0, $zero
    jal BoardListsFind
     addiu $s2, $s2, -0x1
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s1)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s1)
    andi $a0, $s2, 0xFF
    jal BoardPaintLoad
     sw $v0, 0x28($s1)
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x2C($s1)
    addiu $a0, $sp, 0x24
    addiu $a1, $s1, 0x70
    jal memcpy
     li $a2, 0xC
    lbu $v0, 0xA1($s1)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $a1, 0x1888($v0)
    addiu $s0, $s1, 0x5C
    jal TurnY
     addu $a0, $s0, $zero
    addiu $a0, $s1, 0x3C
    addu $a1, $s0, $zero
    jal XformJoin
     addu $a2, $s2, $zero
    addu $a0, $s2, $zero
    addu $a1, $s4, $zero
    jal XformJoin
     addu $a2, $s1, $zero
    lui $a0, %hi(ChoiceBoardSlideIn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceBoardSlideIn)
    lw $ra, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80024414 ChoiceBoardSlideIn
# WHAT IT DOES: Slides a player's new board in.
# HOW: A step a frame from the side it started on until it is in the middle, then counts it as arrived.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBoardSlideIn, "ax", @progbits
.globl ChoiceBoardSlideIn
ChoiceBoardSlideIn:
    addiu $sp, $sp, -0x48
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addiu $s1, $sp, 0x10
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    lw $s0, 0x9C($s2)
    addu $s3, $v0, $zero
    lui $v1, 0x10                        # 0x00100000
    lui $v0, 0xFFF0                      # 0xFFF00000
    slt $s0, $zero, $s0
    subu $s0, $zero, $s0
    and $s0, $s0, $v0
    jal memcpy
     or $s0, $s0, $v1
    addiu $a0, $sp, 0x24
    addiu $a1, $s2, 0x70
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x90($s2)
    lbu $v1, 0xA1($s2)
    addu $v0, $v0, $s0
    sll $v1, $v1, 1
    addu $v1, $v1, $s3
    sw $v0, 0x90($s2)
    lhu $a1, 0x1888($v1)
    addiu $s0, $s2, 0x5C
    jal TurnY
     addu $a0, $s0, $zero
    addiu $a0, $s2, 0x3C
    addu $a1, $s0, $zero
    jal XformJoin
     addu $a2, $s1, $zero
    addu $a0, $s1, $zero
    addiu $a1, $s2, 0x7C
    jal XformJoin
     addu $a2, $s2, $zero
    lbu $a0, 0xA1($s2)
    jal LitSingleShow
     addu $a1, $s2, $zero
    lw $v0, 0x90($s2)
    bne $v0, $zero, 1f
     nop
    lbu $v1, 0xA1($s2)
    addu $v1, $s3, $v1
    lbu $v0, 0x18C4($v1)
    lui $a0, %hi(ChoiceBoardWaitMoveOver)
    addiu $a0, $a0, %lo(ChoiceBoardWaitMoveOver)
    addiu $v0, $v0, 0x1
    jal TaskRunStep
     sb $v0, 0x18C4($v1)
1:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80024518 ChoiceBoardWaitMoveOver
# WHAT IT DOES: Shows the board that has slid in until the move is over.
# HOW: Draws it turning on its stage while the player's state is still that of a move.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBoardWaitMoveOver, "ax", @progbits
.globl ChoiceBoardWaitMoveOver
ChoiceBoardWaitMoveOver:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s3, $v0, $zero
    addiu $a0, $sp, 0x24
    addiu $a1, $s0, 0x70
    jal memcpy
     li $a2, 0xC
    lbu $v0, 0xA1($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $a1, 0x1888($v0)
    addiu $s1, $s0, 0x5C
    jal TurnY
     addu $a0, $s1, $zero
    addiu $a0, $s0, 0x3C
    addu $a1, $s1, $zero
    jal XformJoin
     addu $a2, $s2, $zero
    addu $a0, $s2, $zero
    addiu $a1, $s0, 0x7C
    jal XformJoin
     addu $a2, $s0, $zero
    lbu $a0, 0xA1($s0)
    jal LitSingleShow
     addu $a1, $s0, $zero
    lbu $v0, 0xA1($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    lhu $v0, 0x1898($v0)
    xori $v1, $v0, 0x4
    sltu $v1, $zero, $v1
    xori $v0, $v0, 0x9
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 1f
     nop
    lui $a0, %hi(ChoiceBoardShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceBoardShow)
1:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80024600 ChoiceBoardEnd
# WHAT IT DOES: Gives back the files of the board on show when its task ends.
# HOW: Frees the three of them.
# Entry: the task. Exit: nothing.
.section .text.ChoiceBoardEnd, "ax", @progbits
.globl ChoiceBoardEnd
ChoiceBoardEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80024644 ChoiceOldBoardInit
# WHAT IT DOES: Puts up the board a player has just left, to slide out while the new one comes in: the task's first run.
# HOW: Sets it up as ChoiceBoardInit does, on a stage of its own, with the old kind and the old one of that kind.
# Entry: the task, with its player. Exit: nothing.
.section .text.ChoiceOldBoardInit, "ax", @progbits
.globl ChoiceOldBoardInit
ChoiceOldBoardInit:
    addiu $sp, $sp, -0x98
    sw $s2, 0x78($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x90($sp)
    sw $s7, 0x8C($sp)
    sw $s6, 0x88($sp)
    sw $s5, 0x84($sp)
    sw $s4, 0x80($sp)
    sw $s3, 0x7C($sp)
    sw $s1, 0x74($sp)
    jal SceneMemory
     sw $s0, 0x70($sp)
    addiu $s6, $sp, 0x50
    addu $a0, $s6, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s4, $v0, $zero
    addiu $s5, $s2, 0x5C
    addu $a0, $s5, $zero
    addu $a1, $s6, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s3, $s2, 0x3C
    addu $a0, $s3, $zero
    addu $a1, $s5, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s1, $sp, 0x30
    addu $a0, $s1, $zero
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0x20
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    lbu $a1, 0xA1($s2)
    addiu $s7, $s2, 0x7C
    addu $a0, $s7, $zero
    li $a2, 0x20
    sll $a1, $a1, 5
    addu $a1, $a1, $s4
    jal memcpy
     addiu $a1, $a1, 0x17F8
    addu $a0, $s0, $zero
    li $a1, 0x1000
    jal TurnYX
     li $a2, 0x800
    addu $a0, $s1, $zero
    jal TurnZ
     li $a1, 0x1F00
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    jal XformJoin
     addu $a2, $s3, $zero
    lbu $v0, 0xA1($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s4
    lhu $a1, 0x1888($v0)
    jal TurnY
     addu $a0, $s5, $zero
    addu $a0, $s3, $zero
    addu $a1, $s5, $zero
    jal XformJoin
     addu $a2, $s6, $zero
    addu $a0, $s6, $zero
    addu $a1, $s7, $zero
    jal XformJoin
     addu $a2, $s2, $zero
    lbu $v0, 0xA1($s2)
    addu $s4, $s4, $v0
    lbu $v1, 0x18AC($s4)
    lbu $s0, 0x18B4($s4)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $s0, $s0, $v0
    andi $v0, $s0, 0xFF
    addu $v1, $v1, $v0
    lbu $s1, 0x30($v1)
    andi $s0, $s0, 0xFF
    addu $a0, $s0, $zero
    jal BoardListsFind
     addiu $s1, $s1, -0x1
    addu $a0, $s0, $zero
    jal BoardModelLoad
     sw $v0, 0x20($s2)
    addu $a0, $s0, $zero
    jal BoardPicturesLoad
     sw $v0, 0x24($s2)
    andi $a0, $s1, 0xFF
    jal BoardPaintLoad
     sw $v0, 0x28($s2)
    lui $a0, %hi(ChoiceOldBoardEnd)
    addiu $a0, $a0, %lo(ChoiceOldBoardEnd)
    jal TaskSetEnd
     sw $v0, 0x2C($s2)
    lui $a0, %hi(ChoiceOldBoardSlideOut)
    jal TaskRunStep
     addiu $a0, $a0, %lo(ChoiceOldBoardSlideOut)
    lw $ra, 0x90($sp)
    lw $s7, 0x8C($sp)
    lw $s6, 0x88($sp)
    lw $s5, 0x84($sp)
    lw $s4, 0x80($sp)
    lw $s3, 0x7C($sp)
    lw $s2, 0x78($sp)
    lw $s1, 0x74($sp)
    lw $s0, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 80024810 ChoiceOldBoardSlideOut
# WHAT IT DOES: Slides the old board out.
# HOW: A step a frame to the side away from the new one. When it is there it counts as arrived and the task ends.
# Entry: the task. Exit: nothing.
.section .text.ChoiceOldBoardSlideOut, "ax", @progbits
.globl ChoiceOldBoardSlideOut
ChoiceOldBoardSlideOut:
    addiu $sp, $sp, -0x48
    sw $s3, 0x3C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addiu $s1, $sp, 0x10
    addu $a0, $s1, $zero
    lbu $v1, 0xA1($s3)
    addu $s4, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    addu $v1, $s4, $v1
    lbu $v1, 0x18C0($v1)
    li $a2, 0x20
    lbu $v0, 0x8($v0)
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x1
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $s2, %hi(choice_slide_ends)
    addu $s2, $s2, $v0
    lw $s2, %lo(choice_slide_ends)($s2)
    lui $v1, 0x10                        # 0x00100000
    lui $v0, 0xFFF0                      # 0xFFF00000
    sra $s0, $s2, 31
    and $s0, $s0, $v0
    jal memcpy
     or $s0, $s0, $v1
    addiu $a0, $sp, 0x24
    addiu $a1, $s3, 0x70
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x90($s3)
    lbu $v1, 0xA1($s3)
    addu $v0, $v0, $s0
    sll $v1, $v1, 1
    addu $v1, $v1, $s4
    sw $v0, 0x90($s3)
    lhu $a1, 0x1888($v1)
    addiu $s0, $s3, 0x5C
    jal TurnY
     addu $a0, $s0, $zero
    addiu $a0, $s3, 0x3C
    addu $a1, $s0, $zero
    jal XformJoin
     addu $a2, $s1, $zero
    addu $a0, $s1, $zero
    addiu $a1, $s3, 0x7C
    jal XformJoin
     addu $a2, $s3, $zero
    lw $v0, 0x90($s3)
    bne $v0, $s2, 1f
     nop
    lbu $v1, 0xA1($s3)
    addu $v1, $s4, $v1
    lbu $v0, 0x18C4($v1)
    addiu $v0, $v0, 0x1
    jal TaskEnd
     sb $v0, 0x18C4($v1)
    j 2f
     nop
1:
    lbu $a0, 0xA1($s3)
    jal ModelShow
     addu $a1, $s3, $zero
2:
    lw $ra, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8002494C ChoiceOldBoardEnd
# WHAT IT DOES: Gives back the files of the old board when its task ends.
# HOW: Frees the three of them.
# Entry: the task. Exit: nothing.
.section .text.ChoiceOldBoardEnd, "ax", @progbits
.globl ChoiceOldBoardEnd
ChoiceOldBoardEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80024990 ChoiceRiderInit
# WHAT IT DOES: Puts a player's rider on show: the task's first run.
# HOW: Makes the rider's model in the player's view, in the color chosen, and sets it a little to one side, back and down.
# Entry: the task, with its player. Exit: nothing.
.section .text.ChoiceRiderInit, "ax", @progbits
.globl ChoiceRiderInit
ChoiceRiderInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $a2, 0x28($s0)
    addu $v1, $v1, $a2
    lbu $a0, 0x9($v1)
    addu $v1, $v0, $zero
    li $v0, 0x7
    beql $a0, $v0, 1f
     li $a0, 0x39
1:
    sll $a1, $a2, 4
    subu $a1, $a1, $a2
    sll $a1, $a1, 2
    subu $a1, $a1, $a2
    sll $a1, $a1, 3
    addu $a1, $v1, $a1
    addu $v0, $v1, $a2
    lb $a2, 0x18B8($v0)
    li $a3, -0x1
    li $v0, -0x1
    sw $v0, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    sw $v0, 0x0($s0)
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    jal Sine
     li $a0, 0x800
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 9
    subu $v0, $zero, $v1
    bltzl $v0, 2f
     addiu $v0, $v0, 0x1FFF
2:
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x18($s0)
    jal Cosine
     li $a0, 0x800
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 9
    subu $v0, $zero, $v1
    bltzl $v0, 3f
     addiu $v0, $v0, 0x1FFF
3:
    lui $a0, %hi(ChoiceRiderEnd)
    addiu $a0, $a0, %lo(ChoiceRiderEnd)
    sra $v0, $v0, 13
    sll $v0, $v0, 8
    sw $v0, 0x20($s0)
    lui $v0, 0xFFF0                      # 0xFFF00000
    jal TaskSetEnd
     sw $v0, 0x1C($s0)
    lui $a0, %hi(ChoiceRiderFirstFrame)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceRiderFirstFrame)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024AAC ChoiceRiderFirstFrame
# WHAT IT DOES: Shows a player's rider for the first frame.
# HOW: Turns it by the rider's angle, puts it on the player's stage and starts its standing movement, which has another number for the seventh rider.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderFirstFrame, "ax", @progbits
.globl ChoiceRiderFirstFrame
ChoiceRiderFirstFrame:
    addiu $sp, $sp, -0x48
    sw $s3, 0x3C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s2, $v0, $zero
    lbu $v0, 0x28($s3)
    addiu $s1, $s3, 0x4
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lhu $v0, 0x1880($v0)
    addu $a0, $s1, $zero
    li $a1, 0x2000
    subu $a1, $a1, $v0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    lbu $a1, 0x28($s3)
    addu $a0, $s1, $zero
    addu $a2, $s0, $zero
    sll $a1, $a1, 5
    addiu $a1, $a1, 0x17F8
    jal XformJoin
     addu $a1, $s2, $a1
    lw $a0, 0x0($s3)
    jal ActorSetPlace
     addu $a1, $s0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x28($s3)
    addu $v0, $v0, $v1
    lbu $v1, 0x9($v0)
    li $v0, 0x7
    bne $v1, $v0, 1f
     li $a1, 0x90
    lw $a0, 0x0($s3)
    j 2f
     li $a1, 0x4
1:
    lw $a0, 0x0($s3)
2:
    jal ActorPlay
     nop
    jal ActorDraw
     lw $a0, 0x0($s3)
    lui $a0, %hi(ChoiceRiderTurn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceRiderTurn)
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80024BA0 ChoiceRiderTurn
# WHAT IT DOES: Shows a player's rider, turning.
# HOW: Turns, places, moves and draws the model. When a new color is chosen the model is given back, to be made again.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderTurn, "ax", @progbits
.globl ChoiceRiderTurn
ChoiceRiderTurn:
    addiu $sp, $sp, -0x48
    sw $s3, 0x3C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addu $s2, $v0, $zero
    lbu $v0, 0x28($s3)
    addiu $s1, $s3, 0x4
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lhu $v0, 0x1880($v0)
    addu $a0, $s1, $zero
    li $a1, 0x2000
    subu $a1, $a1, $v0
    jal TurnY
     andi $a1, $a1, 0xFFFF
    lbu $a1, 0x28($s3)
    addu $a0, $s1, $zero
    addu $a2, $s0, $zero
    sll $a1, $a1, 5
    addiu $a1, $a1, 0x17F8
    jal XformJoin
     addu $a1, $s2, $a1
    lw $a0, 0x0($s3)
    jal ActorSetPlace
     addu $a1, $s0, $zero
    lw $a0, 0x0($s3)
    jal ActorStep
     nop
    jal ActorDraw
     lw $a0, 0x0($s3)
    lbu $v0, 0x28($s3)
    sll $v0, $v0, 1
    addu $v0, $v0, $s2
    lhu $v1, 0x1898($v0)
    li $v0, 0x10
    bne $v1, $v0, 1f
     nop
    jal ActorFree
     lw $a0, 0x0($s3)
    lui $a0, %hi(ChoiceRiderRecolor)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceRiderRecolor)
1:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80024C8C ChoiceRiderPickColor
# WHAT IT DOES: Shows a player's rider in the middle of the window while colors are being chosen.
# HOW: Moves and draws the model. For another color it is made again and slid in; when the player is through or goes back it is put to its old place.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderPickColor, "ax", @progbits
.globl ChoiceRiderPickColor
ChoiceRiderPickColor:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x0($s1)
    jal ActorStep
     addu $s0, $v0, $zero
    lw $a0, 0x0($s1)
    jal ActorDraw
     nop
    lbu $v0, 0x28($s1)
    sll $v0, $v0, 1
    addu $v0, $v0, $s0
    lhu $v1, 0x1898($v0)
    li $v0, 0x10
    bne $v1, $v0, 1f
     nop
    jal ActorFree
     lw $a0, 0x0($s1)
    lui $a0, %hi(ChoiceRiderRecolor)
    j 3f
     addiu $a0, $a0, %lo(ChoiceRiderRecolor)
1:
    bne $v1, $zero, 2f
     li $v0, 0x11
    lw $a0, 0x0($s1)
    lui $v0, 0xFFEA                      # 0xFFEA0000
    jal ActorFree
     sw $v0, 0x18($s1)
    lui $a0, %hi(ChoiceRiderRemake)
    j 3f
     addiu $a0, $a0, %lo(ChoiceRiderRemake)
2:
    bne $v1, $v0, 4f
     lui $v0, 0xFFEA                      # 0xFFEA0000
    sw $v0, 0x18($s1)
    lui $a0, %hi(ChoiceRiderTurn)
    addiu $a0, $a0, %lo(ChoiceRiderTurn)
3:
    jal TaskSetStep
     nop
4:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024D40 ChoiceRiderRemake
# WHAT IT DOES: Makes a player's rider again, to stand in its old place.
# HOW: As ChoiceRiderInit makes the model.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderRemake, "ax", @progbits
.globl ChoiceRiderRemake
ChoiceRiderRemake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $a2, 0x28($s0)
    addu $v1, $v1, $a2
    lbu $a0, 0x9($v1)
    addu $v1, $v0, $zero
    li $v0, 0x7
    beql $a0, $v0, 1f
     li $a0, 0x39
1:
    sll $a1, $a2, 4
    subu $a1, $a1, $a2
    sll $a1, $a1, 2
    subu $a1, $a1, $a2
    sll $a1, $a1, 3
    addu $a1, $v1, $a1
    addu $v0, $v1, $a2
    lb $a2, 0x18B8($v0)
    li $a3, -0x1
    li $v0, -0x1
    sw $v0, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    lui $a0, %hi(ChoiceRiderFirstFrame)
    addiu $a0, $a0, %lo(ChoiceRiderFirstFrame)
    jal TaskSetStep
     sw $v0, 0x0($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024DCC ChoiceRiderRecolor
# WHAT IT DOES: Makes a player's rider again in the new color, to slide in.
# HOW: As ChoiceRiderInit makes the model.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderRecolor, "ax", @progbits
.globl ChoiceRiderRecolor
ChoiceRiderRecolor:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $a2, 0x28($s0)
    addu $v1, $v1, $a2
    lbu $a0, 0x9($v1)
    addu $v1, $v0, $zero
    li $v0, 0x7
    beql $a0, $v0, 1f
     li $a0, 0x39
1:
    sll $a1, $a2, 4
    subu $a1, $a1, $a2
    sll $a1, $a1, 2
    subu $a1, $a1, $a2
    sll $a1, $a1, 3
    addu $a1, $v1, $a1
    addu $v0, $v1, $a2
    lb $a2, 0x18B8($v0)
    li $a3, -0x1
    li $v0, -0x1
    sw $v0, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    lui $a0, %hi(ChoiceRiderSetAside)
    addiu $a0, $a0, %lo(ChoiceRiderSetAside)
    jal TaskSetStep
     sw $v0, 0x0($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024E58 ChoiceRiderSetAside
# WHAT IT DOES: Sets the rider in its new color beside the window.
# HOW: Its x from the table, on the side the new color comes from; then its standing movement is started.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderSetAside, "ax", @progbits
.globl ChoiceRiderSetAside
ChoiceRiderSetAside:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addiu $s1, $s2, 0x4
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    addu $s0, $v0, $zero
    jal memcpy
     li $a2, 0x20
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x28($s2)
    lbu $v0, 0x8($v0)
    addu $s0, $s0, $v1
    lbu $v1, 0x18C0($s0)
    lw $a0, 0x0($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(choice_slide_ends)
    addu $at, $at, $v0
    lw $v0, %lo(choice_slide_ends)($at)
    sw $v0, 0x18($s2)
    lw $v1, 0x18($s2)
    addu $a1, $s1, $zero
    sw $zero, 0x20($s2)
    lui $v0, 0xFFF0                      # 0xFFF00000
    sw $v0, 0x1C($s2)
    jal ActorSetPlace
     sw $v1, 0x24($s2)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x28($s2)
    addu $v0, $v0, $v1
    lbu $v1, 0x9($v0)
    li $v0, 0x7
    bne $v1, $v0, 1f
     li $a1, 0x90
    lw $a0, 0x0($s2)
    j 2f
     li $a1, 0x4
1:
    lw $a0, 0x0($s2)
2:
    jal ActorPlay
     nop
    jal ActorDraw
     lw $a0, 0x0($s2)
    lui $a0, %hi(ChoiceRiderSlideIn)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceRiderSlideIn)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024F48 ChoiceRiderSlideIn
# WHAT IT DOES: Slides the rider in its new color in.
# HOW: A step a frame from the side it started on until it is in the middle, then counts it as arrived.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderSlideIn, "ax", @progbits
.globl ChoiceRiderSlideIn
ChoiceRiderSlideIn:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $v1, 0x24($s0)
    lw $a0, 0x0($s0)
    lui $a3, 0x10                        # 0x00100000
    lui $a2, 0xFFF0                      # 0xFFF00000
    lw $a1, 0x18($s0)
    addu $s1, $v0, $zero
    slt $v1, $zero, $v1
    subu $v1, $zero, $v1
    and $v1, $v1, $a2
    or $v1, $v1, $a3
    addu $a1, $a1, $v1
    sw $a1, 0x18($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
    jal ActorDraw
     lw $a0, 0x0($s0)
    lw $v0, 0x18($s0)
    bne $v0, $zero, 1f
     nop
    lbu $v1, 0x28($s0)
    addu $v1, $s1, $v1
    lbu $v0, 0x18C4($v1)
    lui $a0, %hi(ChoiceRiderWaitMoveOver)
    addiu $a0, $a0, %lo(ChoiceRiderWaitMoveOver)
    addiu $v0, $v0, 0x1
    jal TaskRunStep
     sb $v0, 0x18C4($v1)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80024FEC ChoiceRiderWaitMoveOver
# WHAT IT DOES: Shows the rider that has slid in until the change of color is over.
# HOW: Moves and draws it while the player's state is still that of the change.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderWaitMoveOver, "ax", @progbits
.globl ChoiceRiderWaitMoveOver
ChoiceRiderWaitMoveOver:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $a0, 0x0($s0)
    jal ActorStep
     addu $s1, $v0, $zero
    lw $a0, 0x0($s0)
    jal ActorDraw
     nop
    lbu $v0, 0x28($s0)
    sll $v0, $v0, 1
    addu $v0, $v0, $s1
    lhu $v1, 0x1898($v0)
    li $v0, 0x10
    beq $v1, $v0, 1f
     nop
    lui $a0, %hi(ChoiceRiderPickColor)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceRiderPickColor)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80025058 ChoiceRiderEnd
# WHAT IT DOES: Gives the rider's model back when its task ends.
# HOW: Hands it on.
# Entry: the task. Exit: nothing.
.section .text.ChoiceRiderEnd, "ax", @progbits
.globl ChoiceRiderEnd
ChoiceRiderEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80025074 ChoiceOldRiderInit
# WHAT IT DOES: Puts up the rider in the color just left, to slide out while the new one comes in: the task's first run.
# HOW: Makes the model in the old color and sets it in the middle.
# Entry: the task, with its player. Exit: nothing.
.section .text.ChoiceOldRiderInit, "ax", @progbits
.globl ChoiceOldRiderInit
ChoiceOldRiderInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $a2, 0x28($s0)
    addu $v1, $v1, $a2
    lbu $a0, 0x9($v1)
    addu $v1, $v0, $zero
    li $v0, 0x7
    beql $a0, $v0, 1f
     li $a0, 0x39
1:
    sll $a1, $a2, 4
    subu $a1, $a1, $a2
    sll $a1, $a1, 2
    subu $a1, $a1, $a2
    sll $a1, $a1, 3
    addu $a1, $v1, $a1
    addu $v0, $v1, $a2
    lb $a2, 0x18BC($v0)
    li $a3, -0x1
    li $v0, -0x1
    sw $v0, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    sw $v0, 0x0($s0)
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lui $a0, %hi(ChoiceOldRiderEnd)
    addiu $a0, $a0, %lo(ChoiceOldRiderEnd)
    lui $v0, 0xFFF0                      # 0xFFF00000
    sw $zero, 0x18($s0)
    sw $zero, 0x20($s0)
    jal TaskSetEnd
     sw $v0, 0x1C($s0)
    lui $a0, %hi(ChoiceOldRiderFirstFrame)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceOldRiderFirstFrame)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80025130 ChoiceOldRiderFirstFrame
# WHAT IT DOES: Shows the rider in the old color for the first frame.
# HOW: Places the model and starts its standing movement.
# Entry: the task. Exit: nothing.
.section .text.ChoiceOldRiderFirstFrame, "ax", @progbits
.globl ChoiceOldRiderFirstFrame
ChoiceOldRiderFirstFrame:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x28($s0)
    addu $v0, $v0, $v1
    lbu $v1, 0x9($v0)
    li $v0, 0x7
    bne $v1, $v0, 1f
     li $a1, 0x90
    lw $a0, 0x0($s0)
    j 2f
     li $a1, 0x4
1:
    lw $a0, 0x0($s0)
2:
    jal ActorPlay
     nop
    jal ActorDraw
     lw $a0, 0x0($s0)
    lui $a0, %hi(ChoiceOldRiderSlideOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ChoiceOldRiderSlideOut)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800251AC ChoiceOldRiderSlideOut
# WHAT IT DOES: Slides the rider in the old color out.
# HOW: A step a frame to the side away from the new one. When it is there it counts as arrived and the task ends.
# Entry: the task. Exit: nothing.
.section .text.ChoiceOldRiderSlideOut, "ax", @progbits
.globl ChoiceOldRiderSlideOut
ChoiceOldRiderSlideOut:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v1, 0x28($s1)
    addu $s2, $v0, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lw $a0, 0x0($s1)
    addu $v1, $s2, $v1
    lbu $v1, 0x18C0($v1)
    lui $a2, 0x10                        # 0x00100000
    lbu $v0, 0x8($v0)
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0x1
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $s0, %hi(choice_slide_ends)
    addu $s0, $s0, $v0
    lw $s0, %lo(choice_slide_ends)($s0)
    lui $a1, 0xFFF0                      # 0xFFF00000
    lw $v1, 0x18($s1)
    sra $v0, $s0, 31
    and $v0, $v0, $a1
    or $v0, $v0, $a2
    addu $v1, $v1, $v0
    addiu $a1, $s1, 0x4
    jal ActorSetPlace
     sw $v1, 0x18($s1)
    lw $a0, 0x0($s1)
    jal ActorStep
     nop
    jal ActorDraw
     lw $a0, 0x0($s1)
    lw $v0, 0x18($s1)
    bne $v0, $s0, 1f
     nop
    lbu $v1, 0x28($s1)
    addu $v1, $s2, $v1
    lbu $v0, 0x18C4($v1)
    addiu $v0, $v0, 0x1
    jal TaskEnd
     sb $v0, 0x18C4($v1)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80025280 ChoiceOldRiderEnd
# WHAT IT DOES: Gives back the model of the rider in the old color when its task ends.
# HOW: Hands it on.
# Entry: the task. Exit: nothing.
.section .text.ChoiceOldRiderEnd, "ax", @progbits
.globl ChoiceOldRiderEnd
ChoiceOldRiderEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
