# A cutscene's second group of commands for the screen: a wipe that closes on
# an actor, and waiting while an actor speaks.

.set noreorder
.set noat
.set nomacro

# @routine 860B2800 CutsceneSys2WipeSetup
# WHAT IT DOES: Readies a new SYS2 WIPE event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSys2WipeSetup, "ax", @progbits
.globl CutsceneSys2WipeSetup
CutsceneSys2WipeSetup:
    jr $ra
     nop

# @routine 860B2808 CutsceneSys2WipeEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS2 WIPE event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSys2WipeEdit, "ax", @progbits
.globl CutsceneSys2WipeEdit
CutsceneSys2WipeEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2810 CutsceneSys2WipeStart
# WHAT IT DOES: Starts a wipe that opens or closes round an actor.
# HOW: The middle is the actor's place, moved by the settings in steps of 0.2.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneSys2WipeStart, "ax", @progbits
.globl CutsceneSys2WipeStart
CutsceneSys2WipeStart:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a1, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    addu $v0, $s0, $v0
    sw $ra, 0x28($sp)
    sw $s1, 0x24($sp)
    lw $a1, 0x70($v0)
    sw $a1, 0x10($sp)
    lw $a2, 0x74($v0)
    sw $a2, 0x14($sp)
    lw $v0, 0x78($v0)
    addu $s1, $a0, $zero
    sw $v0, 0x18($sp)
    lh $a0, 0x4($s1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v1, $v0, 4
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v1, $v0, 10
    subu $v1, $v1, $v0
    addu $a1, $a1, $v1
    sw $a1, 0x10($sp)
    lh $a1, 0x6($s1)
    addiu $s0, $s0, 0xFF8
    addu $a0, $s0, $zero
    sll $v0, $a1, 1
    addu $v0, $v0, $a1
    sll $v1, $v0, 4
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    sll $v1, $v0, 10
    subu $v1, $v1, $v0
    addu $a2, $a2, $v1
    jal IrisTurnOn
     sw $a2, 0x14($sp)
    lh $a1, 0x0($s1)
    lui $v0, 0x51EB                      # 0x51EB851F
    ori $v0, $v0, 0x851F
    sll $a1, $a1, 16
    mult $a1, $v0
    addu $a0, $s0, $zero
    lh $a2, 0x2($s1)
    sra $a1, $a1, 31
    mfhi $a3
    sra $v0, $a3, 5
    nop
    jal IrisSizeTo
     subu $a1, $v0, $a1
    lh $a2, 0x2($s1)
    addu $a0, $s0, $zero
    jal IrisMoveTo
     addiu $a1, $sp, 0x10
    lb $a1, 0x9($s1)
    jal IrisSetShape
     addu $a0, $s0, $zero
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 860B292C CutsceneSys2WipeLast
# WHAT IT DOES: The fifth routine of the SYS2 WIPE command of a cutscene: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSys2WipeLast, "ax", @progbits
.globl CutsceneSys2WipeLast
CutsceneSys2WipeLast:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2934 CutsceneSys2WaitSetup
# WHAT IT DOES: Readies a new SYS2 WAIT event of a cutscene: there is nothing to ready.
# HOW: Empty.
# Entry: the event, the player, neither used. Exit: nothing.
.section .text.CutsceneSys2WaitSetup, "ax", @progbits
.globl CutsceneSys2WaitSetup
CutsceneSys2WaitSetup:
    jr $ra
     nop

# @routine 860B293C CutsceneSys2WaitEdit
# WHAT IT DOES: Would let a cutscene's editor change a SYS2 WAIT event: left empty.
# HOW: Returns 0.
# Entry: nothing it uses. Exit: 0.
.section .text.CutsceneSys2WaitEdit, "ax", @progbits
.globl CutsceneSys2WaitEdit
CutsceneSys2WaitEdit:
    jr $ra
     addu $v0, $zero, $zero

# @routine 860B2944 CutsceneSys2WaitStart
# WHAT IT DOES: Stops a cutscene until a task that belongs to an actor lets it go on.
# HOW: Marks the player as waiting and makes the task; without one the mark is taken back.
# Entry: the event, the player, the track. Exit: nothing.
.section .text.CutsceneSys2WaitStart, "ax", @progbits
.globl CutsceneSys2WaitStart
CutsceneSys2WaitStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    addu $a0, $s0, $zero
    sll $a2, $a2, 24
    sra $a2, $a2, 24
    sll $v0, $a2, 4
    subu $v0, $v0, $a2
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    sll $v0, $v0, 2
    addiu $v0, $v0, 0xA8
    sw $s2, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal CutscenePlayerWait
     addu $s2, $s0, $v0
    lui $a0, %hi(BalloonSetUp)
    addiu $a0, $a0, %lo(BalloonSetUp)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    addu $v1, $v0, $zero
    beql $v1, $zero, 1f
     sb $zero, 0xFF7($s0)
    sw $s0, 0x0($v1)
    lw $v0, 0x48($s2)
    sw $v0, 0x4($v1)
    lhu $v0, 0x2($s1)
    sh $v0, 0x10($v1)
    lhu $v0, 0x4($s1)
    sh $v0, 0x12($v1)
    lhu $v0, 0x0($s1)
    sh $v0, 0x86($v1)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
