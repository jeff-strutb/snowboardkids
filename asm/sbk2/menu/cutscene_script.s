# A cutscene's script: 16 tracks, each a list of events in order of time.
# All events lie in one array and are linked by their numbers; the ones not
# used are in a list of their own. Much of this file was for the editor: to
# put in, cut, copy and paste events, and to load and save the script.

.set noreorder
.set noat
.set nomacro

# @routine 860B3360 CutsceneScriptCount
# WHAT IT DOES: Tells how many scripts one of a place's three lists has.
# HOW: Looks it up in the table of places.
# Entry: the place, the list. Exit: how many, 0 when there is no such list.
.section .text.CutsceneScriptCount, "ax", @progbits
.globl CutsceneScriptCount
CutsceneScriptCount:
    addu $t0, $a0, $zero
    andi $v0, $a1, 0xFFFF
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 1f
     addu $a3, $a1, $zero
    sll $v0, $a0, 16
    sra $v1, $v0, 16
    slti $v0, $v1, 0x10
    bne $v0, $zero, 2f
     sll $v0, $a1, 16
1:
    j 6f
     addu $v0, $zero, $zero
2:
    sra $a0, $v0, 16
    bne $a0, $zero, 3f
     li $v0, 0x1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    lui $a2, %hi(cutscene_places+0x4)
    addu $a2, $a2, $v0
    lhu $a2, %lo(cutscene_places+0x4)($a2)
    j 4f
     sll $v0, $a3, 16
3:
    bne $a0, $v0, 4f
     sll $v0, $a3, 16
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    lui $a2, %hi(cutscene_places+0xC)
    addu $a2, $a2, $v0
    lhu $a2, %lo(cutscene_places+0xC)($a2)
    sll $v0, $a3, 16
4:
    sra $v0, $v0, 16
    li $v1, 0x2
    bne $v0, $v1, 5f
     sll $v0, $a2, 16
    sll $v1, $t0, 16
    sra $v1, $v1, 16
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    lui $a2, %hi(cutscene_places+0x14)
    addu $a2, $a2, $v0
    lhu $a2, %lo(cutscene_places+0x14)($a2)
    sll $v0, $a2, 16
5:
    sra $v0, $v0, 16
6:
    jr $ra
     nop

# @routine 860B3420 CutsceneScriptMark
# WHAT IT DOES: Finds the mark the script begins with. Nothing is known to reach it.
# HOW: It is the second thing in the script.
# Entry: nothing. Exit: the mark.
.section .text.CutsceneScriptMark, "ax", @progbits
.globl CutsceneScriptMark
CutsceneScriptMark:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     addiu $v0, $v0, 0x4

# @routine 860B3430 CutsceneScriptMarkVersion
# WHAT IT DOES: Finds the second half of the script's mark, "0001". Nothing is known to reach it.
# HOW: It is four bytes on.
# Entry: nothing. Exit: the version's text.
.section .text.CutsceneScriptMarkVersion, "ax", @progbits
.globl CutsceneScriptMarkVersion
CutsceneScriptMarkVersion:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     addiu $v0, $v0, 0x8

# @routine 860B3440 CutsceneScriptUsed
# WHAT IT DOES: Tells how many events are in use. Nothing is known to reach it.
# HOW: Reads it from the script.
# Entry: nothing. Exit: how many.
.section .text.CutsceneScriptUsed, "ax", @progbits
.globl CutsceneScriptUsed
CutsceneScriptUsed:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lhu $v0, 0x10($v0)

# @routine 860B3450 CutsceneScriptDataSize
# WHAT IT DOES: Tells the size of an event's settings. Nothing is known to reach it.
# HOW: Reads it from the script.
# Entry: nothing. Exit: the size.
.section .text.CutsceneScriptDataSize, "ax", @progbits
.globl CutsceneScriptDataSize
CutsceneScriptDataSize:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lbu $v0, 0x12($v0)

# @routine 860B3460 CutsceneScriptTracks
# WHAT IT DOES: Tells how many tracks the script has.
# HOW: Reads it from the script.
# Entry: nothing. Exit: how many.
.section .text.CutsceneScriptTracks, "ax", @progbits
.globl CutsceneScriptTracks
CutsceneScriptTracks:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lbu $v0, 0x13($v0)

# @routine 860B3470 CutsceneScriptMagic
# WHAT IT DOES: Reads a number of the script that is always 0x8000. Nothing is known to reach it.
# HOW: Reads it from the script.
# Entry: nothing. Exit: the number.
.section .text.CutsceneScriptMagic, "ax", @progbits
.globl CutsceneScriptMagic
CutsceneScriptMagic:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lhu $v0, 0x14($v0)

# @routine 860B3480 CutsceneScriptEvents
# WHAT IT DOES: Tells how many events there is room for. Nothing is known to reach it.
# HOW: Reads it from the script.
# Entry: nothing. Exit: how many.
.section .text.CutsceneScriptEvents, "ax", @progbits
.globl CutsceneScriptEvents
CutsceneScriptEvents:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lhu $v0, 0x16($v0)

# @routine 860B3490 CutsceneScriptSet
# WHAT IT DOES: Tells which set the cutscene plays in.
# HOW: Reads it from the script.
# Entry: nothing. Exit: the set.
.section .text.CutsceneScriptSet, "ax", @progbits
.globl CutsceneScriptSet
CutsceneScriptSet:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lh $v0, 0x18($v0)

# @routine 860B34A0 CutsceneScriptSetPut
# WHAT IT DOES: Changes the set the cutscene plays in. Nothing is known to reach it.
# HOW: Writes it to the script.
# Entry: the set. Exit: nothing.
.section .text.CutsceneScriptSetPut, "ax", @progbits
.globl CutsceneScriptSetPut
CutsceneScriptSetPut:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     sh $a0, 0x18($v0)

# @routine 860B34B0 CutsceneTrackFind
# WHAT IT DOES: Finds a track of the script.
# HOW: Looks it up in the script.
# Entry: the track's number. Exit: the track.
.section .text.CutsceneTrackFind, "ax", @progbits
.globl CutsceneTrackFind
CutsceneTrackFind:
    sll $v1, $a0, 2
    addu $v1, $v1, $a0
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    sll $v1, $v1, 1
    addiu $v1, $v1, 0x20
    jr $ra
     addu $v0, $v0, $v1

# @routine 860B34D0 CutsceneScriptLength
# WHAT IT DOES: Tells how many frames the cutscene has.
# HOW: Reads it from the script.
# Entry: nothing. Exit: the frames.
.section .text.CutsceneScriptLength, "ax", @progbits
.globl CutsceneScriptLength
CutsceneScriptLength:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lh $v0, 0x1A($v0)

# @routine 860B34E0 CutsceneScriptLengthPut
# WHAT IT DOES: Changes how many frames the cutscene has. Nothing is known to reach it.
# HOW: Writes it to the script.
# Entry: the frames. Exit: nothing.
.section .text.CutsceneScriptLengthPut, "ax", @progbits
.globl CutsceneScriptLengthPut
CutsceneScriptLengthPut:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     sh $a0, 0x1A($v0)

# @routine 860B34F0 CutsceneScriptTitle
# WHAT IT DOES: Tells which title the cutscene shows.
# HOW: Reads it from the script.
# Entry: nothing. Exit: the title.
.section .text.CutsceneScriptTitle, "ax", @progbits
.globl CutsceneScriptTitle
CutsceneScriptTitle:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     lbu $v0, 0x1C($v0)

# @routine 860B3500 CutsceneScriptTitlePut
# WHAT IT DOES: Changes which title the cutscene shows. Nothing is known to reach it.
# HOW: Writes it to the script.
# Entry: the title. Exit: nothing.
.section .text.CutsceneScriptTitlePut, "ax", @progbits
.globl CutsceneScriptTitlePut
CutsceneScriptTitlePut:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    jr $ra
     sb $a0, 0x1C($v0)

# @routine 860B3510 CutsceneScriptEmptyFirst
# WHAT IT DOES: Hands the script to EmptyResultFirst. Nothing is known to reach it.
# HOW: Gives its address, its size and 0.
# Entry: nothing. Exit: 1.
.section .text.CutsceneScriptEmptyFirst, "ax", @progbits
.globl CutsceneScriptEmptyFirst
CutsceneScriptEmptyFirst:
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    lui $a1, %hi(cutscene_script_size)
    lw $a1, %lo(cutscene_script_size)($a1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal EmptyResultFirst
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    li $v0, 0x1
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B3540 CutsceneScriptEmptySecond
# WHAT IT DOES: Hands the script to EmptyResultSecond. Nothing is known to reach it.
# HOW: Gives its address, its size and 0.
# Entry: nothing. Exit: 1.
.section .text.CutsceneScriptEmptySecond, "ax", @progbits
.globl CutsceneScriptEmptySecond
CutsceneScriptEmptySecond:
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    lui $a1, %hi(cutscene_script_size)
    lw $a1, %lo(cutscene_script_size)($a1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal EmptyResultSecond
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    li $v0, 0x1
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B3570 CutsceneScriptLoad
# WHAT IT DOES: Loads one of a place's scripts from the ROM.
# HOW: Keeps the list's number within 0 to 2, finds the file and unpacks it.
# Entry: the place, the list, which one. Exit: the file in memory, or NULL when there is none.
.section .text.CutsceneScriptLoad, "ax", @progbits
.globl CutsceneScriptLoad
CutsceneScriptLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sll $v0, $a1, 16
    sra $v1, $v0, 16
    slti $v0, $v1, 0x3
    bne $v0, $zero, 1f
     addu $a3, $zero, $zero
    j 2f
     li $t2, 0x2
1:
    nor $v0, $zero, $v1
    sra $v0, $v0, 31
    and $t2, $a1, $v0
2:
    sll $v0, $a0, 16
    sra $v1, $v0, 16
    slti $v0, $v1, 0x10
    beq $v0, $zero, 8f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $t0, $v0, 3
    lui $v0, %hi(cutscene_places)
    addiu $v0, $v0, %lo(cutscene_places)
    addu $t1, $t0, $v0
    sll $v0, $t2, 16
    sra $v1, $v0, 16
    bne $v1, $zero, 3f
     li $v0, 0x1
    lh $v0, 0x4($t1)
    sll $v1, $a2, 16
    sra $a1, $v1, 16
    slt $v0, $a1, $v0
    beq $v0, $zero, 5f
     sll $v0, $a1, 1
    lui $v1, %hi(cutscene_places)
    addu $v1, $v1, $t0
    lw $v1, %lo(cutscene_places)($v1)
    j 4f
     addu $v0, $v0, $a1
3:
    bne $v1, $v0, 6f
     sll $v0, $t2, 16
    lh $v0, 0xC($t1)
    sll $v1, $a2, 16
    sra $a1, $v1, 16
    slt $v0, $a1, $v0
    beq $v0, $zero, 5f
     sll $v0, $a1, 1
    lui $v1, %hi(cutscene_places+0x8)
    addu $v1, $v1, $t0
    lw $v1, %lo(cutscene_places+0x8)($v1)
    addu $v0, $v0, $a1
4:
    sll $v0, $v0, 2
    addu $a3, $v1, $v0
5:
    sll $v0, $t2, 16
6:
    sra $v0, $v0, 16
    li $v1, 0x2
    bne $v0, $v1, 7f
     sll $v1, $a2, 16
    lh $v0, 0x14($t1)
    sra $a1, $v1, 16
    slt $v0, $a1, $v0
    beq $v0, $zero, 7f
     sll $v0, $a0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    sll $v0, $a1, 1
    lui $at, %hi(cutscene_places+0x10)
    addu $at, $at, $v1
    lw $v1, %lo(cutscene_places+0x10)($at)
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $a3, $v1, $v0
7:
    beq $a3, $zero, 9f
     addu $v0, $zero, $zero
    lw $a0, 0x0($a3)
    lw $a1, 0x4($a3)
    jal LoadPacked
     lw $a2, 0x8($a3)
    j 9f
     nop
8:
    addu $v0, $zero, $zero
9:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B36C0 CutsceneScriptTake
# WHAT IT DOES: Makes a loaded file the script and gives the file back.
# HOW: Copies it when its mark is the right one.
# Entry: the file. Exit: 1 when it was taken, else 0.
.section .text.CutsceneScriptTake, "ax", @progbits
.globl CutsceneScriptTake
CutsceneScriptTake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x4($s0)
    lw $v1, 0x4($a0)
    bne $v1, $v0, 1f
     li $s1, 0x1
    lw $v1, 0x8($a0)
    lw $v0, 0x8($s0)
    bnel $v1, $v0, 2f
     addu $s1, $zero, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x78C0
    j 2f
     nop
1:
    addu $s1, $zero, $zero
2:
    jal BlockFree
     addu $a0, $s0, $zero
    addu $v0, $s1, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B3734 CutsceneScriptSave
# WHAT IT DOES: Saves the script. Nothing is known to reach it.
# HOW: Starts PakSaveAsk on it and waits until PakSaveAnswer has an answer.
# Entry: nothing. Exit: the answer.
.section .text.CutsceneScriptSave, "ax", @progbits
.globl CutsceneScriptSave
CutsceneScriptSave:
    lui $v0, %hi(cutscene_script_size)
    lw $v0, %lo(cutscene_script_size)($v0)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    li $s0, -0x1
    lui $a1, %hi(cutscene_file_request)
    addiu $a1, $a1, %lo(cutscene_file_request)
    sw $ra, 0x14($sp)
    sw $v0, 0x0($a1)
    lui $at, %hi(cutscene_file_request+0x20)
    sw $v1, %lo(cutscene_file_request+0x20)($at)
    jal PakSaveAsk
     addu $a0, $zero, $zero
1:
    jal PakSaveAnswer
     nop
    beq $v0, $s0, 1b
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B3790 CutsceneScriptRestore
# WHAT IT DOES: Loads a saved script. Nothing is known to reach it.
# HOW: Reads it to memory of its own, waits for the answer, and takes it over when all went well and its mark is right.
# Entry: nothing. Exit: the answer, 0 when all went well.
.section .text.CutsceneScriptRestore, "ax", @progbits
.globl CutsceneScriptRestore
CutsceneScriptRestore:
    lui $a0, %hi(cutscene_script_size)
    lw $a0, %lo(cutscene_script_size)($a0)
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    li $s2, -0x1
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal TaskGetBlock
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    lui $v1, %hi(cutscene_script_size)
    lw $v1, %lo(cutscene_script_size)($v1)
    lui $a1, %hi(cutscene_file_request)
    addiu $a1, $a1, %lo(cutscene_file_request)
    addu $s1, $v0, $zero
    lui $at, %hi(cutscene_file_request+0x20)
    sw $s1, %lo(cutscene_file_request+0x20)($at)
    jal PakLoadAsk
     sw $v1, 0x0($a1)
1:
    jal PakLoadAnswer
     nop
    addu $s0, $v0, $zero
    beq $s0, $s2, 1b
     nop
    bne $s0, $zero, 2f
     nop
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    lw $v0, 0x4($s1)
    lw $v1, 0x4($a0)
    bne $v1, $v0, 2f
     nop
    lw $v1, 0x8($a0)
    lw $v0, 0x8($s1)
    bne $v1, $v0, 2f
     addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x78C0
2:
    jal BlockFree
     addu $a0, $s1, $zero
    addu $v0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B384C CutsceneEventTake
# WHAT IT DOES: Takes an event out of the list of free ones.
# HOW: Takes the first and makes the next one the first.
# Entry: nothing. Exit: the event's number.
.section .text.CutsceneEventTake, "ax", @progbits
.globl CutsceneEventTake
CutsceneEventTake:
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    lhu $v0, 0xC($a0)
    sll $v1, $v0, 6
    addu $v1, $a0, $v1
    lhu $v1, 0xF8($v1)
    jr $ra
     sh $v1, 0xC($a0)

# @routine 860B386C CutsceneEventClear
# WHAT IT DOES: Clears an event's settings.
# HOW: Sets all bytes of them to 0, from the last to the first.
# Entry: the event. Exit: nothing.
.section .text.CutsceneEventClear, "ax", @progbits
.globl CutsceneEventClear
CutsceneEventClear:
    li $v0, 0x37
    addiu $a0, $a0, 0x37
1:
    sb $zero, 0x0($a0)
    addiu $v0, $v0, -0x1
    bgez $v0, 1b
     addiu $a0, $a0, -0x1
    jr $ra
     nop

# @routine 860B388C CutsceneEventReset
# WHAT IT DOES: Clears an event: its settings, frame and command, but not its links.
# HOW: Uses CutsceneEventClear for the settings.
# Entry: the event's number. Exit: nothing.
.section .text.CutsceneEventReset, "ax", @progbits
.globl CutsceneEventReset
CutsceneEventReset:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sll $s0, $a0, 6
    addiu $a0, $s0, 0xC0
    sw $ra, 0x14($sp)
    jal CutsceneEventClear
     addu $a0, $v0, $a0
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    addu $v1, $v1, $s0
    sb $zero, 0xFE($v1)
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    sh $zero, 0xFC($v1)
    addu $v0, $v0, $s0
    sb $zero, 0xFF($v0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B38E4 CutsceneScriptInit
# WHAT IT DOES: Makes an empty script.
# HOW: Links all events as free ones, writes the mark and the sizes, and gives each track one event of the empty command at frame 0.
# Entry: the player. Exit: nothing; cutscene_script is the script.
.section .text.CutsceneScriptInit, "ax", @progbits
.globl CutsceneScriptInit
CutsceneScriptInit:
    addiu $sp, $sp, -0x30
    sw $s4, 0x28($sp)
    addu $s4, $a0, $zero
    li $v0, 0x78E0
    sw $ra, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $at, %hi(cutscene_script_size)
    sw $v0, %lo(cutscene_script_size)($at)
    jal TaskGetBlock
     li $a0, 0x78E0
    addu $s0, $zero, $zero
    lui $at, %hi(cutscene_script)
    sw $v0, %lo(cutscene_script)($at)
    addu $a0, $s0, $zero
1:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    sll $a1, $a0, 6
    addiu $v1, $a0, 0x1
    addiu $a2, $a0, -0x1
    addu $s0, $v1, $zero
    addu $v0, $v0, $a1
    sh $s0, 0xF8($v0)
    jal CutsceneEventReset
     sh $a2, 0xFA($v0)
    slti $v0, $s0, 0x1E0
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    li $v0, 0x45
    sb $v0, 0x4($v1)
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0xFA($v1)
    sh $v0, 0x78B8($v1)
    li $v0, 0x44
    sw $zero, 0x0($v1)
    sb $v0, 0x5($a0)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    li $v0, 0x41
    sb $v0, 0x6($v1)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    li $v0, 0x54
    sb $v0, 0x7($v1)
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    li $v1, 0x30
    sb $v1, 0x8($v0)
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    sb $v1, 0x9($v0)
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    sb $v1, 0xA($v0)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    addu $s0, $zero, $zero
    li $v0, 0x31
    sb $v0, 0xB($v1)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    li $s2, -0x1
    li $v0, 0x38
    sb $v0, 0x12($v1)
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    ori $s3, $zero, 0xFFFF
    li $v0, 0x1DF
    sh $v0, 0xE($v1)
    li $v0, 0x10
    sh $zero, 0xC($v1)
    sh $zero, 0x10($v1)
    sb $v0, 0x13($a0)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    addu $s1, $zero, $zero
    ori $v0, $zero, 0x8000
    sh $v0, 0x14($v1)
    li $v0, 0x1E0
    sh $v0, 0x16($v1)
    li $v0, 0x64
    sh $zero, 0x18($v1)
    sh $v0, 0x1A($v1)
    sb $zero, 0x1C($v1)
2:
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    lhu $v0, 0x10($v1)
    addiu $v0, $v0, 0x1
    jal CutsceneEventTake
     sh $v0, 0x10($v1)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    sll $a1, $s0, 24
    addu $v1, $v1, $s1
    sb $zero, 0x26($v1)
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    addiu $s0, $s0, 0x1
    sra $a1, $a1, 24
    sh $v0, 0x20($v1)
    sh $s2, 0x24($v1)
    addu $a0, $a0, $s1
    sb $s2, 0x27($a0)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    addu $v1, $v1, $s1
    sb $zero, 0x28($v1)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    andi $v0, $v0, 0xFFFF
    sll $v0, $v0, 6
    addu $v1, $v1, $s1
    sb $s2, 0x29($v1)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    addiu $a0, $v0, 0xC0
    addiu $s1, $s1, 0xA
    addu $a0, $v1, $a0
    addu $v1, $v1, $v0
    sh $s3, 0xF8($v1)
    sh $s3, 0xFA($v1)
    sw $a1, 0x10($sp)
    jal CutsceneEventSetCommand
     addu $a1, $s4, $zero
    slti $v0, $s0, 0x10
    bne $v0, $zero, 2b
     li $v0, -0x1
    lui $at, %hi(cutscene_copy_full)
    sb $zero, %lo(cutscene_copy_full)($at)
    lui $at, %hi(cutscene_cut_track)
    sh $v0, %lo(cutscene_cut_track)($at)
    lui $at, %hi(cutscene_cut_frame)
    sh $v0, %lo(cutscene_cut_frame)($at)
    lui $at, %hi(cutscene_cut_undo)
    sb $zero, %lo(cutscene_cut_undo)($at)
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B3B40 CutsceneScriptFree
# WHAT IT DOES: Gives the script's memory back.
# HOW: Does nothing when there is none.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneScriptFree, "ax", @progbits
.globl CutsceneScriptFree
CutsceneScriptFree:
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    addiu $sp, $sp, -0x18
    beq $a0, $zero, 1f
     sw $ra, 0x10($sp)
    jal BlockFree
     nop
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B3B68 CutsceneTrackSearch
# WHAT IT DOES: Finds an event of a track by its frame, or the one a new event would come after.
# HOW: Goes along the list while the next event is not later than the frame.
# Entry: the track, the frame, 1 to find the place for a new event or 0 to find an event of just that frame. Exit: the event's number; NO_EVENT when the frame is taken already, or when no event has it.
.section .text.CutsceneTrackSearch, "ax", @progbits
.globl CutsceneTrackSearch
CutsceneTrackSearch:
    addiu $sp, $sp, -0x38
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    andi $a0, $a0, 0xFF
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    sw $ra, 0x30($sp)
    sw $s7, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    addu $v1, $v1, $v0
    lhu $s2, 0x20($v1)
    addu $s7, $a1, $zero
    addu $s5, $a2, $zero
    jal CutsceneEventFind
     addu $a0, $s2, $zero
    lhu $s1, 0x38($v0)
    ori $v0, $zero, 0xFFFF
    andi $v1, $s1, 0xFFFF
    beq $v1, $v0, 3f
     andi $v0, $s5, 0xFF
    andi $s3, $s7, 0xFFFF
    andi $s4, $s5, 0xFF
    ori $s6, $zero, 0xFFFF
1:
    jal CutsceneEventFind
     andi $a0, $s2, 0xFFFF
    lhu $v0, 0x3C($v0)
    bne $v0, $s3, 2f
     andi $s0, $s1, 0xFFFF
    bne $s4, $zero, 4f
     ori $v0, $zero, 0xFFFF
2:
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $v0, 0x3C($v0)
    sltu $v0, $s3, $v0
    bne $v0, $zero, 3f
     andi $v0, $s5, 0xFF
    addu $s2, $s1, $zero
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $s1, 0x38($v0)
    bne $s1, $s6, 1b
     andi $v0, $s5, 0xFF
3:
    bne $v0, $zero, 4f
     andi $v0, $s2, 0xFFFF
    jal CutsceneEventFind
     andi $a0, $s2, 0xFFFF
    lhu $v1, 0x3C($v0)
    andi $v0, $s7, 0xFFFF
    bne $v1, $v0, 4f
     ori $v0, $zero, 0xFFFF
    andi $v0, $s2, 0xFFFF
4:
    lw $ra, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 860B3C7C CutsceneTrackEventAt
# WHAT IT DOES: Finds the event a track has at a frame.
# HOW: Goes along the list until it is past the frame.
# Entry: the track, the frame. Exit: the event's number, or NO_EVENT.
.section .text.CutsceneTrackEventAt, "ax", @progbits
.globl CutsceneTrackEventAt
CutsceneTrackEventAt:
    addiu $sp, $sp, -0x20
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    andi $a0, $a0, 0xFF
    sll $v0, $a0, 2
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    addu $v1, $v1, $v0
    lhu $a0, 0x20($v1)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a0, 0xFFFF
    beq $v1, $v0, 2f
     andi $s1, $a1, 0xFFFF
    ori $s2, $zero, 0xFFFF
    andi $s0, $a0, 0xFFFF
1:
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $v0, 0x3C($v0)
    sltu $v0, $s1, $v0
    bne $v0, $zero, 2f
     ori $v0, $zero, 0xFFFF
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $v0, 0x3C($v0)
    beq $v0, $s1, 2f
     addu $v0, $s0, $zero
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $a0, 0x38($v0)
    bnel $a0, $s2, 1b
     andi $s0, $a0, 0xFFFF
    ori $v0, $zero, 0xFFFF
2:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B3D24 CutsceneTrackInsert
# WHAT IT DOES: Puts a new event into a track. Only the editor's paste reaches it.
# HOW: Finds its place in time, takes a free event and links it in.
# Entry: the track, the frame. Exit: the event's number, or NO_EVENT when the frame is taken or there is no room.
.section .text.CutsceneTrackInsert, "ax", @progbits
.globl CutsceneTrackInsert
CutsceneTrackInsert:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lhu $v0, 0x10($v0)
    sltiu $v0, $v0, 0x1E0
    beq $v0, $zero, 1f
     addu $s4, $a1, $zero
    andi $a0, $a0, 0xFF
    andi $s1, $s4, 0xFFFF
    addu $a1, $s1, $zero
    jal CutsceneTrackSearch
     li $a2, 0x1
    addu $s3, $v0, $zero
    andi $s0, $s3, 0xFFFF
    ori $s2, $zero, 0xFFFF
    beq $s0, $s2, 5f
     ori $v0, $zero, 0xFFFF
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $v0, 0x3C($v0)
    bne $v0, $s1, 2f
     nop
1:
    j 5f
     ori $v0, $zero, 0xFFFF
2:
    jal CutsceneEventTake
     nop
    lui $a1, %hi(cutscene_script)
    lw $a1, %lo(cutscene_script)($a1)
    sll $v1, $s0, 6
    addu $v1, $a1, $v1
    lhu $a2, 0xF8($v1)
    addu $a0, $v0, $zero
    andi $v0, $a2, 0xFFFF
    beq $v0, $s2, 3f
     sh $a0, 0xF8($v1)
    sll $v0, $v0, 6
    addu $v0, $a1, $v0
    sh $a0, 0xFA($v0)
3:
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    andi $s0, $a0, 0xFFFF
    addu $a0, $s0, $zero
    sll $v0, $s0, 6
    addu $v1, $v1, $v0
    sh $s3, 0xFA($v1)
    jal CutsceneEventReset
     sh $a2, 0xF8($v1)
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    lhu $v0, 0x10($v1)
    addiu $v0, $v0, 0x1
    beq $s0, $s2, 4f
     sh $v0, 0x10($v1)
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal CutsceneEventFind
     sh $s4, 0x3C($v0)
    addu $a0, $s0, $zero
    jal CutsceneEventFind
     sb $zero, 0x3E($v0)
    sb $zero, 0x3F($v0)
4:
    addu $v0, $s0, $zero
5:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B3E58 CutsceneEventsMove
# WHAT IT DOES: Moves a run of events behind another event. Nothing is known to reach it.
# HOW: Closes the gap and links the run in. The first event's link back is not set: a bug.
# Entry: the first and the last event of the run, the event to put them behind. Exit: nothing.
.section .text.CutsceneEventsMove, "ax", @progbits
.globl CutsceneEventsMove
CutsceneEventsMove:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    sw $s2, 0x18($sp)
    andi $s2, $a2, 0xFFFF
    addu $a0, $s2, $zero
    sw $ra, 0x24($sp)
    sw $s1, 0x14($sp)
    jal CutsceneEventFind
     sw $s0, 0x10($sp)
    andi $s0, $s3, 0xFFFF
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    andi $s1, $s4, 0xFFFF
    jal CutsceneEventFind
     addu $a0, $s1, $zero
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    sll $s1, $s1, 6
    sll $s0, $s0, 6
    ori $a2, $zero, 0xFFFF
    addu $v0, $a0, $s1
    lhu $a1, 0xF8($v0)
    addu $s0, $a0, $s0
    lhu $v1, 0xFA($s0)
    andi $v0, $a1, 0xFFFF
    beq $v0, $a2, 1f
     sll $v0, $v0, 6
    addu $v0, $a0, $v0
    sh $v1, 0xFA($v0)
1:
    andi $v1, $v1, 0xFFFF
    beq $v1, $a2, 2f
     sll $v1, $v1, 6
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addu $v0, $v0, $v1
    sh $a1, 0xF8($v0)
2:
    lui $v1, %hi(cutscene_script)
    lw $v1, %lo(cutscene_script)($v1)
    sll $v0, $s2, 6
    addu $v0, $v1, $v0
    lhu $a1, 0xF8($v0)
    sh $s3, 0xF8($v0)
    addu $v0, $v1, $s1
    sh $a1, 0xF8($v0)
    andi $v0, $a1, 0xFFFF
    beq $v0, $a2, 3f
     sll $v0, $v0, 6
    addu $v0, $v1, $v0
    sh $s4, 0xFA($v0)
3:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B3F48 CutsceneEventFind
# WHAT IT DOES: Finds an event by its number.
# HOW: Looks it up in the script.
# Entry: the number. Exit: the event.
.section .text.CutsceneEventFind, "ax", @progbits
.globl CutsceneEventFind
CutsceneEventFind:
    andi $a0, $a0, 0xFFFF
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    sll $a0, $a0, 6
    addiu $a0, $a0, 0xC0
    jr $ra
     addu $v0, $v0, $a0

# @routine 860B3F64 CutsceneEditorTracksColor
# WHAT IT DOES: Colours the rows of tracks on the editor's screen. Nothing is known to reach it.
# HOW: The chosen track's row gets another colour.
# Entry: the window, the chosen track. Exit: nothing.
.section .text.CutsceneEditorTracksColor, "ax", @progbits
.globl CutsceneEditorTracksColor
CutsceneEditorTracksColor:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addiu $sp, $sp, -0x30
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $v0, 0x13($v0)
    addu $s2, $a0, $zero
    blez $v0, 4f
     addu $s1, $zero, $zero
    sll $v0, $a1, 16
    sra $s3, $v0, 16
    lui $s0, 0x3                         # 0x00030000
1:
    bne $s1, $s3, 2f
     addu $a0, $s2, $zero
    sra $a1, $s0, 16
    j 3f
     li $a2, 0x7
2:
    sra $a1, $s0, 16
    li $a2, 0x3
3:
    jal LetterWindowSetRowPalette
     addiu $s1, $s1, 0x1
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    lui $v1, 0x1                         # 0x00010000
    lbu $v0, 0x13($v0)
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addu $s0, $s0, $v1
4:
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B3FFC CutsceneEditorTracksPrint
# WHAT IT DOES: Prints the editor's table: a row for each track, a column for each of five frames, with the commands' short names. Nothing is known to reach it.
# HOW: Prints each row empty first and the names over it. The rows begin at line 3, the first frame at column 10; a frame takes 6 letters.
#   It goes on for two frames more than the heading shows.
# Entry: the window, the first frame shown. Exit: nothing.
.section .text.CutsceneEditorTracksPrint, "ax", @progbits
.globl CutsceneEditorTracksPrint
CutsceneEditorTracksPrint:
    addiu $sp, $sp, -0x90
    sw $s7, 0x84($sp)
    addu $s7, $a0, $zero
    addiu $a0, $sp, 0x20
    sw $s0, 0x68($sp)
    andi $s0, $a1, 0xFFFF
    lui $a1, %hi(D_860BAE04)
    addiu $a1, $a1, %lo(D_860BAE04)
    addu $a2, $s0, $zero
    addiu $a3, $s0, 0x1
    addiu $v0, $s0, 0x2
    sw $v0, 0x10($sp)
    addiu $v0, $s0, 0x3
    sw $v0, 0x14($sp)
    addiu $v0, $s0, 0x4
    sw $ra, 0x8C($sp)
    sw $fp, 0x88($sp)
    sw $s6, 0x80($sp)
    sw $s5, 0x7C($sp)
    sw $s4, 0x78($sp)
    sw $s3, 0x74($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    jal sprintf
     sw $v0, 0x18($sp)
    addu $a0, $s7, $zero
    addu $a1, $zero, $zero
    li $a2, 0x2
    addiu $a3, $sp, 0x20
    li $v0, 0x2
    jal LetterWindowPutColouredText
     sw $v0, 0x10($sp)
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    lbu $v0, 0x13($v0)
    beq $v0, $zero, 5f
     addu $s2, $zero, $zero
    addu $s6, $s0, $zero
    addiu $t0, $s6, 0x6
    sw $t0, 0x64($sp)
    ori $fp, $zero, 0xFFFF
    li $s3, 0x3
    li $s5, 0x20
1:
    jal CutsceneTrackFind
     addu $a0, $s2, $zero
    lh $a0, 0x4($v0)
    jal ActorKindName
     nop
    addiu $a0, $sp, 0x20
    lui $a1, %hi(D_860BAE24)
    addiu $a1, $a1, %lo(D_860BAE24)
    addu $a2, $s2, $zero
    jal sprintf
     addu $a3, $v0, $zero
    addu $a0, $s7, $zero
    addu $a1, $zero, $zero
    sll $a2, $s3, 16
    sra $a2, $a2, 16
    jal LetterWindowPutText
     addiu $a3, $sp, 0x20
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addu $v0, $v0, $s5
    jal CutsceneEventFind
     lhu $a0, 0x0($v0)
    addu $s1, $v0, $zero
    lhu $s0, 0x3C($s1)
    lw $t0, 0x64($sp)
    slt $v0, $t0, $s0
    bne $v0, $zero, 4f
     subu $v0, $s0, $s6
    addiu $s4, $s6, 0x6
2:
    bltz $v0, 3f
     sll $s0, $v0, 1
    lbu $a0, 0x3E($s1)
    lbu $a1, 0x3F($s1)
    addu $s0, $s0, $v0
    sll $s0, $s0, 1
    addiu $s0, $s0, 0x6
    jal CutsceneCommandCode
     addiu $s0, $s0, 0x4
    addu $a0, $s7, $zero
    sll $s0, $s0, 16
    sra $a1, $s0, 16
    sll $a2, $s3, 16
    sra $a2, $a2, 16
    jal LetterWindowPutText
     addu $a3, $v0, $zero
3:
    lhu $a0, 0x38($s1)
    beq $a0, $fp, 4f
     nop
    jal CutsceneEventFind
     nop
    lhu $v1, 0x38($s1)
    beq $v1, $fp, 4f
     nop
    addu $s1, $v0, $zero
    lhu $s0, 0x3C($v0)
    slt $v0, $s4, $s0
    beq $v0, $zero, 2b
     subu $v0, $s0, $s6
4:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addiu $s3, $s3, 0x1
    lbu $v0, 0x13($v0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s5, $s5, 0xA
5:
    lw $ra, 0x8C($sp)
    lw $fp, 0x88($sp)
    lw $s7, 0x84($sp)
    lw $s6, 0x80($sp)
    lw $s5, 0x7C($sp)
    lw $s4, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 860B41E0 CutsceneScriptLastFrame
# WHAT IT DOES: Finds the frame of the last event of all tracks. Nothing is known to reach it.
# HOW: Takes the greatest of the tracks' last frames.
# Entry: nothing. Exit: the frame.
.section .text.CutsceneScriptLastFrame, "ax", @progbits
.globl CutsceneScriptLastFrame
CutsceneScriptLastFrame:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x18($sp)
1:
    jal CutsceneScriptTracks
     nop
    andi $v1, $s0, 0xFFFF
    andi $v0, $v0, 0xFF
    sltu $v1, $v1, $v0
    beq $v1, $zero, 3f
     andi $a0, $s0, 0xFF
    ori $a1, $zero, 0x8000
    jal CutsceneTrackSearch
     li $a2, 0x1
    jal CutsceneEventFind
     andi $a0, $v0, 0xFFFF
    lhu $v1, 0x3C($v0)
    sltu $v0, $s1, $v1
    bnel $v0, $zero, 2f
     addu $s1, $v1, $zero
2:
    j 1b
     addiu $s0, $s0, 0x1
3:
    addu $v0, $s1, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 860B4258 CutsceneTrackLastFrame
# WHAT IT DOES: Finds the frame of a track's last event. Nothing is known to reach it.
# HOW: Looks for the event before a frame that no event reaches.
# Entry: the track. Exit: the frame.
.section .text.CutsceneTrackLastFrame, "ax", @progbits
.globl CutsceneTrackLastFrame
CutsceneTrackLastFrame:
    addiu $sp, $sp, -0x18
    andi $a0, $a0, 0xFF
    ori $a1, $zero, 0x8000
    sw $ra, 0x10($sp)
    jal CutsceneTrackSearch
     li $a2, 0x1
    jal CutsceneEventFind
     andi $a0, $v0, 0xFFFF
    lhu $v0, 0x3C($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B4288 CutsceneScriptStart
# WHAT IT DOES: Tells where the script begins in memory. Nothing is known to reach it.
# HOW: Reads the global.
# Entry: nothing. Exit: the address.
.section .text.CutsceneScriptStart, "ax", @progbits
.globl CutsceneScriptStart
CutsceneScriptStart:
    lui $v0, %hi(cutscene_script)
    jr $ra
     lw $v0, %lo(cutscene_script)($v0)

# @routine 860B4294 CutsceneScriptEnd
# WHAT IT DOES: Tells where the script's last byte is in memory. Nothing is known to reach it.
# HOW: Adds the size less one.
# Entry: nothing. Exit: the address.
.section .text.CutsceneScriptEnd, "ax", @progbits
.globl CutsceneScriptEnd
CutsceneScriptEnd:
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    lui $v1, %hi(cutscene_script_size)
    lw $v1, %lo(cutscene_script_size)($v1)
    addu $v0, $v0, $v1
    jr $ra
     addiu $v0, $v0, -0x1

# @routine 860B42B0 CutsceneCutTrack
# WHAT IT DOES: Tells which track an event was cut from. Nothing is known to reach it.
# HOW: Gives back what it was given when nothing was cut.
# Entry: a track. Exit: the track.
.section .text.CutsceneCutTrack, "ax", @progbits
.globl CutsceneCutTrack
CutsceneCutTrack:
    lui $v0, %hi(cutscene_cut_undo)
    lb $v0, %lo(cutscene_cut_undo)($v0)
    beq $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    lui $v1, %hi(cutscene_cut_track)
    lh $v1, %lo(cutscene_cut_track)($v1)
    li $v0, -0x1
    beq $v1, $v0, 1f
     addu $a1, $v1, $zero
    j 2f
     andi $v0, $a1, 0xFFFF
1:
    andi $v0, $a0, 0xFFFF
2:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 860B42E8 CutsceneCutFrame
# WHAT IT DOES: Tells which frame an event was cut from. Nothing is known to reach it.
# HOW: Gives back what it was given when nothing was cut.
# Entry: a frame. Exit: the frame.
.section .text.CutsceneCutFrame, "ax", @progbits
.globl CutsceneCutFrame
CutsceneCutFrame:
    lui $v0, %hi(cutscene_cut_undo)
    lb $v0, %lo(cutscene_cut_undo)($v0)
    beq $v0, $zero, 1f
     addiu $sp, $sp, -0x8
    lui $v1, %hi(cutscene_cut_frame)
    lh $v1, %lo(cutscene_cut_frame)($v1)
    li $v0, -0x1
    beq $v1, $v0, 1f
     addu $a1, $v1, $zero
    j 2f
     andi $v0, $a1, 0xFFFF
1:
    andi $v0, $a0, 0xFFFF
2:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 860B4320 CutsceneCutUndo
# WHAT IT DOES: Puts the event that was cut back where it was. Nothing is known to reach it.
# HOW: Pastes it at its old track and frame, once.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneCutUndo, "ax", @progbits
.globl CutsceneCutUndo
CutsceneCutUndo:
    lui $v0, %hi(cutscene_cut_undo)
    lb $v0, %lo(cutscene_cut_undo)($v0)
    addiu $sp, $sp, -0x28
    beq $v0, $zero, 1f
     sw $ra, 0x20($sp)
    lui $v0, %hi(cutscene_cut_track)
    lh $v0, %lo(cutscene_cut_track)($v0)
    li $v1, -0x1
    beq $v0, $v1, 1f
     addu $a0, $v0, $zero
    lui $v0, %hi(cutscene_cut_frame)
    lh $v0, %lo(cutscene_cut_frame)($v0)
    beq $v0, $v1, 1f
     addu $a1, $v0, $zero
    andi $a0, $a0, 0xFF
    jal CutsceneEventPaste
     andi $a1, $a1, 0xFFFF
1:
    lui $at, %hi(cutscene_cut_undo)
    sb $zero, %lo(cutscene_cut_undo)($at)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B4378 CutsceneEventCut
# WHAT IT DOES: Cuts an event out of a track. Nothing is known to reach it.
# HOW: Copies it, links its neighbours and puts it at the end of the free list. The event at frame 0 stays.
# Entry: the track, the frame. Exit: nothing.
.section .text.CutsceneEventCut, "ax", @progbits
.globl CutsceneEventCut
CutsceneEventCut:
    addiu $sp, $sp, -0x28
    sw $s3, 0x1C($sp)
    addu $s3, $a0, $zero
    sw $s4, 0x20($sp)
    addu $s4, $a1, $zero
    andi $a0, $s3, 0xFF
    andi $a1, $s4, 0xFFFF
    addu $a2, $zero, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal CutsceneTrackSearch
     sw $s0, 0x10($sp)
    addu $s1, $v0, $zero
    andi $s0, $s1, 0xFFFF
    ori $s2, $zero, 0xFFFF
    beq $s0, $s2, 3f
     nop
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lhu $v0, 0x3C($v0)
    beq $v0, $zero, 3f
     nop
    jal CutsceneEventFind
     addu $a0, $s0, $zero
    lui $a0, %hi(cutscene_copy)
    addiu $a0, $a0, %lo(cutscene_copy)
    addu $a1, $v0, $zero
    jal memcpy
     li $a2, 0x40
    lui $a0, %hi(cutscene_script)
    lw $a0, %lo(cutscene_script)($a0)
    sll $v0, $s0, 6
    addu $v0, $a0, $v0
    lhu $v1, 0xE($a0)
    lhu $a1, 0xF8($v0)
    lhu $a2, 0xFA($v0)
    sll $v1, $v1, 6
    addu $v1, $a0, $v1
    andi $v0, $a2, 0xFFFF
    sh $s1, 0xF8($v1)
    beq $v0, $s2, 1f
     sh $s1, 0xE($a0)
    sll $v0, $v0, 6
    addu $v0, $a0, $v0
    sh $a1, 0xF8($v0)
1:
    andi $v1, $a1, 0xFFFF
    beq $v1, $s2, 2f
     sll $v1, $v1, 6
    lui $v0, %hi(cutscene_script)
    lw $v0, %lo(cutscene_script)($v0)
    addu $v0, $v0, $v1
    sh $a2, 0xFA($v0)
2:
    lui $a1, %hi(cutscene_script)
    lw $a1, %lo(cutscene_script)($a1)
    lhu $v1, 0x10($a1)
    li $a0, 0x1
    andi $v0, $s3, 0xFF
    lui $at, %hi(cutscene_copy_full)
    sb $a0, %lo(cutscene_copy_full)($at)
    lui $at, %hi(cutscene_cut_track)
    sh $v0, %lo(cutscene_cut_track)($at)
    lui $at, %hi(cutscene_cut_frame)
    sh $s4, %lo(cutscene_cut_frame)($at)
    lui $at, %hi(cutscene_cut_undo)
    sb $a0, %lo(cutscene_cut_undo)($at)
    addiu $v1, $v1, -0x1
    sh $v1, 0x10($a1)
3:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B44A8 CutsceneEventCopy
# WHAT IT DOES: Copies an event so that it can be pasted. Nothing is known to reach it.
# HOW: Copies the settings and the command, not the links or the frame.
# Entry: the track, the frame. Exit: nothing.
.section .text.CutsceneEventCopy, "ax", @progbits
.globl CutsceneEventCopy
CutsceneEventCopy:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    andi $a0, $a0, 0xFF
    jal CutsceneTrackEventAt
     andi $a1, $a1, 0xFFFF
    andi $a0, $v0, 0xFFFF
    ori $v0, $zero, 0xFFFF
    beq $a0, $v0, 2f
     nop
    jal CutsceneEventFind
     nop
    lui $a2, %hi(cutscene_copy)
    addiu $a2, $a2, %lo(cutscene_copy)
    addu $v1, $a2, $zero
    addu $a1, $v0, $zero
    addu $a0, $v0, $zero
    addiu $a3, $a2, 0x38
1:
    lbu $v0, 0x0($a0)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a3
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x1
    lbu $v0, 0x3E($a1)
    sb $v0, 0x3E($a2)
    lbu $v1, 0x3F($a1)
    li $v0, 0x1
    lui $at, %hi(cutscene_copy_full)
    sb $v0, %lo(cutscene_copy_full)($at)
    lui $at, %hi(cutscene_cut_undo)
    sb $zero, %lo(cutscene_cut_undo)($at)
    sb $v1, 0x3F($a2)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B4534 CutsceneEventPaste
# WHAT IT DOES: Pastes the copied event into a track. Only the undoing of a cut reaches it.
# HOW: Puts a new event in when the frame has none. A command that needs a figure is not pasted to a track without one.
# Entry: the track, the frame. Exit: nothing.
.section .text.CutsceneEventPaste, "ax", @progbits
.globl CutsceneEventPaste
CutsceneEventPaste:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s1, 0x14($sp)
    andi $s1, $a0, 0xFF
    addu $a0, $s1, $zero
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    jal CutsceneTrackFind
     sw $s0, 0x10($sp)
    lh $v0, 0x4($v0)
    lui $s3, %hi(cutscene_copy)
    addiu $s3, $s3, %lo(cutscene_copy)
    lui $v1, %hi(cutscene_copy_full)
    lbu $v1, %lo(cutscene_copy_full)($v1)
    nor $v0, $zero, $v0
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    beq $v1, $zero, 3f
     ori $s0, $v0, 0x1
    lui $a0, %hi(cutscene_copy+0x3E)
    jal CutsceneGroupKind
     lbu $a0, %lo(cutscene_copy+0x3E)($a0)
    beq $v0, $s0, 3f
     addu $a0, $s1, $zero
    andi $s0, $s2, 0xFFFF
    jal CutsceneTrackEventAt
     addu $a1, $s0, $zero
    addu $a0, $v0, $zero
    andi $v1, $a0, 0xFFFF
    ori $v0, $zero, 0xFFFF
    bne $v1, $v0, 1f
     nop
    addu $a0, $s1, $zero
    jal CutsceneTrackInsert
     addu $a1, $s0, $zero
    addu $a0, $v0, $zero
1:
    jal CutsceneEventFind
     andi $a0, $a0, 0xFFFF
    addu $a1, $v0, $zero
    addu $v1, $a1, $zero
    addu $a0, $s3, $zero
    addiu $a2, $a1, 0x38
2:
    lbu $v0, 0x0($a0)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    slt $v0, $v1, $a2
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x1
    lbu $v0, 0x3E($s3)
    sb $v0, 0x3E($a1)
    lbu $v0, 0x3F($s3)
    sb $v0, 0x3F($a1)
    lui $at, %hi(cutscene_cut_undo)
    sb $zero, %lo(cutscene_cut_undo)($at)
3:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B462C CutsceneEventShift
# WHAT IT DOES: Moves an event to an earlier or later frame. Nothing is known to reach it.
# HOW: Adds to its frame and does not look at its neighbours.
# Entry: the track, the event's frame, how many frames to move it. Exit: nothing.
.section .text.CutsceneEventShift, "ax", @progbits
.globl CutsceneEventShift
CutsceneEventShift:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a2, $zero
    andi $a0, $a0, 0xFF
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x14($sp)
    jal CutsceneTrackSearch
     addu $a2, $zero, $zero
    andi $a0, $v0, 0xFFFF
    ori $v0, $zero, 0xFFFF
    beq $a0, $v0, 1f
     nop
    jal CutsceneEventFind
     nop
    lhu $v1, 0x3C($v0)
    addu $v1, $v1, $s0
    sh $v1, 0x3C($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
