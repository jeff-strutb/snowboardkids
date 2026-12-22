# The first scene: gets ready what every later scene uses, then makes way for the next.

.set noreorder
.set noat
.set nomacro

# @routine 80067FB0 FirstSceneStart
# WHAT IT DOES: The first scene's start: loads the race's counters and the small letters.
# HOW: Copies the overlay in, which stays for good, and asks for the letters' file.
# Entry: nothing. Exit: nothing.
.section .text.FirstSceneStart, "ax", @progbits
.globl FirstSceneStart
FirstSceneStart:
    addiu $sp, $sp, -0x30
    li $a0, 0x4
    sw $ra, 0x2C($sp)
    jal SceneGetMemory
     sw $s0, 0x28($sp)
    lui $a0, 0xA                         # 0x000A0000
    addiu $a0, $a0, -0x210
    lui $a1, 0xA                         # 0x000A0000
    addiu $a1, $a1, -0x90
    lui $a2, %hi(RandomRestart)
    addiu $a2, $a2, %lo(RandomRestart)
    lui $v1, %hi(random_table)
    addiu $v1, $v1, %lo(random_table)
    sw $v1, 0x10($sp)
    lui $v1, %hi(random_table)
    addiu $v1, $v1, %lo(random_table)
    sw $v1, 0x14($sp)
    lui $v1, %hi(random_place)
    addiu $v1, $v1, %lo(random_place)
    sw $v1, 0x18($sp)
    lui $v1, %hi(random_place)
    addiu $v1, $v1, %lo(random_place)
    sw $v1, 0x1C($sp)
    lui $v1, %hi(RiderSetState)
    addiu $v1, $v1, %lo(RiderSetState)
    addu $s0, $v0, $zero
    lui $a3, %hi(RandomRestart)
    addiu $a3, $a3, %lo(RandomRestart)
    jal RomLoadOverlay
     sw $v1, 0x20($sp)
    lui $a0, 0x21                        # 0x00210000
    addiu $a0, $a0, 0x5D70
    lui $a1, 0x21                        # 0x00210000
    addiu $a1, $a1, 0x6290
    jal LoadPacked
     li $a2, 0x918
    lui $a0, %hi(FirstSceneReady)
    addiu $a0, $a0, %lo(FirstSceneReady)
    jal SceneSetStep
     sw $v0, 0x0($s0)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80068060 FirstSceneReady
# WHAT IT DOES: The first scene once the letters are there: hands them on and ends.
# HOW: The scene does not run while it waits for a load. The letters are never given back.
# Entry: nothing. Exit: nothing.
.section .text.FirstSceneReady, "ax", @progbits
.globl FirstSceneReady
FirstSceneReady:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    jal SmallLettersSet
     lw $a0, 0x0($v0)
    lui $a0, %hi(FirstSceneNext)
    jal SceneEnd
     addiu $a0, $a0, %lo(FirstSceneNext)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80068090 FirstSceneEndOnResult
# WHAT IT DOES: Ends the scene once a child scene has left a result. Nothing is known to reach it.
# HOW: Takes the result and looks whether it is 0.
# Entry: nothing. Exit: nothing.
.section .text.FirstSceneEndOnResult, "ax", @progbits
.globl FirstSceneEndOnResult
FirstSceneEndOnResult:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(FirstSceneNext)
    jal SceneEnd
     addiu $a0, $a0, %lo(FirstSceneNext)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800680C4 FirstSceneNext
# WHAT IT DOES: Starts the scene that follows the first one.
# HOW: Makes it when the first one is gone.
# Entry: nothing. Exit: nothing.
.section .text.FirstSceneNext, "ax", @progbits
.globl FirstSceneNext
FirstSceneNext:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(FrontFlowStart)
    addiu $a0, $a0, %lo(FrontFlowStart)
    jal SceneStart
     li $a1, 0xC8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
