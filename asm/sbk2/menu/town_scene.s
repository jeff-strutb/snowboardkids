# The town between the races: its scene, from the load to the leaving through
# a door.

.set noreorder
.set noat
.set nomacro

# @routine 80016EA0 TownStart
# WHAT IT DOES: Makes the town.
# HOW: Two cameras, the tasks of the walker, his figure, the camera, the scenery, the people and the doors, and the files.
# Entry: nothing. Exit: nothing.
.section .text.TownStart, "ax", @progbits
.globl TownStart
TownStart:
    addiu $sp, $sp, -0x50
    li $a0, 0x430
    sw $ra, 0x48($sp)
    sw $s1, 0x44($sp)
    jal SceneGetMemory
     sw $s0, 0x40($sp)
    li $a0, 0x4
    jal SongPlay
     addu $s0, $v0, $zero
    li $v0, 0x63
    sh $zero, 0x3E8($s0)
    sb $zero, 0x428($s0)
    sb $zero, 0x427($s0)
    sb $v0, 0x429($s0)
    sb $zero, 0x425($s0)
    sb $zero, 0x424($s0)
    sb $zero, 0x42E($s0)
    sw $zero, 0x3D0($s0)
    sw $zero, 0x3D4($s0)
    sw $zero, 0x3D8($s0)
    sb $zero, 0x42A($s0)
    lui $t0, %hi(walker_radius)
    lhu $t0, %lo(walker_radius)($t0)
    lui $a0, 0x6666                      # 0x66666667
    ori $a0, $a0, 0x6667
    sll $v1, $t0, 16
    sra $v0, $v1, 16
    mult $v0, $a0
    li $a1, 0xA
    li $a2, 0x14
    addu $a3, $zero, $zero
    addu $s1, $zero, $zero
    li $a0, 0x30
    li $v0, 0xFF
    sra $v1, $v1, 31
    sb $v0, 0x403($s0)
    mfhi $t1
    sra $v0, $t1, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 16
    sra $v0, $v0, 15
    subu $t0, $t0, $v0
    sh $t0, 0x3FE($s0)
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0xA
    jal MenuViewFullScreen
     addu $a3, $zero, $zero
    addiu $a0, $s0, 0x1D8
    li $a1, 0x8
    li $a2, 0xF
    jal MenuViewFullScreen
     li $a3, 0x1
    lui $a0, %hi(TownWalkWait)
    addiu $a0, $a0, %lo(TownWalkWait)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(TownFigureStart)
    addiu $a0, $a0, %lo(TownFigureStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lui $a0, %hi(TownPeopleInit)
    addiu $a0, $a0, %lo(TownPeopleInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lui $a0, %hi(TownFarModelStart)
    addiu $a0, $a0, %lo(TownFarModelStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5C
    lui $a0, %hi(TownPlaceStart)
    addiu $a0, $a0, %lo(TownPlaceStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5D
    lui $a0, %hi(TownCameraStart)
    addiu $a0, $a0, %lo(TownCameraStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x62
1:
    lui $a0, %hi(TownDoorStart)
    addiu $a0, $a0, %lo(TownDoorStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    sb $s1, 0x0($v0)
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x6
    bne $v0, $zero, 1b
     addu $a1, $zero, $zero
    lui $a0, %hi(PhoneBoxStart)
    addiu $a0, $a0, %lo(PhoneBoxStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    lui $a0, %hi(ClockTowerStart)
    addiu $a0, $a0, %lo(ClockTowerStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    lui $a0, %hi(TownExitWatchInit)
    addiu $a0, $a0, %lo(TownExitWatchInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    lui $a0, %hi(DoorSignsInit)
    addiu $a0, $a0, %lo(DoorSignsInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x6BC0
    lui $a1, 0x42                        # 0x00420000
    jal LoadPlain
     addiu $a1, $a1, -0x6920
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x5770
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x4ED0
    li $a2, 0x3108
    jal LoadPacked
     sw $v0, 0x3E4($s0)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x3DC($s0)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    addu $a2, $zero, $zero
    jal ViewFade
     sw $v0, 0x3E0($s0)
    lui $a0, %hi(TownWaitLoad)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TownWaitLoad)
    lw $ra, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80017110 TownWaitLoad
# WHAT IT DOES: Lets the town come up when all of it is loaded.
# HOW: Counts a wait down, waits for the loads and starts the fade.
# Entry: nothing. Exit: nothing.
.section .text.TownWaitLoad, "ax", @progbits
.globl TownWaitLoad
TownWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $v1, $v0, $zero
    lbu $v0, 0x429($v1)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    j 2f
     sb $v0, 0x429($v1)
1:
    jal RomLoadsLeft
     nop
    bne $v0, $zero, 2f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(TownUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TownUpdate)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001716C TownUpdate
# WHAT IT DOES: Keeps the town until the walker leaves it.
# HOW: Ends the window's tasks when they are done with; on leaving gives everything back and notes the door.
# Entry: nothing. Exit: the door, for the scene behind it.
.section .text.TownUpdate, "ax", @progbits
.globl TownUpdate
TownUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x42E($s0)
    beq $v1, $zero, 2f
     li $v0, 0x2
    bne $v1, $v0, 1f
     li $a0, 0x2
    jal TaskEndKindId
     li $a1, 0x1
    j 2f
     sb $zero, 0x42E($s0)
1:
    jal TaskEndKind
     li $a0, 0x2
    sb $zero, 0x42E($s0)
2:
    lbu $v0, 0x427($s0)
    beq $v0, $zero, 5f
     nop
    jal SongFadeOut
     li $a0, 0xA
    jal ViewRemove
     addu $a0, $s0, $zero
    jal ViewRemove
     addiu $a0, $s0, 0x1D8
    lw $a0, 0x3E4($s0)
    jal BlockFree
     nop
    lw $a0, 0x3DC($s0)
    jal BlockFree
     sw $v0, 0x3E4($s0)
    lw $a0, 0x3E0($s0)
    jal BlockFree
     sw $v0, 0x3DC($s0)
    lbu $v1, 0x427($s0)
    sw $v0, 0x3E0($s0)
    li $v0, 0xFF
    bne $v1, $v0, 3f
     nop
    lui $a0, %hi(TownTellLeft)
    j 4f
     addiu $a0, $a0, %lo(TownTellLeft)
3:
    lbu $v0, 0x425($s0)
    lui $a0, %hi(TownTellHouse)
    addiu $a0, $a0, %lo(TownTellHouse)
    addiu $v0, $v0, 0x1
    lui $at, %hi(town_house)
    sb $v0, %lo(town_house)($at)
4:
    jal SceneEnd
     nop
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80017248 TownTellHouse
# WHAT IT DOES: Tells the parent scene that a house was entered.
# HOW: Result 1.
# Entry: nothing. Exit: nothing.
.section .text.TownTellHouse, "ax", @progbits
.globl TownTellHouse
TownTellHouse:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80017264 TownTellLeft
# WHAT IT DOES: Tells the parent scene that the walker left the town.
# HOW: Result 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.TownTellLeft, "ax", @progbits
.globl TownTellLeft
TownTellLeft:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80017280 TownPlaceStart
# WHAT IT DOES: Makes the town's scenery and its light.
# HOW: Place 0 of the table of places.
# Entry: the task's work. Exit: nothing.
.section .text.TownPlaceStart, "ax", @progbits
.globl TownPlaceStart
TownPlaceStart:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    sw $ra, 0x34($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal PlaceOpen
     addu $a2, $v0, $zero
    lui $a0, %hi(TownPlaceEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(TownPlaceEnd)
    addu $a0, $s0, $zero
    addiu $a1, $sp, 0x10
    jal PlaceLight
     addiu $a2, $sp, 0x28
    lui $a0, %hi(TownPlaceReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownPlaceReady)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800172DC TownPlaceReady
# WHAT IT DOES: Shortens the wait for the town once its scenery is loaded.
# HOW: Leaves two frames of it.
# Entry: the task's work. Exit: nothing.
.section .text.TownPlaceReady, "ax", @progbits
.globl TownPlaceReady
TownPlaceReady:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    li $v1, 0x2
    lui $a0, %hi(TownPlaceDraw)
    addiu $a0, $a0, %lo(TownPlaceDraw)
    jal TaskSetStep
     sb $v1, 0x429($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001730C TownPlaceDraw
# WHAT IT DOES: Shows the town's scenery each frame.
# HOW: Hands it on.
# Entry: the task's work. Exit: nothing.
.section .text.TownPlaceDraw, "ax", @progbits
.globl TownPlaceDraw
TownPlaceDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal PlaceDraw
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80017328 TownPlaceEnd
# WHAT IT DOES: Gives the scenery's files back.
# HOW: Hands it on when the task ends.
# Entry: the task's work. Exit: nothing.
.section .text.TownPlaceEnd, "ax", @progbits
.globl TownPlaceEnd
TownPlaceEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal PlaceClose
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
