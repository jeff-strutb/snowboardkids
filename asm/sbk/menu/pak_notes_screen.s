# The screen that lists the notes on a Controller Pak and erases them: this
# file opens it, runs it and leaves it. Its objects draw it and read what the
# player is doing from pak_screen.

.set noreorder
.set noat
.set nomacro

# @routine 8000C600 PakNotesOpen
# WHAT IT DOES: Opens the screen of the Controller Pak's notes, or passes it
#   over when there is no sound Pak in the first controller.
# HOW: Sets the view, loads the sheets, starts the screen's five objects and
#   reads the notes and the free space.
# Entry: nothing. Exit: the screen runs from the next frame on.
.section .text.PakNotesOpen, "ax", @progbits
.globl PakNotesOpen
PakNotesOpen:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal PakCheck
     move $a0, $zero
    lui $t6, %hi(pak_findings)
    lh $t6, %lo(pak_findings)($t6)
    li $at, 0x1
    beq $t6, $at, 1f
     lui $a0, %hi(PakNotesFadeOut)
    addiu $a0, $a0, %lo(PakNotesFadeOut)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x24($sp)
1:
    jal ViewsReset
     nop
    lui $at, %hi(D_800E0A50)
    lwc1 $f4, %lo(D_800E0A50)($at)       # 1.33333337f
    li $t7, 0xD0
    li $t8, 0x140
    li $t9, 0xF0
    sw $t9, 0x18($sp)
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $v0, %hi(current_task)
    lui $at, %hi(draw_wait_length)
    addiu $v0, $v0, %lo(current_task)
    sb $zero, %lo(draw_wait_length)($at)
    lw $t0, 0x0($v0)
    lui $at, %hi(scene_signal)
    sw $zero, 0x18($t0)
    lw $t1, 0x0($v0)
    lui $a0, 0x5E                        # 0x005E0000
    sw $zero, 0x1C($t1)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(pak_tries)
    sb $zero, %lo(pak_tries)($at)
    lui $at, %hi(pak_free_bytes)
    sw $zero, %lo(pak_free_bytes)($at)
    lui $at, %hi(pak_free_notes)
    sw $zero, %lo(pak_free_notes)($at)
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lw $t2, 0x0($v0)
    lui $at, %hi(screen_dark)
    lw $t3, 0x18($t2)
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, 0x350
    addiu $a0, $a0, -0x230
    li $a2, 0x21
    jal FileLoadPacked
     sh $t3, %lo(screen_dark)($at)
    lui $a0, 0x59                        # 0x00590000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x7590
    addiu $a0, $a0, 0x3D10
    jal FileLoadPacked
     li $a2, 0x22
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x5560
    addiu $a0, $a0, -0x7590
    jal FileLoadPacked
     li $a2, 0x23
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    jal FileLoadPacked
     li $a2, 0x24
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x5E                        # 0x005E0000
    addiu $a1, $a1, 0xE40
    addiu $a0, $a0, 0x350
    jal FileLoadPacked
     li $a2, 0x26
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x29
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(PakJobButtonsInit)
    addiu $a0, $a0, %lo(PakJobButtonsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(PakReplyButtonsInit)
    addiu $a0, $a0, %lo(PakReplyButtonsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(PakSpaceInit)
    addiu $a0, $a0, %lo(PakSpaceInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(PakNoteListInit)
    addiu $a0, $a0, %lo(PakNoteListInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lui $a0, %hi(PakBackdropInit)
    addiu $a0, $a0, %lo(PakBackdropInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5E
    lui $v0, %hi(pak_screen)
    addiu $v0, $v0, %lo(pak_screen)
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sb $zero, 0x3($v0)
    sb $zero, 0x4($v0)
    jal PakListFiles
     sb $zero, 0x5($v0)
    jal PakMeasure
     nop
    lui $a0, %hi(PakNotesPickJob)
    addiu $a0, $a0, %lo(PakNotesPickJob)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x24($sp)
2:
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8000C818 PakNotesPickJob
# WHAT IT DOES: The two buttons at the top: erase notes, or leave.
# HOW: Left and right move, A or start picks. There is no way out with B.
# Entry: nothing. Exit: nothing.
.section .text.PakNotesPickJob, "ax", @progbits
.globl PakNotesPickJob
PakNotesPickJob:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x4                         # 0x00040100
    ori $at, $at, 0x100
    addiu $sp, $sp, -0x20
    and $t6, $v0, $at
    sw $ra, 0x1C($sp)
    beq $t6, $zero, 1f
     sw $s0, 0x18($sp)
    lui $s0, %hi(pak_screen)
    addiu $s0, $s0, %lo(pak_screen)
    lbu $t7, 0x0($s0)
    li $at, 0x1
    beq $t7, $at, 1f
     li $t8, 0x1
    sb $t8, 0x0($s0)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    b 3f
     andi $t1, $v0, 0x8000
1:
    lui $at, 0x8                         # 0x00080200
    ori $at, $at, 0x200
    lui $s0, %hi(pak_screen)
    and $t9, $v0, $at
    beq $t9, $zero, 2f
     addiu $s0, $s0, %lo(pak_screen)
    lbu $t0, 0x0($s0)
    li $a0, 0x19
    beq $t0, $zero, 2f
     li $a1, 0x32
    jal SoundPlay
     sb $zero, 0x0($s0)
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
2:
    andi $t1, $v0, 0x8000
3:
    bne $t1, $zero, 4f
     andi $t2, $v0, 0x1000
    beq $t2, $zero, 6f
4:
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lbu $t3, 0x0($s0)
    li $at, 0x1
    bne $t3, $at, 5f
     lui $a0, %hi(PakNotesPickNote)
    lui $a0, %hi(PakNotesFadeOut)
    addiu $a0, $a0, %lo(PakNotesFadeOut)
    jal TaskSetStep
     move $a1, $zero
    b 6f
     nop
5:
    addiu $a0, $a0, %lo(PakNotesPickNote)
    jal TaskSetStep
     move $a1, $zero
    li $t4, 0x1
    sb $t4, 0x3($s0)
    sb $zero, 0x5($s0)
6:
    jal ObjectsRun
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000C924 PakNotesPickNote
# WHAT IT DOES: The list of the sixteen notes: moves the cursor and picks one.
# HOW: Five rows are seen. The cursor moves in them until it stands on the first
#   or the last; from there the list moves under it, which scrolled tells the
#   list's object. An empty note cannot be picked.
# Entry: nothing. Exit: nothing.
.section .text.PakNotesPickNote, "ax", @progbits
.globl PakNotesPickNote
PakNotesPickNote:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    addiu $sp, $sp, -0x20
    and $t6, $v1, $at
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a0, $zero
    lui $a2, %hi(pak_screen)
    addiu $a2, $a2, %lo(pak_screen)
    lbu $v0, 0x1($a2)
    nop
    beq $v0, $zero, 1f
     addiu $t7, $v0, -0x1
    sb $t7, 0x1($a2)
    b 2f
     li $a0, 0x1
1:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    lui $a2, %hi(pak_screen)
    and $t8, $v1, $at
    beq $t8, $zero, 2f
     addiu $a2, $a2, %lo(pak_screen)
    lbu $v0, 0x1($a2)
    li $at, 0xF
    beq $v0, $at, 2f
     addiu $t9, $v0, 0x1
    sb $t9, 0x1($a2)
    li $a0, 0x2
2:
    bne $a0, $zero, 3f
     move $v1, $a0
    b 10f
     sb $zero, 0x5($a2)
3:
    li $a0, 0x19
    li $a1, 0x32
    jal SoundPlay
     sw $v1, 0x18($sp)
    lui $a2, %hi(pak_screen)
    addiu $a2, $a2, %lo(pak_screen)
    lbu $a0, 0x4($a2)
    lw $v1, 0x18($sp)
    beq $a0, $zero, 4f
     move $v0, $a0
    li $at, 0x4
    beq $v0, $at, 4f
     nop
    b 8f
     sb $zero, 0x5($a2)
4:
    bne $v0, $zero, 5f
     li $at, 0x2
    bne $v1, $at, 6f
     li $at, 0x4
    b 8f
     sb $zero, 0x5($a2)
5:
    li $at, 0x4
6:
    bne $v0, $at, 7f
     li $t0, 0x1
    li $at, 0x1
    bne $v1, $at, 7f
     nop
    b 8f
     sb $zero, 0x5($a2)
7:
    sb $t0, 0x5($a2)
8:
    lbu $t1, 0x5($a2)
    li $at, 0x1
    bne $t1, $zero, 10f
     nop
    bne $v1, $at, 9f
     addiu $t3, $a0, 0x1
    addiu $t2, $a0, -0x1
    b 10f
     sb $t2, 0x4($a2)
9:
    sb $t3, 0x4($a2)
10:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
    andi $t4, $v1, 0x8000
    bne $t4, $zero, 11f
     andi $t5, $v1, 0x1000
    beq $t5, $zero, 12f
     andi $t1, $v1, 0x4000
11:
    lbu $t6, 0x1($a2)
    lui $t8, %hi(pak_note_list)
    sll $t7, $t6, 5
    addu $t8, $t8, $t7
    lhu $t8, %lo(pak_note_list)($t8)
    li $a0, 0x18
    beq $t8, $zero, 12f
     andi $t1, $v1, 0x4000
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(PakNotesPickReply)
    addiu $a0, $a0, %lo(PakNotesPickReply)
    jal TaskSetStep
     move $a1, $zero
    lui $a2, %hi(pak_screen)
    addiu $a2, $a2, %lo(pak_screen)
    li $t9, 0x2
    li $t0, 0x1
    sb $t9, 0x3($a2)
    b 13f
     sb $t0, 0x2($a2)
    andi $t1, $v1, 0x4000
12:
    beq $t1, $zero, 13f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(PakNotesPickJob)
    addiu $a0, $a0, %lo(PakNotesPickJob)
    jal TaskSetStep
     move $a1, $zero
    lui $a2, %hi(pak_screen)
    addiu $a2, $a2, %lo(pak_screen)
    sb $zero, 0x3($a2)
13:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8000CB08 PakNotesPickReply
# WHAT IT DOES: The two buttons at the bottom: erase the note or not.
# HOW: Erase opens the window that asks whether the player is sure, with its
#   cursor on no. The other button and B go back to the list.
# Entry: nothing. Exit: nothing.
.section .text.PakNotesPickReply, "ax", @progbits
.globl PakNotesPickReply
PakNotesPickReply:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x4                         # 0x00040100
    ori $at, $at, 0x100
    addiu $sp, $sp, -0x20
    and $t6, $v0, $at
    sw $ra, 0x1C($sp)
    beq $t6, $zero, 1f
     sw $s0, 0x18($sp)
    lui $s0, %hi(pak_screen)
    addiu $s0, $s0, %lo(pak_screen)
    lbu $t7, 0x2($s0)
    li $at, 0x1
    beq $t7, $at, 1f
     li $t8, 0x1
    sb $t8, 0x2($s0)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    b 3f
     andi $t1, $v0, 0x8000
1:
    lui $at, 0x8                         # 0x00080200
    ori $at, $at, 0x200
    lui $s0, %hi(pak_screen)
    and $t9, $v0, $at
    beq $t9, $zero, 2f
     addiu $s0, $s0, %lo(pak_screen)
    lbu $t0, 0x2($s0)
    li $a0, 0x19
    beq $t0, $zero, 2f
     li $a1, 0x32
    jal SoundPlay
     sb $zero, 0x2($s0)
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
2:
    andi $t1, $v0, 0x8000
3:
    bne $t1, $zero, 4f
     andi $t2, $v0, 0x1000
    beq $t2, $zero, 6f
     andi $t7, $v0, 0x4000
4:
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lbu $t3, 0x2($s0)
    lui $a0, %hi(PakNotesPickNote)
    bne $t3, $zero, 5f
     addiu $a0, $a0, %lo(PakNotesPickNote)
    lui $a0, %hi(EraseSureInit)
    addiu $a0, $a0, %lo(EraseSureInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(PakNotesAskSure)
    addiu $a0, $a0, %lo(PakNotesAskSure)
    jal TaskSetStep
     move $a1, $zero
    li $t4, 0x3
    li $t5, 0x1
    sb $t4, 0x3($s0)
    b 7f
     sb $t5, 0x2($s0)
5:
    jal TaskSetStep
     move $a1, $zero
    li $t6, 0x1
    b 7f
     sb $t6, 0x3($s0)
6:
    beq $t7, $zero, 7f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(PakNotesPickNote)
    addiu $a0, $a0, %lo(PakNotesPickNote)
    jal TaskSetStep
     move $a1, $zero
    li $t8, 0x1
    sb $t8, 0x3($s0)
7:
    jal ObjectsRun
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000CC5C PakNotesAskSure
# WHAT IT DOES: The question whether the player is sure, and the erasing.
# HOW: After the erasing the list and the free space are read again; when the
#   Pak refuses, a notice says so. No and B go back to the two buttons.
# Entry: nothing. Exit: nothing.
.section .text.PakNotesAskSure, "ax", @progbits
.globl PakNotesAskSure
PakNotesAskSure:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    addiu $sp, $sp, -0x20
    and $t6, $v0, $at
    sw $ra, 0x1C($sp)
    beq $t6, $zero, 1f
     sw $s0, 0x18($sp)
    lui $s0, %hi(pak_screen)
    addiu $s0, $s0, %lo(pak_screen)
    lbu $t7, 0x2($s0)
    li $a0, 0x19
    beq $t7, $zero, 1f
     li $a1, 0x32
    jal SoundPlay
     sb $zero, 0x2($s0)
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    b 3f
     andi $t1, $v0, 0x8000
1:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    lui $s0, %hi(pak_screen)
    and $t8, $v0, $at
    beq $t8, $zero, 2f
     addiu $s0, $s0, %lo(pak_screen)
    lbu $t9, 0x2($s0)
    li $at, 0x1
    beq $t9, $at, 2f
     li $t0, 0x1
    sb $t0, 0x2($s0)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    nop
2:
    andi $t1, $v0, 0x8000
3:
    bne $t1, $zero, 4f
     andi $t2, $v0, 0x1000
    beq $t2, $zero, 7f
     andi $t0, $v0, 0x4000
4:
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lbu $t3, 0x2($s0)
    lui $a0, %hi(PakNotesPickReply)
    bne $t3, $zero, 6f
     addiu $a0, $a0, %lo(PakNotesPickReply)
    lbu $a0, 0x1($s0)
    jal PakEraseFile
     nop
    lui $t4, %hi(pak_tries)
    lbu $t4, %lo(pak_tries)($t4)
    lui $a0, %hi(EraseFailedInit)
    bne $t4, $zero, 5f
     addiu $a0, $a0, %lo(EraseFailedInit)
    lbu $t5, 0x1($s0)
    lui $at, %hi(pak_note_list)
    sll $t6, $t5, 5
    addu $at, $at, $t6
    jal PakListFiles
     sh $zero, %lo(pak_note_list)($at)
    jal PakMeasure
     nop
    lui $a0, %hi(PakNotesPickNote)
    addiu $a0, $a0, %lo(PakNotesPickNote)
    jal TaskSetStep
     move $a1, $zero
    li $t7, 0x1
    b 8f
     sb $t7, 0x3($s0)
5:
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    li $t8, 0x4
    lui $a0, %hi(PakNotesShowNotice)
    sb $zero, 0x6($s0)
    sb $t8, 0x3($s0)
    addiu $a0, $a0, %lo(PakNotesShowNotice)
    jal TaskSetStep
     move $a1, $zero
    b 8f
     nop
6:
    jal TaskSetStep
     move $a1, $zero
    li $t9, 0x2
    sb $t9, 0x3($s0)
    b 8f
     sb $zero, 0x2($s0)
7:
    beq $t0, $zero, 8f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $a0, %hi(PakNotesPickReply)
    addiu $a0, $a0, %lo(PakNotesPickReply)
    jal TaskSetStep
     move $a1, $zero
    li $t1, 0x2
    sb $t1, 0x3($s0)
    sb $zero, 0x2($s0)
8:
    jal ObjectsRun
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000CE0C PakNotesShowNotice
# WHAT IT DOES: Waits while the notice says that the note was not erased.
# HOW: A button sends the window away; when it is gone the list goes on.
# Entry: nothing. Exit: nothing.
.section .text.PakNotesShowNotice, "ax", @progbits
.globl PakNotesShowNotice
PakNotesShowNotice:
    lui $v0, %hi(erase_failed_state)
    lbu $v0, %lo(erase_failed_state)($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $v0, $at, 2f
     sw $ra, 0x14($sp)
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x18
    andi $t6, $v1, 0x8000
    bne $t6, $zero, 1f
     andi $t7, $v1, 0x1000
    beq $t7, $zero, 3f
     li $at, 0x3
1:
    jal SoundPlay
     li $a1, 0x32
    li $t8, 0x2
    lui $at, %hi(erase_failed_state)
    sb $t8, %lo(erase_failed_state)($at)
    li $v0, 0x2
2:
    li $at, 0x3
3:
    bne $v0, $at, 4f
     lui $a0, %hi(PakNotesPickNote)
    lui $at, %hi(pak_tries)
    sb $zero, %lo(pak_tries)($at)
    addiu $a0, $a0, %lo(PakNotesPickNote)
    jal TaskSetStep
     move $a1, $zero
    li $t9, 0x1
    lui $at, %hi(pak_screen+0x3)
    sb $t9, %lo(pak_screen+0x3)($at)
4:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8000CEA0 PakNotesFadeOut
# WHAT IT DOES: Fades the notes' screen out and ends it.
# HOW: When the screen is black it asks for the drawing to stop, waits until it
#   has and frees what was loaded.
# Entry: nothing. Exit: nothing.
.section .text.PakNotesFadeOut, "ax", @progbits
.globl PakNotesFadeOut
PakNotesFadeOut:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t6, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 2f
     lui $t2, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     li $a2, 0x1
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $at, 0xFF
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    li $t1, 0x1
    lw $t0, 0x18($t9)
    nop
    bne $t0, $at, 1f
     lui $at, %hi(drawing_off)
    b 3f
     sb $t1, %lo(drawing_off)($at)
1:
    jal ObjectsRun
     nop
    b 4f
     lw $ra, 0x14($sp)
2:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 4f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     move $a0, $zero
    jal TaskEnd
     li $a0, 0x4
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
