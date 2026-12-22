# The line at the title that asks for the start button.

.set noreorder
.set noat
.set nomacro

# @routine 8005408C StartPromptDraw
# WHAT IT DOES: Writes the line, or that there is no controller.
# HOW: The second has a palette of its own.
# Entry: nothing. Exit: nothing.
.section .text.StartPromptDraw, "ax", @progbits
.globl StartPromptDraw
StartPromptDraw:
    lui $t6, %hi(controller_count)
    lbu $t6, %lo(controller_count)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     sw $a0, 0x18($sp)
    lui $a2, %hi(D_800E11F0)
    addiu $a2, $a2, %lo(D_800E11F0)
    li $a0, -0x44
    li $a1, 0x38
    jal SmallLettersWrite
     move $a3, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a2, %hi(D_800E1204)
    addiu $a2, $a2, %lo(D_800E1204)
    li $a0, -0x5C
    li $a1, 0x38
    jal SmallLettersWrite
     li $a3, 0x1
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800540EC StartPromptUpdate
# WHAT IT DOES: Shows the line, blinking.
# HOW: Eight frames on, eight off.
# Entry: the object, not used. Exit: nothing.
.section .text.StartPromptUpdate, "ax", @progbits
.globl StartPromptUpdate
StartPromptUpdate:
    lui $t6, %hi(frame_counter)
    lh $t6, %lo(frame_counter)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x8
    sw $ra, 0x14($sp)
    beq $t7, $zero, 1f
     sw $a0, 0x18($sp)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(StartPromptDraw)
    addiu $a1, $a1, %lo(StartPromptDraw)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $zero
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
