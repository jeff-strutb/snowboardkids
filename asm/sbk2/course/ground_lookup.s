# What the rest of the game asks of the ground under a place.

.set noreorder
.set noat
.set nomacro

# @routine 8005CFC0 GroundHeightGet
# WHAT IT DOES: Tells how high the ground lies at a place.
# HOW: Hands it on.
# Entry: the ground, the cell the place lies in, the place. Exit: the height.
.section .text.GroundHeightGet, "ax", @progbits
.globl GroundHeightGet
GroundHeightGet:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal GroundFloorHeight
     andi $a1, $a1, 0xFFFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005CFDC GroundHeightAndNormal
# WHAT IT DOES: Tells how high the ground lies at a place, and which way it faces.
# HOW: Hands it on without the fourth parameter, which is not used.
# Entry: the ground, the cell, the place, a word, where the direction goes. Exit: the height, the direction.
.section .text.GroundHeightAndNormal, "ax", @progbits
.globl GroundHeightAndNormal
GroundHeightAndNormal:
    addiu $sp, $sp, -0x18
    lw $a3, 0x28($sp)
    sw $ra, 0x10($sp)
    jal GroundFloorPlane
     andi $a1, $a1, 0xFFFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005CFFC GroundKindGet
# WHAT IT DOES: Tells what kind of ground lies at a place.
# HOW: Hands it on.
# Entry: the ground, the cell, the place, where the two answers go. Exit: the answers.
.section .text.GroundKindGet, "ax", @progbits
.globl GroundKindGet
GroundKindGet:
    addiu $sp, $sp, -0x20
    lw $v0, 0x30($sp)
    andi $a1, $a1, 0xFFFF
    sw $ra, 0x18($sp)
    jal GroundFloorKind
     sw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005D020 GroundRoomAbove
# WHAT IT DOES: Tells how much room there is above a place, up to what hangs over the ground.
# HOW: Hands it on.
# Entry: the ground, the cell, the place, the height to measure from. Exit: the room.
.section .text.GroundRoomAbove, "ax", @progbits
.globl GroundRoomAbove
GroundRoomAbove:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal GroundRoofRoom
     andi $a1, $a1, 0xFFFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
