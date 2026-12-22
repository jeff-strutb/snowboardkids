# The four views the screen can be split into: where each lies, its viewport
# and its two perspectives.

.set noreorder
.set noat
.set nomacro

# @routine 800704F0 ViewsReset
# WHAT IT DOES: Turns all four views off and gives them their first values.
# HOW: The viewport's depth part is the full range: 0x1FF wide around 0x1FF.
# Entry: nothing. Exit: nothing.
.section .text.ViewsReset, "ax", @progbits
.globl ViewsReset
ViewsReset:
    lui $at, %hi(views+0x6)
    sb $zero, %lo(views)($at)
    sb $zero, %lo(views+0x1)($at)
    sb $zero, %lo(views+0x2)($at)
    sb $zero, %lo(views+0x3)($at)
    sb $zero, %lo(views+0x4)($at)
    sb $zero, %lo(views+0x5)($at)
    sb $zero, %lo(views+0x6)($at)
    lui $at, %hi(first_view_fade)
    sh $zero, %lo(first_view_fade)($at)
    lui $at, %hi(views+0x16)
    li $t6, 0x1FF
    sh $t6, %lo(views+0x14)($at)
    sh $zero, %lo(views+0x16)($at)
    lui $at, %hi(views+0x1E)
    li $t7, 0x1FF
    sh $t7, %lo(views+0x1C)($at)
    sh $zero, %lo(views+0x1E)($at)
    lui $at, %hi(views+0xB6)
    sb $zero, %lo(views+0xB0)($at)
    sb $zero, %lo(views+0xB1)($at)
    sb $zero, %lo(views+0xB2)($at)
    sb $zero, %lo(views+0xB3)($at)
    sb $zero, %lo(views+0xB4)($at)
    sb $zero, %lo(views+0xB5)($at)
    sb $zero, %lo(views+0xB6)($at)
    lui $at, %hi(views+0xB8)
    sh $zero, %lo(views+0xB8)($at)
    lui $at, %hi(views+0xC6)
    li $t8, 0x1FF
    sh $t8, %lo(views+0xC4)($at)
    sh $zero, %lo(views+0xC6)($at)
    lui $at, %hi(views+0xCE)
    li $t9, 0x1FF
    sh $t9, %lo(views+0xCC)($at)
    sh $zero, %lo(views+0xCE)($at)
    lui $at, %hi(views+0x166)
    sb $zero, %lo(views+0x160)($at)
    sb $zero, %lo(views+0x161)($at)
    sb $zero, %lo(views+0x162)($at)
    sb $zero, %lo(views+0x163)($at)
    sb $zero, %lo(views+0x164)($at)
    sb $zero, %lo(views+0x165)($at)
    sb $zero, %lo(views+0x166)($at)
    lui $at, %hi(views+0x168)
    sh $zero, %lo(views+0x168)($at)
    lui $at, %hi(views+0x176)
    li $t0, 0x1FF
    sh $t0, %lo(views+0x174)($at)
    sh $zero, %lo(views+0x176)($at)
    lui $at, %hi(views+0x17E)
    li $t1, 0x1FF
    sh $t1, %lo(views+0x17C)($at)
    sh $zero, %lo(views+0x17E)($at)
    lui $at, %hi(views+0x216)
    sb $zero, %lo(views+0x210)($at)
    sb $zero, %lo(views+0x211)($at)
    sb $zero, %lo(views+0x212)($at)
    sb $zero, %lo(views+0x213)($at)
    sb $zero, %lo(views+0x214)($at)
    sb $zero, %lo(views+0x215)($at)
    sb $zero, %lo(views+0x216)($at)
    lui $at, %hi(views+0x218)
    sh $zero, %lo(views+0x218)($at)
    lui $at, %hi(views+0x226)
    li $t2, 0x1FF
    sh $t2, %lo(views+0x224)($at)
    sh $zero, %lo(views+0x226)($at)
    lui $at, %hi(views+0x22E)
    li $t3, 0x1FF
    sh $t3, %lo(views+0x22C)($at)
    jr $ra
     sh $zero, %lo(views+0x22E)($at)

# @routine 80070614 ViewClose
# WHAT IT DOES: Turns one view off and gives it its first values.
# HOW: As ViewsReset, for one.
# Entry: the view's number. Exit: nothing.
.section .text.ViewClose, "ax", @progbits
.globl ViewClose
ViewClose:
    sll $t6, $a0, 2
    subu $t6, $t6, $a0
    sll $t6, $t6, 2
    subu $t6, $t6, $a0
    lui $t7, %hi(views)
    addiu $t7, $t7, %lo(views)
    sll $t6, $t6, 4
    addu $v0, $t6, $t7
    li $v1, 0x1FF
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x2($v0)
    sb $zero, 0x3($v0)
    sb $zero, 0x4($v0)
    sb $zero, 0x5($v0)
    sb $zero, 0x6($v0)
    sh $zero, 0x8($v0)
    sh $v1, 0x14($v0)
    sh $zero, 0x16($v0)
    sh $v1, 0x1C($v0)
    jr $ra
     sh $zero, 0x1E($v0)

# @routine 8007066C ViewOpen
# WHAT IT DOES: Opens a view that sees 2800 far, as most courses are shown.
# HOW: Centre and size become the machine's viewport, in quarter pixels, and
#   the edges to draw between, cut to the screen. The edges are written over
#   themselves once on the way. A view that lies outside is marked not visible.
#   The scene is seen from 10 to 2800, what lies behind it to 15000.
# Entry: the view's number; its centre; the width and height it may draw on;
#   the width and height of the viewport; their ratio.
#   Exit: nothing.
.section .text.ViewOpen, "ax", @progbits
.globl ViewOpen
ViewOpen:
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    lui $t8, %hi(views)
    addiu $t8, $t8, %lo(views)
    sll $t7, $t7, 4
    addu $v0, $t7, $t8
    addiu $sp, $sp, -0x30
    sw $a3, 0x3C($sp)
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    sll $t1, $a1, 2
    lhu $t3, 0x46($sp)
    lhu $t5, 0x4A($sp)
    lhu $t0, 0x42($sp)
    sh $t1, 0x18($v0)
    li $t9, 0x1
    sll $t2, $a2, 2
    sll $t6, $t5, 1
    sb $t9, 0x0($v0)
    sh $t2, 0x1A($v0)
    sll $t4, $t3, 1
    sh $t4, 0x10($v0)
    sh $t6, 0x12($v0)
    sw $ra, 0x24($sp)
    bgez $a3, 1f
     sra $v1, $a3, 1
    addiu $at, $a3, 0x1
    sra $v1, $at, 1
1:
    addu $t1, $v1, $a1
    sh $t1, 0xAC($v0)
    lh $t5, 0xAC($v0)
    subu $t7, $a1, $v1
    sh $t7, 0xA8($v0)
    bgez $t0, 2f
     sra $t8, $t0, 1
    addiu $at, $t0, 0x1
    sra $t8, $at, 1
2:
    subu $t9, $a2, $t8
    addu $t2, $t8, $a2
    sh $t9, 0xAA($v0)
    sh $t2, 0xAE($v0)
    sh $t5, 0xAC($v0)
    lh $t3, 0xA8($v0)
    lh $t4, 0xAA($v0)
    lh $t6, 0xAE($v0)
    lh $t8, 0xAC($v0)
    li $t7, 0x1
    sb $t7, 0x1($v0)
    sh $t3, 0xA8($v0)
    sh $t4, 0xAA($v0)
    bgez $t8, 3f
     sh $t6, 0xAE($v0)
    sb $zero, 0x1($v0)
3:
    lh $t9, 0xAE($v0)
    addiu $a0, $v0, 0x28
    bgez $t9, 4f
     addiu $a1, $v0, 0x20
    sb $zero, 0x1($v0)
4:
    lh $t1, 0xA8($v0)
    lui $a2, 0x428C                      # 0x428C0000
    slti $at, $t1, 0x140
    bne $at, $zero, 5f
     nop
    sb $zero, 0x1($v0)
5:
    lh $t2, 0xAA($v0)
    li $t6, 0x13F
    slti $at, $t2, 0xF0
    bne $at, $zero, 6f
     nop
    sb $zero, 0x1($v0)
6:
    lh $t3, 0xA8($v0)
    li $t8, 0xEF
    bgez $t3, 7f
     nop
    sh $zero, 0xA8($v0)
7:
    lh $t4, 0xAA($v0)
    nop
    bgez $t4, 8f
     nop
    sh $zero, 0xAA($v0)
8:
    lh $t5, 0xAC($v0)
    nop
    slti $at, $t5, 0x140
    bne $at, $zero, 9f
     nop
    sh $t6, 0xAC($v0)
9:
    lh $t7, 0xAE($v0)
    nop
    slti $at, $t7, 0xF0
    bne $at, $zero, 10f
     lui $at, 0x4120                      # 0x41200000
    sh $t8, 0xAE($v0)
    lui $at, 0x4120                      # 10f
10:
    mtc1 $at, $f4
    lui $at, 0x452F                      # 2800f
    mtc1 $at, $f6
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f8
    lw $a3, 0x4C($sp)
    sw $v0, 0x2C($sp)
    swc1 $f4, 0x10($sp)
    swc1 $f6, 0x14($sp)
    jal guPerspective
     swc1 $f8, 0x18($sp)
    lui $at, 0x4120                      # 10f
    mtc1 $at, $f10
    lui $at, %hi(D_800E1530)
    lwc1 $f16, %lo(D_800E1530)($at)      # 15000f
    lw $v0, 0x2C($sp)
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f18
    lw $a3, 0x4C($sp)
    lui $a2, 0x428C                      # 0x428C0000
    swc1 $f10, 0x10($sp)
    swc1 $f16, 0x14($sp)
    addiu $a0, $v0, 0x68
    addiu $a1, $v0, 0x22
    jal guPerspective
     swc1 $f18, 0x18($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80070860 ViewOpenWithAngle
# WHAT IT DOES: Opens a view with its own angle and distance.
# HOW: As ViewOpen, the angle and the first distance from the caller.
# Entry: the view's number; its centre; the width and height it may draw on;
#   the width and height of the viewport; their ratio; the angle in
#   degrees; how far it sees.
#   Exit: nothing.
.section .text.ViewOpenWithAngle, "ax", @progbits
.globl ViewOpenWithAngle
ViewOpenWithAngle:
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    lui $t8, %hi(views)
    addiu $t8, $t8, %lo(views)
    sll $t7, $t7, 4
    addu $v0, $t7, $t8
    addiu $sp, $sp, -0x30
    sw $a3, 0x3C($sp)
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    sll $t1, $a1, 2
    lhu $t3, 0x46($sp)
    lhu $t5, 0x4A($sp)
    lhu $t0, 0x42($sp)
    sh $t1, 0x18($v0)
    li $t9, 0x1
    sll $t2, $a2, 2
    sll $t6, $t5, 1
    sb $t9, 0x0($v0)
    sh $t2, 0x1A($v0)
    sll $t4, $t3, 1
    sh $t4, 0x10($v0)
    sh $t6, 0x12($v0)
    sw $ra, 0x24($sp)
    bgez $a3, 1f
     sra $v1, $a3, 1
    addiu $at, $a3, 0x1
    sra $v1, $at, 1
1:
    addu $t1, $v1, $a1
    sh $t1, 0xAC($v0)
    lh $t5, 0xAC($v0)
    subu $t7, $a1, $v1
    sh $t7, 0xA8($v0)
    bgez $t0, 2f
     sra $t8, $t0, 1
    addiu $at, $t0, 0x1
    sra $t8, $at, 1
2:
    subu $t9, $a2, $t8
    addu $t2, $t8, $a2
    sh $t9, 0xAA($v0)
    sh $t2, 0xAE($v0)
    sh $t5, 0xAC($v0)
    lh $t3, 0xA8($v0)
    lh $t4, 0xAA($v0)
    lh $t6, 0xAE($v0)
    lh $t8, 0xAC($v0)
    li $t7, 0x1
    sb $t7, 0x1($v0)
    sh $t3, 0xA8($v0)
    sh $t4, 0xAA($v0)
    bgez $t8, 3f
     sh $t6, 0xAE($v0)
    sb $zero, 0x1($v0)
3:
    lh $t9, 0xAE($v0)
    addiu $a0, $v0, 0x28
    bgez $t9, 4f
     addiu $a1, $v0, 0x20
    sb $zero, 0x1($v0)
4:
    lh $t1, 0xA8($v0)
    nop
    slti $at, $t1, 0x140
    bne $at, $zero, 5f
     nop
    sb $zero, 0x1($v0)
5:
    lh $t2, 0xAA($v0)
    li $t6, 0x13F
    slti $at, $t2, 0xF0
    bne $at, $zero, 6f
     nop
    sb $zero, 0x1($v0)
6:
    lh $t3, 0xA8($v0)
    li $t8, 0xEF
    bgez $t3, 7f
     nop
    sh $zero, 0xA8($v0)
7:
    lh $t4, 0xAA($v0)
    nop
    bgez $t4, 8f
     nop
    sh $zero, 0xAA($v0)
8:
    lh $t5, 0xAC($v0)
    nop
    slti $at, $t5, 0x140
    bne $at, $zero, 9f
     nop
    sh $t6, 0xAC($v0)
9:
    lh $t7, 0xAE($v0)
    nop
    slti $at, $t7, 0xF0
    bne $at, $zero, 10f
     lh $t9, 0x52($sp)
    sh $t8, 0xAE($v0)
    lh $t9, 0x52($sp)
10:
    lw $t1, 0x54($sp)
    mtc1 $t9, $f4
    lui $at, 0x4120                      # 10f
    cvt.s.w $f0, $f4
    mtc1 $at, $f6
    mtc1 $t1, $f8
    lui $at, 0x3F00                      # 0.5f
    cvt.s.w $f10, $f8
    mtc1 $at, $f16
    mfc1 $a2, $f0
    lw $a3, 0x4C($sp)
    swc1 $f10, 0x14($sp)
    swc1 $f0, 0x28($sp)
    sw $v0, 0x2C($sp)
    swc1 $f6, 0x10($sp)
    jal guPerspective
     swc1 $f16, 0x18($sp)
    lui $at, 0x4120                      # 10f
    mtc1 $at, $f18
    lui $at, %hi(D_800E1534)
    lwc1 $f4, %lo(D_800E1534)($at)       # 15000f
    lw $v0, 0x2C($sp)
    lwc1 $f0, 0x28($sp)
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f6
    lw $a3, 0x4C($sp)
    mfc1 $a2, $f0
    swc1 $f18, 0x10($sp)
    swc1 $f4, 0x14($sp)
    addiu $a0, $v0, 0x68
    addiu $a1, $v0, 0x22
    jal guPerspective
     swc1 $f6, 0x18($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80070A70 ViewOpenNear
# WHAT IT DOES: Opens a view that sees 1000 far, for the seventh course.
# HOW: As ViewOpen with 1000 for 2800.
# Entry: the view's number; its centre; the width and height it may draw on;
#   the width and height of the viewport; their ratio.
#   Exit: nothing.
.section .text.ViewOpenNear, "ax", @progbits
.globl ViewOpenNear
ViewOpenNear:
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    lui $t8, %hi(views)
    addiu $t8, $t8, %lo(views)
    sll $t7, $t7, 4
    addu $v0, $t7, $t8
    addiu $sp, $sp, -0x30
    sw $a3, 0x3C($sp)
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    sll $t1, $a1, 2
    lhu $t3, 0x46($sp)
    lhu $t5, 0x4A($sp)
    lhu $t0, 0x42($sp)
    sh $t1, 0x18($v0)
    li $t9, 0x1
    sll $t2, $a2, 2
    sll $t6, $t5, 1
    sb $t9, 0x0($v0)
    sh $t2, 0x1A($v0)
    sll $t4, $t3, 1
    sh $t4, 0x10($v0)
    sh $t6, 0x12($v0)
    sw $ra, 0x24($sp)
    bgez $a3, 1f
     sra $v1, $a3, 1
    addiu $at, $a3, 0x1
    sra $v1, $at, 1
1:
    addu $t1, $v1, $a1
    sh $t1, 0xAC($v0)
    lh $t5, 0xAC($v0)
    subu $t7, $a1, $v1
    sh $t7, 0xA8($v0)
    bgez $t0, 2f
     sra $t8, $t0, 1
    addiu $at, $t0, 0x1
    sra $t8, $at, 1
2:
    subu $t9, $a2, $t8
    addu $t2, $t8, $a2
    sh $t9, 0xAA($v0)
    sh $t2, 0xAE($v0)
    sh $t5, 0xAC($v0)
    lh $t3, 0xA8($v0)
    lh $t4, 0xAA($v0)
    lh $t6, 0xAE($v0)
    lh $t8, 0xAC($v0)
    li $t7, 0x1
    sb $t7, 0x1($v0)
    sh $t3, 0xA8($v0)
    sh $t4, 0xAA($v0)
    bgez $t8, 3f
     sh $t6, 0xAE($v0)
    sb $zero, 0x1($v0)
3:
    lh $t9, 0xAE($v0)
    addiu $a0, $v0, 0x28
    bgez $t9, 4f
     addiu $a1, $v0, 0x20
    sb $zero, 0x1($v0)
4:
    lh $t1, 0xA8($v0)
    lui $a2, 0x428C                      # 0x428C0000
    slti $at, $t1, 0x140
    bne $at, $zero, 5f
     nop
    sb $zero, 0x1($v0)
5:
    lh $t2, 0xAA($v0)
    li $t6, 0x13F
    slti $at, $t2, 0xF0
    bne $at, $zero, 6f
     nop
    sb $zero, 0x1($v0)
6:
    lh $t3, 0xA8($v0)
    li $t8, 0xEF
    bgez $t3, 7f
     nop
    sh $zero, 0xA8($v0)
7:
    lh $t4, 0xAA($v0)
    nop
    bgez $t4, 8f
     nop
    sh $zero, 0xAA($v0)
8:
    lh $t5, 0xAC($v0)
    nop
    slti $at, $t5, 0x140
    bne $at, $zero, 9f
     nop
    sh $t6, 0xAC($v0)
9:
    lh $t7, 0xAE($v0)
    nop
    slti $at, $t7, 0xF0
    bne $at, $zero, 10f
     lui $at, 0x4120                      # 0x41200000
    sh $t8, 0xAE($v0)
    lui $at, 0x4120                      # 10f
10:
    mtc1 $at, $f4
    lui $at, 0x447A                      # 1000f
    mtc1 $at, $f6
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f8
    lw $a3, 0x4C($sp)
    sw $v0, 0x2C($sp)
    swc1 $f4, 0x10($sp)
    swc1 $f6, 0x14($sp)
    jal guPerspective
     swc1 $f8, 0x18($sp)
    lui $at, 0x4120                      # 10f
    mtc1 $at, $f10
    lui $at, %hi(D_800E1538)
    lwc1 $f16, %lo(D_800E1538)($at)      # 15000f
    lw $v0, 0x2C($sp)
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f18
    lw $a3, 0x4C($sp)
    lui $a2, 0x428C                      # 0x428C0000
    swc1 $f10, 0x10($sp)
    swc1 $f16, 0x14($sp)
    addiu $a0, $v0, 0x68
    addiu $a1, $v0, 0x22
    jal guPerspective
     swc1 $f18, 0x18($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80070C64 ViewOpenFar
# WHAT IT DOES: Opens a view that sees 10000 far, for the screens outside a race.
# HOW: As ViewOpen with 10000 for 2800.
# Entry: the view's number; its centre; the width and height it may draw on;
#   the width and height of the viewport; their ratio.
#   Exit: nothing.
.section .text.ViewOpenFar, "ax", @progbits
.globl ViewOpenFar
ViewOpenFar:
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    lui $t8, %hi(views)
    addiu $t8, $t8, %lo(views)
    sll $t7, $t7, 4
    addu $v0, $t7, $t8
    addiu $sp, $sp, -0x30
    sw $a3, 0x3C($sp)
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    sll $t1, $a1, 2
    lhu $t3, 0x46($sp)
    lhu $t5, 0x4A($sp)
    lhu $t0, 0x42($sp)
    sh $t1, 0x18($v0)
    li $t9, 0x1
    sll $t2, $a2, 2
    sll $t6, $t5, 1
    sb $t9, 0x0($v0)
    sh $t2, 0x1A($v0)
    sll $t4, $t3, 1
    sh $t4, 0x10($v0)
    sh $t6, 0x12($v0)
    sw $ra, 0x24($sp)
    bgez $a3, 1f
     sra $v1, $a3, 1
    addiu $at, $a3, 0x1
    sra $v1, $at, 1
1:
    addu $t1, $v1, $a1
    sh $t1, 0xAC($v0)
    lh $t5, 0xAC($v0)
    subu $t7, $a1, $v1
    sh $t7, 0xA8($v0)
    bgez $t0, 2f
     sra $t8, $t0, 1
    addiu $at, $t0, 0x1
    sra $t8, $at, 1
2:
    subu $t9, $a2, $t8
    addu $t2, $t8, $a2
    sh $t9, 0xAA($v0)
    sh $t2, 0xAE($v0)
    sh $t5, 0xAC($v0)
    lh $t3, 0xA8($v0)
    lh $t4, 0xAA($v0)
    lh $t6, 0xAE($v0)
    lh $t8, 0xAC($v0)
    li $t7, 0x1
    sb $t7, 0x1($v0)
    sh $t3, 0xA8($v0)
    sh $t4, 0xAA($v0)
    bgez $t8, 3f
     sh $t6, 0xAE($v0)
    sb $zero, 0x1($v0)
3:
    lh $t9, 0xAE($v0)
    addiu $a0, $v0, 0x28
    bgez $t9, 4f
     addiu $a1, $v0, 0x20
    sb $zero, 0x1($v0)
4:
    lh $t1, 0xA8($v0)
    lui $a2, 0x428C                      # 0x428C0000
    slti $at, $t1, 0x140
    bne $at, $zero, 5f
     nop
    sb $zero, 0x1($v0)
5:
    lh $t2, 0xAA($v0)
    li $t6, 0x13F
    slti $at, $t2, 0xF0
    bne $at, $zero, 6f
     nop
    sb $zero, 0x1($v0)
6:
    lh $t3, 0xA8($v0)
    li $t8, 0xEF
    bgez $t3, 7f
     nop
    sh $zero, 0xA8($v0)
7:
    lh $t4, 0xAA($v0)
    nop
    bgez $t4, 8f
     nop
    sh $zero, 0xAA($v0)
8:
    lh $t5, 0xAC($v0)
    nop
    slti $at, $t5, 0x140
    bne $at, $zero, 9f
     nop
    sh $t6, 0xAC($v0)
9:
    lh $t7, 0xAE($v0)
    nop
    slti $at, $t7, 0xF0
    bne $at, $zero, 10f
     lui $at, 0x4120                      # 0x41200000
    sh $t8, 0xAE($v0)
    lui $at, 0x4120                      # 10f
10:
    mtc1 $at, $f4
    lui $at, %hi(D_800E153C)
    lwc1 $f6, %lo(D_800E153C)($at)       # 10000f
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f8
    lw $a3, 0x4C($sp)
    sw $v0, 0x2C($sp)
    swc1 $f4, 0x10($sp)
    swc1 $f6, 0x14($sp)
    jal guPerspective
     swc1 $f8, 0x18($sp)
    lui $at, 0x4120                      # 10f
    mtc1 $at, $f10
    lui $at, %hi(D_800E1540)
    lwc1 $f16, %lo(D_800E1540)($at)      # 15000f
    lw $v0, 0x2C($sp)
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f18
    lw $a3, 0x4C($sp)
    lui $a2, 0x428C                      # 0x428C0000
    swc1 $f10, 0x10($sp)
    swc1 $f16, 0x14($sp)
    addiu $a0, $v0, 0x68
    addiu $a1, $v0, 0x22
    jal guPerspective
     swc1 $f18, 0x18($sp)
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80070E58 ViewSetColor
# WHAT IT DOES: Has a view cleared with a colour. Nothing is known to reach it.
# HOW: Sets clear_colour and the three bytes after it.
# Entry: the view's number, the colour. Exit: nothing.
.section .text.ViewSetColor, "ax", @progbits
.globl ViewSetColor
ViewSetColor:
    sll $t6, $a0, 2
    subu $t6, $t6, $a0
    sll $t6, $t6, 2
    subu $t6, $t6, $a0
    lui $t7, %hi(views)
    addiu $t7, $t7, %lo(views)
    sll $t6, $t6, 4
    addu $v0, $t6, $t7
    li $t8, 0x1
    sb $t8, 0x3($v0)
    sb $a1, 0x4($v0)
    sb $a2, 0x5($v0)
    jr $ra
     sb $a3, 0x6($v0)

# @routine 80070E90 ViewMark
# WHAT IT DOES: Has the depth of a view cleared before it is drawn.
# HOW: Sets clear_depth.
# Entry: the view's number. Exit: nothing.
.section .text.ViewMark, "ax", @progbits
.globl ViewMark
ViewMark:
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 4
    lui $at, %hi(views+0x2)
    addu $at, $at, $t7
    li $t6, 0x1
    jr $ra
     sb $t6, %lo(views+0x2)($at)
