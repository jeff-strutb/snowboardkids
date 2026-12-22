# The credits: the names roll by while every rider and shopkeeper walks past
# behind them.

.set noreorder
.set noat
.set nomacro

# @routine 80003E40 CreditsLight
# WHAT IT DOES: Lights the view the credits' walkers are in.
# HOW: A warm light, two weaker ones without colour and a bluish ambient light.
# Entry: the credits. Exit: nothing.
.section .text.CreditsLight, "ax", @progbits
.globl CreditsLight
CreditsLight:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    li $v1, 0x7F
    li $v0, 0xE0
    li $a0, 0xA0
    sw $ra, 0x10($sp)
    sb $v0, 0xE44($a3)
    sb $v0, 0xE45($a3)
    li $v0, 0x32
    sb $v0, 0xE4C($a3)
    sb $v0, 0xE4D($a3)
    sb $v0, 0xE4E($a3)
    li $v0, -0x7F
    sb $v0, 0xE58($a3)
    li $v0, 0x65
    sb $v0, 0xE54($a3)
    sb $v0, 0xE55($a3)
    sb $v0, 0xE56($a3)
    li $v0, 0x80
    sb $v0, 0xE5C($a3)
    li $v0, 0x90
    sb $a0, 0xE46($a3)
    sb $a0, 0xE5E($a3)
    lhu $a0, 0x842($a3)
    li $a1, 0x3
    addiu $a2, $a3, 0xE44
    sb $zero, 0xE48($a3)
    sb $v1, 0xE49($a3)
    sb $v1, 0xE4A($a3)
    sb $v1, 0xE50($a3)
    sb $v1, 0xE51($a3)
    sb $zero, 0xE52($a3)
    sb $v1, 0xE59($a3)
    sb $zero, 0xE5A($a3)
    sb $v0, 0xE5D($a3)
    jal ViewGroupSetLights
     addiu $a3, $a3, 0xE5C
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003EE0 CreditsSetUp
# WHAT IT DOES: Sets the credits up.
# HOW: Loads their code, overlay C, their letters and six pictures, makes five views of the whole screen, the last with depth, and starts the song.
# Entry: nothing. Exit: nothing.
.section .text.CreditsSetUp, "ax", @progbits
.globl CreditsSetUp
CreditsSetUp:
    addiu $sp, $sp, -0x78
    sw $ra, 0x6C($sp)
    sw $fp, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    sdc1 $f20, 0x70($sp)
    jal SceneGetMemory
     li $a0, 0xE68
    lui $a0, 0x1E                        # 0x001E0000
    addiu $a0, $a0, -0x3DA0
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x2E90
    lui $a2, %hi(CreditsEndPicturesStart)
    addiu $a2, $a2, %lo(CreditsEndPicturesStart)
    lui $a3, %hi(CreditsEndPicturesStart)
    addiu $a3, $a3, %lo(CreditsEndPicturesStart)
    lui $v1, %hi(staff_roll_cues)
    addiu $v1, $v1, %lo(staff_roll_cues)
    sw $v1, 0x10($sp)
    lui $v1, %hi(staff_roll_cues)
    addiu $v1, $v1, %lo(staff_roll_cues)
    sw $v1, 0x14($sp)
    lui $v1, %hi(credits_data_end)
    addiu $v1, $v1, %lo(credits_data_end)
    sw $v1, 0x18($sp)
    lui $v1, %hi(credits_data_end)
    addiu $v1, $v1, %lo(credits_data_end)
    sw $v1, 0x1C($sp)
    lui $v1, %hi(credits_data_end)
    addiu $v1, $v1, %lo(credits_data_end)
    addu $fp, $v0, $zero
    jal RomLoadOverlay
     sw $v1, 0x20($sp)
    li $a0, 0x40
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    li $a0, 0x1
    li $v0, -0x90
    sh $v0, 0x940($fp)
    li $v0, 0x68
    sh $v0, 0x942($fp)
    addiu $v0, $fp, 0x94C
    sh $zero, 0xE40($fp)
    sh $zero, 0xE42($fp)
    sb $zero, 0x0($fp)
    sh $zero, 0x2($fp)
    sh $zero, 0x944($fp)
    sw $v0, 0x948($fp)
    jal LettersLoad
     sb $zero, 0x94C($fp)
    li $a0, 0x1
    jal MessageFileLoad
     sw $v0, 0x960($fp)
    li $a0, 0x3
    jal MessageFileLoad
     sw $v0, 0x964($fp)
    lui $a0, 0x68                        # 0x00680000
    addiu $a0, $a0, -0x17A0
    lui $a1, 0x68                        # 0x00680000
    addiu $a1, $a1, -0x480
    li $a2, 0x2448
    jal LoadPacked
     sw $v0, 0x968($fp)
    lui $a0, 0x4A                        # 0x004A0000
    addiu $a0, $a0, -0x45E0
    lui $a1, 0x4A                        # 0x004A0000
    addiu $a1, $a1, -0x43C0
    li $a2, 0x2B0
    jal LoadPacked
     sw $v0, 0xDEC($fp)
    addu $s2, $zero, $zero
    addu $s1, $fp, $zero
    addu $s0, $zero, $zero
    sw $v0, 0x95C($fp)
1:
    lui $a0, %hi(credits_picture_files)
    addu $a0, $a0, $s0
    lw $a0, %lo(credits_picture_files)($a0)
    lui $a1, %hi(credits_picture_files+0x4)
    addu $a1, $a1, $s0
    lw $a1, %lo(credits_picture_files+0x4)($a1)
    lui $a2, %hi(credits_picture_files+0x8)
    addu $a2, $a2, $s0
    lw $a2, %lo(credits_picture_files+0x8)($a2)
    addiu $s0, $s0, 0xC
    jal LoadPacked
     addiu $s2, $s2, 0x1
    sw $v0, 0x9B8($s1)
    slti $v0, $s2, 0x6
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x4
    addiu $s7, $fp, 0x8
    addu $a0, $s7, $zero
    addu $a1, $zero, $zero
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f20
    addu $a2, $zero, $zero
    li $a3, 0xB
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s7, $zero
    addu $a0, $s7, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $s4, -0x78
    li $s3, 0x9F
    li $s2, 0x77
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addu $a0, $s7, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addiu $s6, $fp, 0x1E0
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    li $a2, 0x1
    li $a3, 0xC
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s6, $zero
    addu $a0, $s6, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addiu $s5, $fp, 0x3B8
    addu $a0, $s5, $zero
    addu $a1, $zero, $zero
    li $a2, 0x2
    li $a3, 0xB
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s5, $zero
    addu $a0, $s5, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s5, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addiu $s1, $fp, 0x590
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    li $a2, 0x3
    li $a3, 0xB
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addu $a0, $s1, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addiu $s0, $fp, 0x768
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0x4
    li $a3, 0xD
    li $v0, 0x1
    jal ViewAdd
     sw $v0, 0x10($sp)
    mfc1 $a1, $f20
    addu $a0, $s0, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addu $a0, $s0, $zero
    jal ViewSetGroup
     li $a1, 0x1
    lui $a1, 0x4220                      # 0x42200000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f0
    addu $a0, $s0, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    addiu $a0, $sp, 0x28
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x140                       # 0x01400000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0x842($fp)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x28
    addu $a0, $s7, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s7, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s6, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s5, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    li $a0, 0xB
    li $a1, 0x80
    jal SongPlaySwelling
     addu $a2, $zero, $zero
    jal CreditsLight
     addu $a0, $fp, $zero
    lui $a0, %hi(CreditsRun)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CreditsRun)
    lw $ra, 0x6C($sp)
    lw $fp, 0x68($sp)
    lw $s7, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    ldc1 $f20, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 80004368 CreditsRun
# WHAT IT DOES: Runs the credits until their last frame.
# HOW: Starts the parts of overlay C at first and steps them. At the last frame, which it stores once more, sound and all views go dark.
# Entry: nothing. Exit: nothing.
.section .text.CreditsRun, "ax", @progbits
.globl CreditsRun
CreditsRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lh $v1, 0x2($s0)
    li $v0, 0x1C98
    bne $v1, $v0, 1f
     li $v0, 0x1C98
    sh $v0, 0x2($s0)
    jal SongFadeOut
     li $a0, 0x4
    addiu $a0, $s0, 0x8
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x1E
    addiu $a0, $s0, 0x1E0
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x1E
    addiu $a0, $s0, 0x3B8
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x1E
    addiu $a0, $s0, 0x590
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x1E
    addiu $a0, $s0, 0x768
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x1E
    lui $a0, %hi(CreditsFadeOut)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CreditsFadeOut)
1:
    lb $v0, 0x0($s0)
    bne $v0, $zero, 2f
     nop
    jal CreditsSongStart
     addu $a0, $s0, $zero
    jal StaffRollInit
     addu $a0, $s0, $zero
    jal CreditsEndPicturesStart
     addu $a0, $s0, $zero
    li $v0, 0x1
    sb $v0, 0x0($s0)
2:
    jal StaffRollUpdate
     addu $a0, $s0, $zero
    jal CreditsEndPicturesUpdate
     addu $a0, $s0, $zero
    jal CreditsSendWalker
     addu $a0, $s0, $zero
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x2($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80004454 CreditsFadeOut
# WHAT IT DOES: Runs the credits while they go dark and ends them.
# HOW: 32 frames after the last one it takes the views away and frees every file.
# Entry: nothing. Exit: nothing.
.section .text.CreditsFadeOut, "ax", @progbits
.globl CreditsFadeOut
CreditsFadeOut:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lh $v1, 0x2($s0)
    li $v0, 0x1CB8
    bne $v1, $v0, 2f
     nop
    jal ViewRemove
     addiu $a0, $s0, 0x768
    jal ViewRemove
     addiu $a0, $s0, 0x590
    jal ViewRemove
     addiu $a0, $s0, 0x3B8
    jal ViewRemove
     addiu $a0, $s0, 0x1E0
    jal ViewRemove
     addiu $a0, $s0, 0x8
    lw $a0, 0x95C($s0)
    jal BlockFree
     addu $s1, $zero, $zero
    lw $a0, 0x968($s0)
    jal BlockFree
     sw $v0, 0x95C($s0)
    lw $a0, 0x964($s0)
    jal BlockFree
     sw $v0, 0x968($s0)
    lw $a0, 0x960($s0)
    jal BlockFree
     sw $v0, 0x964($s0)
    lw $a0, 0xDEC($s0)
    jal BlockFree
     sw $v0, 0x960($s0)
    sw $v0, 0xDEC($s0)
1:
    lw $a0, 0x9B8($s0)
    jal BlockFree
     addiu $s1, $s1, 0x1
    sw $v0, 0x9B8($s0)
    slti $v0, $s1, 0x6
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x4
    lui $a0, %hi(CreditsOver)
    jal SceneEnd
     addiu $a0, $a0, %lo(CreditsOver)
    j 3f
     nop
2:
    jal StaffRollUpdate
     addu $a0, $s0, $zero
    jal CreditsEndPicturesUpdate
     addu $a0, $s0, $zero
    jal CreditsSendWalker
     addu $a0, $s0, $zero
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x2($s0)
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000454C CreditsOver
# WHAT IT DOES: Tells the scene that asked for the credits that they are over.
# HOW: Gives it the result 1; asks for its own memory without using it.
# Entry: nothing. Exit: nothing.
.section .text.CreditsOver, "ax", @progbits
.globl CreditsOver
CreditsOver:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80004570 CreditsSendWalker
# WHAT IT DOES: Sends the next one walking past, every 61 frames.
# HOW: Between frame 300 and 0x1842. After the last one the first comes again in the next clothing.
# Entry: the credits. Exit: nothing.
.section .text.CreditsSendWalker, "ax", @progbits
.globl CreditsSendWalker
CreditsSendWalker:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $a0, 0x2($s0)
    addiu $v0, $a0, -0x12C
    sltiu $v0, $v0, 0x1717
    bne $v0, $zero, 1f
     sll $v0, $a0, 16
    li $v0, 0x12C
    j 5f
     sh $v0, 0xE60($s0)
1:
    lh $v1, 0xE60($s0)
    sra $v0, $v0, 16
    bne $v0, $v1, 5f
     nop
    lh $v0, 0xE40($s0)
    lui $v1, %hi(credits_walker_count)
    lh $v1, %lo(credits_walker_count)($v1)
    slt $v0, $v0, $v1
    bne $v0, $zero, 3f
     nop
    lh $a0, 0xE42($s0)
    sh $zero, 0xE40($s0)
    addiu $v1, $a0, 0x1
    bgez $v1, 2f
     addu $v0, $v1, $zero
    addiu $v0, $a0, 0x4
2:
    sra $v0, $v0, 2
    sll $v0, $v0, 2
    subu $v0, $v1, $v0
    sh $v0, 0xE42($s0)
3:
    lui $a0, %hi(CreditsWalkerStart)
    addiu $a0, $a0, %lo(CreditsWalkerStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $v1, $v0, $zero
    beq $v1, $zero, 4f
     nop
    lhu $v0, 0xE40($s0)
    sh $v0, 0x6($v1)
    lhu $v0, 0xE42($s0)
    sh $v0, 0x8($v1)
4:
    lhu $v0, 0xE40($s0)
    lhu $v1, 0x2($s0)
    addiu $v0, $v0, 0x1
    addiu $v1, $v1, 0x3D
    sh $v0, 0xE40($s0)
    sh $v1, 0xE60($s0)
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000464C CreditsWalkerStart
# WHAT IT DOES: Starts one who walks past.
# HOW: Makes the actor the table names, turned, sized and raised as it says, at the side of the screen, and sets the view's eye.
# Entry: the task. Exit: nothing.
.section .text.CreditsWalkerStart, "ax", @progbits
.globl CreditsWalkerStart
CreditsWalkerStart:
    addiu $sp, $sp, -0x50
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal SceneMemory
     sw $s1, 0x44($sp)
    lh $s1, 0x6($s0)
    li $a0, 0x160
    addu $s2, $v0, $zero
    lui $v0, %hi(credits_walkers)
    addiu $v0, $v0, %lo(credits_walkers)
    sh $zero, 0xA($s0)
    sh $zero, 0x4($s0)
    sll $s1, $s1, 4
    jal TaskGetBlock
     addu $s1, $s1, $v0
    sw $v0, 0x0($s0)
    lh $a1, 0x0($s1)
    lb $a3, 0x9($s0)
    li $v0, -0x1
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    sw $v0, 0x18($sp)
    lw $a0, 0x0($s0)
    jal ActorOpen
     addiu $a2, $s2, 0x768
    lw $a0, 0x0($s0)
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     addiu $a0, $a0, 0x18
    lw $a0, 0x0($s0)
    lhu $a1, 0x6($s1)
    jal TurnY
     addiu $a0, $a0, 0x18
    lw $a0, 0x0($s0)
    lh $a1, 0xA($s1)
    addiu $a0, $a0, 0x18
    addu $a2, $a1, $zero
    jal TurnScale
     addu $a3, $a1, $zero
    lw $v1, 0x0($s0)
    lui $v0, %hi(credits_walk_edge)
    lw $v0, %lo(credits_walk_edge)($v0)
    sw $v0, 0x2C($v1)
    lw $a0, 0x0($s0)
    lw $v1, 0xC($s1)
    lw $v0, 0x30($a0)
    addu $v0, $v0, $v1
    sw $v0, 0x30($a0)
    lw $a0, 0x0($s0)
    jal ActorSetSignal
     lb $a1, 0x5($s1)
    lui $a1, %hi(credits_eye_x)
    lw $a1, %lo(credits_eye_x)($a1)
    lui $a2, %hi(credits_eye_y)
    lw $a2, %lo(credits_eye_y)($a2)
    lui $a3, %hi(credits_eye_z)
    lw $a3, %lo(credits_eye_z)($a3)
    lui $v0, %hi(credits_eye_up_y+0x2)
    lh $v0, %lo(credits_eye_up_y+0x2)($v0)
    lui $v1, %hi(credits_eye_up_z+0x2)
    lh $v1, %lo(credits_eye_up_z+0x2)($v1)
    addiu $a0, $sp, 0x20
    sw $zero, 0x10($sp)
    sw $v0, 0x14($sp)
    jal XformOrbit
     sw $v1, 0x18($sp)
    lhu $a0, 0x842($s2)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    lui $a0, %hi(CreditsWalkerEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(CreditsWalkerEnd)
    lui $a0, %hi(CreditsWalkerUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CreditsWalkerUpdate)
    lw $ra, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 800047A0 CreditsWalkerUpdate
# WHAT IT DOES: Moves one who walks past and draws it, until it is off the other side.
# HOW: State 0 starts its motion. The UFO's own task is told two things more, 3 and then 8 in each frame. Asks for the credits' memory without using it.
# Entry: the task. Exit: nothing.
.section .text.CreditsWalkerUpdate, "ax", @progbits
.globl CreditsWalkerUpdate
CreditsWalkerUpdate:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $v0, 0x6($s0)
    lui $v1, %hi(credits_walkers)
    addiu $v1, $v1, %lo(credits_walkers)
    lh $a0, 0x4($s0)
    sll $v0, $v0, 4
    addu $v1, $v0, $v1
    li $v0, 0x1
    beq $a0, $v0, 3f
     slti $v0, $a0, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $a0, $zero, 2f
     nop
    j 6f
     nop
1:
    beq $a0, $v0, 4f
     li $v0, 0x73
    j 6f
     nop
2:
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x2($v1)
    li $v0, 0x1
    j 6f
     sh $v0, 0x4($s0)
3:
    lh $v1, 0x0($v1)
    li $v0, 0x73
    bne $v1, $v0, 5f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetSignal
     li $a1, 0x3
    li $v0, 0x2
    j 5f
     sh $v0, 0x4($s0)
4:
    lh $v1, 0x0($v1)
    bne $v1, $v0, 5f
     nop
    lw $a0, 0x0($s0)
    jal ActorSetSignal
     li $a1, 0x8
5:
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
6:
    lw $a0, 0x0($s0)
    lui $v1, %hi(credits_walk_step)
    lw $v1, %lo(credits_walk_step)($v1)
    lw $v0, 0x2C($a0)
    subu $v0, $v0, $v1
    sw $v0, 0x2C($a0)
    lw $a0, 0x0($s0)
    lui $v0, %hi(credits_walk_edge)
    lw $v0, %lo(credits_walk_edge)($v0)
    lw $v1, 0x2C($a0)
    subu $v0, $zero, $v0
    slt $v1, $v1, $v0
    beq $v1, $zero, 7f
     nop
    jal ActorClose
     nop
    li $v0, 0x1
    jal TaskEnd
     sh $v0, 0xA($s0)
    j 8f
     nop
7:
    jal ActorDraw
     nop
8:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800048D0 CreditsWalkerEnd
# WHAT IT DOES: Gives back the memory of one who walked past.
# HOW: Frees what the actor holds, unless that was done, and the actor. Asks for the credits' memory without using it.
# Entry: the task. Exit: nothing.
.section .text.CreditsWalkerEnd, "ax", @progbits
.globl CreditsWalkerEnd
CreditsWalkerEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lh $v0, 0xA($s0)
    bne $v0, $zero, 1f
     nop
    jal ActorClose
     lw $a0, 0x0($s0)
1:
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
