# What the options screen shows: the title, a name for each row, the two words
# of each switch, and the frames round the switches of the chosen row.

.set noreorder
.set noat
.set nomacro

# @routine 80037710 OptionsTitleInit
# WHAT IT DOES: Starts the options' title with a picture at each side.
# HOW: Both are the same picture, the left one turned over.
# Entry: the title. Exit: nothing.
.section .text.OptionsTitleInit, "ax", @progbits
.globl OptionsTitleInit
OptionsTitleInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $a0, 0x1
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal LettersLoad
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x6920
    addu $s1, $v0, $zero
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x63A0
    jal LoadPacked
     li $a2, 0xBB8
    lui $a0, %hi(OptionsTitleEnd)
    addiu $a0, $a0, %lo(OptionsTitleEnd)
    jal TaskSetEnd
     addu $s2, $v0, $zero
    lui $a0, %hi(OptionsTitleDraw)
    addiu $a0, $a0, %lo(OptionsTitleDraw)
    li $v0, -0x50
    sh $v0, 0x0($s0)
    li $v0, -0x58
    sh $v0, 0x2($s0)
    lui $v0, %hi(options_title)
    addiu $v0, $v0, %lo(options_title)
    li $v1, 0xFF
    sw $v0, 0x4($s0)
    li $v0, -0x90
    li $a2, -0x60
    li $a1, 0x2
    sh $v0, 0x14($s0)
    li $v0, 0x1
    sb $v0, 0x20($s0)
    li $v0, 0x58
    sw $s1, 0x8($s0)
    sh $v1, 0xC($s0)
    sh $v1, 0xE($s0)
    sb $zero, 0x10($s0)
    sh $a2, 0x16($s0)
    sw $s2, 0x18($s0)
    sh $a1, 0x1C($s0)
    sh $v1, 0x1E($s0)
    sb $zero, 0x21($s0)
    sh $v0, 0x24($s0)
    sh $a2, 0x26($s0)
    sw $s2, 0x28($s0)
    sh $a1, 0x2C($s0)
    sh $v1, 0x2E($s0)
    sb $zero, 0x30($s0)
    jal TaskSetStep
     sb $zero, 0x31($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800377FC OptionsTitleDraw
# WHAT IT DOES: Draws the title.
# HOW: Puts the line and the two pictures in the draw queue.
# Entry: the title. Exit: nothing.
.section .text.OptionsTitleDraw, "ax", @progbits
.globl OptionsTitleDraw
OptionsTitleDraw:
    addiu $sp, $sp, -0x20
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    addu $a3, $s2, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal DrawAdd
     sw $s0, 0x10($sp)
    addu $s1, $zero, $zero
    li $s0, 0x14
1:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s2, $s0
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037874 OptionsTitleEnd
# WHAT IT DOES: Ends the title.
# HOW: Gives the letters and the pictures back.
# Entry: the title. Exit: nothing.
.section .text.OptionsTitleEnd, "ax", @progbits
.globl OptionsTitleEnd
OptionsTitleEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x8($s0)
    lw $a0, 0x18($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    sw $v0, 0x18($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800378AC OptionsSwitchesInit
# WHAT IT DOES: Starts the two words of each switch.
# HOW: The one that holds gets the brighter colour. The third switch is kept the other way round than
#      the first two and has words of its own.
# Entry: the switches. Exit: nothing.
.section .text.OptionsSwitchesInit, "ax", @progbits
.globl OptionsSwitchesInit
OptionsSwitchesInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x6920
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x63A0
    jal LoadPacked
     li $a2, 0xBB8
    li $a0, 0x1
    jal LettersLoad
     addu $s1, $v0, $zero
    lui $a0, %hi(OptionsSwitchesEnd)
    addiu $a0, $a0, %lo(OptionsSwitchesEnd)
    jal TaskSetEnd
     sw $v0, 0xD8($s0)
    addu $a2, $zero, $zero
    li $t5, 0x1
    li $t4, 0xFF
    li $t3, 0x5
    lui $t2, %hi(options_word_second)
    addiu $t2, $t2, %lo(options_word_second)
    lui $t1, %hi(options_word_first)
    addiu $t1, $t1, %lo(options_word_first)
    lui $t0, %hi(options_word_fourth)
    addiu $t0, $t0, %lo(options_word_fourth)
    lui $a3, %hi(options_word_third)
    addiu $a3, $a3, %lo(options_word_third)
    addu $a0, $s0, $zero
    addu $a1, $s0, $zero
1:
    andi $v1, $a2, 0x1
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addiu $v0, $v0, 0x18
    sh $v0, 0x0($a1)
    srl $v0, $a2, 31
    addu $v0, $a2, $v0
    sra $v0, $v0, 1
    sll $v0, $v0, 5
    addiu $v0, $v0, -0x20
    sh $v0, 0x2($a1)
    slti $v0, $a2, 0x2
    sw $s1, 0x4($a1)
    sh $t5, 0x8($a1)
    sh $zero, 0xA($a1)
    beq $v0, $zero, 2f
     sb $zero, 0xC($a1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x1F($v0)
    j 5f
     addu $v0, $v0, $v1
2:
    slti $v0, $a2, 0x4
    beq $v0, $zero, 3f
     andi $v1, $a2, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    j 4f
     lbu $v0, 0x20($v0)
3:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x21($v0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1
4:
    addu $v0, $v0, $v1
5:
    andi $v0, $v0, 0x1
    ori $v0, $v0, 0x2
    sb $v0, 0xD($a1)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addiu $v0, $v0, 0x16
    sh $v0, 0x60($a0)
    lhu $v0, 0x2($a1)
    addiu $v0, $v0, 0x2
    sh $v0, 0x62($a0)
    lw $v0, 0xD8($s0)
    sh $zero, 0x6C($a0)
    sh $t4, 0x6E($a0)
    sb $t3, 0x70($a0)
    sw $v0, 0x68($a0)
    slti $v0, $a2, 0x4
    beq $v0, $zero, 6f
     nop
    beql $v1, $zero, 7f
     sw $t1, 0x64($a0)
    j 7f
     sw $t2, 0x64($a0)
6:
    beql $v1, $zero, 7f
     sw $a3, 0x64($a0)
    sw $t0, 0x64($a0)
7:
    addiu $a0, $a0, 0x14
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x6
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x10
    lui $a0, %hi(OptionsSwitchesDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(OptionsSwitchesDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037A64 OptionsSwitchesDraw
# WHAT IT DOES: Draws the words of the switches.
# HOW: The word that holds in the chosen row takes the row's glow.
# Entry: the switches. Exit: nothing.
.section .text.OptionsSwitchesDraw, "ax", @progbits
.globl OptionsSwitchesDraw
OptionsSwitchesDraw:
    addiu $sp, $sp, -0x38
    sw $s4, 0x30($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x34($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s3, $v0, $zero
    addu $s2, $zero, $zero
    addu $s0, $s4, $zero
    addu $s1, $s4, $zero
    slti $v0, $s2, 0x2
1:
    beq $v0, $zero, 2f
     slti $v0, $s2, 0x4
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $a0, 0x1F($v0)
    j 4f
     andi $v0, $s2, 0x1
2:
    beq $v0, $zero, 3f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $a0, 0x20($v0)
    j 4f
     andi $v0, $s2, 0x1
3:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x21($v0)
    addiu $v0, $v0, 0x1
    andi $a0, $v0, 0x1
    andi $v0, $s2, 0x1
4:
    addu $v0, $a0, $v0
    andi $v0, $v0, 0x1
    ori $v0, $v0, 0x2
    sb $v0, 0xD($s1)
    lhu $v0, 0x1E2($s3)
    bnel $v0, $zero, 5f
     sh $zero, 0xA($s1)
    lbu $v1, 0x1EC($s3)
    sll $v0, $v1, 1
    addu $v0, $a0, $v0
    bnel $v0, $s2, 5f
     sh $zero, 0xA($s1)
    addu $v0, $s3, $v1
    lbu $v0, 0x1E8($v0)
    sh $v0, 0xA($s1)
    lbu $v0, 0x1EC($s3)
    addu $v0, $s3, $v0
    lbu $v0, 0x1E8($v0)
    j 6f
     sh $v0, 0x6C($s0)
5:
    sh $zero, 0x6C($s0)
6:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawFlash)
    addiu $a2, $a2, %lo(SheetSpriteDrawFlash)
    jal DrawAdd
     addu $a3, $s1, $zero
    lbu $v0, 0x6D($s0)
    lh $a2, 0x60($s0)
    lh $a3, 0x62($s0)
    sw $v0, 0x10($sp)
    lbu $v1, 0x70($s0)
    addiu $s1, $s1, 0x10
    li $v0, 0x8
    sw $v0, 0x18($sp)
    li $v0, 0x1
    sw $v0, 0x1C($sp)
    sw $v1, 0x14($sp)
    lw $a0, 0xD8($s4)
    lw $a1, 0x64($s0)
    addiu $s2, $s2, 0x1
    jal LettersWritePlain
     addiu $s0, $s0, 0x14
    slti $v0, $s2, 0x6
    bne $v0, $zero, 1b
     slti $v0, $s2, 0x2
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80037BC4 OptionsSwitchesEnd
# WHAT IT DOES: Ends the switches.
# HOW: Gives the letters and the pictures back.
# Entry: the switches. Exit: nothing.
.section .text.OptionsSwitchesEnd, "ax", @progbits
.globl OptionsSwitchesEnd
OptionsSwitchesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0xD8($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0xD8($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80037BFC OptionsRowNamesInit
# WHAT IT DOES: Starts the names of the four rows.
# HOW: Three stand below one another at the left; the last, the way out, is moved to the middle below.
# Entry: the names. Exit: nothing.
.section .text.OptionsRowNamesInit, "ax", @progbits
.globl OptionsRowNamesInit
OptionsRowNamesInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x6920
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x63A0
    jal LoadPacked
     li $a2, 0xBB8
    li $a0, 0x1
    jal LettersLoad
     addu $s1, $v0, $zero
    lui $a0, %hi(OptionsRowNamesEnd)
    addiu $a0, $a0, %lo(OptionsRowNamesEnd)
    jal TaskSetEnd
     sw $v0, 0x90($s0)
    addu $a3, $zero, $zero
    li $t4, -0x80
    li $t3, 0x1
    li $t2, -0x7C
    li $t1, 0xFF
    li $t0, 0x5
    lui $a2, %hi(options_names)
    addiu $a2, $a2, %lo(options_names)
    addu $a0, $s0, $zero
    li $a1, -0x20
    addu $v1, $s0, $zero
1:
    sh $t4, 0x0($v1)
    sh $a1, 0x2($v1)
    sw $s1, 0x4($v1)
    sh $zero, 0x8($v1)
    sh $zero, 0xA($v1)
    sb $zero, 0xC($v1)
    sb $t3, 0xD($v1)
    sh $t2, 0x40($a0)
    lhu $v0, 0x2($v1)
    sh $v0, 0x42($a0)
    lw $v0, 0x0($a2)
    addiu $a1, $a1, 0x20
    addiu $v1, $v1, 0x10
    sw $v0, 0x44($a0)
    lw $v0, 0x90($s0)
    addiu $a3, $a3, 0x1
    addiu $a2, $a2, 0x4
    sh $zero, 0x4C($a0)
    sh $t1, 0x4E($a0)
    sb $t0, 0x50($a0)
    sw $v0, 0x48($a0)
    slti $v0, $a3, 0x4
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x14
    li $v0, 0x48
    sh $v0, 0x32($s0)
    lhu $v1, 0x32($s0)
    lui $a0, %hi(OptionsRowNamesDraw)
    addiu $a0, $a0, %lo(OptionsRowNamesDraw)
    li $v0, -0x44
    sh $v0, 0x30($s0)
    li $v0, -0x40
    sh $v0, 0x7C($s0)
    addiu $v1, $v1, 0x2
    jal TaskSetStep
     sh $v1, 0x7E($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037D18 OptionsRowNamesDraw
# WHAT IT DOES: Draws the names of the rows.
# HOW: The chosen row glows; when the screen is left it flashes.
# Entry: the names. Exit: nothing.
.section .text.OptionsRowNamesDraw, "ax", @progbits
.globl OptionsRowNamesDraw
OptionsRowNamesDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x34($sp)
    addu $s5, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s3, $v0, $zero
    addu $s2, $zero, $zero
    li $s4, 0x1
    addu $s0, $s5, $zero
    addu $s1, $s0, $zero
1:
    lhu $v0, 0x1E2($s3)
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x1EC($s3)
    bnel $v0, $s2, 5f
     sh $zero, 0xA($s1)
    addu $v0, $s3, $s2
    lbu $v1, 0x1E8($v0)
    sh $v1, 0xA($s1)
    lbu $v0, 0x1E8($v0)
    j 6f
     sh $v0, 0x4C($s0)
2:
    bnel $v0, $s4, 4f
     sb $s4, 0xD($s1)
    lbu $v0, 0x1EC($s3)
    bnel $v0, $s2, 4f
     sb $s4, 0xD($s1)
    lhu $v0, 0x1E0($s3)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 3f
     li $v0, 0xFF
    j 4f
     sb $v0, 0xD($s1)
3:
    sb $s4, 0xD($s1)
4:
    sh $zero, 0xA($s1)
5:
    sh $zero, 0x4C($s0)
6:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawFlash)
    addiu $a2, $a2, %lo(SheetSpriteDrawFlash)
    jal DrawAdd
     addu $a3, $s1, $zero
    lbu $v0, 0x4D($s0)
    lh $a2, 0x40($s0)
    lh $a3, 0x42($s0)
    sw $v0, 0x10($sp)
    lbu $v1, 0x50($s0)
    addiu $s1, $s1, 0x10
    li $v0, 0x8
    sw $v0, 0x18($sp)
    sw $s4, 0x1C($sp)
    sw $v1, 0x14($sp)
    lw $a0, 0x90($s5)
    lw $a1, 0x44($s0)
    addiu $s2, $s2, 0x1
    jal LettersWritePlain
     addiu $s0, $s0, 0x14
    slti $v0, $s2, 0x4
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80037E40 OptionsRowNamesEnd
# WHAT IT DOES: Ends the names.
# HOW: Gives the letters and the pictures back.
# Entry: the names. Exit: nothing.
.section .text.OptionsRowNamesEnd, "ax", @progbits
.globl OptionsRowNamesEnd
OptionsRowNamesEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x48($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x48($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80037E78 OptionsFrameInit
# WHAT IT DOES: Starts the frame round the chosen row, made of two halves.
# HOW: Loads its pictures and puts the halves side by side.
# Entry: the frame. Exit: nothing.
.section .text.OptionsFrameInit, "ax", @progbits
.globl OptionsFrameInit
OptionsFrameInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, %hi(OptionsFrameEnd)
    addiu $a0, $a0, %lo(OptionsFrameEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $v1, $zero, $zero
    li $a1, -0x20
    li $a0, 0x8
1:
    sh $a0, 0x0($s0)
    sh $a1, 0x2($s0)
    sw $s1, 0x4($s0)
    sh $v1, 0x8($s0)
    sh $zero, 0xA($s0)
    sb $zero, 0xD($s0)
    sb $zero, 0xC($s0)
    addiu $s0, $s0, 0x10
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x78
    lui $a0, %hi(OptionsFrameDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(OptionsFrameDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037F14 OptionsFrameDraw
# WHAT IT DOES: Draws the frame round the chosen row's switch.
# HOW: With the row's glow; the last row has none.
# Entry: the frame. Exit: nothing.
.section .text.OptionsFrameDraw, "ax", @progbits
.globl OptionsFrameDraw
OptionsFrameDraw:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    addu $s2, $zero, $zero
1:
    lhu $v0, 0x1E2($s1)
    bnel $v0, $zero, 2f
     addiu $s2, $s2, 0x1
    lbu $v1, 0x1EC($s1)
    sltiu $v0, $v1, 0x3
    beql $v0, $zero, 2f
     addiu $s2, $s2, 0x1
    sll $v0, $v1, 5
    addiu $v0, $v0, -0x20
    sh $v0, 0x2($s0)
    lbu $v0, 0x1EC($s1)
    li $a0, 0x8
    addu $a1, $zero, $zero
    addu $v0, $s1, $v0
    lbu $v0, 0x1E8($v0)
    lui $a2, %hi(SheetSpriteDrawFlash)
    addiu $a2, $a2, %lo(SheetSpriteDrawFlash)
    addu $a3, $s0, $zero
    jal DrawAdd
     sh $v0, 0xA($s0)
    addiu $s2, $s2, 0x1
2:
    slti $v0, $s2, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80037FB0 OptionsFrameEnd
# WHAT IT DOES: Ends the frame.
# HOW: Gives its pictures back.
# Entry: the frame. Exit: nothing.
.section .text.OptionsFrameEnd, "ax", @progbits
.globl OptionsFrameEnd
OptionsFrameEnd:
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
