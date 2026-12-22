# The screen that asks how many play.

.set noreorder
.set noat
.set nomacro

# @routine 80003140 PlayerCountSetup
# WHAT IT DOES: Sets up the screen that asks how many play.
# HOW: Loads the pictures, makes the object that draws the screen and clears
#   what the next screens keep for each player.
# Entry: nothing. Exit: nothing; the next frame runs PlayerCountRun. The course
#   is 9 and the players are one until chosen.
.section .text.PlayerCountSetup, "ax", @progbits
.globl PlayerCountSetup
PlayerCountSetup:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    jal SongPlay
     li $a0, 0x1
    jal ViewsReset
     nop
    lui $at, %hi(D_800E0900)
    lwc1 $f4, %lo(D_800E0900)($at)       # 1.33333337f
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
    lui $v0, %hi(current_task)
    lui $at, %hi(draw_wait_length)
    addiu $v0, $v0, %lo(current_task)
    sb $zero, %lo(draw_wait_length)($at)
    lw $t9, 0x0($v0)
    lui $at, %hi(choice_blink)
    sw $zero, 0x18($t9)
    lw $t0, 0x0($v0)
    li $v1, 0x1
    sw $zero, 0x1C($t0)
    sb $zero, %lo(choice_blink)($at)
    lui $at, %hi(rider_menu_files_loaded)
    sb $v1, %lo(rider_menu_files_loaded)($at)
    lui $at, %hi(shop_menu_choice)
    sb $zero, %lo(shop_menu_choice)($at)
    lui $at, %hi(extra_courses)
    sb $zero, %lo(extra_courses)($at)
    lui $at, %hi(rumble_on)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(course)
    li $t1, 0x9
    sh $t1, %lo(course)($at)
    lui $at, %hi(scene_signal)
    sw $zero, %lo(scene_signal)($at)
    lui $at, %hi(menu_hold_frames)
    sh $zero, %lo(menu_hold_frames)($at)
    lui $at, %hi(player_count)
    sb $v1, %lo(player_count)($at)
    lw $t2, 0x0($v0)
    lui $at, %hi(screen_dark)
    lw $t3, 0x18($t2)
    lui $a0, 0x5A                        # 0x005A0000
    lui $a1, 0x5A                        # 0x005A0000
    addiu $a1, $a1, -0x2020
    addiu $a0, $a0, -0x5560
    li $a2, 0x21
    jal FileLoadPacked
     sh $t3, %lo(screen_dark)($at)
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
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
    lui $a0, %hi(QuestionBoxInit)
    addiu $a0, $a0, %lo(QuestionBoxInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    sw $v0, %lo(menu_object_a)($at)
    lui $v1, %hi(pak_check_menu)
    addiu $v1, $v1, %lo(pak_check_menu)
    sb $zero, 0x0($v1)
    sb $zero, 0x1($v1)
    sh $zero, 0x2($v1)
    sb $zero, 0x4($v1)
    lui $at, %hi(pad_has_rumble)
    sb $zero, %lo(pad_has_rumble)($at)
    lui $at, %hi(pak_check_menu+0x6)
    sh $zero, %lo(pak_check_menu+0x6)($at)
    lui $at, %hi(pak_check_menu+0xE)
    sb $zero, %lo(pak_check_menu+0xE)($at)
    lui $at, %hi(pak_check_menu+0x12)
    sh $zero, %lo(pak_check_menu+0x12)($at)
    lui $at, %hi(riders+0x6)
    sb $zero, %lo(riders+0x6)($at)
    lui $at, %hi(pad_has_rumble+0x1)
    sb $zero, %lo(pad_has_rumble+0x1)($at)
    lui $at, %hi(pak_check_menu+0xF)
    sh $zero, %lo(pak_check_menu+0x8)($at)
    sb $zero, %lo(pak_check_menu+0xF)($at)
    lui $at, %hi(pak_check_menu+0x14)
    sh $zero, %lo(pak_check_menu+0x14)($at)
    lui $at, %hi(riders+0x612)
    sb $zero, %lo(riders+0x612)($at)
    lui $at, %hi(pad_has_rumble+0x2)
    sb $zero, %lo(pad_has_rumble+0x2)($at)
    lui $at, %hi(pak_check_menu+0xA)
    sh $zero, %lo(pak_check_menu+0xA)($at)
    lui $at, %hi(pak_check_menu+0x16)
    sb $zero, %lo(pak_check_menu+0x10)($at)
    sh $zero, %lo(pak_check_menu+0x16)($at)
    lui $at, %hi(riders+0xC1E)
    sb $zero, %lo(riders+0xC1E)($at)
    lui $at, %hi(pad_has_rumble+0x3)
    sb $zero, %lo(pad_has_rumble+0x3)($at)
    lui $at, %hi(pak_check_menu+0xC)
    sh $zero, %lo(pak_check_menu+0xC)($at)
    lui $at, %hi(pak_check_menu+0x11)
    sb $zero, %lo(pak_check_menu+0x11)($at)
    lui $at, %hi(pak_check_menu+0x18)
    sh $zero, %lo(pak_check_menu+0x18)($at)
    lui $at, %hi(riders+0x122A)
    lui $a0, %hi(PlayerCountRun)
    sb $zero, %lo(riders+0x122A)($at)
    addiu $a0, $a0, %lo(PlayerCountRun)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8000337C PlayerCountRun
# WHAT IT DOES: Takes the number of players.
# HOW: Up and down count between one and the number of controllers; held, they
#   repeat every third frame after the ninth. The object that draws the screen
#   moves its state on and the screen ends when that is 5.
# Entry: nothing. Exit: nothing; player_count the number of players.
.section .text.PlayerCountRun, "ax", @progbits
.globl PlayerCountRun
PlayerCountRun:
    lui $t6, %hi(pak_check_menu)
    lbu $t6, %lo(pak_check_menu)($t6)
    addiu $sp, $sp, -0x20
    li $t0, 0x1
    bne $t0, $t6, 2f
     sw $ra, 0x14($sp)
    lui $v0, %hi(buttons_pressed)
    lw $v0, %lo(buttons_pressed)($v0)
    sll $a0, $t0, 16
    andi $t7, $v0, 0x8000
    bne $t7, $zero, 1f
     andi $t8, $v0, 0x1000
    beq $t8, $zero, 2f
1:
     sra $t9, $a0, 16
    move $a0, $t9
    jal SoundPlay
     li $a1, 0x32
    lui $at, %hi(pak_check_menu+0x1)
    li $t1, 0x2
    li $t0, 0x1
    sb $t1, %lo(pak_check_menu)($at)
    sb $zero, %lo(pak_check_menu+0x1)($at)
2:
    lui $t2, %hi(current_task)
    lw $t2, %lo(current_task)($t2)
    lui $v0, %hi(choice_blink)
    lw $t3, 0x1C($t2)
    nop
    bne $t0, $t3, 13f
     nop
    lbu $v0, %lo(choice_blink)($v0)
    lui $a0, 0x1                         # 0x00010800
    bne $v0, $zero, 12f
     move $v1, $v0
    lui $v1, %hi(buttons_held)
    lw $v1, %lo(buttons_held)($v1)
    lui $a3, %hi(buttons_pressed)
    lw $a3, %lo(buttons_pressed)($a3)
    ori $a0, $a0, 0x800
    and $v0, $v1, $a0
    bne $v0, $zero, 3f
     and $t5, $a3, $a0
    lui $a1, 0x2                         # 0x00020400
    ori $a1, $a1, 0x400
    and $t4, $v1, $a1
    bne $t4, $zero, 3f
     lui $a2, %hi(menu_hold_frames)
    addiu $a2, $a2, %lo(menu_hold_frames)
    sh $zero, 0x0($a2)
3:
    lui $a1, 0x2                         # 0x00020400
    lui $a2, %hi(menu_hold_frames)
    addiu $a2, $a2, %lo(menu_hold_frames)
    bne $t5, $zero, 4f
     ori $a1, $a1, 0x400
    beq $v0, $zero, 6f
     and $t9, $a3, $a1
    lhu $v0, 0x0($a2)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 6f
     li $at, 0x3
    div $zero, $v0, $at
    mfhi $t6
    bne $t6, $zero, 6f
     nop
4:
    lhu $v0, 0x0($a2)
    lui $v1, %hi(player_count)
    bne $v0, $zero, 5f
     addiu $v1, $v1, %lo(player_count)
    addiu $t7, $v0, 0x1
    sh $t7, 0x0($a2)
5:
    lbu $v0, 0x0($v1)
    li $a0, 0x19
    beq $t0, $v0, 9f
     addiu $t8, $v0, -0x1
    sb $t8, 0x0($v1)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lui $a2, %hi(menu_hold_frames)
    lw $a3, 0x18($sp)
    b 9f
     addiu $a2, $a2, %lo(menu_hold_frames)
6:
    bne $t9, $zero, 7f
     and $t1, $v1, $a1
    beq $t1, $zero, 9f
     nop
    lhu $v0, 0x0($a2)
    nop
    slti $at, $v0, 0x9
    bne $at, $zero, 9f
     li $at, 0x3
    div $zero, $v0, $at
    mfhi $t2
    bne $t2, $zero, 9f
     nop
7:
    lhu $v0, 0x0($a2)
    lui $v1, %hi(player_count)
    bne $v0, $zero, 8f
     addiu $v1, $v1, %lo(player_count)
    addiu $t3, $v0, 0x1
    sh $t3, 0x0($a2)
8:
    lui $t4, %hi(controller_count)
    lbu $t4, %lo(controller_count)($t4)
    lbu $v0, 0x0($v1)
    li $a0, 0x19
    beq $t4, $v0, 9f
     addiu $t5, $v0, 0x1
    sb $t5, 0x0($v1)
    li $a1, 0x32
    jal SoundPlay
     sw $a3, 0x18($sp)
    lui $a2, %hi(menu_hold_frames)
    lw $a3, 0x18($sp)
    addiu $a2, $a2, %lo(menu_hold_frames)
9:
    lhu $v0, 0x0($a2)
    andi $t9, $a3, 0x8000
    beq $v0, $zero, 10f
     addiu $t6, $v0, 0x1
    andi $t7, $t6, 0xFFFF
    ori $at, $zero, 0xFFFF
    bne $t7, $at, 10f
     sh $t6, 0x0($a2)
    li $t8, 0xA
    sh $t8, 0x0($a2)
10:
    bne $t9, $zero, 11f
     andi $t1, $a3, 0x1000
    beq $t1, $zero, 13f
11:
     li $t2, 0x1
    lui $at, %hi(choice_blink)
    sb $t2, %lo(choice_blink)($at)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    b 13f
     nop
12:
    slti $at, $v1, 0x13
    beq $at, $zero, 13f
     addiu $t3, $v0, 0x1
    lui $at, %hi(choice_blink)
    sb $t3, %lo(choice_blink)($at)
13:
    lui $t4, %hi(pak_check_menu)
    lbu $t4, %lo(pak_check_menu)($t4)
    li $at, 0x5
    bne $t4, $at, 14f
     lui $a0, %hi(PakScreenSetup)
    addiu $a0, $a0, %lo(PakScreenSetup)
    jal TaskSetStep
     move $a1, $zero
    lui $t5, %hi(current_task)
    lw $t5, %lo(current_task)($t5)
    lui $at, %hi(choice_blink)
    sw $zero, 0x18($t5)
    sb $zero, %lo(choice_blink)($at)
14:
    jal ObjectsRun
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop
