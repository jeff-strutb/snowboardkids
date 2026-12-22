# The files of models, pictures and motions: which part of the game's ROM holds
# the one that is wanted, and loading it into the scene's memory. Plain files are
# named by where they begin and end; packed ones also by their size when unpacked.

.set noreorder
.set noat
.set nomacro

# @routine 8005D990 RiderModelsLoad
# WHAT IT DOES: Loads the models of a rider in one of his looks.
# HOW: Finds the file by rider and look; it is a plain one.
# Entry: the rider, the look. Exit: the memory it is loaded into.
.section .text.RiderModelsLoad, "ax", @progbits
.globl RiderModelsLoad
RiderModelsLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sra $a0, $a0, 14
    sw $ra, 0x10($sp)
    lui $v0, %hi(rider_model_files)
    addu $v0, $v0, $a0
    lw $v0, %lo(rider_model_files)($v0)
    sll $a1, $a1, 16
    sra $a1, $a1, 13
    addu $a1, $a1, $v0
    lw $a0, 0x0($a1)
    jal LoadPlain
     lw $a1, 0x4($a1)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005D9D0 RiderPicturesLoad
# WHAT IT DOES: Loads the pictures on a rider's models in one of his looks.
# HOW: Finds the file by rider and look; it is a packed one.
# Entry: the rider, the look. Exit: the memory it is loaded into.
.section .text.RiderPicturesLoad, "ax", @progbits
.globl RiderPicturesLoad
RiderPicturesLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sra $a0, $a0, 14
    sw $ra, 0x10($sp)
    lui $v1, %hi(rider_picture_files)
    addu $v1, $v1, $a0
    lw $v1, %lo(rider_picture_files)($v1)
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    sll $v0, $a1, 1
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal LoadPacked
     lw $a2, 0x8($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DA20 RiderMotionsLoad
# WHAT IT DOES: Loads the motions of a rider.
# HOW: Finds the file by rider; rider 10 has none.
# Entry: the rider. Exit: the memory it is loaded into, or NULL.
.section .text.RiderMotionsLoad, "ax", @progbits
.globl RiderMotionsLoad
RiderMotionsLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    li $v0, 0xA
    beq $a0, $v0, 1f
     sw $ra, 0x10($sp)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $a0, %hi(rider_motion_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(rider_motion_files)($a0)
    lui $a1, %hi(rider_motion_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(rider_motion_files+0x4)($a1)
    lui $a2, %hi(rider_motion_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(rider_motion_files+0x8)($a2)
    j 2f
     nop
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DA84 RiderPlainListsFind
# WHAT IT DOES: Finds what a rider's models are drawn from, for the course where the riders wear the first set.
# HOW: Looks it up by rider and look.
# Entry: the rider, the look. Exit: the display lists of his parts, one record for each.
.section .text.RiderPlainListsFind, "ax", @progbits
.globl RiderPlainListsFind
RiderPlainListsFind:
    sll $a0, $a0, 16
    sra $a0, $a0, 14
    lui $v0, %hi(rider_plain_lists)
    addu $v0, $v0, $a0
    lw $v0, %lo(rider_plain_lists)($v0)
    sll $a1, $a1, 16
    sra $a1, $a1, 14
    addu $a1, $a1, $v0
    jr $ra
     lw $v0, 0x0($a1)

# @routine 8005DAAC RiderListsFind
# WHAT IT DOES: Finds what a rider's models are drawn from.
# HOW: Looks it up by rider and look.
# Entry: the rider, the look. Exit: the display lists of his parts, one record for each.
.section .text.RiderListsFind, "ax", @progbits
.globl RiderListsFind
RiderListsFind:
    sll $a0, $a0, 16
    sra $a0, $a0, 14
    lui $v0, %hi(rider_lists)
    addu $v0, $v0, $a0
    lw $v0, %lo(rider_lists)($v0)
    sll $a1, $a1, 16
    sra $a1, $a1, 14
    addu $a1, $a1, $v0
    jr $ra
     lw $v0, 0x0($a1)

# @routine 8005DAD4 EffectPicturesLoad
# WHAT IT DOES: Loads the pictures that all of the race's effects share.
# HOW: One packed file.
# Entry: nothing. Exit: the memory it is loaded into.
.section .text.EffectPicturesLoad, "ax", @progbits
.globl EffectPicturesLoad
EffectPicturesLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, -0x31C0
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x2980
    jal LoadPacked
     ori $a2, $zero, 0xA518
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DB00 TaskFileLoad
# WHAT IT DOES: Loads one of the files that three of the race's tasks draw from.
# HOW: Finds the packed file by its number.
# Entry: the number. Exit: the memory it is loaded into.
.section .text.TaskFileLoad, "ax", @progbits
.globl TaskFileLoad
TaskFileLoad:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lui $a0, %hi(rider_set_pictures)
    addu $a0, $a0, $v0
    lw $a0, %lo(rider_set_pictures)($a0)
    lui $a1, %hi(rider_set_pictures+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(rider_set_pictures+0x4)($a1)
    lui $a2, %hi(rider_set_pictures+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(rider_set_pictures+0x8)($a2)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DB48 BoardModelLoad
# WHAT IT DOES: Loads the model of a snowboard.
# HOW: Finds the plain file by board.
# Entry: the board. Exit: the memory it is loaded into.
.section .text.BoardModelLoad, "ax", @progbits
.globl BoardModelLoad
BoardModelLoad:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 16
    sra $v0, $v0, 13
    sw $ra, 0x10($sp)
    lui $a0, %hi(board_model_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(board_model_files)($a0)
    lui $a1, %hi(board_model_files+0x4)
    addu $a1, $a1, $v0
    jal LoadPlain
     lw $a1, %lo(board_model_files+0x4)($a1)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DB80 BoardPicturesLoad
# WHAT IT DOES: Loads the pictures on a snowboard.
# HOW: Finds the packed file by board.
# Entry: the board. Exit: the memory it is loaded into.
.section .text.BoardPicturesLoad, "ax", @progbits
.globl BoardPicturesLoad
BoardPicturesLoad:
    addiu $sp, $sp, -0x18
    sll $a0, $a0, 16
    sra $a0, $a0, 16
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lui $a0, %hi(board_picture_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(board_picture_files)($a0)
    lui $a1, %hi(board_picture_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(board_picture_files+0x4)($a1)
    lui $a2, %hi(board_picture_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(board_picture_files+0x8)($a2)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DBD0 BoardPaintLoad
# WHAT IT DOES: Loads the paint of a snowboard.
# HOW: Finds the packed file by paint. Paint 16 is none; one past it is taken as paint 0.
# Entry: the paint. Exit: the memory it is loaded into, or NULL.
.section .text.BoardPaintLoad, "ax", @progbits
.globl BoardPaintLoad
BoardPaintLoad:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 16
    sra $v1, $v0, 16
    li $v0, 0x10
    beq $v1, $v0, 1f
     sw $ra, 0x10($sp)
    slti $v0, $v1, 0x10
    subu $v0, $zero, $v0
    and $v0, $a0, $v0
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    lui $a0, %hi(board_paint_files)
    addu $a0, $a0, $v1
    lw $a0, %lo(board_paint_files)($a0)
    lui $a1, %hi(board_paint_files+0x4)
    addu $a1, $a1, $v1
    lw $a1, %lo(board_paint_files+0x4)($a1)
    lui $a2, %hi(board_paint_files+0x8)
    addu $a2, $a2, $v1
    jal LoadPacked
     lw $a2, %lo(board_paint_files+0x8)($a2)
    j 2f
     nop
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DC48 BoardListsFind
# WHAT IT DOES: Finds what a snowboard's model is drawn from.
# HOW: Looks it up by board.
# Entry: the board. Exit: its display lists.
.section .text.BoardListsFind, "ax", @progbits
.globl BoardListsFind
BoardListsFind:
    sll $a0, $a0, 16
    sra $a0, $a0, 14
    lui $v0, %hi(board_lists)
    addu $v0, $v0, $a0
    jr $ra
     lw $v0, %lo(board_lists)($v0)

# @routine 8005DC60 CourseRiderFileLoad
# WHAT IT DOES: Loads the file a rider's record holds at 01C, which goes with the course.
# HOW: Courses 1, 2 and 3 have one of their own; elsewhere it is found by number.
# Entry: the number. Exit: the memory it is loaded into.
.section .text.CourseRiderFileLoad, "ax", @progbits
.globl CourseRiderFileLoad
CourseRiderFileLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x7A($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0x2
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, -0x5BB0
    lui $a1, 0x41                        # 0x00410000
    addiu $a1, $a1, -0x5A70
    j 4f
     li $a2, 0x250
1:
    bne $v1, $v0, 2f
     li $v0, 0x3
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, -0x5A70
    lui $a1, 0x41                        # 0x00410000
    addiu $a1, $a1, -0x58A0
    j 4f
     li $a2, 0x260
2:
    beq $v1, $v0, 3f
     sll $v0, $s0, 1
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    lui $a0, %hi(board_pictures_first)
    addu $a0, $a0, $v0
    lw $a0, %lo(board_pictures_first)($a0)
    lui $a1, %hi(board_pictures_first+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(board_pictures_first+0x4)($a1)
    lui $a2, %hi(board_pictures_first+0x8)
    addu $a2, $a2, $v0
    j 4f
     lw $a2, %lo(board_pictures_first+0x8)($a2)
3:
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, -0x58A0
    lui $a1, 0x41                        # 0x00410000
    addiu $a1, $a1, -0x56D0
    li $a2, 0x270
4:
    jal LoadPacked
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DD20 CourseRiderFileSize
# WHAT IT DOES: Tells how large the file is that CourseRiderFileLoad loads. Nothing is known to reach it.
# HOW: Goes by the course in the same way.
# Entry: the number. Exit: the size when unpacked.
.section .text.CourseRiderFileSize, "ax", @progbits
.globl CourseRiderFileSize
CourseRiderFileSize:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x7A($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0x2
    j 4f
     li $v0, 0x250
1:
    bne $v1, $v0, 2f
     li $v0, 0x3
    j 4f
     li $v0, 0x260
2:
    beq $v1, $v0, 3f
     sll $v0, $s0, 1
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    lui $at, %hi(board_pictures_first+0x8)
    addu $at, $at, $v0
    j 4f
     lw $v0, %lo(board_pictures_first+0x8)($at)
3:
    li $v0, 0x270
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DD90 RiderExtraFileLoad
# WHAT IT DOES: Loads the file a rider's record holds at 02C.
# HOW: Finds the packed file by its number.
# Entry: the number. Exit: the memory it is loaded into.
.section .text.RiderExtraFileLoad, "ax", @progbits
.globl RiderExtraFileLoad
RiderExtraFileLoad:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lui $a0, %hi(board_pictures_second)
    addu $a0, $a0, $v0
    lw $a0, %lo(board_pictures_second)($a0)
    lui $a1, %hi(board_pictures_second+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(board_pictures_second+0x4)($a1)
    lui $a2, %hi(board_pictures_second+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(board_pictures_second+0x8)($a2)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DDD8 FaceListsFind
# WHAT IT DOES: Finds what a rider's heads with other faces are drawn from.
# HOW: Asks for the third of the three things a set of heads has.
# Entry: the rider, the look. Exit: the display lists of the heads, one record for each.
.section .text.FaceListsFind, "ax", @progbits
.globl FaceListsFind
FaceListsFind:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sll $a0, $a0, 16
    sll $a1, $a1, 16
    sra $a0, $a0, 16
    sra $a1, $a1, 16
    jal ActorFaceFile
     li $a2, 0x2
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DE04 FaceModelsLoad
# WHAT IT DOES: Loads the models of a rider's heads with other faces.
# HOW: Asks for the first of the three things a set of heads has.
# Entry: the rider, the look. Exit: the memory it is loaded into.
.section .text.FaceModelsLoad, "ax", @progbits
.globl FaceModelsLoad
FaceModelsLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sll $a0, $a0, 16
    sll $a1, $a1, 16
    sra $a0, $a0, 16
    sra $a1, $a1, 16
    jal ActorFaceFile
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005DE30 FacePicturesLoad
# WHAT IT DOES: Loads the pictures on a rider's heads with other faces.
# HOW: Asks for the second of the three things a set of heads has.
# Entry: the rider, the look. Exit: the memory it is loaded into.
.section .text.FacePicturesLoad, "ax", @progbits
.globl FacePicturesLoad
FacePicturesLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    sll $a0, $a0, 16
    sll $a1, $a1, 16
    sra $a0, $a0, 16
    sra $a1, $a1, 16
    jal ActorFaceFile
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
