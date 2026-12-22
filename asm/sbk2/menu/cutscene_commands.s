# The commands a cutscene's script is written in. They come in groups; each
# has a name for the editor and up to five routines. This file finds a command
# and calls its routines. The editor itself is not in the game any more, and
# what only it called is reached by nothing.

.set noreorder
.set noat
.set nomacro

# @routine 860B00C0 CutsceneCommandFind
# WHAT IT DOES: Finds a command.
# HOW: Looks it up in its group's list.
# Entry: the group, the command. Exit: the command.
.section .text.CutsceneCommandFind, "ax", @progbits
.globl CutsceneCommandFind
CutsceneCommandFind:
    andi $a0, $a0, 0xFF
    sll $a0, $a0, 3
    lui $v1, %hi(cutscene_groups)
    addu $v1, $v1, $a0
    lw $v1, %lo(cutscene_groups)($v1)
    andi $a1, $a1, 0xFF
    sll $v0, $a1, 1
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    subu $v0, $v0, $a1
    sll $v0, $v0, 2
    jr $ra
     addu $v0, $v1, $v0

# @routine 860B00F4 CutsceneCommandCode
# WHAT IT DOES: Finds the short name of a command, for the editor's table.
# HOW: It is the first thing in the command.
# Entry: the group, the command. Exit: the name.
.section .text.CutsceneCommandCode, "ax", @progbits
.globl CutsceneCommandCode
CutsceneCommandCode:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    andi $a0, $a0, 0xFF
    jal CutsceneCommandFind
     andi $a1, $a1, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0114 CutsceneCommandVersion
# WHAT IT DOES: Reads the version of a command. Nothing is known to reach it.
# HOW: Reads the byte after its short name.
# Entry: the group, the command. Exit: the version.
.section .text.CutsceneCommandVersion, "ax", @progbits
.globl CutsceneCommandVersion
CutsceneCommandVersion:
    addiu $sp, $sp, -0x18
    andi $a0, $a0, 0xFF
    sw $ra, 0x10($sp)
    jal CutsceneCommandFind
     andi $a1, $a1, 0xFF
    lbu $v0, 0x7($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0138 CutsceneCommandName
# WHAT IT DOES: Finds the full name of a command. Nothing is known to reach it.
# HOW: Gives blanks when group or command is 0xFF, none.
# Entry: the group, the command. Exit: the name.
.section .text.CutsceneCommandName, "ax", @progbits
.globl CutsceneCommandName
CutsceneCommandName:
    addiu $sp, $sp, -0x18
    andi $a0, $a0, 0xFF
    xori $v1, $a0, 0xFF
    sltiu $v1, $v1, 0x1
    andi $a1, $a1, 0xFF
    xori $v0, $a1, 0xFF
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 1f
     sw $ra, 0x10($sp)
    jal CutsceneCommandFind
     nop
    j 2f
     addiu $v0, $v0, 0x8
1:
    lui $v0, %hi(cutscene_data)
    addiu $v0, $v0, %lo(cutscene_data)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B0184 CutsceneCommandNext
# WHAT IT DOES: Finds the command after one in its group. Nothing is known to reach it.
# HOW: Goes round at the end.
# Entry: the group, the command. Exit: the next one.
.section .text.CutsceneCommandNext, "ax", @progbits
.globl CutsceneCommandNext
CutsceneCommandNext:
    andi $a0, $a0, 0xFF
    sll $a0, $a0, 3
    lui $at, %hi(cutscene_groups+0x4)
    addu $at, $at, $a0
    lh $a0, %lo(cutscene_groups+0x4)($at)
    addiu $v0, $a1, 0x1
    andi $v1, $v0, 0xFF
    slt $v1, $v1, $a0
    subu $v1, $zero, $v1
    and $v0, $v0, $v1
    jr $ra
     andi $v0, $v0, 0xFF

# @routine 860B01B4 CutsceneCommandPrevious
# WHAT IT DOES: Finds the command before one in its group. Nothing is known to reach it.
# HOW: 0 less 1 is 255, which is past the end and becomes the last one.
# Entry: the group, the command. Exit: the one before.
.section .text.CutsceneCommandPrevious, "ax", @progbits
.globl CutsceneCommandPrevious
CutsceneCommandPrevious:
    addiu $sp, $sp, -0x8
    andi $a0, $a0, 0xFF
    sll $a0, $a0, 3
    lui $v1, %hi(cutscene_groups+0x4)
    addu $v1, $v1, $a0
    lh $v1, %lo(cutscene_groups+0x4)($v1)
    addiu $a1, $a1, -0x1
    andi $v0, $a1, 0xFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 1f
     addu $a0, $v1, $zero
    addiu $a1, $a0, -0x1
1:
    andi $v0, $a1, 0xFF
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 860B01F0 CutsceneCommandLimit
# WHAT IT DOES: Keeps a command number within its group. Nothing is known to reach it.
# HOW: Takes the last one for any past the end.
# Entry: the group, the command. Exit: the command.
.section .text.CutsceneCommandLimit, "ax", @progbits
.globl CutsceneCommandLimit
CutsceneCommandLimit:
    andi $a0, $a0, 0xFF
    sll $a0, $a0, 3
    lui $v1, %hi(cutscene_groups+0x4)
    addu $v1, $v1, $a0
    lh $v1, %lo(cutscene_groups+0x4)($v1)
    addiu $sp, $sp, -0x8
    andi $v0, $a1, 0xFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 1f
     addu $a0, $v1, $zero
    addiu $a1, $a0, -0x1
1:
    andi $v0, $a1, 0xFF
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 860B0228 CutsceneGroupNext
# WHAT IT DOES: Finds the group after one, leaving out those of a kind. Nothing is known to reach it.
# HOW: Goes round at the end, and on while the group is of that kind.
# Entry: the group, the kind to leave out or -1. Exit: the next group.
.section .text.CutsceneGroupNext, "ax", @progbits
.globl CutsceneGroupNext
CutsceneGroupNext:
    lui $a2, %hi(cutscene_group_count)
    lhu $a2, %lo(cutscene_group_count)($a2)
    addiu $a0, $a0, 0x1
    andi $v0, $a0, 0xFF
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sltu $v0, $v0, $a2
    subu $v0, $zero, $v0
    and $v1, $a0, $v0
    li $v0, -0x1
    beq $a1, $v0, 2f
     nop
    andi $v0, $v1, 0xFF
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    bne $v0, $a1, 2f
     nop
    addu $a1, $a2, $zero
    addu $a0, $v0, $zero
    addiu $v1, $v1, 0x1
1:
    andi $v0, $v1, 0xFF
    sltu $v0, $v0, $a1
    subu $v0, $zero, $v0
    and $v1, $v1, $v0
    andi $v0, $v1, 0xFF
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    beql $v0, $a0, 1b
     addiu $v1, $v1, 0x1
2:
    jr $ra
     andi $v0, $v1, 0xFF

# @routine 860B02B4 CutsceneGroupPrevious
# WHAT IT DOES: Finds the group before one, leaving out those of a kind. Nothing is known to reach it.
# HOW: Goes round at the start. It steps over one group only, so the second of two such in a row is not left out.
# Entry: the group, the kind to leave out or -1. Exit: the group before.
.section .text.CutsceneGroupPrevious, "ax", @progbits
.globl CutsceneGroupPrevious
CutsceneGroupPrevious:
    addiu $a0, $a0, -0x1
    andi $v0, $a0, 0xFF
    li $a2, 0xFF
    bne $v0, $a2, 1f
     sll $v0, $a1, 16
    lui $v0, %hi(cutscene_group_count+0x1)
    lbu $v0, %lo(cutscene_group_count+0x1)($v0)
    addiu $a0, $v0, -0x1
    sll $v0, $a1, 16
1:
    sra $v1, $v0, 16
    li $v0, -0x1
    beq $v1, $v0, 2f
     nop
    andi $v0, $a0, 0xFF
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    bne $v0, $v1, 2f
     nop
    addiu $a0, $a0, -0x1
    andi $v0, $a0, 0xFF
    bne $v0, $a2, 2f
     nop
    lui $v0, %hi(cutscene_group_count+0x1)
    lbu $v0, %lo(cutscene_group_count+0x1)($v0)
    addiu $a0, $v0, -0x1
2:
    jr $ra
     andi $v0, $a0, 0xFF

# @routine 860B0328 CutsceneEventSetCommand
# WHAT IT DOES: Gives an event its command and readies its settings.
# HOW: Clears the settings and calls the command's setup, unless the event has that command already, or the command needs a figure and the track has none.
# Entry: the event, the player, the group, the command, the track. Exit: nothing.
.section .text.CutsceneEventSetCommand, "ax", @progbits
.globl CutsceneEventSetCommand
CutsceneEventSetCommand:
    addiu $sp, $sp, -0x30
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s6, 0x28($sp)
    addu $s6, $a1, $zero
    sw $s3, 0x1C($sp)
    li $s3, 0x1
    sw $s0, 0x10($sp)
    addu $s0, $a2, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a3, $zero
    sw $s5, 0x24($sp)
    lbu $s5, 0x43($sp)
    andi $a0, $s0, 0xFF
    sltu $v0, $zero, $a0
    andi $a1, $s1, 0xFF
    sltu $v1, $zero, $a1
    or $v0, $v0, $v1
    sw $ra, 0x2C($sp)
    beq $v0, $zero, 1f
     sw $s4, 0x20($sp)
    lbu $v0, 0x3E($s2)
    bne $v0, $a0, 1f
     nop
    lbu $v0, 0x3F($s2)
    beq $v0, $a1, 3f
     nop
1:
    jal CutsceneEventClear
     addu $a0, $s2, $zero
    andi $s4, $s0, 0xFF
    addu $a0, $s4, $zero
    andi $a1, $s1, 0xFF
    sb $s0, 0x3E($s2)
    jal CutsceneCommandFind
     sb $s1, 0x3F($s2)
    lw $v1, 0x18($v0)
    beq $v1, $zero, 3f
     sll $v0, $s5, 24
    sra $a2, $v0, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $s6, $v0
    lw $v0, 0xF0($v0)
    bne $v0, $zero, 2f
     sll $v0, $s4, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    xori $v0, $v0, 0x1
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    and $s3, $s3, $v0
2:
    beq $s3, $zero, 3f
     addu $a0, $s2, $zero
    jalr $v1
     addu $a1, $s6, $zero
3:
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B043C CutsceneEventEdit
# WHAT IT DOES: Lets the editor change an event's settings. Nothing is known to reach it.
# HOW: Calls the command's edit, unless it needs a figure and the track has none.
# Entry: the event, the player, three values for the command, the track. Exit: what the command says, or 0.
.section .text.CutsceneEventEdit, "ax", @progbits
.globl CutsceneEventEdit
CutsceneEventEdit:
    addiu $sp, $sp, -0x38
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $s3, 0x24($sp)
    addu $s3, $a1, $zero
    sw $s4, 0x28($sp)
    addu $s4, $a2, $zero
    sw $s5, 0x2C($sp)
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lbu $a0, 0x3E($s0)
    lbu $a1, 0x3F($s0)
    lw $s6, 0x48($sp)
    lw $s1, 0x4C($sp)
    jal CutsceneCommandFind
     addu $s5, $a3, $zero
    addu $a2, $v0, $zero
    lw $v0, 0x1C($a2)
    beq $v0, $zero, 2f
     li $s2, 0x1
    sll $v0, $s1, 24
    sra $v1, $v0, 24
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s3, $v0
    lw $v0, 0xF0($v0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x3E($s0)
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    xori $v0, $v0, 0x1
    sltu $s2, $zero, $v0
1:
    beq $s2, $zero, 2f
     addu $a0, $s0, $zero
    addu $a1, $s3, $zero
    sw $s6, 0x10($sp)
    sw $v1, 0x14($sp)
    lw $v0, 0x1C($a2)
    addu $a2, $s4, $zero
    jalr $v0
     addu $a3, $s5, $zero
    j 3f
     nop
2:
    addu $v0, $zero, $zero
3:
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 860B0534 CutsceneEventStart
# WHAT IT DOES: Carries an event out when its frame has come.
# HOW: Notes the command with the track's actor, for the step routine, and calls the command's start, unless it needs a figure and the track has none.
# Entry: the event, the player, the track. Exit: 1 when the command has a start, else 0.
.section .text.CutsceneEventStart, "ax", @progbits
.globl CutsceneEventStart
CutsceneEventStart:
    addiu $sp, $sp, -0x30
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a1, $zero
    sw $ra, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lbu $a0, 0x3E($s1)
    lbu $a1, 0x3F($s1)
    sll $a2, $a2, 24
    sra $s2, $a2, 24
    sll $v0, $s2, 4
    subu $v0, $v0, $s2
    sll $v0, $v0, 2
    addu $v0, $v0, $s2
    sll $s6, $v0, 2
    addiu $v0, $s6, 0xA8
    jal CutsceneCommandFind
     addu $s3, $s5, $v0
    addu $v1, $v0, $zero
    lw $v0, 0x20($v1)
    addu $s0, $zero, $zero
    beq $v0, $zero, 3f
     li $s4, 0x1
    lbu $v0, 0x3E($s1)
    sb $v0, 0x42($s3)
    lbu $v0, 0x3F($s1)
    sb $v0, 0x43($s3)
    addu $v0, $s5, $s6
    lw $v0, 0xF0($v0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x3E($s1)
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    xori $v0, $v0, 0x1
    sltu $s4, $zero, $v0
1:
    beq $s4, $zero, 2f
     addu $a0, $s1, $zero
    lw $v0, 0x20($v1)
    addu $a1, $s5, $zero
    jalr $v0
     addu $a2, $s2, $zero
2:
    li $s0, 0x1
3:
    addu $v0, $s0, $zero
    lw $ra, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B0628 CutsceneActorStep
# WHAT IT DOES: Goes on with the command a track is busy with.
# HOW: Calls the step of the command noted with the actor, unless it needs a figure and the track has none.
# Entry: the player, the track. Exit: 1 when there was a step, else 0.
.section .text.CutsceneActorStep, "ax", @progbits
.globl CutsceneActorStep
CutsceneActorStep:
    addiu $sp, $sp, -0x30
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sll $a1, $a1, 24
    sw $s1, 0x14($sp)
    sra $s1, $a1, 24
    sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    sw $s5, 0x24($sp)
    sll $s5, $v0, 2
    addiu $v0, $s5, 0xA8
    sw $s0, 0x10($sp)
    addu $s0, $s3, $v0
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s2, 0x18($sp)
    lbu $v0, 0x44($s0)
    addu $s2, $zero, $zero
    beq $v0, $zero, 3f
     li $s4, 0x1
    lbu $a0, 0x42($s0)
    jal CutsceneCommandFind
     lbu $a1, 0x43($s0)
    lw $v1, 0x24($v0)
    beq $v1, $zero, 3f
     addu $v0, $s3, $s5
    lw $v0, 0xF0($v0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x42($s0)
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    xori $v0, $v0, 0x1
    sltu $s4, $zero, $v0
1:
    beq $s4, $zero, 2f
     addu $a0, $s3, $zero
    jalr $v1
     addu $a1, $s1, $zero
2:
    li $s2, 0x1
3:
    addu $v0, $s2, $zero
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B06FC CutsceneEventLast
# WHAT IT DOES: Calls the fifth routine of an event's command. Nothing is known to reach it.
# HOW: Leaves it out when the command needs a figure and the track has none.
# Entry: the event, the player, the track. Exit: what the routine says, or 0.
.section .text.CutsceneEventLast, "ax", @progbits
.globl CutsceneEventLast
CutsceneEventLast:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $ra, 0x20($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lbu $a0, 0x3E($s0)
    lbu $a1, 0x3F($s0)
    jal CutsceneCommandFind
     addu $s1, $a2, $zero
    lw $v1, 0x28($v0)
    beq $v1, $zero, 2f
     li $s2, 0x1
    sll $v0, $s1, 24
    sra $a2, $v0, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $s3, $v0
    lw $v0, 0xF0($v0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0x3E($s0)
    sll $v0, $v0, 3
    lui $at, %hi(cutscene_groups+0x6)
    addu $at, $at, $v0
    lh $v0, %lo(cutscene_groups+0x6)($at)
    xori $v0, $v0, 0x1
    sltu $s2, $zero, $v0
1:
    beq $s2, $zero, 2f
     addu $a0, $s0, $zero
    jalr $v1
     addu $a1, $s3, $zero
    sll $v0, $v0, 16
    j 3f
     sra $v0, $v0, 16
2:
    addu $v0, $zero, $zero
3:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B07BC CutsceneCommandWindowClear
# WHAT IT DOES: Hands a window to LetterWindowFill with fixed numbers, a part of the editor's screen. Nothing is known to reach it.
# HOW: Column 2, row 20, colour 0x11, 8 rows of 32.
# Entry: the window. Exit: nothing.
.section .text.CutsceneCommandWindowClear, "ax", @progbits
.globl CutsceneCommandWindowClear
CutsceneCommandWindowClear:
    addiu $sp, $sp, -0x20
    li $v0, 0x8
    sw $v0, 0x10($sp)
    li $v0, 0x20
    li $a1, 0x2
    li $a2, 0x14
    li $a3, 0x11
    sw $ra, 0x18($sp)
    jal LetterWindowFill
     sw $v0, 0x14($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B07F0 CutsceneGroupKind
# WHAT IT DOES: Tells the kind of a group: whether its commands need a figure.
# HOW: Reads it from the group.
# Entry: the group. Exit: the kind.
.section .text.CutsceneGroupKind, "ax", @progbits
.globl CutsceneGroupKind
CutsceneGroupKind:
    andi $a0, $a0, 0xFF
    sll $a0, $a0, 3
    lui $v0, %hi(cutscene_groups+0x6)
    addu $v0, $v0, $a0
    jr $ra
     lh $v0, %lo(cutscene_groups+0x6)($v0)
