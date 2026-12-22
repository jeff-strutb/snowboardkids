# Three pictures that fade in one after another in a row, stay, and fade out
# together.

.set noreorder
.set noat
.set nomacro

# @routine 860B9020 FadingRowStart
# WHAT IT DOES: Starts the row of three pictures.
# HOW: Clears the shared record, sets three to come and makes the task that brings them.
# Entry: the shared record. Exit: nothing.
.section .text.FadingRowStart, "ax", @progbits
.globl FadingRowStart
FadingRowStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $v0, 0x3
    lui $a0, %hi(FadingRowSetUp)
    addiu $a0, $a0, %lo(FadingRowSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $ra, 0x14($sp)
    sb $zero, 0x0($s0)
    sb $zero, 0x1($s0)
    sb $v0, 0x2($s0)
    jal TaskStart
     sb $zero, 0x3($s0)
    bnel $v0, $zero, 1f
     sw $s0, 0x0($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B9074 FadingRowSheetLoad
# WHAT IT DOES: Loads the pictures' sheet.
# HOW: Asks for it from the ROM; its full size is 0x658 bytes.
# Entry: where to keep it. Exit: nothing.
.section .text.FadingRowSheetLoad, "ax", @progbits
.globl FadingRowSheetLoad
FadingRowSheetLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x64                        # 0x00640000
    addiu $a0, $a0, 0x6910
    lui $a1, 0x64                        # 0x00640000
    addiu $a1, $a1, 0x6CD0
    sw $ra, 0x14($sp)
    jal LoadPacked
     li $a2, 0x658
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B90B0 FadingRowSheetFree
# WHAT IT DOES: Gives the pictures' sheet back.
# HOW: Frees it and clears its place.
# Entry: where it is kept. Exit: nothing.
.section .text.FadingRowSheetFree, "ax", @progbits
.globl FadingRowSheetFree
FadingRowSheetFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B90DC FadingRowPictureSetUp
# WHAT IT DOES: Sets up one picture of the row.
# HOW: The places are 32 dots apart, the middle one in the middle; it starts unseen.
# Entry: the task. Exit: nothing.
.section .text.FadingRowPictureSetUp, "ax", @progbits
.globl FadingRowPictureSetUp
FadingRowPictureSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(FadingRowPictureEnd)
    addiu $a0, $a0, %lo(FadingRowPictureEnd)
    sw $ra, 0x14($sp)
    jal TaskSetEnd
     nop
    jal FadingRowSheetLoad
     addiu $a0, $s0, 0x4
    lh $v0, 0xC($s0)
    lw $v1, 0x4($s0)
    lh $a0, 0xC($s0)
    sh $zero, 0x12($s0)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 5
    sh $v0, 0x10($s0)
    sw $v1, 0x14($s0)
    lui $v1, %hi(fading_row_pictures)
    addu $v1, $v1, $a0
    lbu $v1, %lo(fading_row_pictures)($v1)
    lui $a0, %hi(FadingRowPictureShow)
    addiu $a0, $a0, %lo(FadingRowPictureShow)
    li $v0, 0x400
    sh $v0, 0x1C($s0)
    sh $v0, 0x1A($s0)
    li $v0, 0xFF
    sh $zero, 0x1E($s0)
    sh $v0, 0x20($s0)
    sb $zero, 0x22($s0)
    sb $zero, 0x23($s0)
    sb $zero, 0x24($s0)
    sw $zero, 0x8($s0)
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    jal TaskSetStep
     sh $v1, 0x18($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B9180 FadingRowPictureLeave
# WHAT IT DOES: Fades a picture of the row out.
# HOW: Takes 10 of 255 a frame and ends once it is unseen.
# Entry: the task. Exit: nothing.
.section .text.FadingRowPictureLeave, "ax", @progbits
.globl FadingRowPictureLeave
FadingRowPictureLeave:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lw $v1, 0x8($a3)
    bgtz $v1, 1f
     lui $v0, 0xFFF6                      # 0xFFF60000
    jal TaskEnd
     nop
    j 3f
     nop
1:
    addu $v0, $v1, $v0
    bgez $v0, 2f
     sw $v0, 0x8($a3)
    sw $zero, 0x8($a3)
2:
    lh $v0, 0x8($a3)
    li $a0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    sb $v0, 0x24($a3)
    jal DrawAdd
     addiu $a3, $a3, 0x10
3:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B91E4 FadingRowPictureShow
# WHAT IT DOES: Fades a picture of the row in and keeps it until the row leaves.
# HOW: Adds 10 of 255 a frame; when the shared record says so, it fades out from the next frame on.
# Entry: the task. Exit: nothing.
.section .text.FadingRowPictureShow, "ax", @progbits
.globl FadingRowPictureShow
FadingRowPictureShow:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x0($s0)
    lb $v1, 0x3($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(FadingRowPictureLeave)
    jal TaskSetStep
     addiu $a0, $a0, %lo(FadingRowPictureLeave)
1:
    lw $v0, 0x8($s0)
    lui $v1, 0xA                         # 0x000A0000
    addu $v0, $v0, $v1
    lui $v1, 0xFF                        # 0x00FF0000
    sw $v0, 0x8($s0)
    slt $v0, $v1, $v0
    bnel $v0, $zero, 2f
     sw $v1, 0x8($s0)
2:
    lh $v0, 0x8($s0)
    li $a0, 0x1
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    addiu $a3, $s0, 0x10
    jal DrawAdd
     sb $v0, 0x24($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B9264 FadingRowPictureEnd
# WHAT IT DOES: Ends a picture of the row.
# HOW: Counts it out and gives its sheet back.
# Entry: the task. Exit: nothing.
.section .text.FadingRowPictureEnd, "ax", @progbits
.globl FadingRowPictureEnd
FadingRowPictureEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v1, 0x0($a0)
    lbu $v0, 0x1($v1)
    addiu $a0, $a0, 0x4
    addiu $v0, $v0, -0x1
    jal FadingRowSheetFree
     sb $v0, 0x1($v1)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B9290 FadingRowSetUp
# WHAT IT DOES: Sets up the task that brings the pictures.
# HOW: Loads the sheet beforehand, so that it is there for all three.
# Entry: the task. Exit: nothing.
.section .text.FadingRowSetUp, "ax", @progbits
.globl FadingRowSetUp
FadingRowSetUp:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal FadingRowSheetLoad
     addiu $a0, $s0, 0x4
    lui $a0, %hi(FadingRowEnd)
    addiu $a0, $a0, %lo(FadingRowEnd)
    jal TaskSetEnd
     sh $zero, 0x8($s0)
    lui $a0, %hi(FadingRowRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(FadingRowRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 860B92D4 FadingRowRun
# WHAT IT DOES: Brings the pictures one by one and sends them away again.
# HOW: One every 20 frames; 120 frames after the last it lets them fade, and ends when all are gone.
# Entry: the task. Exit: nothing.
.section .text.FadingRowRun, "ax", @progbits
.globl FadingRowRun
FadingRowRun:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    lw $a0, 0x0($s0)
    lb $v0, 0x2($a0)
    bne $v0, $zero, 1f
     nop
    lh $v0, 0x8($s0)
    bne $v0, $zero, 3f
     addu $v1, $v0, $zero
    li $a1, 0x1
    sb $a1, 0x3($a0)
    lw $v1, 0x0($s0)
    lb $v0, 0x1($v1)
    bne $v0, $zero, 5f
     nop
    jal TaskEnd
     sb $a1, 0x0($v1)
    j 5f
     nop
1:
    lh $v0, 0x8($s0)
    bne $v0, $zero, 3f
     addu $v1, $v0, $zero
    lui $a0, %hi(FadingRowPictureSetUp)
    addiu $a0, $a0, %lo(FadingRowPictureSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     nop
    lw $v0, 0x0($s0)
    sw $v0, 0x0($a0)
    lw $v0, 0x0($s0)
    lbu $v1, 0x2($v0)
    li $v0, 0x3
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    subu $v0, $v0, $v1
    sh $v0, 0xC($a0)
    lw $v1, 0x0($s0)
    lbu $v0, 0x1($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x1($v1)
2:
    lw $v1, 0x0($s0)
    lbu $v0, 0x2($v1)
    addiu $v0, $v0, -0x1
    sb $v0, 0x2($v1)
    lw $v0, 0x0($s0)
    lb $v0, 0x2($v0)
    bne $v0, $zero, 4f
     li $v0, 0x14
    j 4f
     li $v0, 0x78
3:
    addiu $v0, $v1, -0x1
4:
    sh $v0, 0x8($s0)
5:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 860B93CC FadingRowEnd
# WHAT IT DOES: Ends the task that brought the pictures.
# HOW: Gives its sheet back.
# Entry: the task. Exit: nothing.
.section .text.FadingRowEnd, "ax", @progbits
.globl FadingRowEnd
FadingRowEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal FadingRowSheetFree
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
