# The numbers of the loaded data blocks: 64 slots, one for each kind of thing
# the game loads (fonts, sprite sheets, models, scratch buffers).

.set noreorder
.set noat
.set nomacro

# @routine 800458E0 DataSlotsClear
# WHAT IT DOES: Marks every data slot empty, when the game starts.
# HOW: Sets all 64 to -1.
# Entry: nothing. Exit: nothing.
.section .text.DataSlotsClear, "ax", @progbits
.globl DataSlotsClear
DataSlotsClear:
    lui $v1, %hi(loaded_blocks)
    lui $a0, %hi(small_letters_palette)
    addiu $a0, $a0, %lo(small_letters_palette)
    addiu $v1, $v1, %lo(loaded_blocks)
    li $v0, -0x1
1:
    addiu $v1, $v1, 0x8
    sh $v0, -0x8($v1)
    sh $v0, -0x6($v1)
    sh $v0, -0x4($v1)
    bne $v1, $a0, 1b
     sh $v0, -0x2($v1)
    jr $ra
     nop

# @routine 80045914 DataSlotsFreeScene
# WHAT IT DOES: Gives back all the data a scene loaded, before the next one.
# HOW: Frees each block from slot 7 on; the slot becomes what the free
#   returns, -1.
# Entry: nothing. Exit: nothing.
.section .text.DataSlotsFreeScene, "ax", @progbits
.globl DataSlotsFreeScene
DataSlotsFreeScene:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    sw $s1, 0x1C($sp)
    lui $s0, %hi(pak_run_tape)
    lui $s2, %hi(small_letters_palette)
    sw $ra, 0x24($sp)
    addiu $s2, $s2, %lo(small_letters_palette)
    addiu $s0, $s0, %lo(pak_run_tape)
    li $s1, -0x1
1:
    lh $a0, 0x0($s0)
    nop
    beq $s1, $a0, 2f
     nop
    jal MemoryGive
     nop
    sh $v0, 0x0($s0)
2:
    addiu $s0, $s0, 0x2
    bne $s0, $s2, 1b
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
