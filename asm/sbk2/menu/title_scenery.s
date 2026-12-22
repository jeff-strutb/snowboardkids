# What stands on the title screen: the backdrop, the menu's lines, the blinking
# prompt and the light on the riders.

.set noreorder
.set noat
.set nomacro

# @routine 800163A0 TitleBackdropEnd
# WHAT IT DOES: Gives the backdrop's file back.
# HOW: Frees it when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBackdropEnd, "ax", @progbits
.globl TitleBackdropEnd
TitleBackdropEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x38($s0)
    sw $v0, 0x38($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800163CC TitleBackdropDraw
# WHAT IT DOES: Shows the title's backdrop.
# HOW: Hands it to the drawing of its camera each frame.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBackdropDraw, "ax", @progbits
.globl TitleBackdropDraw
TitleBackdropDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a3, $a0, $zero
    li $a0, 0x8
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addu $a1, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800163F8 TitleBackdropReady
# WHAT IT DOES: Gets the backdrop ready when its file is there.
# HOW: Reads the picture's head and moves it 16 lines down.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBackdropReady, "ax", @progbits
.globl TitleBackdropReady
TitleBackdropReady:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal TileMapInit
     lw $a1, 0x38($s0)
    lui $a0, %hi(TitleBackdropDraw)
    addiu $a0, $a0, %lo(TitleBackdropDraw)
    li $v0, 0x10
    jal TaskSetStep
     sh $v0, 0x2($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80016434 TitleBackdropStart
# WHAT IT DOES: Starts the title's backdrop.
# HOW: Loads its file.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBackdropStart, "ax", @progbits
.globl TitleBackdropStart
TitleBackdropStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, 0x4CF0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x7AE0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x7B50
    lui $a0, %hi(TitleBackdropEnd)
    addiu $a0, $a0, %lo(TitleBackdropEnd)
    jal TaskSetEnd
     sw $v0, 0x38($s0)
    lui $a0, %hi(TitleBackdropReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TitleBackdropReady)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80016488 TitleLinesStart
# WHAT IT DOES: Makes the lines of the title menu.
# HOW: One for each mode there is, two for the second page and two below.
# Entry: the task's work. Exit: nothing.
.section .text.TitleLinesStart, "ax", @progbits
.globl TitleLinesStart
TitleLinesStart:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x7AE0
    addu $s1, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x6BC0
    jal LoadPacked
     li $a2, 0x2238
    lui $a0, %hi(TitleLinesEnd)
    addiu $a0, $a0, %lo(TitleLinesEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    lbu $v0, 0x3BC($s1)
    blez $v0, 2f
     addu $a0, $zero, $zero
    li $t0, -0x38
    li $a3, 0x80
    li $a2, 0xF0
    li $a1, 0x26
    addu $v1, $s0, $zero
1:
    sh $a1, 0x2($v1)
    addiu $a1, $a1, 0x10
    sh $t0, 0x0($v1)
    sb $zero, 0xD($v1)
    sw $s2, 0x4($v1)
    sh $a0, 0x8($v1)
    sh $a3, 0xA($v1)
    sb $a2, 0xE($v1)
    sb $zero, 0xC($v1)
    lbu $v0, 0x3BC($s1)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x10
2:
    addu $a0, $zero, $zero
    li $t1, -0x38
    li $t0, 0x80
    li $a3, 0xF0
    li $a2, 0x2E
    li $a1, 0x40
3:
    addu $v0, $s0, $a1
    sh $a2, 0x2($v0)
    addiu $a2, $a2, 0x12
    addiu $v1, $a0, 0x3
    addiu $a0, $a0, 0x1
    sh $t1, 0x0($v0)
    sb $zero, 0xD($v0)
    sw $s2, 0x4($v0)
    sh $v1, 0x8($v0)
    sh $t0, 0xA($v0)
    sb $a3, 0xE($v0)
    sb $zero, 0xC($v0)
    slti $v0, $a0, 0x2
    bne $v0, $zero, 3b
     addiu $a1, $a1, 0x10
    li $v0, 0x55
    sh $v0, 0x62($s0)
    lhu $v1, 0x62($s0)
    lui $a0, %hi(TitleLinesDraw)
    addiu $a0, $a0, %lo(TitleLinesDraw)
    li $a1, -0x48
    li $v0, 0x5
    sh $v0, 0x68($s0)
    li $v0, 0x6
    sh $a1, 0x60($s0)
    sw $s2, 0x64($s0)
    sh $a1, 0x6C($s0)
    sw $s2, 0x70($s0)
    sh $v0, 0x74($s0)
    addiu $v1, $v1, 0xE
    jal TaskSetStep
     sh $v1, 0x6E($s0)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800165D8 TitleLinesDraw
# WHAT IT DOES: Shows the lines of the title menu.
# HOW: The page shown gives which ones; the cursor's line is bright, the others dark.
# Entry: the task's work. Exit: nothing.
.section .text.TitleLinesDraw, "ax", @progbits
.globl TitleLinesDraw
TitleLinesDraw:
    addiu $sp, $sp, -0x38
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $v1, %hi(pads_present)
    lbu $v1, %lo(pads_present)($v1)
    beq $v1, $zero, 5f
     addu $s1, $v0, $zero
    lbu $v0, 0x3BD($s1)
    bne $v0, $zero, 1f
     li $s3, 0x2
    lbu $s3, 0x3BC($s1)
1:
    beq $s3, $zero, 5f
     addu $s0, $zero, $zero
    li $s5, 0xFF
    li $s4, 0x80
2:
    lbu $v0, 0x3BB($s1)
    bne $s0, $v0, 3f
     nop
    lbu $v0, 0x3BD($s1)
    sll $v0, $v0, 2
    addu $v0, $s0, $v0
    sll $v0, $v0, 4
    addu $v0, $s2, $v0
    j 4f
     sh $s5, 0xA($v0)
3:
    lbu $v0, 0x3BD($s1)
    sll $v0, $v0, 2
    addu $v0, $s0, $v0
    sll $v0, $v0, 4
    addu $v0, $s2, $v0
    sh $s4, 0xA($v0)
4:
    li $a0, 0x8
    lbu $a3, 0x3BD($s1)
    li $a1, 0x1
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    sll $a3, $a3, 2
    addu $a3, $s0, $a3
    sll $a3, $a3, 4
    jal DrawAdd
     addu $a3, $s2, $a3
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $s3
    bne $v0, $zero, 2b
     nop
5:
    li $a0, 0x8
    li $a1, 0x1
    lui $s0, %hi(SheetSpriteDraw)
    addiu $s0, $s0, %lo(SheetSpriteDraw)
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s2, 0x60
    li $a0, 0x8
    li $a1, 0x1
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s2, 0x6C
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800166FC TitleLinesEnd
# WHAT IT DOES: Gives the lines' sheet back.
# HOW: Frees it when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TitleLinesEnd, "ax", @progbits
.globl TitleLinesEnd
TitleLinesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80016728 TitleBlinkStart
# WHAT IT DOES: Starts the small picture that blinks beside the menu.
# HOW: Loads its sheet and waits half a second before the first blink.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBlinkStart, "ax", @progbits
.globl TitleBlinkStart
TitleBlinkStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x7AE0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x6BC0
    li $a2, 0x2238
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(TitleBlinkEnd)
    addiu $a0, $a0, %lo(TitleBlinkEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(TitleBlinkUpdate)
    addiu $a0, $a0, %lo(TitleBlinkUpdate)
    li $v0, 0x58
    sh $v0, 0x0($s0)
    li $v0, 0x30
    sh $v0, 0x2($s0)
    li $v0, 0x7
    sh $v0, 0x8($s0)
    li $v0, 0x1E
    sw $s1, 0x4($s0)
    sb $v0, 0xC($s0)
    sb $zero, 0xE($s0)
    jal TaskSetStep
     sb $zero, 0xD($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800167B0 TitleBlinkUpdate
# WHAT IT DOES: Blinks the small picture.
# HOW: Sixteen frames of changing between two pictures every second frame, then half a second of rest.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBlinkUpdate, "ax", @progbits
.globl TitleBlinkUpdate
TitleBlinkUpdate:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lbu $v0, 0xC($a3)
    bne $v0, $zero, 2f
     addiu $v0, $v0, -0x1
    lbu $v0, 0xD($a3)
    addiu $v0, $v0, 0x1
    sb $v0, 0xD($a3)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0xE($a3)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
    sb $v0, 0xE($a3)
    addiu $v0, $v0, 0x7
    sh $v0, 0x8($a3)
1:
    lbu $v1, 0xD($a3)
    li $v0, 0x10
    bne $v1, $v0, 3f
     li $a0, 0x8
    li $v0, 0x1E
    sb $zero, 0xD($a3)
2:
    sb $v0, 0xC($a3)
    li $a0, 0x8
3:
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     li $a1, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80016834 TitleBlinkEnd
# WHAT IT DOES: Gives the small picture's sheet back.
# HOW: Frees it when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TitleBlinkEnd, "ax", @progbits
.globl TitleBlinkEnd
TitleBlinkEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80016860 TitlePlaceStart
# WHAT IT DOES: Makes the scenery behind the title's riders, with its light.
# HOW: Place 2 of the table of places; its light is set on the front camera.
# Entry: the task's work. Exit: nothing.
.section .text.TitlePlaceStart, "ax", @progbits
.globl TitlePlaceStart
TitlePlaceStart:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $s0, $zero
    li $a1, 0x2
    jal PlaceOpen
     addiu $a2, $v0, 0x1D8
    lui $a0, %hi(TitlePlaceEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(TitlePlaceEnd)
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal PlaceLight
     addiu $a2, $sp, 0x28
    lui $a0, %hi(TitlePlaceDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TitlePlaceDraw)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800168BC TitlePlaceDraw
# WHAT IT DOES: Shows the scenery each frame.
# HOW: Hands it on.
# Entry: the task's work. Exit: nothing.
.section .text.TitlePlaceDraw, "ax", @progbits
.globl TitlePlaceDraw
TitlePlaceDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal PlaceDraw
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800168D8 TitlePlaceEnd
# WHAT IT DOES: Gives the scenery's files back.
# HOW: Hands it on when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TitlePlaceEnd, "ax", @progbits
.globl TitlePlaceEnd
TitlePlaceEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal PlaceClose
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
