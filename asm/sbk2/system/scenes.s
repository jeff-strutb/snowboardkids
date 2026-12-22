# The scenes and their tasks: the lists that run everything in the game, and
# the memory they hold. A scene runs its own routine and then its tasks, each
# in order of priority.

.set noreorder
.set noat
.set nomacro

# @routine 800693C4 SceneStart
# WHAT IT DOES: Makes a scene that has no parent.
# HOW: Takes one off the free list and links it in before the first scene with a higher number.
# Entry: its routine, its priority. Exit: nothing.
.section .text.SceneStart, "ax", @progbits
.globl SceneStart
SceneStart:
    lui $a2, %hi(scene_free)
    lw $a2, %lo(scene_free)($a2)
    lui $v1, %hi(scene_list+0x4)
    lw $v1, %lo(scene_list+0x4)($v1)
    lw $v0, 0x8($a2)
    lui $a3, %hi(scene_list)
    addiu $a3, $a3, %lo(scene_list)
    lui $at, %hi(scene_free)
    sw $v0, %lo(scene_free)($at)
    beql $v1, $zero, 2f
     sw $a3, 0x0($a2)
    andi $t0, $a1, 0xFF
1:
    lw $v1, 0x4($a3)
    lbu $v0, 0x19($v1)
    sltu $v0, $t0, $v0
    bnel $v0, $zero, 2f
     sw $a3, 0x0($a2)
    lw $v0, 0x4($v1)
    bne $v0, $zero, 1b
     addu $a3, $v1, $zero
    sw $a3, 0x0($a2)
2:
    lw $v0, 0x4($a3)
    sw $v0, 0x4($a2)
    sw $a2, 0x4($a3)
    lw $v0, 0x4($a2)
    bnel $v0, $zero, 3f
     sw $a2, 0x0($v0)
3:
    li $v0, -0x1
    sb $zero, 0x1A($a2)
    sw $a0, 0x10($a2)
    sb $zero, 0x18($a2)
    sb $a1, 0x19($a2)
    sw $zero, 0x28($a2)
    sw $zero, 0x30($a2)
    sw $zero, 0x34($a2)
    sw $zero, 0x2C($a2)
    sh $zero, 0x48($a2)
    sw $v0, 0x1C($a2)
    sw $zero, 0x20($a2)
    sw $zero, 0xC($a2)
    sh $zero, 0x4C($a2)
    jr $ra
     sh $zero, 0x4A($a2)

# @routine 80069470 SceneStartChild
# WHAT IT DOES: Makes a scene as a child of the running one, which can wait for its result.
# HOW: As SceneStart, then counts it with its parent.
# Entry: its routine, its priority. Exit: nothing.
.section .text.SceneStartChild, "ax", @progbits
.globl SceneStartChild
SceneStartChild:
    lui $a2, %hi(scene_free)
    lw $a2, %lo(scene_free)($a2)
    lui $v1, %hi(scene_list+0x4)
    lw $v1, %lo(scene_list+0x4)($v1)
    lw $v0, 0x8($a2)
    lui $a3, %hi(scene_list)
    addiu $a3, $a3, %lo(scene_list)
    lui $at, %hi(scene_free)
    sw $v0, %lo(scene_free)($at)
    beql $v1, $zero, 2f
     sw $a3, 0x0($a2)
    andi $t0, $a1, 0xFF
1:
    lw $v1, 0x4($a3)
    lbu $v0, 0x19($v1)
    sltu $v0, $t0, $v0
    bnel $v0, $zero, 2f
     sw $a3, 0x0($a2)
    lw $v0, 0x4($v1)
    bne $v0, $zero, 1b
     addu $a3, $v1, $zero
    sw $a3, 0x0($a2)
2:
    lw $v0, 0x4($a3)
    sw $v0, 0x4($a2)
    sw $a2, 0x4($a3)
    lw $v0, 0x4($a2)
    bnel $v0, $zero, 3f
     sw $a2, 0x0($v0)
3:
    sb $zero, 0x1A($a2)
    sb $zero, 0x18($a2)
    sb $a1, 0x19($a2)
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    li $v0, -0x1
    sw $a0, 0x10($a2)
    sw $zero, 0x28($a2)
    sw $zero, 0x30($a2)
    sw $zero, 0x34($a2)
    sw $zero, 0x2C($a2)
    sh $zero, 0x48($a2)
    sw $v0, 0x1C($a2)
    sw $zero, 0x20($a2)
    sh $zero, 0x4C($a2)
    sh $zero, 0x4A($a2)
    sw $v1, 0xC($a2)
    lhu $v0, 0x4C($v1)
    addiu $v0, $v0, 0x1
    jr $ra
     sh $v0, 0x4C($v1)

# @routine 800697CC SceneEnd
# WHAT IT DOES: Ends the running scene.
# HOW: Marks it; it is taken off the list once its tasks and children are gone.
# Entry: what to call when its memory is free again, or NULL. Exit: nothing.
.section .text.SceneEnd, "ax", @progbits
.globl SceneEnd
SceneEnd:
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    beq $v1, $zero, 1f
     li $v0, 0x2
    sb $v0, 0x18($v1)
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    sw $a0, 0x14($v0)
1:
    jr $ra
     nop

# @routine 800697F4 SceneSetResult
# WHAT IT DOES: Tells the running scene's parent how it went.
# HOW: Stores it with the parent, if there is one.
# Entry: the result. Exit: nothing.
.section .text.SceneSetResult, "ax", @progbits
.globl SceneSetResult
SceneSetResult:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0xC($v0)
    bnel $v0, $zero, 1f
     sh $a0, 0x4A($v0)
1:
    jr $ra
     nop

# @routine 80069810 SceneTakeResult
# WHAT IT DOES: Takes the result a child scene left.
# HOW: Reads it and clears it.
# Entry: nothing. Exit: the result, 0 when there is none yet.
.section .text.SceneTakeResult, "ax", @progbits
.globl SceneTakeResult
SceneTakeResult:
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    lhu $v0, 0x4A($v1)
    sh $zero, 0x4A($v1)
    sll $v0, $v0, 16
    jr $ra
     sra $v0, $v0, 16

# @routine 8006982C SceneSetStep
# WHAT IT DOES: Changes what the running scene does from the next frame on.
# HOW: Sets its update.
# Entry: the routine. Exit: nothing.
.section .text.SceneSetStep, "ax", @progbits
.globl SceneSetStep
SceneSetStep:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    jr $ra
     sw $a0, 0x10($v0)

# @routine 8006983C SceneRunStep
# WHAT IT DOES: Changes what the running scene does and runs that in this frame too.
# HOW: Sets its update and asks for another run.
# Entry: the routine. Exit: nothing.
.section .text.SceneRunStep, "ax", @progbits
.globl SceneRunStep
SceneRunStep:
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    li $v0, 0x1
    sw $a0, 0x10($v1)
    jr $ra
     sb $v0, 0x1B($v1)

# @routine 80069854 SceneGetMemory
# WHAT IT DOES: Gives the running scene its own memory.
# HOW: Allocates it and clears it.
# Entry: its size. Exit: the memory.
.section .text.SceneGetMemory, "ax", @progbits
.globl SceneGetMemory
SceneGetMemory:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    addu $a0, $zero, $zero
    addu $a1, $s0, $zero
    sw $ra, 0x1C($sp)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    beq $s0, $zero, 2f
     sw $v0, 0x28($v1)
    addu $v1, $v0, $zero
    addu $a0, $s0, $v1
    sb $zero, 0x0($v1)
1:
    addiu $v1, $v1, 0x1
    sltu $v0, $v1, $a0
    bnel $v0, $zero, 1b
     sb $zero, 0x0($v1)
2:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x28($v0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800698BC SceneMemory
# WHAT IT DOES: Finds the running scene's own memory.
# HOW: Reads it from the scene.
# Entry: nothing. Exit: the memory.
.section .text.SceneMemory, "ax", @progbits
.globl SceneMemory
SceneMemory:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    jr $ra
     lw $v0, 0x28($v0)

# @routine 800698CC SceneSetMark
# WHAT IT DOES: Sets a mark on the running scene; what it is for is not known.
# HOW: Stores it.
# Entry: the mark. Exit: nothing.
.section .text.SceneSetMark, "ax", @progbits
.globl SceneSetMark
SceneSetMark:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    jr $ra
     sb $a0, 0x1A($v0)

# @routine 800698EC SceneMakeTasks
# WHAT IT DOES: Gives the running scene its tasks: how many it may have of each of the eight kinds.
# HOW: Allocates one pool for all of them and strings it on the free list.
# Entry: the eight counts. Exit: nothing.
.section .text.SceneMakeTasks, "ax", @progbits
.globl SceneMakeTasks
SceneMakeTasks:
    addiu $sp, $sp, -0x20
    lw $t0, 0x30($sp)
    lw $t1, 0x34($sp)
    lw $t2, 0x38($sp)
    lw $t3, 0x3C($sp)
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    addu $v0, $a0, $a1
    addu $v0, $a2, $v0
    addu $v0, $a3, $v0
    sw $ra, 0x18($sp)
    addu $v0, $t0, $v0
    addu $v0, $t1, $v0
    addu $v0, $t2, $v0
    addu $v0, $t3, $v0
    sh $v0, 0x48($v1)
    lh $v0, 0x48($v1)
    sh $a0, 0x38($v1)
    addu $a0, $zero, $zero
    sh $a2, 0x3C($v1)
    addiu $a2, $sp, 0x10
    sh $a1, 0x3A($v1)
    sh $a3, 0x3E($v1)
    sh $t0, 0x40($v1)
    sh $t1, 0x42($v1)
    sh $t2, 0x44($v1)
    sh $t3, 0x46($v1)
    sll $a1, $v0, 3
    addu $a1, $a1, $v0
    sll $a1, $a1, 2
    addu $a1, $a1, $v0
    jal BlockGet
     sll $a1, $a1, 3
    lui $a0, %hi(scene_now)
    lw $a0, %lo(scene_now)($a0)
    lh $v1, 0x48($a0)
    addu $a2, $zero, $zero
    sw $v0, 0x2C($a0)
    sw $zero, 0x30($a0)
    blez $v1, 2f
     sw $zero, 0x34($a0)
    addu $a1, $a0, $zero
1:
    sll $v0, $a2, 16
    sra $v0, $v0, 16
    lw $a0, 0x2C($a1)
    sll $v1, $v0, 3
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lw $v0, 0x34($a1)
    sll $v1, $v1, 3
    addu $a0, $v1, $a0
    sw $v0, 0x8($a0)
    lw $a0, 0x2C($a1)
    addiu $v0, $a2, 0x1
    addu $a2, $v0, $zero
    addu $a0, $a0, $v1
    lh $v1, 0x48($a1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 1b
     sw $a0, 0x34($a1)
2:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800699F4 TaskStart
# WHAT IT DOES: Makes a task in the running scene.
# HOW: Pays for it from the budget of its kind, takes one off the free list and links it in before the first one with a higher number.
# Entry: its routine, its kind, its id, its priority. Exit: its work, or NULL when the budget is spent.
.section .text.TaskStart, "ax", @progbits
.globl TaskStart
TaskStart:
    lui $t0, %hi(scene_now)
    lw $t0, %lo(scene_now)($t0)
    beq $t0, $zero, 6f
     addiu $sp, $sp, -0x8
    andi $v0, $a1, 0xFF
    sll $v0, $v0, 1
    addu $t1, $v0, $t0
    lh $v0, 0x38($t1)
    beq $v0, $zero, 6f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x38($t1)
    lw $t1, 0x34($t0)
    lw $v1, 0x30($t0)
    lw $v0, 0x8($t1)
    bne $v1, $zero, 1f
     sw $v0, 0x34($t0)
    sw $zero, 0x4($t1)
    sw $zero, 0x0($t1)
    j 5f
     sw $t1, 0x30($t0)
1:
    lbu $v0, 0xF($v1)
    andi $t2, $a3, 0xFF
    sltu $v0, $t2, $v0
    beql $v0, $zero, 3f
     addu $t0, $v1, $zero
    sw $v1, 0x4($t1)
    lw $v0, 0x4($t1)
    sw $zero, 0x0($t1)
    sw $t1, 0x0($v0)
    j 5f
     sw $t1, 0x30($t0)
2:
    lw $v1, 0x4($t0)
    lbu $v0, 0xF($v1)
    sltu $v0, $t2, $v0
    bne $v0, $zero, 4f
     nop
    addu $t0, $v1, $zero
3:
    lw $v0, 0x4($t0)
    bne $v0, $zero, 2b
     nop
4:
    lw $v0, 0x4($t0)
    sw $t0, 0x0($t1)
    sw $v0, 0x4($t1)
    sw $t1, 0x4($t0)
    lw $v0, 0x4($t1)
    bnel $v0, $zero, 5f
     sw $t1, 0x0($v0)
5:
    addiu $v0, $t1, 0x28
    li $v1, 0x1
    sb $a1, 0xC($t1)
    sb $a2, 0xD($t1)
    sb $a3, 0xF($t1)
    sw $a0, 0x20($t1)
    sw $zero, 0x24($t1)
    sb $v1, 0xE($t1)
    sb $zero, 0x11($t1)
    j 7f
     sw $zero, 0x18($t1)
6:
    addu $v0, $zero, $zero
7:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80069AEC TaskRoom
# WHAT IT DOES: Tells how many more tasks of a kind the running scene may have.
# HOW: Reads the budget.
# Entry: the kind. Exit: how many.
.section .text.TaskRoom, "ax", @progbits
.globl TaskRoom
TaskRoom:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    sll $a0, $a0, 1
    addu $a0, $a0, $v0
    jr $ra
     lh $v0, 0x38($a0)

# @routine 80069B04 TaskRunAll
# WHAT IT DOES: Runs the tasks of the running scene once.
# HOW: Goes down the list: a running task is called, again if it asks for it; an ended one is called for the last time, unlinked and given back; one that waits for a load goes on when it is there.
# Entry: nothing. Exit: nothing.
.section .text.TaskRunAll, "ax", @progbits
.globl TaskRunAll
TaskRunAll:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $v0, 0x30($v0)
    lui $at, %hi(task_now)
    sw $v0, %lo(task_now)($at)
    beq $v0, $zero, 8f
     li $s0, 0x1
    lui $s1, %hi(D_8009EA40)
    addiu $s1, $s1, %lo(D_8009EA40)
1:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    lbu $v1, 0xE($v0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 7f
     sll $v0, $v1, 2
    addu $v0, $v0, $s1
    lw $v0, 0x0($v0)
    jr $v0
     nop
2:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    sb $zero, 0x10($v0)
    lui $a0, %hi(task_now)
    lw $a0, %lo(task_now)($a0)
    lw $v0, 0x20($a0)
    jalr $v0
     addiu $a0, $a0, 0x28
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    lbu $v0, 0x10($v1)
    beq $v0, $zero, 7f
     nop
    lbu $v0, 0xE($v1)
    beq $v0, $s0, 2b
     nop
    j 7f
     nop
    lui $a0, %hi(task_now)
    lw $a0, %lo(task_now)($a0)
    lw $v0, 0x24($a0)
    beq $v0, $zero, 3f
     nop
    jalr $v0
     addiu $a0, $a0, 0x28
3:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    lw $v1, 0x0($v0)
    bne $v1, $zero, 4f
     nop
    lui $v1, %hi(scene_now)
    lw $v1, %lo(scene_now)($v1)
    lw $v0, 0x4($v0)
    j 5f
     sw $v0, 0x30($v1)
4:
    lw $v0, 0x4($v0)
    sw $v0, 0x4($v1)
5:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    lw $v1, 0x4($v0)
    beq $v1, $zero, 6f
     nop
    lw $v0, 0x0($v0)
    sw $v0, 0x0($v1)
6:
    lui $a0, %hi(scene_now)
    lw $a0, %lo(scene_now)($a0)
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    lw $v0, 0x34($a0)
    sw $v0, 0x8($v1)
    sw $v1, 0x34($a0)
    lbu $v1, 0xC($v1)
    sll $v1, $v1, 1
    addu $v1, $v1, $a0
    lhu $v0, 0x38($v1)
    addiu $v0, $v0, 0x1
    j 7f
     sh $v0, 0x38($v1)
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    jal BlockIsLoading
     lw $a0, 0x1C($v0)
    bne $v0, $zero, 7f
     nop
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    j 7f
     sb $s0, 0xE($v0)
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    jal BlockIsLoading
     lw $a0, 0x1C($v0)
    bne $v0, $zero, 7f
     li $v0, 0x2
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    sb $v0, 0xE($v1)
7:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    lw $v0, 0x4($v0)
    lui $at, %hi(task_now)
    bne $v0, $zero, 1b
     sw $v0, %lo(task_now)($at)
8:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80069CC0 TaskSetStep
# WHAT IT DOES: Changes what the running task does from the next frame on.
# HOW: Sets its update.
# Entry: the routine. Exit: nothing.
.section .text.TaskSetStep, "ax", @progbits
.globl TaskSetStep
TaskSetStep:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    jr $ra
     sw $a0, 0x20($v0)

# @routine 80069CD0 TaskRunStep
# WHAT IT DOES: Changes what the running task does and runs that in this frame too.
# HOW: Sets its update and asks for another run.
# Entry: the routine. Exit: nothing.
.section .text.TaskRunStep, "ax", @progbits
.globl TaskRunStep
TaskRunStep:
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    li $v0, 0x1
    sw $a0, 0x20($v1)
    jr $ra
     sb $v0, 0x10($v1)

# @routine 80069CE8 TaskSetEnd
# WHAT IT DOES: Sets what is called when the running task has ended.
# HOW: Stores the routine with the task.
# Entry: the routine. Exit: nothing.
.section .text.TaskSetEnd, "ax", @progbits
.globl TaskSetEnd
TaskSetEnd:
    lui $v0, %hi(task_now)
    lw $v0, %lo(task_now)($v0)
    jr $ra
     sw $a0, 0x24($v0)

# @routine 80069CF8 TaskEnd
# WHAT IT DOES: Ends the running task.
# HOW: Marks it; one that waits for a load ends when that is there.
# Entry: nothing. Exit: nothing.
.section .text.TaskEnd, "ax", @progbits
.globl TaskEnd
TaskEnd:
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    lbu $v0, 0xE($v1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 1f
     li $v0, 0x4
    li $v0, 0x2
1:
    jr $ra
     sb $v0, 0xE($v1)

# @routine 80069D20 TaskAnyLeft
# WHAT IT DOES: Tells whether the running scene has any task left.
# HOW: Looks at its list.
# Entry: nothing. Exit: 1 or 0.
.section .text.TaskAnyLeft, "ax", @progbits
.globl TaskAnyLeft
TaskAnyLeft:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v0, 0x30($v0)
    jr $ra
     sltu $v0, $zero, $v0

# @routine 80069D34 TaskEndAll
# WHAT IT DOES: Ends every task of the running scene.
# HOW: Marks each as TaskEnd does.
# Entry: nothing. Exit: nothing.
.section .text.TaskEndAll, "ax", @progbits
.globl TaskEndAll
TaskEndAll:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v1, 0x30($v0)
    beq $v1, $zero, 3f
     nop
    li $a1, 0x4
    li $a0, 0x2
1:
    lbu $v0, 0xE($v1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    beql $v0, $zero, 2f
     sb $a0, 0xE($v1)
    sb $a1, 0xE($v1)
2:
    lw $v1, 0x4($v1)
    bne $v1, $zero, 1b
     nop
3:
    jr $ra
     nop

# @routine 80069D7C TaskEndKind
# WHAT IT DOES: Ends every task of one kind in the running scene.
# HOW: Marks each as TaskEnd does.
# Entry: the kind. Exit: nothing.
.section .text.TaskEndKind, "ax", @progbits
.globl TaskEndKind
TaskEndKind:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v1, 0x30($v0)
    beq $v1, $zero, 3f
     nop
    andi $a0, $a0, 0xFF
    li $a2, 0x4
    li $a1, 0x2
1:
    lbu $v0, 0xC($v1)
    bne $v0, $a0, 2f
     nop
    lbu $v0, 0xE($v1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    beql $v0, $zero, 2f
     sb $a1, 0xE($v1)
    sb $a2, 0xE($v1)
2:
    lw $v1, 0x4($v1)
    bne $v1, $zero, 1b
     nop
3:
    jr $ra
     nop

# @routine 80069DD4 TaskEndKindId
# WHAT IT DOES: Ends the tasks of one kind and id in the running scene.
# HOW: Marks each as TaskEnd does.
# Entry: the kind, the id. Exit: nothing.
.section .text.TaskEndKindId, "ax", @progbits
.globl TaskEndKindId
TaskEndKindId:
    lui $v0, %hi(scene_now)
    lw $v0, %lo(scene_now)($v0)
    lw $v1, 0x30($v0)
    beq $v1, $zero, 3f
     nop
    andi $a0, $a0, 0xFF
    andi $a1, $a1, 0xFF
    li $a3, 0x4
    li $a2, 0x2
1:
    lbu $v0, 0xC($v1)
    bne $v0, $a0, 2f
     nop
    lbu $v0, 0xD($v1)
    bne $v0, $a1, 2f
     nop
    lbu $v0, 0xE($v1)
    addiu $v0, $v0, -0x3
    sltiu $v0, $v0, 0x2
    beql $v0, $zero, 2f
     sb $a2, 0xE($v1)
    sb $a3, 0xE($v1)
2:
    lw $v1, 0x4($v1)
    bne $v1, $zero, 1b
     nop
3:
    jr $ra
     nop

# @routine 8006A1C0 TaskGetBlock
# WHAT IT DOES: Gives the running task a block of memory.
# HOW: Allocates it and notes that the task holds one.
# Entry: its size. Exit: the block.
.section .text.TaskGetBlock, "ax", @progbits
.globl TaskGetBlock
TaskGetBlock:
    addiu $sp, $sp, -0x20
    addu $a1, $a0, $zero
    addu $a0, $zero, $zero
    sw $ra, 0x18($sp)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $v1, %hi(task_now)
    lw $v1, %lo(task_now)($v1)
    beq $v1, $zero, 1f
     addu $a0, $v0, $zero
    li $v0, 0x1
    sb $v0, 0x11($v1)
1:
    lw $ra, 0x18($sp)
    addu $v0, $a0, $zero
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006A200 BlockFree
# WHAT IT DOES: Gives a block of memory back.
# HOW: Hands it on.
# Entry: the block, or NULL. Exit: NULL, to be stored in its place.
.section .text.BlockFree, "ax", @progbits
.globl BlockFree
BlockFree:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal BlockRelease
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
