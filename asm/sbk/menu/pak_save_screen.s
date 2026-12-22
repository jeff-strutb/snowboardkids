# The screen that saves the game on the Controller Pak: a talk in windows,
# each answer leading to the next, then the question what to do now.

.set noreorder
.set noat
.set nomacro

# @routine 80008D60 PakSaveOpen
# WHAT IT DOES: Opens the screen that saves the game on the Controller Pak.
# HOW: Sets the view, puts the first rider's money in the save, loads the
#   sheets and starts the backdrop and the talk's window.
# Entry: nothing. Exit: the screen runs from the next frame on.
.section .text.PakSaveOpen, "ax", @progbits
.globl PakSaveOpen
PakSaveOpen:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal ViewsReset
     nop
    lui $at, %hi(D_800E09E0)
    lwc1 $f4, %lo(D_800E09E0)($at)       # 1.33333337f
    li $t6, 0xD0
    li $t7, 0x140
    li $t8, 0xF0
    sw $t8, 0x18($sp)
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a0, $zero
    li $a1, 0xA0
    li $a2, 0x78
    li $a3, 0x120
    jal ViewOpen
     swc1 $f4, 0x1C($sp)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    lui $at, %hi(pak_findings)
    sh $zero, %lo(pak_findings)($at)
    lui $at, %hi(menu_question_step)
    sh $zero, %lo(menu_question_step)($at)
    lui $at, %hi(pak_tries)
    lui $v0, %hi(riders)
    sb $zero, %lo(pak_tries)($at)
    addiu $v0, $v0, %lo(riders)
    lui $v1, %hi(current_task)
    sb $zero, 0x8($v0)
    lui $at, %hi(choice_blink)
    addiu $v1, $v1, %lo(current_task)
    sb $zero, %lo(choice_blink)($at)
    lw $t0, 0x0($v1)
    li $t9, 0xFF
    lui $at, %hi(menu_object_a)
    sw $t9, 0x18($t0)
    sw $zero, %lo(menu_object_a)($at)
    lui $at, %hi(menu_object_b)
    sw $zero, %lo(menu_object_b)($at)
    lui $at, %hi(menu_object_c)
    sw $zero, %lo(menu_object_c)($at)
    lui $at, %hi(board_levels_object)
    sw $zero, %lo(board_levels_object)($at)
    lw $t1, 0x0($v1)
    lui $at, %hi(screen_dark)
    lw $t2, 0x18($t1)
    lui $a0, 0x5A                        # 0x005A0000
    sh $t2, %lo(screen_dark)($at)
    lw $t3, 0xC($v0)
    lui $at, %hi(save_records+0x4)
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    li $a2, 0x21
    jal FileLoadPacked
     sw $t3, %lo(save_records+0x4)($at)
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    jal FileLoadPacked
     li $a2, 0x24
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
    lui $a0, 0x61                        # 0x00610000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x670
    addiu $a0, $a0, -0xE60
    jal FileLoadPacked
     li $a2, 0x29
    jal ObjectListInit
     move $a0, $zero
    lui $a0, %hi(SaveWindowCardInit)
    addiu $a0, $a0, %lo(SaveWindowCardInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(SaveWindowChoicesInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(SaveWindowChoicesInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x60
    lui $at, %hi(board_levels_object)
    sw $v0, %lo(board_levels_object)($at)
    lui $v1, %hi(save_window_words_state)
    addiu $v1, $v1, %lo(save_window_words_state)
    lui $a2, %hi(pak_screen)
    addiu $a2, $a2, %lo(pak_screen)
    lui $a0, %hi(PakSaveRun)
    sb $zero, 0x0($v1)
    sh $zero, 0x2($v1)
    sh $zero, 0x4($v1)
    sh $zero, 0x6($v1)
    sb $zero, 0x3($a2)
    sb $zero, 0x2($a2)
    addiu $a0, $a0, %lo(PakSaveRun)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80008F2C PakSaveRun
# WHAT IT DOES: The save screen's frame: runs the talk about the Pak and does
#   the jobs it asks for.
# HOW: The text shown is the talk's step, unless menu_question_step holds a question.
#   Steps 0 to 3 look for the Pak, write to it and read what came of it; the
#   others wait for a button and lead to the next text, at once or by asking
#   the open window to change. A yes or no question answers with the text that
#   its question leads to. When the last window is done it counts to 35 and
#   leaves. After the fade in it asks its question first (PakSaveAsk).
# Entry: nothing. Exit: nothing.
# @table 800E09E4 PakSaveRun_table
.section .text.PakSaveRun, "ax", @progbits
.globl PakSaveRun
PakSaveRun:
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    addiu $sp, $sp, -0x30
    lw $t6, 0x0($v1)
    sw $ra, 0x14($sp)
    sw $zero, 0x24($sp)
    lw $v0, 0x18($t6)
    lui $t0, %hi(menu_object_c)
    lw $t0, %lo(menu_object_c)($t0)
    beq $v0, $zero, 1f
     lui $a2, %hi(save_window_words_state)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x24
    jal ScreenDarkStep
     move $a2, $zero
    lui $v1, %hi(current_task)
    addiu $v1, $v1, %lo(current_task)
    lw $t8, 0x0($v1)
    li $t4, 0x3
    sw $v0, 0x18($t8)
    lw $t9, 0x0($v1)
    lui $v0, %hi(pak_screen)
    lw $t3, 0x18($t9)
    addiu $v0, $v0, %lo(pak_screen)
    bne $t3, $zero, 51f
     li $t5, 0x1
    lui $a0, %hi(EraseSureInit)
    sb $t4, 0x3($v0)
    sb $t5, 0x2($v0)
    addiu $a0, $a0, %lo(EraseSureInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(PakSaveAsk)
    addiu $a0, $a0, %lo(PakSaveAsk)
    jal TaskSetStep
     move $a1, $zero
    b 52f
     lw $t5, 0x24($sp)
1:
    lui $v0, %hi(choice_blink)
    lbu $v0, %lo(choice_blink)($v0)
    addiu $a2, $a2, %lo(save_window_words_state)
    bne $v0, $zero, 50f
     lui $t2, %hi(menu_question_step)
    lbu $v1, 0x0($a2)
    li $at, 0x1
    bne $v1, $at, 49f
     addiu $t2, $t2, %lo(menu_question_step)
    lh $a3, 0x0($t2)
    lui $t1, %hi(pak_findings)
    beq $a3, $zero, 2f
     addiu $t1, $t1, %lo(pak_findings)
    b 3f
     li $v0, 0x6
2:
    lh $v0, 0x0($t1)
    nop
3:
    sltiu $at, $v0, 0x13
    beq $at, $zero, 49f
     sll $t6, $v0, 2
    lui $at, %hi(PakSaveRun_table)
    addu $at, $at, $t6
    lw $t6, %lo(PakSaveRun_table)($at)
    nop
    jr $t6
     nop
4:
    lui $at, %hi(pad_has_rumble)
    sb $zero, %lo(pad_has_rumble)($at)
    jal RumbleFind
     move $a0, $zero
    lui $v0, %hi(rumble_errors)
    lw $v0, %lo(rumble_errors)($v0)
    lui $v1, %hi(pad_has_rumble)
    li $at, 0x1
    beq $v0, $at, 5f
     addiu $v1, $v1, %lo(pad_has_rumble)
    li $at, 0xB
    beq $v0, $at, 5f
     li $at, 0x4
    beq $v0, $at, 5f
     li $t7, 0x1
    b 6f
     sb $t7, 0x0($v1)
5:
    sb $zero, 0x0($v1)
6:
    jal PakCheck
     move $a0, $zero
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    lh $t8, 0x0($t1)
    li $at, 0x10
    bne $t8, $at, 49f
     li $t9, 0x11
    b 49f
     sh $t9, 0x0($t1)
7:
    jal PakFindGame
     move $a0, $zero
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    lh $v0, 0x0($t1)
    li $at, 0x9
    beq $v0, $at, 8f
     li $t3, 0x8
    li $at, 0x2
    bne $v0, $at, 49f
     nop
8:
    sh $t3, 0x0($t1)
    li $t4, 0x1
    lui $at, %hi(menu_question_step)
    b 49f
     sh $t4, %lo(menu_question_step)($at)
9:
    li $a1, 0x3
    beq $a1, $v1, 49f
     move $a0, $zero
    jal PakSaveGame
     sw $t0, 0x1C($sp)
    lui $v1, %hi(pak_tries)
    addiu $v1, $v1, %lo(pak_tries)
    lbu $v0, 0x0($v1)
    lui $a2, %hi(save_window_words_state)
    lw $t0, 0x1C($sp)
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    addiu $a2, $a2, %lo(save_window_words_state)
    bne $v0, $zero, 10f
     li $a1, 0x3
    li $t5, 0x5
    li $t6, 0x3
    li $t7, 0x100
    sh $t5, 0x4($a2)
    sb $t6, 0x0($a2)
    b 49f
     sh $t7, 0x2($a2)
10:
    bne $a1, $v0, 49f
     nop
    beq $t0, $zero, 11f
     li $t8, 0x3
    li $t9, 0xD
    li $t3, 0x100
    sb $t8, 0x0($a2)
    sh $t9, 0x4($a2)
    b 12f
     sh $t3, 0x2($a2)
11:
    li $t4, 0xD
    sh $t4, 0x0($t1)
12:
    b 49f
     sb $zero, 0x0($v1)
13:
    move $a0, $zero
    jal PakRepair
     sw $t0, 0x1C($sp)
    lui $v1, %hi(pak_tries)
    addiu $v1, $v1, %lo(pak_tries)
    lbu $v0, 0x0($v1)
    lui $a2, %hi(save_window_words_state)
    lw $t0, 0x1C($sp)
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    bne $v0, $zero, 15f
     addiu $a2, $a2, %lo(save_window_words_state)
    beq $t0, $zero, 14f
     li $t5, 0x3
    li $t6, 0x10
    sb $t5, 0x0($a2)
    b 49f
     sh $t6, 0x4($a2)
14:
    li $t7, 0x10
    b 49f
     sh $t7, 0x0($t1)
15:
    li $a1, 0x3
    bne $a1, $v0, 49f
     nop
    beq $t0, $zero, 16f
     li $t8, 0x3
    li $t9, 0xE
    sb $t8, 0x0($a2)
    b 17f
     sh $t9, 0x4($a2)
16:
    li $t3, 0xE
    sh $t3, 0x0($t1)
17:
    b 49f
     sb $zero, 0x0($v1)
18:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x1
    andi $t4, $v1, 0x8000
    bne $t4, $zero, 19f
     andi $t5, $v1, 0x1000
    beq $t5, $zero, 49f
19:
     li $a1, 0x32
    jal SoundPlay
     sw $t0, 0x1C($sp)
    lw $t0, 0x1C($sp)
    lui $a2, %hi(save_window_words_state)
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    beq $t0, $zero, 20f
     addiu $a2, $a2, %lo(save_window_words_state)
    li $t6, 0x1
    li $t7, 0x100
    sb $t6, 0x0($a2)
    sh $t7, 0x2($a2)
    b 49f
     sh $zero, 0x0($t1)
20:
    b 49f
     sh $zero, 0x0($t1)
21:
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lbu $t8, 0x8($v0)
    li $t9, 0x1
    bne $t8, $zero, 49f
     nop
    b 49f
     sb $t9, 0x8($v0)
22:
    li $a1, 0x3
    beq $a1, $a3, 23f
     li $at, 0x4
    bne $a3, $at, 49f
23:
     lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    and $t3, $v1, $at
    beq $t3, $zero, 25f
     lui $at, 0x2                         # 0x00020000
    beq $a1, $a3, 24f
     addiu $t4, $a3, -0x1
    sh $t4, 0x0($t2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lui $t2, %hi(menu_question_step)
    lw $v1, %lo(buttons_pressed)($v1)
    addiu $t2, $t2, %lo(menu_question_step)
24:
    lui $at, 0x2                         # 0x00020400
25:
    ori $at, $at, 0x400
    and $t5, $v1, $at
    beq $t5, $zero, 27f
     andi $t7, $v1, 0x8000
    lh $a3, 0x0($t2)
    li $at, 0x4
    beq $a3, $at, 26f
     addiu $t6, $a3, 0x1
    sh $t6, 0x0($t2)
    li $a0, 0x19
    jal SoundPlay
     li $a1, 0x32
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    nop
26:
    andi $t7, $v1, 0x8000
27:
    bne $t7, $zero, 28f
     andi $t8, $v1, 0x1000
    beq $t8, $zero, 49f
28:
     li $a0, 0x1
    jal SoundPlay
     li $a1, 0x32
    lui $a3, %hi(menu_question_step)
    lh $a3, %lo(menu_question_step)($a3)
    lui $a2, %hi(save_window_words_state)
    lui $t1, %hi(pak_findings)
    li $at, 0x4
    addiu $t1, $t1, %lo(pak_findings)
    bne $a3, $at, 32f
     addiu $a2, $a2, %lo(save_window_words_state)
    lh $v0, 0x0($t1)
    li $at, 0x8
    bne $v0, $at, 29f
     li $t9, 0xF
    b 37f
     sh $t9, 0x6($a2)
29:
    li $at, 0x7
    bne $v0, $at, 30f
     li $t3, 0x3
    b 37f
     sh $t3, 0x6($a2)
30:
    li $at, 0xF
    bne $v0, $at, 31f
     li $t4, 0x4
    b 37f
     sh $zero, 0x6($a2)
31:
    b 37f
     sh $t4, 0x6($a2)
32:
    lh $v0, 0x0($t1)
    li $at, 0x8
    bne $v0, $at, 33f
     li $t5, 0x2
    b 37f
     sh $t5, 0x6($a2)
33:
    li $at, 0xA
    beq $v0, $at, 34f
     li $t6, 0xF
    li $at, 0x11
    bne $v0, $at, 35f
     li $at, 0x7
34:
    b 37f
     sh $t6, 0x6($a2)
    li $at, 0x7
35:
    bne $v0, $at, 36f
     li $t8, 0x5
    li $t7, 0x4
    b 37f
     sh $t7, 0x6($a2)
36:
    sh $t8, 0x6($a2)
37:
    addiu $t9, $a3, 0x2
    lui $at, %hi(menu_question_step)
    b 49f
     sh $t9, %lo(menu_question_step)($at)
38:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x1
    andi $t3, $v1, 0x8000
    bne $t3, $zero, 39f
     andi $t4, $v1, 0x1000
    beq $t4, $zero, 49f
     nop
39:
    jal SoundPlay
     li $a1, 0x32
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    lh $t5, 0x0($t1)
    lui $t6, %hi(pak_text_next_step)
    addu $t6, $t6, $t5
    lbu $t6, %lo(pak_text_next_step)($t6)
    lui $at, %hi(menu_question_step)
    b 49f
     sh $t6, %lo(menu_question_step)($at)
40:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x1
    andi $t7, $v1, 0x8000
    bne $t7, $zero, 41f
     andi $t8, $v1, 0x1000
    beq $t8, $zero, 49f
     nop
41:
    jal SoundPlay
     li $a1, 0x32
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    lh $t9, 0x0($t1)
    lui $t3, %hi(pak_text_next_step)
    addu $t3, $t3, $t9
    lbu $t3, %lo(pak_text_next_step)($t3)
    lui $at, %hi(menu_question_step)
    b 49f
     sh $t3, %lo(menu_question_step)($at)
42:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x1
    andi $t4, $v1, 0x8000
    bne $t4, $zero, 43f
     andi $t5, $v1, 0x1000
    beq $t5, $zero, 49f
43:
     li $a1, 0x32
    jal SoundPlay
     sw $t0, 0x1C($sp)
    lui $t1, %hi(pak_findings)
    addiu $t1, $t1, %lo(pak_findings)
    lh $t6, 0x0($t1)
    lui $a2, %hi(save_window_words_state)
    lw $t0, 0x1C($sp)
    li $at, 0xE
    bne $t6, $at, 45f
     addiu $a2, $a2, %lo(save_window_words_state)
    beq $t0, $zero, 44f
     li $t7, 0x3
    li $t8, 0x12
    sb $t7, 0x0($a2)
    b 49f
     sh $t8, 0x4($a2)
44:
    li $t9, 0x7
    b 49f
     sh $t9, 0x0($t1)
45:
    beq $t0, $zero, 46f
     li $t3, 0x1
    li $t4, 0x100
    sb $t3, 0x0($a2)
    sh $t4, 0x2($a2)
    b 49f
     sh $zero, 0x0($t1)
46:
    b 49f
     sh $zero, 0x0($t1)
47:
    lui $v1, %hi(buttons_pressed)
    lw $v1, %lo(buttons_pressed)($v1)
    li $a0, 0x1
    andi $t5, $v1, 0x8000
    bne $t5, $zero, 48f
     andi $t6, $v1, 0x1000
    beq $t6, $zero, 49f
     nop
48:
    jal SoundPlay
     li $a1, 0x32
    lui $a2, %hi(save_window_words_state)
    addiu $a2, $a2, %lo(save_window_words_state)
    li $t7, 0x3
    li $t8, 0x100
    sb $t7, 0x0($a2)
    sh $t8, 0x2($a2)
    sh $zero, 0x4($a2)
49:
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lbu $t9, 0x8($v0)
    nop
    andi $t3, $t9, 0x1
    b 51f
     sw $t3, 0x24($sp)
50:
    addiu $t4, $v0, 0x1
    lui $at, %hi(choice_blink)
    sb $t4, %lo(choice_blink)($at)
51:
    lw $t5, 0x24($sp)
52:
    lui $t7, %hi(choice_blink)
    beq $t5, $zero, 53f
     li $t6, 0x1
    lui $at, %hi(choice_blink)
    sb $t6, %lo(choice_blink)($at)
53:
    lbu $t7, %lo(choice_blink)($t7)
    li $at, 0x23
    bne $t7, $at, 54f
     lui $a0, %hi(PakSaveFadeOut)
    addiu $a0, $a0, %lo(PakSaveFadeOut)
    jal TaskSetStep
     move $a1, $zero
54:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop
.section .rodata.PakSaveRun_table, "a", @progbits
PakSaveRun_table:
    .word 4b
    .word 7b
    .word 9b
    .word 13b
    .word 18b
    .word 21b
    .word 22b
    .word 38b
    .word 38b
    .word 38b
    .word 38b
    .word 38b
    .word 38b
    .word 38b
    .word 42b
    .word 40b
    .word 42b
    .word 38b
    .word 47b

# @routine 800095DC PakSaveFadeOut
# WHAT IT DOES: Fades the save screen out and ends it.
# HOW: Goes on drawing until the screen is black, asks for the drawing to
#   stop, waits until it has and frees what was loaded.
# Entry: nothing. Exit: scene_signal is as it was set before.
.section .text.PakSaveFadeOut, "ax", @progbits
.globl PakSaveFadeOut
PakSaveFadeOut:
    lui $t6, %hi(current_task)
    lw $t6, %lo(current_task)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x18($t6)
    li $at, 0xFF
    beq $v0, $at, 1f
     lui $t2, %hi(frames_free)
    sll $a0, $v0, 16
    sra $t7, $a0, 16
    move $a0, $t7
    li $a1, 0x20
    jal ScreenDarkStep
     li $a2, 0x1
    lui $t8, %hi(current_task)
    lw $t8, %lo(current_task)($t8)
    jal ObjectsRun
     sw $v0, 0x18($t8)
    lui $t9, %hi(current_task)
    lw $t9, %lo(current_task)($t9)
    li $at, 0xFF
    lw $t0, 0x18($t9)
    li $t1, 0x1
    bne $t0, $at, 2f
     lui $at, %hi(drawing_off)
    b 2f
     sb $t1, %lo(drawing_off)($at)
1:
    lbu $t2, %lo(frames_free)($t2)
    li $at, 0x2
    bne $t2, $at, 3f
     lw $ra, 0x14($sp)
    jal DataSlotsFreeScene
     nop
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(draw_wait_length)
    sb $zero, %lo(draw_wait_length)($at)
    jal TaskResume
     li $a0, 0x2
    jal TaskEnd
     li $a0, 0x4
2:
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80009690 PakSaveAsk
# WHAT IT DOES: The question the save screen opens with: save or not.
# HOW: Up and down move between the two answers. The upper goes on to the talk
#   about the Pak, the lower and B leave with the result 1.
# Entry: nothing. Exit: scene_signal is 1 when the player leaves.
.section .text.PakSaveAsk, "ax", @progbits
.globl PakSaveAsk
PakSaveAsk:
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    lui $at, 0x1                         # 0x00010800
    ori $at, $at, 0x800
    addiu $sp, $sp, -0x18
    and $t6, $v0, $at
    beq $t6, $zero, 1f
     sw $ra, 0x14($sp)
    lui $v1, %hi(pak_screen)
    addiu $v1, $v1, %lo(pak_screen)
    lbu $t7, 0x2($v1)
    li $a0, 0x19
    beq $t7, $zero, 1f
     li $a1, 0x32
    jal SoundPlay
     sb $zero, 0x2($v1)
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    b 3f
     andi $t1, $v0, 0x8000
1:
    lui $at, 0x2                         # 0x00020400
    ori $at, $at, 0x400
    lui $v1, %hi(pak_screen)
    and $t8, $v0, $at
    beq $t8, $zero, 2f
     addiu $v1, $v1, %lo(pak_screen)
    lbu $t9, 0x2($v1)
    li $at, 0x1
    beq $t9, $at, 2f
     li $t0, 0x1
    sb $t0, 0x2($v1)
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
    beq $t2, $zero, 6f
     andi $t5, $v0, 0x4000
4:
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $t3, %hi(pak_screen+0x2)
    lbu $t3, %lo(pak_screen+0x2)($t3)
    li $t4, 0x1
    bne $t3, $zero, 5f
     lui $at, %hi(scene_signal)
    lui $at, %hi(pak_screen+0x3)
    lui $a0, %hi(PakSaveRun)
    sb $zero, %lo(pak_screen+0x3)($at)
    addiu $a0, $a0, %lo(PakSaveRun)
    jal TaskSetStep
     move $a1, $zero
    b 7f
     nop
5:
    lui $a0, %hi(PakSaveFadeOut)
    sw $t4, %lo(scene_signal)($at)
    addiu $a0, $a0, %lo(PakSaveFadeOut)
    jal TaskSetStep
     move $a1, $zero
    b 7f
     nop
6:
    beq $t5, $zero, 7f
     li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    li $t6, 0x1
    lui $at, %hi(scene_signal)
    lui $a0, %hi(PakSaveFadeOut)
    sw $t6, %lo(scene_signal)($at)
    addiu $a0, $a0, %lo(PakSaveFadeOut)
    jal TaskSetStep
     move $a1, $zero
7:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
