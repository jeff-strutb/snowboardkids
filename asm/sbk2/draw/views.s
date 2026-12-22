# The views: the parts of the screen that are drawn by themselves, each with its
# place, edges, camera, lights, fog, fade and lists of what is to be drawn. The
# whole screen is the first of them and all the others lie in it.

.set noreorder
.set noat
.set nomacro

# @routine 8006F6F4 ScreenShift
# WHAT IT DOES: Puts the whole screen at its shift.
# HOW: Two globals say how far it is moved; they are 0 from the start.
# Entry: nothing. Exit: the first view's place.
.section .text.ScreenShift, "ax", @progbits
.globl ScreenShift
ScreenShift:
    lui $v0, %hi(screen_shift_x)
    lhu $v0, %lo(screen_shift_x)($v0)
    lui $v1, %hi(screen_shift_y)
    lhu $v1, %lo(screen_shift_y)($v1)
    lui $at, %hi(view_screen+0xA0)
    sh $v0, %lo(view_screen+0xA0)($at)
    lui $at, %hi(view_screen+0xA2)
    jr $ra
     sh $v1, %lo(view_screen+0xA2)($at)

# @routine 8006F718 ViewReset
# WHAT IT DOES: Sets up the first view, the whole screen, and leaves no
#   other.
# HOW: Its edges are the screen's from the middle. It has no number of its
#   own: the table of the views by number is emptied.
# Entry: nothing. Exit: view_screen, view_by_id.
.section .text.ViewReset, "ax", @progbits
.globl ViewReset
ViewReset:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(view_screen)
    addiu $a0, $a0, %lo(view_screen)
    ori $v0, $zero, 0xFFFF
    sw $ra, 0x10($sp)
    sw $zero, 0x0($a0)
    lui $at, %hi(view_screen+0x16)
    sh $v0, %lo(view_screen+0x16)($at)
    li $v0, -0xA0
    lui $at, %hi(view_screen+0xA4)
    sh $v0, %lo(view_screen+0xA4)($at)
    li $v0, -0x78
    lui $at, %hi(view_screen+0xA6)
    sh $v0, %lo(view_screen+0xA6)($at)
    li $v0, 0xA0
    lui $at, %hi(view_screen+0xA8)
    sh $v0, %lo(view_screen+0xA8)($at)
    li $v0, 0x78
    lui $at, %hi(view_screen+0x4)
    sw $zero, %lo(view_screen+0x4)($at)
    lui $at, %hi(view_screen+0x8)
    sw $zero, %lo(view_screen+0x8)($at)
    lui $at, %hi(view_screen+0xC)
    sw $zero, %lo(view_screen+0xC)($at)
    lui $at, %hi(view_screen+0x10)
    sw $zero, %lo(view_screen+0x10)($at)
    lui $at, %hi(view_screen+0x14)
    sb $zero, %lo(view_screen+0x14)($at)
    lui $at, %hi(view_screen+0xA0)
    sh $zero, %lo(view_screen+0xA0)($at)
    lui $at, %hi(view_screen+0xA2)
    sh $zero, %lo(view_screen+0xA2)($at)
    lui $at, %hi(view_screen+0xAA)
    sh $v0, %lo(view_screen+0xAA)($at)
    lui $at, %hi(view_screen+0xBC)
    sb $zero, %lo(view_screen+0xBC)($at)
    lui $at, %hi(view_screen+0xBD)
    sb $zero, %lo(view_screen+0xBD)($at)
    lui $at, %hi(view_screen+0xBE)
    sb $zero, %lo(view_screen+0xBE)($at)
    lui $at, %hi(view_screen+0xBF)
    sb $zero, %lo(view_screen+0xBF)($at)
    lui $at, %hi(view_screen+0xC1)
    sb $zero, %lo(view_screen+0xC1)($at)
    lui $at, %hi(screen_shift_x)
    sh $zero, %lo(screen_shift_x)($at)
    lui $at, %hi(screen_shift_y)
    sh $zero, %lo(screen_shift_y)($at)
    lui $at, %hi(view_screen+0xB9)
    sb $zero, %lo(view_screen+0xB9)($at)
    lui $at, %hi(view_screen+0xBA)
    sb $zero, %lo(view_screen+0xBA)($at)
    lui $at, %hi(view_screen+0xBB)
    jal ViewEmpty
     sb $zero, %lo(view_screen+0xBB)($at)
    jal NodeMemoryEmpty
     nop
    jal ScreenShift
     nop
    li $v1, 0x10
    lui $v0, %hi(view_by_id+0x40)
    addiu $v0, $v0, %lo(view_by_id+0x40)
1:
    sw $zero, 0x0($v0)
    addiu $v1, $v1, -0x1
    bgez $v1, 1b
     addiu $v0, $v0, -0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006F82C ViewPlaceAll
# WHAT IT DOES: Works out where every view lies on the screen.
# HOW: Goes down the list, where a parent stands before its children. A
#   view's middle is taken from its parent's, its edges from its own middle
#   and cut to the parent's edges; edges that cross make an empty view. The
#   viewport's middle, in quarters of a dot, goes with it.
# Entry: nothing. Exit: the views' centers, clips and viewports.
.section .text.ViewPlaceAll, "ax", @progbits
.globl ViewPlaceAll
ViewPlaceAll:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    li $s0, 0xA0
    li $t9, 0x78
    addu $t8, $zero, $zero
    addu $t7, $zero, $zero
    li $t6, 0x13F
    lui $t4, %hi(view_screen)
    addiu $t4, $t4, %lo(view_screen)
    beq $t4, $zero, 9f
     li $t5, 0xEF
1:
    lw $v0, 0x0($t4)
    beq $v0, $zero, 2f
     nop
    lhu $s0, 0xAC($v0)
    lhu $t9, 0xAE($v0)
    lhu $t8, 0xB0($v0)
    lhu $t7, 0xB2($v0)
    lhu $t6, 0xB4($v0)
    lhu $t5, 0xB6($v0)
2:
    lhu $v0, 0xA0($t4)
    lhu $v1, 0xA2($t4)
    lhu $t0, 0xA4($t4)
    lhu $t1, 0xA6($t4)
    lhu $t2, 0xA8($t4)
    lhu $t3, 0xAA($t4)
    addu $v0, $s0, $v0
    sh $v0, 0xAC($t4)
    lh $v0, 0xAC($t4)
    addu $v1, $t9, $v1
    sh $v1, 0xAE($t4)
    lh $v1, 0xAE($t4)
    lhu $a0, 0xAC($t4)
    lhu $a1, 0xAE($t4)
    lhu $a2, 0xAC($t4)
    lhu $a3, 0xAE($t4)
    sll $v0, $v0, 2
    sll $v1, $v1, 2
    addu $a0, $a0, $t0
    addu $a1, $a1, $t1
    sh $v1, 0xD2($t4)
    sh $a0, 0xB0($t4)
    lh $v1, 0xB0($t4)
    addu $a2, $a2, $t2
    addu $a3, $a3, $t3
    sh $v0, 0xD0($t4)
    sll $v0, $t8, 16
    sra $v0, $v0, 16
    sh $a1, 0xB2($t4)
    sh $a2, 0xB4($t4)
    slt $v1, $v1, $v0
    beq $v1, $zero, 3f
     sh $a3, 0xB6($t4)
    sh $t8, 0xB0($t4)
3:
    lh $v1, 0xB2($t4)
    sll $v0, $t7, 16
    sra $v0, $v0, 16
    slt $v1, $v1, $v0
    bnel $v1, $zero, 4f
     sh $t7, 0xB2($t4)
4:
    lh $v1, 0xB4($t4)
    sll $v0, $t6, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bnel $v0, $zero, 5f
     sh $t6, 0xB4($t4)
5:
    lh $v1, 0xB6($t4)
    sll $v0, $t5, 16
    sra $v0, $v0, 16
    slt $v0, $v0, $v1
    bnel $v0, $zero, 6f
     sh $t5, 0xB6($t4)
6:
    lh $v1, 0xB0($t4)
    lh $v0, 0xB4($t4)
    slt $v0, $v0, $v1
    beq $v0, $zero, 7f
     addu $a0, $v1, $zero
    sh $a0, 0xB4($t4)
7:
    lh $v1, 0xB2($t4)
    lh $v0, 0xB6($t4)
    slt $v0, $v0, $v1
    beq $v0, $zero, 8f
     addu $a0, $v1, $zero
    sh $a0, 0xB6($t4)
8:
    lw $t4, 0x8($t4)
    bne $t4, $zero, 1b
     nop
9:
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006F994 ViewSetPlace
# WHAT IT DOES: Gives a view its place and its edges.
# HOW: They count from the next picture on.
# Entry: the view, its middle from its parent's, its left, top, right and
#   bottom from its middle. Exit: nothing.
.section .text.ViewSetPlace, "ax", @progbits
.globl ViewSetPlace
ViewSetPlace:
    lhu $v0, 0x12($sp)
    lhu $v1, 0x16($sp)
    lhu $t0, 0x1A($sp)
    sh $a1, 0xA0($a0)
    sh $a2, 0xA2($a0)
    sh $a3, 0xA4($a0)
    sh $v0, 0xA6($a0)
    sh $v1, 0xA8($a0)
    jr $ra
     sh $t0, 0xAA($a0)

# @routine 8006F9BC ViewSetScale
# WHAT IT DOES: Makes what a view shows larger or smaller.
# HOW: Sets the viewport's scale, in quarters of a dot from the middle; the
#   height is kept for others to read.
# Entry: the view, the width and the height, 1 for the whole screen's. Exit:
#   nothing.
.section .text.ViewSetScale, "ax", @progbits
.globl ViewSetScale
ViewSetScale:
    lui $at, 0x4420                      # 640f
    mtc1 $at, $f0
    mtc1 $a1, $f6
    nop
    mul.s $f4, $f6, $f0
    lui $at, 0x43F0                      # 480f
    mtc1 $at, $f0
    mtc1 $a2, $f2
    nop
    mul.s $f0, $f2, $f0
    swc1 $f2, 0x1D0($a0)
    trunc.w.s $f2, $f4
    mfc1 $v0, $f2
    nop
    sh $v0, 0xC8($a0)
    trunc.w.s $f2, $f0
    mfc1 $v1, $f2
    nop
    jr $ra
     sh $v1, 0xCA($a0)

# @routine 8006FA0C ViewSetLens
# WHAT IT DOES: Gives a view its lens.
# HOW: Makes the perspective matrix with a scale of 1.
# Entry: the view, the angle from top to bottom in degrees, the width by the
#   height, the near and the far end of what is seen. Exit: nothing.
.section .text.ViewSetLens, "ax", @progbits
.globl ViewSetLens
ViewSetLens:
    addiu $sp, $sp, -0x28
    lwc1 $f0, 0x38($sp)
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f2
    addu $v0, $a0, $zero
    mtc1 $a1, $f4
    mtc1 $a2, $f6
    addiu $a0, $v0, 0xE0
    sw $a3, 0x10($sp)
    mfc1 $a2, $f4
    mfc1 $a3, $f6
    addiu $a1, $v0, 0xD8
    sw $ra, 0x20($sp)
    swc1 $f0, 0x14($sp)
    jal guPerspective
     swc1 $f2, 0x18($sp)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8006FA58 ViewEmpty
# WHAT IT DOES: Empties a view's lists of what is to be drawn.
# HOW: Strings its eight layers together, the first in front of the next,
#   with nothing in them.
# Entry: the view. Exit: nothing.
.section .text.ViewEmpty, "ax", @progbits
.globl ViewEmpty
ViewEmpty:
    li $a1, 0x7
    addiu $v0, $a0, 0x70
1:
    sw $zero, 0x1C($v0)
    addiu $a1, $a1, -0x1
    bgez $a1, 1b
     addiu $v0, $v0, -0x10
    li $a1, 0x1
    li $a3, 0x28
    addu $a2, $zero, $zero
2:
    addu $v0, $a0, $a2
    addu $v1, $a0, $a3
    sw $v1, 0x18($v0)
    addiu $a3, $a3, 0x10
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x8
    bne $v0, $zero, 2b
     addiu $a2, $a2, 0x10
    jr $ra
     sw $zero, 0x88($a0)

# @routine 8006FAA4 ViewAdd
# WHAT IT DOES: Makes a view and puts it in the lists.
# HOW: In the list of all it goes right after its parent, in the order of
#   drawing before the first of a higher priority. It starts with the
#   screen's size, no turn of the camera, no light, a lens of 30 degrees,
#   black fog far away and no fade; its place and edges are left to
#   ViewSetPlace.
# Entry: the view's record, its parent or NULL for the whole screen, its
#   number, its priority, its kind (0 flat, 1 with depth). Exit: view_by_id
#   has it.
.section .text.ViewAdd, "ax", @progbits
.globl ViewAdd
ViewAdd:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    addu $t0, $a2, $zero
    andi $v0, $t0, 0xFFFF
    sll $v0, $v0, 2
    sw $ra, 0x24($sp)
    sdc1 $f20, 0x28($sp)
    lui $at, %hi(view_by_id)
    addu $at, $at, $v0
    sw $s0, %lo(view_by_id)($at)
    lbu $t1, 0x43($sp)
    bnel $a1, $zero, 2f
     sw $a1, 0x0($s0)
    lui $v0, %hi(view_screen)
    addiu $v0, $v0, %lo(view_screen)
    sw $v0, 0x0($s0)
    sw $v0, 0x4($s0)
    lui $v0, %hi(view_screen+0x8)
    lw $v0, %lo(view_screen+0x8)($v0)
    beq $v0, $zero, 1f
     sw $v0, 0x8($s0)
    sw $s0, 0x4($v0)
1:
    lui $at, %hi(view_screen+0x8)
    j 4f
     sw $s0, %lo(view_screen+0x8)($at)
2:
    sw $a1, 0x4($s0)
    lw $v0, 0x8($a1)
    beq $v0, $zero, 3f
     sw $v0, 0x8($s0)
    sw $s0, 0x4($v0)
3:
    sw $s0, 0x8($a1)
4:
    lui $v0, %hi(view_screen+0x10)
    lw $v0, %lo(view_screen+0x10)($v0)
    lui $a0, %hi(view_screen)
    addiu $a0, $a0, %lo(view_screen)
    beql $v0, $zero, 6f
     sw $a0, 0xC($s0)
    andi $a1, $a3, 0xFF
5:
    lw $v1, 0x10($a0)
    lbu $v0, 0x14($v1)
    sltu $v0, $a1, $v0
    bnel $v0, $zero, 6f
     sw $a0, 0xC($s0)
    lw $v0, 0x10($v1)
    bne $v0, $zero, 5b
     addu $a0, $v1, $zero
    sw $a0, 0xC($s0)
6:
    lw $v0, 0x10($a0)
    sw $v0, 0x10($s0)
    sw $s0, 0x10($a0)
    lw $v0, 0x10($s0)
    bnel $v0, $zero, 7f
     sw $s0, 0xC($v0)
7:
    addiu $a0, $s0, 0x120
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sb $a3, 0x14($s0)
    li $a3, 0x280
    li $v1, 0x1E0
    li $v0, 0x1FF
    sh $t0, 0x16($s0)
    sb $t1, 0x15($s0)
    sb $zero, 0xB8($s0)
    sh $zero, 0xDA($s0)
    sh $zero, 0x140($s0)
    sh $a3, 0xC8($s0)
    sh $v1, 0xCA($s0)
    sh $v0, 0xCC($s0)
    sh $zero, 0xCE($s0)
    sh $a3, 0xD0($s0)
    sh $v1, 0xD2($s0)
    sh $v0, 0xD4($s0)
    jal memcpy
     sh $zero, 0xD6($s0)
    lui $a2, 0x41F0                      # 0x41F00000
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f0
    lui $at, 0x44FA                      # 2000f
    mtc1 $at, $f2
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f20
    lui $a3, 0x3FAA                      # 0x3FAAAAAB
    ori $a3, $a3, 0xAAAB
    addiu $a0, $s0, 0xE0
    addiu $a1, $s0, 0xD8
    swc1 $f0, 0x10($sp)
    swc1 $f2, 0x14($sp)
    jal guPerspective
     swc1 $f20, 0x18($sp)
    addu $a0, $s0, $zero
    li $v0, 0xFF
    sb $v0, 0x1CF($a0)
    li $v0, 0x3DE
    sh $v0, 0x1C8($a0)
    li $v0, 0x3E6
    sb $zero, 0x1CE($a0)
    sb $zero, 0x1CD($a0)
    sb $zero, 0x1CC($a0)
    sh $v0, 0x1CA($a0)
    sb $zero, 0xBC($a0)
    sb $zero, 0xBD($a0)
    sb $zero, 0xBE($a0)
    sb $zero, 0xBF($a0)
    sb $zero, 0xC1($a0)
    jal ViewEmpty
     swc1 $f20, 0x1D0($a0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    ldc1 $f20, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8006FC68 ViewNothing
# WHAT IT DOES: Does nothing. Nothing is known to reach it.
# HOW: An empty body.
# Entry: nothing. Exit: nothing.
.section .text.ViewNothing, "ax", @progbits
.globl ViewNothing
ViewNothing:
    jr $ra
     nop

# @routine 8006FC70 ViewGroupSetLights
# WHAT IT DOES: Lights all views of a group.
# HOW: Each view gets its own copy, every colour twice as the graphics chip
#   wants it; the light from everywhere goes behind the last lamp.
# Entry: the group, how many lights shine from a side, those lights, the
#   colour of the light from everywhere. Exit: nothing.
.section .text.ViewGroupSetLights, "ax", @progbits
.globl ViewGroupSetLights
ViewGroupSetLights:
    lui $t2, %hi(view_screen+0x8)
    lw $t2, %lo(view_screen+0x8)($t2)
    beq $t2, $zero, 5f
     addiu $sp, $sp, -0x8
    andi $a0, $a0, 0xFFFF
    andi $t4, $a1, 0xFFFF
1:
    lhu $v0, 0xDA($t2)
    bne $v0, $a0, 4f
     nop
    addu $t3, $t4, $zero
    blez $t3, 3f
     addu $t1, $zero, $zero
    addu $t0, $a2, $zero
    addu $v1, $t2, $zero
2:
    lbu $v0, 0x0($t0)
    sb $v0, 0x14C($v1)
    sb $v0, 0x148($v1)
    lbu $v0, 0x1($t0)
    sb $v0, 0x14D($v1)
    sb $v0, 0x149($v1)
    lbu $v0, 0x2($t0)
    sb $v0, 0x14E($v1)
    sb $v0, 0x14A($v1)
    lbu $v0, 0x4($t0)
    sb $v0, 0x150($v1)
    lbu $v0, 0x5($t0)
    sb $v0, 0x151($v1)
    lbu $v0, 0x6($t0)
    addiu $t1, $t1, 0x1
    addiu $t0, $t0, 0x8
    sb $v0, 0x152($v1)
    slt $v0, $t1, $t3
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x10
3:
    lbu $v1, 0x0($a3)
    sll $v0, $t1, 4
    addu $v0, $t2, $v0
    sb $v1, 0x14C($v0)
    sb $v1, 0x148($v0)
    lbu $v1, 0x1($a3)
    sb $v1, 0x14D($v0)
    sb $v1, 0x149($v0)
    lbu $v1, 0x2($a3)
    sb $v1, 0x14E($v0)
    sb $v1, 0x14A($v0)
    sh $a1, 0x140($t2)
4:
    lw $t2, 0x8($t2)
    bne $t2, $zero, 1b
     nop
5:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8006FD3C ViewGroupSetCamera
# WHAT IT DOES: Puts the camera of all views of a group somewhere.
# HOW: Each view gets its own copy.
# Entry: the group, the camera's turn and place. Exit: nothing.
.section .text.ViewGroupSetCamera, "ax", @progbits
.globl ViewGroupSetCamera
ViewGroupSetCamera:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    lui $s0, %hi(view_screen+0x8)
    lw $s0, %lo(view_screen+0x8)($s0)
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $ra, 0x1C($sp)
    beq $s0, $zero, 3f
     sw $s1, 0x14($sp)
    andi $s1, $a0, 0xFFFF
1:
    lhu $v0, 0xDA($s0)
    bne $v0, $s1, 2f
     addiu $a0, $s0, 0x120
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x20
2:
    lw $s0, 0x8($s0)
    bne $s0, $zero, 1b
     nop
3:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006FDA0 ViewFade
# WHAT IT DOES: Has a view fade into its fade colour or out of it.
# HOW: With no steps the target is reached at once.
# Entry: the view or NULL for the whole screen, how much of the colour in the
#   end, in how many pictures. Exit: nothing.
.section .text.ViewFade, "ax", @progbits
.globl ViewFade
ViewFade:
    bne $a0, $zero, 1f
     andi $v0, $a2, 0xFF
    lui $a0, %hi(view_screen)
    addiu $a0, $a0, %lo(view_screen)
1:
    sb $a1, 0xC0($a0)
    bne $v0, $zero, 2f
     sb $a2, 0xC1($a0)
    sb $a1, 0xBF($a0)
2:
    jr $ra
     nop

# @routine 8006FDC8 ViewFadeById
# WHAT IT DOES: Has the views with a number fade, as ViewFade does.
# HOW: Looks at all views as they are drawn, the whole screen too.
# Entry: the number, how much of the colour in the end, in how many pictures.
#   Exit: nothing.
.section .text.ViewFadeById, "ax", @progbits
.globl ViewFadeById
ViewFadeById:
    lui $v1, %hi(view_screen)
    addiu $v1, $v1, %lo(view_screen)
    beq $v1, $zero, 3f
     nop
    andi $a0, $a0, 0xFFFF
    andi $a3, $a2, 0xFF
1:
    lhu $v0, 0x16($v1)
    bne $v0, $a0, 2f
     nop
    sb $a1, 0xC0($v1)
    bne $a3, $zero, 2f
     sb $a2, 0xC1($v1)
    sb $a1, 0xBF($v1)
2:
    lw $v1, 0x10($v1)
    bne $v1, $zero, 1b
     nop
3:
    jr $ra
     nop

# @routine 8006FE10 ViewFadeLeft
# WHAT IT DOES: How many pictures a view's fade still takes.
# HOW: Reads the count, which PictureBuild lowers.
# Entry: the view or NULL for the whole screen. Exit: the count, 0 when the
#   fade is over.
.section .text.ViewFadeLeft, "ax", @progbits
.globl ViewFadeLeft
ViewFadeLeft:
    bne $a0, $zero, 1f
     nop
    lui $a0, %hi(view_screen)
    addiu $a0, $a0, %lo(view_screen)
1:
    jr $ra
     lbu $v0, 0xC1($a0)

# @routine 8006FE28 ViewSetFadeColour
# WHAT IT DOES: Sets the colour a view fades into.
# HOW: How much of it is seen stays as it is.
# Entry: the view or NULL for the whole screen, the colour. Exit: nothing.
.section .text.ViewSetFadeColour, "ax", @progbits
.globl ViewSetFadeColour
ViewSetFadeColour:
    bnel $a0, $zero, 1f
     sb $a1, 0xBC($a0)
    lui $a0, %hi(view_screen)
    addiu $a0, $a0, %lo(view_screen)
    sb $a1, 0xBC($a0)
1:
    sb $a2, 0xBD($a0)
    jr $ra
     sb $a3, 0xBE($a0)

# @routine 8006FE48 ViewGroupSetFog
# WHAT IT DOES: Sets the fog of all views of a group.
# HOW: Near and far are places in the depth from 0 to 1000.
# Entry: the group, where the fog begins, where nothing else is seen any
#   more, its colour. Exit: nothing.
.section .text.ViewGroupSetFog, "ax", @progbits
.globl ViewGroupSetFog
ViewGroupSetFog:
    lui $v1, %hi(view_screen+0x8)
    lw $v1, %lo(view_screen+0x8)($v1)
    lbu $t1, 0x13($sp)
    beq $v1, $zero, 3f
     lbu $t0, 0x17($sp)
    andi $a0, $a0, 0xFFFF
1:
    lhu $v0, 0xDA($v1)
    bne $v0, $a0, 2f
     nop
    sh $a1, 0x1C8($v1)
    sh $a2, 0x1CA($v1)
    sb $a3, 0x1CC($v1)
    sb $t1, 0x1CD($v1)
    sb $t0, 0x1CE($v1)
2:
    lw $v1, 0x8($v1)
    bne $v1, $zero, 1b
     nop
3:
    jr $ra
     nop

# @routine 8006FE94 ViewClearColour
# WHAT IT DOES: Has a view filled with a colour before it is drawn.
# HOW: Only notes it; PictureBuild does it for every picture.
# Entry: the view (nothing happens for NULL), the colour. Exit: nothing.
.section .text.ViewClearColour, "ax", @progbits
.globl ViewClearColour
ViewClearColour:
    beq $a0, $zero, 1f
     nop
    lbu $v0, 0xB8($a0)
    sb $a1, 0xB9($a0)
    sb $a2, 0xBA($a0)
    sb $a3, 0xBB($a0)
    ori $v0, $v0, 0x1
    sb $v0, 0xB8($a0)
1:
    jr $ra
     nop

# @routine 8006FEBC ViewKeepColour
# WHAT IT DOES: Has a view no longer filled with a colour.
# HOW: Takes back ViewClearColour.
# Entry: the view, nothing happens for NULL. Exit: nothing.
.section .text.ViewKeepColour, "ax", @progbits
.globl ViewKeepColour
ViewKeepColour:
    beq $a0, $zero, 1f
     nop
    lbu $v0, 0xB8($a0)
    andi $v0, $v0, 0xFE
    sb $v0, 0xB8($a0)
1:
    jr $ra
     nop

# @routine 8006FED8 ViewClearDepth
# WHAT IT DOES: Has a view's depths forgotten before it is drawn.
# HOW: Only notes it; PictureBuild does it for every picture.
# Entry: the view. Exit: nothing.
.section .text.ViewClearDepth, "ax", @progbits
.globl ViewClearDepth
ViewClearDepth:
    lbu $v0, 0xB8($a0)
    ori $v0, $v0, 0x2
    jr $ra
     sb $v0, 0xB8($a0)

# @routine 8006FEE8 ViewKeepDepth
# WHAT IT DOES: Has a view keep the depths of the views before it. Nothing is
#   known to reach it.
# HOW: Takes back ViewClearDepth.
# Entry: the view. Exit: nothing.
.section .text.ViewKeepDepth, "ax", @progbits
.globl ViewKeepDepth
ViewKeepDepth:
    lbu $v0, 0xB8($a0)
    andi $v0, $v0, 0xFD
    jr $ra
     sb $v0, 0xB8($a0)

# @routine 8006FEF8 ViewSetGroup
# WHAT IT DOES: Puts a view in a group.
# HOW: Views of a group get their lights, camera and fog together.
# Entry: the view, the group. Exit: nothing.
.section .text.ViewSetGroup, "ax", @progbits
.globl ViewSetGroup
ViewSetGroup:
    jr $ra
     sh $a1, 0xDA($a0)

# @routine 8006FF00 ViewRemove
# WHAT IT DOES: Takes a view out of the lists.
# HOW: Its children go to its parent, but a slip leaves out the last view of
#   the list, which keeps a parent that is gone.
# Entry: the view. Exit: view_by_id no longer has it.
.section .text.ViewRemove, "ax", @progbits
.globl ViewRemove
ViewRemove:
    lhu $v0, 0x16($a0)
    sll $v0, $v0, 2
    lui $at, %hi(view_by_id)
    addu $at, $at, $v0
    sw $zero, %lo(view_by_id)($at)
    lui $v0, %hi(view_screen+0x8)
    lw $v0, %lo(view_screen+0x8)($v0)
    lui $v1, %hi(view_screen)
    beq $v0, $zero, 3f
     addiu $v1, $v1, %lo(view_screen)
1:
    lw $v0, 0x0($v1)
    bne $v0, $a0, 2f
     nop
    lw $v0, 0x0($a0)
    sw $v0, 0x0($v1)
2:
    lw $v1, 0x8($v1)
    lw $v0, 0x8($v1)
    bne $v0, $zero, 1b
     nop
3:
    lw $v1, 0x8($a0)
    beq $v1, $zero, 4f
     nop
    lw $v0, 0x4($a0)
    sw $v0, 0x4($v1)
4:
    lw $v1, 0x4($a0)
    lw $v0, 0x8($a0)
    sw $v0, 0x8($v1)
    lw $v1, 0x10($a0)
    beq $v1, $zero, 5f
     nop
    lw $v0, 0xC($a0)
    sw $v0, 0xC($v1)
5:
    lw $v1, 0xC($a0)
    lw $v0, 0x10($a0)
    jr $ra
     sw $v0, 0x10($v1)

# @routine 8006FF90 DrawAdd
# WHAT IT DOES: Has something drawn in this picture: the call nearly
#   everything that is seen goes through.
# HOW: Puts a record of the routine and its argument first in the layer, so
#   what is added last is drawn first. Nothing happens when there is no such
#   view or no memory. The list is empty again after the picture.
# Entry: the view's number, the layer from 0 to 7, the routine that adds to
#   the display list, its argument, which must last until then. Exit:
#   nothing.
.section .text.DrawAdd, "ax", @progbits
.globl DrawAdd
DrawAdd:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    andi $a0, $a0, 0xFFFF
    sll $a0, $a0, 2
    sw $ra, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lui $s0, %hi(view_by_id)
    addu $s0, $s0, $a0
    lw $s0, %lo(view_by_id)($s0)
    addu $s3, $a3, $zero
    beq $s0, $zero, 1f
     addu $s1, $a1, $zero
    jal NodeAlloc
     li $a0, 0x10
    addu $a0, $v0, $zero
    beq $a0, $zero, 1f
     andi $v0, $s1, 0xFF
    sll $v0, $v0, 4
    addu $v0, $s0, $v0
    lw $v1, 0x18($v0)
    sw $s2, 0x4($a0)
    sw $s3, 0x8($a0)
    sb $s1, 0xF($a0)
    sw $v1, 0x0($a0)
    sw $a0, 0x18($v0)
1:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8007001C DrawAddToView
# WHAT IT DOES: Has something drawn in a given view. Nothing is known to
#   reach it.
# HOW: As DrawAdd, without looking the view up.
# Entry: the view, the layer, the routine, its argument. Exit: nothing.
.section .text.DrawAddToView, "ax", @progbits
.globl DrawAddToView
DrawAddToView:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a3, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x20($sp)
    jal NodeAlloc
     li $a0, 0x10
    addu $a0, $v0, $zero
    beq $a0, $zero, 1f
     andi $v0, $s0, 0xFF
    sll $v0, $v0, 4
    addu $v0, $s1, $v0
    lw $v1, 0x18($v0)
    sw $s2, 0x4($a0)
    sw $s3, 0x8($a0)
    sb $s0, 0xF($a0)
    sw $v1, 0x0($a0)
    sw $a0, 0x18($v0)
1:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80070094 DrawAddToGroup
# WHAT IT DOES: Has something drawn in all views of a group. Nothing is known
#   to reach it.
# HOW: As DrawAdd, with a record for each of the views, the whole
#   screen too.
# Entry: the group, the layer, the routine, its argument. Exit: nothing.
.section .text.DrawAddToGroup, "ax", @progbits
.globl DrawAddToGroup
DrawAddToGroup:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    addu $s4, $a2, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a3, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s0, 0x10($sp)
    lui $s0, %hi(view_screen)
    addiu $s0, $s0, %lo(view_screen)
    sw $ra, 0x28($sp)
    sw $s3, 0x1C($sp)
    beq $s0, $zero, 3f
     sw $s2, 0x18($sp)
    andi $s3, $a0, 0xFFFF
    andi $v0, $s1, 0xFF
    sll $s2, $v0, 4
1:
    lhu $v0, 0xDA($s0)
    bne $v0, $s3, 2f
     nop
    jal NodeAlloc
     li $a0, 0x10
    addu $a0, $v0, $zero
    beq $a0, $zero, 2f
     addu $v0, $s0, $s2
    lw $v1, 0x18($v0)
    sw $s4, 0x4($a0)
    sw $s5, 0x8($a0)
    sb $s1, 0xF($a0)
    sw $v1, 0x0($a0)
    sw $a0, 0x18($v0)
2:
    lw $s0, 0x10($s0)
    bne $s0, $zero, 1b
     nop
3:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80070140 PlaceTooFar
# WHAT IT DOES: Whether something is too far from the camera to be drawn.
# HOW: Looks along each axis by itself; the view is the one being drawn.
# Entry: the place. Exit: 1 when it is too far, else 0.
.section .text.PlaceTooFar, "ax", @progbits
.globl PlaceTooFar
PlaceTooFar:
    lui $a1, %hi(view_now)
    lw $a1, %lo(view_now)($a1)
    lw $v1, 0x0($a0)
    lw $v0, 0x134($a1)
    lui $a3, 0xFEA                       # 0x0FEA0000
    lui $a2, 0x1FD4                      # 0x1FD40000
    subu $v0, $v0, $v1
    addu $v0, $v0, $a3
    sltu $v0, $a2, $v0
    bne $v0, $zero, 1f
     li $v0, 0x1
    lw $v0, 0x138($a1)
    lw $v1, 0x4($a0)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a3
    sltu $v0, $a2, $v0
    bne $v0, $zero, 1f
     li $v0, 0x1
    lw $v0, 0x13C($a1)
    lw $v1, 0x8($a0)
    subu $v0, $v0, $v1
    addu $v0, $v0, $a3
    sltu $v0, $a2, $v0
1:
    jr $ra
     nop
