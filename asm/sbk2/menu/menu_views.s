# The views of the menu screens that show models: one that fills the screen, or
# one for each player, with the lens, the light and the fog they share.

.set noreorder
.set noat
.set nomacro

# @routine 80027CA0 MenuViewFullScreen
# WHAT IT DOES: Sets up a view that fills the screen.
# HOW: Lists it at its depth, then sets its size, its window, its lens, its fog, its eye 0x20 back, no fade, and one lamp.
# Entry: the view, its number, its depth, 0 for one that clears what is behind it. Exit: nothing.
.section .text.MenuViewFullScreen, "ax", @progbits
.globl MenuViewFullScreen
MenuViewFullScreen:
    addiu $sp, $sp, -0x50
    sw $s0, 0x40($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x44($sp)
    addu $s1, $a1, $zero
    addu $v1, $a2, $zero
    andi $a3, $a3, 0xFF
    bne $a3, $zero, 1f
     sw $ra, 0x48($sp)
    li $v0, 0x1
    j 2f
     sw $v0, 0x10($sp)
1:
    sw $zero, 0x10($sp)
    addu $a0, $s0, $zero
2:
    addu $a1, $zero, $zero
    andi $a2, $s1, 0xFF
    jal ViewAdd
     andi $a3, $v1, 0xFF
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    nop
    mfc1 $a1, $f0
    addu $a0, $s0, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    addu $a0, $s0, $zero
    andi $a1, $s1, 0xFF
    jal ViewSetGroup
     addiu $a1, $a1, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x98
    li $v0, -0x70
    sw $v0, 0x10($sp)
    li $v0, 0x97
    sw $v0, 0x14($sp)
    li $v0, 0x6F
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    lui $a1, 0x4248                      # 0x42480000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x457A                      # 4000f
    mtc1 $at, $f0
    addu $a0, $s0, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    li $a1, 0x3D4
    li $a2, 0x3E6
    lhu $a0, 0xDA($s0)
    li $a3, 0x64
    li $v0, 0x64
    sw $v0, 0x10($sp)
    jal ViewGroupSetFog
     sw $v0, 0x14($sp)
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x20                        # 0x00200000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    lhu $a0, 0xDA($s0)
    lui $a2, %hi(menu_lamp)
    addiu $a2, $a2, %lo(menu_lamp)
    lui $a3, %hi(menu_ambient)
    addiu $a3, $a3, %lo(menu_ambient)
    jal ViewGroupSetLights
     li $a1, 0x1
    lw $ra, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80027E04 MenuViewsHalves
# WHAT IT DOES: Sets up the views of two players, one above the other.
# HOW: Lists one for each player with the fog, eye and lamp of MenuViewFullScreen, then gives the first two half the screen's height each.
# Entry: the views in a row, the first one's number, their depth, 0 for ones that clear what is behind them. Exit: nothing.
.section .text.MenuViewsHalves, "ax", @progbits
.globl MenuViewsHalves
MenuViewsHalves:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0xA0
    sw $s2, 0x50($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x58($sp)
    addu $s4, $s2, $zero
    sw $s3, 0x54($sp)
    addu $s3, $zero, $zero
    sw $ra, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    sdc1 $f30, 0x98($sp)
    sdc1 $f28, 0x90($sp)
    sdc1 $f26, 0x88($sp)
    sdc1 $f24, 0x80($sp)
    sdc1 $f22, 0x78($sp)
    sdc1 $f20, 0x70($sp)
    lbu $v0, 0x8($v0)
    addu $s5, $a2, $zero
    blez $v0, 3f
     addu $s7, $a3, $zero
    li $s6, 0x64
    andi $s1, $a1, 0xFF
1:
    andi $v0, $s7, 0xFF
    bnel $v0, $zero, 2f
     sw $zero, 0x10($sp)
    li $v0, 0x1
    sw $v0, 0x10($sp)
2:
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    andi $a2, $s1, 0xFFFF
    jal ViewAdd
     andi $a3, $s5, 0xFF
    addu $a0, $s2, $zero
    addiu $s1, $s1, 0x1
    andi $s0, $s1, 0xFFFF
    jal ViewSetGroup
     addu $a1, $s0, $zero
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x20                        # 0x00200000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s2)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addu $a0, $s0, $zero
    lui $a2, %hi(menu_lamp)
    addiu $a2, $a2, %lo(menu_lamp)
    lui $a3, %hi(menu_ambient)
    addiu $a3, $a3, %lo(menu_ambient)
    jal ViewGroupSetLights
     li $a1, 0x1
    addu $a0, $s0, $zero
    li $a1, 0x3E3
    li $a2, 0x3E7
    li $a3, 0x64
    sw $s6, 0x10($sp)
    jal ViewGroupSetFog
     sw $s6, 0x14($sp)
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1D8
3:
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    li $a2, -0x35
    li $a3, -0xA0
    li $s2, -0x34
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f28
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f30
    li $s1, 0xA0
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f28
    mfc1 $a2, $f30
    nop
    jal ViewSetScale
     addu $a0, $s4, $zero
    lui $at, 0x4248                      # 50f
    mtc1 $at, $f20
    lui $at, 0x402A                      # 0x402AAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f22
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f24
    lui $at, 0x453B                      # 0x453B8000
    ori $at, $at, 0x8000
    mtc1 $at, $f26
    addu $a0, $s4, $zero
    mfc1 $a1, $f20
    mfc1 $a2, $f22
    mfc1 $a3, $f24
    addiu $s4, $s4, 0x1D8
    jal ViewSetLens
     swc1 $f26, 0x10($sp)
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    li $a2, 0x35
    li $a3, -0xA0
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f28
    mfc1 $a2, $f30
    nop
    jal ViewSetScale
     addu $a0, $s4, $zero
    mfc1 $a1, $f20
    mfc1 $a2, $f22
    mfc1 $a3, $f24
    addu $a0, $s4, $zero
    jal ViewSetLens
     swc1 $f26, 0x10($sp)
    lw $ra, 0x68($sp)
    lw $s7, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    ldc1 $f30, 0x98($sp)
    ldc1 $f28, 0x90($sp)
    ldc1 $f26, 0x88($sp)
    ldc1 $f24, 0x80($sp)
    ldc1 $f22, 0x78($sp)
    ldc1 $f20, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 80028074 MenuViewsQuarters
# WHAT IT DOES: Sets up the views of three or four players, a quarter of the screen each.
# HOW: Lists them as MenuViewsHalves does, then gives them the corners: left above, left below, right above, right below.
# Entry: the views in a row, the first one's number, their depth, 0 for ones that clear what is behind them. Exit: nothing.
.section .text.MenuViewsQuarters, "ax", @progbits
.globl MenuViewsQuarters
MenuViewsQuarters:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x98
    sw $s2, 0x50($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x54($sp)
    addu $s3, $s2, $zero
    sw $s4, 0x58($sp)
    addu $s4, $zero, $zero
    sw $ra, 0x68($sp)
    sw $s7, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s1, 0x4C($sp)
    sw $s0, 0x48($sp)
    sdc1 $f28, 0x90($sp)
    sdc1 $f26, 0x88($sp)
    sdc1 $f24, 0x80($sp)
    sdc1 $f22, 0x78($sp)
    sdc1 $f20, 0x70($sp)
    lbu $v0, 0x8($v0)
    addu $s5, $a2, $zero
    blez $v0, 3f
     addu $s7, $a3, $zero
    li $s6, 0x64
    andi $s1, $a1, 0xFF
1:
    andi $v0, $s7, 0xFF
    bnel $v0, $zero, 2f
     sw $zero, 0x10($sp)
    li $v0, 0x1
    sw $v0, 0x10($sp)
2:
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    andi $a2, $s1, 0xFFFF
    jal ViewAdd
     andi $a3, $s5, 0xFF
    addu $a0, $s2, $zero
    addiu $s1, $s1, 0x1
    andi $s0, $s1, 0xFFFF
    jal ViewSetGroup
     addu $a1, $s0, $zero
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x20                        # 0x00200000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s2)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addu $a0, $s0, $zero
    lui $a2, %hi(menu_lamp)
    addiu $a2, $a2, %lo(menu_lamp)
    lui $a3, %hi(menu_ambient)
    addiu $a3, $a3, %lo(menu_ambient)
    jal ViewGroupSetLights
     li $a1, 0x1
    addu $a0, $s0, $zero
    li $a1, 0x3E3
    li $a2, 0x3E7
    li $a3, 0x64
    sw $s6, 0x10($sp)
    jal ViewGroupSetFog
     sw $s6, 0x14($sp)
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s4, $s4, 0x1
    slt $v0, $s4, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1D8
3:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x3
    beq $v1, $v0, 4f
     li $v0, 0x4
    beq $v1, $v0, 5f
     addu $a0, $s3, $zero
    j 7f
     nop
4:
    addu $a0, $s3, $zero
    li $a1, -0x49
    li $a2, -0x35
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f20
    li $a3, -0x48
    li $s2, -0x34
    li $s1, 0x48
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s3, $zero
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f22
    lui $at, 0x3FAA                      # 0x3FAAAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f24
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f26
    lui $at, 0x453B                      # 0x453B8000
    ori $at, $at, 0x8000
    mtc1 $at, $f28
    addu $a0, $s3, $zero
    mfc1 $a1, $f22
    mfc1 $a2, $f24
    mfc1 $a3, $f26
    addiu $s3, $s3, 0x1D8
    jal ViewSetLens
     swc1 $f28, 0x10($sp)
    addu $a0, $s3, $zero
    li $a1, -0x49
    li $a2, 0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
    mfc1 $a1, $f22
    mfc1 $a2, $f24
    mfc1 $a3, $f26
    addiu $s3, $s3, 0x1D8
    jal ViewSetLens
     swc1 $f28, 0x10($sp)
    addu $a0, $s3, $zero
    li $a1, 0x49
    j 6f
     li $a2, -0x35
5:
    li $a1, -0x49
    li $a2, -0x35
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f20
    li $a3, -0x48
    li $s2, -0x34
    li $s1, 0x48
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s3, $zero
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f22
    lui $at, 0x3FAA                      # 0x3FAAAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f24
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f26
    lui $at, 0x453B                      # 0x453B8000
    ori $at, $at, 0x8000
    mtc1 $at, $f28
    addu $a0, $s3, $zero
    mfc1 $a1, $f22
    mfc1 $a2, $f24
    mfc1 $a3, $f26
    addiu $s3, $s3, 0x1D8
    jal ViewSetLens
     swc1 $f28, 0x10($sp)
    addu $a0, $s3, $zero
    li $a1, -0x49
    li $a2, 0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
    mfc1 $a1, $f22
    mfc1 $a2, $f24
    mfc1 $a3, $f26
    addiu $s3, $s3, 0x1D8
    jal ViewSetLens
     swc1 $f28, 0x10($sp)
    addu $a0, $s3, $zero
    li $a1, 0x49
    li $a2, -0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s3, $zero
    addu $a0, $s3, $zero
    mfc1 $a1, $f22
    mfc1 $a2, $f24
    mfc1 $a3, $f26
    addiu $s3, $s3, 0x1D8
    jal ViewSetLens
     swc1 $f28, 0x10($sp)
    addu $a0, $s3, $zero
    li $a1, 0x49
    li $a2, 0x35
6:
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    mfc1 $a1, $f20
    addu $a0, $s3, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    mfc1 $a1, $f22
    mfc1 $a2, $f24
    mfc1 $a3, $f26
    addu $a0, $s3, $zero
    jal ViewSetLens
     swc1 $f28, 0x10($sp)
7:
    lw $ra, 0x68($sp)
    lw $s7, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    ldc1 $f28, 0x90($sp)
    ldc1 $f26, 0x88($sp)
    ldc1 $f24, 0x80($sp)
    ldc1 $f22, 0x78($sp)
    ldc1 $f20, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x98
