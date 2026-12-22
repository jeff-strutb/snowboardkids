# The scenes' round of a frame, and the loads a scene or a task waits for.

.set noreorder
.set noat
.set nomacro

# @routine 800692F0 SceneListReset
# WHAT IT DOES: Gets the list of scenes ready when the game starts.
# HOW: Empties the list, clears the 16 scenes and strings them on the free list.
# Entry: nothing. Exit: the list, the free ones, no scene and no task running.
.section .text.SceneListReset, "ax", @progbits
.globl SceneListReset
SceneListReset:
    lui $v0, %hi(scene_pool+0x38)
    addiu $v0, $v0, %lo(scene_pool+0x38)
    addiu $a2, $v0, -0x38
    addu $v1, $zero, $zero
    addu $a1, $v0, $zero
    lui $at, %hi(scene_list+0x4)
    sw $zero, %lo(scene_list+0x4)($at)
    lui $at, %hi(scene_list)
    sw $zero, %lo(scene_list)($at)
    lui $at, %hi(scene_now)
    sw $zero, %lo(scene_now)($at)
    lui $at, %hi(task_now)
    sw $zero, %lo(task_now)($at)
    lui $at, %hi(scene_free)
    sw $zero, %lo(scene_free)($at)
1:
    li $a0, 0x7
    addiu $v0, $a1, 0xE
    lui $at, %hi(scene_pool+0x24)
    addu $at, $at, $v1
    sw $zero, %lo(scene_pool+0x24)($at)
    lui $at, %hi(scene_pool+0x28)
    addu $at, $at, $v1
    sw $zero, %lo(scene_pool+0x28)($at)
    lui $at, %hi(scene_pool+0x30)
    addu $at, $at, $v1
    sw $zero, %lo(scene_pool+0x30)($at)
    lui $at, %hi(scene_pool+0x34)
    addu $at, $at, $v1
    sw $zero, %lo(scene_pool+0x34)($at)
    lui $at, %hi(scene_pool+0x2C)
    addu $at, $at, $v1
    sw $zero, %lo(scene_pool+0x2C)($at)
    lui $at, %hi(scene_pool+0x48)
    addu $at, $at, $v1
    sh $zero, %lo(scene_pool+0x48)($at)
2:
    sh $zero, 0x0($v0)
    addiu $a0, $a0, -0x1
    bgez $a0, 2b
     addiu $v0, $v0, -0x2
    lui $v0, %hi(scene_free)
    lw $v0, %lo(scene_free)($v0)
    lui $at, %hi(scene_free)
    sw $a2, %lo(scene_free)($at)
    addiu $a2, $a2, 0x50
    lui $at, %hi(scene_pool+0x8)
    addu $at, $at, $v1
    sw $v0, %lo(scene_pool+0x8)($at)
    addiu $v1, $v1, 0x50
    slti $v0, $v1, 0x500
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x50
    jr $ra
     nop

# @routine 80069530 SceneRunAll
# WHAT IT DOES: Runs all scenes for one frame.
# HOW: First every new one is set going. Then down the list: a running one does its own routine, again if it asks for it,
#   and its tasks. One that ends waits for its children, lets its tasks end and gives its memory back; it is taken off
#   the list, and its last routine called, when the frame it ended in has been drawn. One that waits for a load goes on
#   when that is there.
# Entry: nothing. Exit: scene_now is NULL.
.section .text.SceneRunAll, "ax", @progbits
.globl SceneRunAll
SceneRunAll:
    lui $v0, %hi(scene_list+0x4)
    lw $v0, %lo(scene_list+0x4)($v0)
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lui $at, %hi(scene_now)
    beq $v0, $zero, 3f
     sw $v0, %lo(scene_now)($at)
    li $a0, 0x1
1:
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    lbu $v0, 0x18($v1)
    beql $v0, $zero, 2f
     sb $a0, 0x18($v1)
2:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x4($v0)
    lui $at, %hi(scene_now)
    bne $v0, $zero, 1b
     sw $v0, %lo(scene_now)($at)
3:
    lui $v0, %hi(scene_list+0x4)
    lw $v0, %lo(scene_list+0x4)($v0)
    lui $at, %hi(scene_now)
    sw $v0, %lo(scene_now)($at)
    beq $v0, $zero, 13f
     li $s0, 0x1
    lui $s1, %hi(D_8009EA28)
    addiu $s1, $s1, %lo(D_8009EA28)
4:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lbu $v1, 0x18($v0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 12f
     sll $v0, $v1, 2
    addu $v0, $v0, $s1
    lw $v0, 0x0($v0)
    jr $v0
     nop
5:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    sb $zero, 0x1B($v0)
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x10($v0)
    jalr $v0
     nop
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    lbu $v0, 0x1B($v1)
    beq $v0, $zero, 6f
     nop
    lbu $v0, 0x18($v1)
    beq $v0, $s0, 5b
     nop
6:
    lbu $v0, 0x18($v1)
    bne $v0, $s0, 12f
     nop
    jal TaskRunAll
     nop
    j 12f
     nop
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lh $v0, 0x4C($v0)
    bne $v0, $zero, 12f
     nop
    jal TaskEndAll
     nop
    jal TaskRunAll
     nop
    jal TaskAnyLeft
     nop
    bne $v0, $zero, 12f
     nop
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    jal BlockRelease
     lw $a0, 0x2C($v0)
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    lw $a0, 0x28($v1)
    jal BlockRelease
     sw $v0, 0x2C($v1)
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    lui $a0, %hi(frame_made)
    lw $a0, %lo(frame_made)($a0)
    sw $v0, 0x28($v1)
    li $v0, 0x4
    sw $a0, 0x1C($v1)
    j 12f
     sb $v0, 0x18($v1)
    lui $a2, %hi(scene_now)
    lw $a2, %lo(scene_now)($a2)
    lw $a1, 0x1C($a2)
    blez $a1, 8f
     lui $v0, 0xFFF                       # 0x0FFFFFFF
    ori $v0, $v0, 0xFFFF
    lui $v1, %hi(frame_drawn)
    lw $v1, %lo(frame_drawn)($v1)
    lui $a0, 0x7FF                       # 0x07FFFFFF
    ori $a0, $a0, 0xFFFF
    subu $v1, $v1, $a1
    and $v1, $v1, $v0
    slt $a0, $a0, $v1
    bne $a0, $zero, 7f
     li $v0, -0x1
    sw $v0, 0x1C($a2)
7:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x1C($v0)
    bgtz $v0, 12f
     nop
8:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x14($v0)
    beq $v0, $zero, 9f
     nop
    jalr $v0
     nop
9:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v1, 0xC($v0)
    beq $v1, $zero, 10f
     nop
    lhu $v0, 0x4C($v1)
    addiu $v0, $v0, -0x1
    sh $v0, 0x4C($v1)
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
10:
    lw $v1, 0x4($v0)
    beq $v1, $zero, 11f
     nop
    lw $v0, 0x0($v0)
    sw $v0, 0x0($v1)
11:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lui $a0, %hi(scene_free)
    lw $a0, %lo(scene_free)($a0)
    lw $a1, 0x0($v0)
    lw $v1, 0x4($v0)
    lui $at, %hi(scene_free)
    sw $v0, %lo(scene_free)($at)
    sw $v1, 0x4($a1)
    j 12f
     sw $a0, 0x8($v0)
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    jal BlockIsLoading
     lw $a0, 0x24($v0)
    bne $v0, $zero, 12f
     nop
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    sb $s0, 0x18($v0)
12:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x4($v0)
    lui $at, %hi(scene_now)
    bne $v0, $zero, 4b
     sw $v0, %lo(scene_now)($at)
13:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800698DC SceneMark
# WHAT IT DOES: Tells the mark of the running scene that SceneSetMark sets.
# HOW: Reads it.
# Entry: nothing. Exit: the mark.
.section .text.SceneMark, "ax", @progbits
.globl SceneMark
SceneMark:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    jr $ra
     lbu $v0, 0x1A($v0)

# @routine 80069E3C LoadPlain
# WHAT IT DOES: Loads a piece of the ROM as it stands, for the running task or, outside of one, for the running scene.
# HOW: Asks for the load. If it is not there at once, the task or scene waits; with several loads for the latest one.
# Entry: the piece's start and end in the ROM. Exit: the memory it goes to.
.section .text.LoadPlain, "ax", @progbits
.globl LoadPlain
LoadPlain:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    bne $v0, $zero, 2f
     sw $s0, 0x10($sp)
    jal RomLoadPlain
     nop
    addu $s0, $v0, $zero
    jal BlockIsLoading
     addu $a0, $s0, $zero
    beq $v0, $zero, 5f
     li $v0, 0x3
    lui $s1, %hi(scene_now)
    lw $s1, %lo(scene_now)($s1)
    lbu $v1, 0x18($s1)
    beq $v1, $v0, 1f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    sw $v0, 0x20($v1)
    li $v0, 0x3
    sw $s0, 0x24($v1)
    j 5f
     sb $v0, 0x18($v1)
1:
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lw $v1, 0x20($s1)
    sltu $v1, $v1, $v0
    beq $v1, $zero, 6f
     addu $v0, $s0, $zero
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    sw $v0, 0x20($v1)
    j 5f
     sw $s0, 0x24($v1)
2:
    jal RomLoadPlain
     nop
    addu $s0, $v0, $zero
    jal BlockIsLoading
     addu $a0, $s0, $zero
    beq $v0, $zero, 4f
     nop
    lui $s1, %hi(task_now)
    lw $s1, %lo(task_now)($s1)
    lbu $v0, 0xE($s1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 3f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sw $v0, 0x18($v1)
    li $v0, 0x3
    sw $s0, 0x1C($v1)
    j 4f
     sb $v0, 0xE($v1)
3:
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lw $v1, 0x18($s1)
    sltu $v1, $v1, $v0
    beq $v1, $zero, 4f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sw $v0, 0x18($v1)
    sw $s0, 0x1C($v1)
4:
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    li $v0, 0x1
    sb $v0, 0x11($v1)
5:
    addu $v0, $s0, $zero
6:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80069F94 LoadPacked
# WHAT IT DOES: Loads and unpacks a piece of the ROM, for the running task or, outside of one, for the running scene.
# HOW: As LoadPlain, with a packed piece.
# Entry: the piece's start and end in the ROM, its size once unpacked. Exit: the memory it goes to.
.section .text.LoadPacked, "ax", @progbits
.globl LoadPacked
LoadPacked:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    bne $v0, $zero, 2f
     sw $s0, 0x10($sp)
    jal RomLoadPacked
     nop
    addu $s0, $v0, $zero
    jal BlockIsLoading
     addu $a0, $s0, $zero
    beq $v0, $zero, 5f
     li $v0, 0x3
    lui $s1, %hi(scene_now)
    lw $s1, %lo(scene_now)($s1)
    lbu $v1, 0x18($s1)
    beq $v1, $v0, 1f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    sw $v0, 0x20($v1)
    li $v0, 0x3
    sw $s0, 0x24($v1)
    j 5f
     sb $v0, 0x18($v1)
1:
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lw $v1, 0x20($s1)
    sltu $v1, $v1, $v0
    beq $v1, $zero, 6f
     addu $v0, $s0, $zero
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    sw $v0, 0x20($v1)
    j 5f
     sw $s0, 0x24($v1)
2:
    jal RomLoadPacked
     nop
    addu $s0, $v0, $zero
    jal BlockIsLoading
     addu $a0, $s0, $zero
    beq $v0, $zero, 4f
     nop
    lui $s1, %hi(task_now)
    lw $s1, %lo(task_now)($s1)
    lbu $v0, 0xE($s1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 3f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sw $v0, 0x18($v1)
    li $v0, 0x3
    sw $s0, 0x1C($v1)
    j 4f
     sb $v0, 0xE($v1)
3:
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lw $v1, 0x18($s1)
    sltu $v1, $v1, $v0
    beq $v1, $zero, 4f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sw $v0, 0x18($v1)
    sw $s0, 0x1C($v1)
4:
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    li $v0, 0x1
    sb $v0, 0x11($v1)
5:
    addu $v0, $s0, $zero
6:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006A0EC LoadPackedInto
# WHAT IT DOES: Loads and unpacks a piece of the ROM into memory the running task has already.
# HOW: As LoadPacked, with the block given. Outside of a task it does nothing.
# Entry: the piece's start and end in the ROM, its size once unpacked, the block. Exit: the block.
.section .text.LoadPackedInto, "ax", @progbits
.globl LoadPackedInto
LoadPackedInto:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x18($sp)
    beq $v0, $zero, 3f
     sw $s1, 0x14($sp)
    jal RomLoadPackedInto
     nop
    addu $s0, $v0, $zero
    jal BlockIsLoading
     addu $a0, $s0, $zero
    beq $v0, $zero, 2f
     nop
    lui $s1, %hi(task_now)
    lw $s1, %lo(task_now)($s1)
    lbu $v0, 0xE($s1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 1f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sw $v0, 0x18($v1)
    li $v0, 0x3
    sw $s0, 0x1C($v1)
    j 2f
     sb $v0, 0xE($v1)
1:
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lw $v1, 0x18($s1)
    sltu $v1, $v1, $v0
    beq $v1, $zero, 2f
     nop
    jal BlockLoadOrder
     addu $a0, $s0, $zero
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sw $v0, 0x18($v1)
    sw $s0, 0x1C($v1)
2:
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    li $v0, 0x1
    sb $v0, 0x11($v1)
3:
    addu $v0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
