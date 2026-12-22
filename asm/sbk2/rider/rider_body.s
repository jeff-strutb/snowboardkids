# A rider's body in this frame: each part put where it belongs, the pictures put
# on the draw lists, the sound of his board, and the snow it throws up.

.set noreorder
.set noat
.set nomacro

# @routine 820B8894 RiderBuildBody
# WHAT IT DOES: Builds a rider's body for this frame, has it drawn in every view, gives his board its sound and lets it throw up snow.
# HOW: The turns of the whole rider are joined into the root, which squash_height may shrink; then each part is joined to the one it hangs on, in
#   the order the bones' list gives. While unseen_time runs only his board is drawn, with blinking at its beginning and its end; in a shade of
#   the ground both lights are changed. The sound goes by what he does and then by the ground under him, its loudness by his speed, and for
#   snow its pitch by how far the board stands across his way. Snow comes from two points picked at random on the edges that touch the
#   ground.
# Entry: the rider. Exit: nothing.
# @table 820BB270 RiderBuildBody_table
.section .text.RiderBuildBody, "ax", @progbits
.globl RiderBuildBody
RiderBuildBody:
    addiu $sp, $sp, -0xE0
    sw $s2, 0xC0($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xD8($sp)
    sw $s7, 0xD4($sp)
    sw $s6, 0xD0($sp)
    sw $s5, 0xCC($sp)
    sw $s4, 0xC8($sp)
    sw $s3, 0xC4($sp)
    sw $s1, 0xBC($sp)
    jal SceneMemory
     sw $s0, 0xB8($sp)
    addu $a0, $s2, $zero
    jal RiderModelsSet
     addu $s5, $v0, $zero
    lw $a0, 0x0($s2)
    jal MotionLinksFind
     lh $a1, 0xA8C($s2)
    lw $v1, 0xB84($s2)
    andi $v1, $v1, 0x8
    beq $v1, $zero, 2f
     addu $s4, $v0, $zero
    addiu $a0, $s2, 0x990
    addiu $a1, $s2, 0x970
    addiu $s0, $s2, 0x9F0
    jal XformJoin
     addu $a2, $s0, $zero
    addiu $a0, $s2, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x18
    lui $s0, %hi(turn_scratch)
    addiu $s0, $s0, %lo(turn_scratch)
    addu $a0, $s0, $zero
    jal TurnY
     li $a1, 0x1000
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x800
    beq $v0, $zero, 1f
     addu $a0, $s0, $zero
    addiu $a1, $sp, 0x18
    addiu $s0, $sp, 0x38
    jal XformJoin
     addu $a2, $s0, $zero
    j 3f
     addiu $a0, $s2, 0x9D0
1:
    j 4f
     addiu $a1, $sp, 0x18
2:
    addiu $a0, $s2, 0x990
    addiu $a1, $s2, 0x970
    addiu $s0, $s2, 0x9F0
    jal XformJoin
     addu $a2, $s0, $zero
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x800
    beq $v0, $zero, 3f
     addiu $a0, $s2, 0x9B0
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x18
    addiu $a0, $s2, 0x9D0
    j 4f
     addiu $a1, $sp, 0x18
3:
    addu $a1, $s0, $zero
4:
    jal XformJoin
     addiu $a2, $s2, 0x950
    lw $v0, 0xB88($s2)
    andi $v0, $v0, 0x10
    beq $v0, $zero, 8f
     nop
    lh $v1, 0x956($s2)
    lhu $v0, 0xB9E($s2)
    mult $v1, $v0
    mflo $a0
    nop
    nop
    bltzl $a0, 5f
     addiu $a0, $a0, 0x1FFF
5:
    lh $v1, 0x958($s2)
    lhu $v0, 0xB9E($s2)
    mult $v1, $v0
    mflo $a1
    sra $v0, $a0, 13
    nop
    bgez $a1, 6f
     sh $v0, 0x956($s2)
    addiu $a1, $a1, 0x1FFF
6:
    lh $v1, 0x95A($s2)
    lhu $v0, 0xB9E($s2)
    mult $v1, $v0
    mflo $v1
    sra $v0, $a1, 13
    nop
    bgez $v1, 7f
     sh $v0, 0x958($s2)
    addiu $v1, $v1, 0x1FFF
7:
    sra $v0, $v1, 13
    sh $v0, 0x95A($s2)
8:
    lbu $v0, 0xBB7($s2)
    blez $v0, 15f
     addu $s3, $zero, $zero
    addiu $s1, $sp, 0x18
    addu $s0, $s4, $zero
9:
    lbu $v1, 0x1($s0)
    li $v0, 0xFF
    bne $v1, $v0, 12f
     sll $a1, $v1, 4
    lbu $v1, 0x0($s0)
    li $v0, 0x10
    bne $v1, $v0, 11f
     sll $a0, $v1, 3
    addu $a0, $s1, $zero
    addiu $a1, $s2, 0x928
    jal memcpy
     li $a2, 0x20
    lw $v0, 0xB84($s2)
    lui $v1, 0x80                        # 0x00800000
    and $v0, $v0, $v1
    beq $v0, $zero, 10f
     addu $a0, $s1, $zero
    lh $a1, 0xBA0($s2)
    lh $a2, 0xBA2($s2)
    jal TurnScale
     addu $a3, $a1, $zero
10:
    lbu $v0, 0x0($s0)
    addu $a0, $s1, $zero
    j 13f
     addiu $a1, $s2, 0x950
11:
    addu $a0, $a0, $v1
    sll $a0, $a0, 3
    addu $a0, $a0, $s2
    addiu $a0, $a0, 0x4A8
    addiu $a1, $s2, 0x950
    sll $a2, $v1, 4
    j 14f
     subu $a2, $a2, $v1
12:
    lbu $v0, 0x0($s0)
    subu $a1, $a1, $v1
    sll $a1, $a1, 2
    addiu $a1, $a1, 0x38
    addu $a1, $s2, $a1
    sll $a0, $v0, 3
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    addu $a0, $a0, $s2
    addiu $a0, $a0, 0x4A8
13:
    sll $a2, $v0, 4
    subu $a2, $a2, $v0
14:
    sll $a2, $a2, 2
    addiu $a2, $a2, 0x38
    jal XformJoin
     addu $a2, $s2, $a2
    lbu $v0, 0xBB7($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 9b
     addiu $s0, $s0, 0x2
15:
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x8
    beq $v0, $zero, 16f
     nop
    addiu $s1, $sp, 0x18
    addu $a0, $s1, $zero
    addiu $s0, $s2, 0x3F8
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lui $a0, %hi(turn_scratch)
    addiu $a0, $a0, %lo(turn_scratch)
    addu $a1, $s1, $zero
    jal XformJoin
     addu $a2, $s0, $zero
16:
    lhu $v1, 0xBA4($s2)
    beq $v1, $zero, 18f
     addu $s1, $zero, $zero
    sltiu $v0, $v1, 0x8F
    bne $v0, $zero, 17f
     li $s1, 0x1
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    xori $s1, $v0, 0x1
17:
    sltiu $v0, $v1, 0x8
    beq $v0, $zero, 18f
     nop
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $s1, $s1, $v0
18:
    lw $v0, 0xB84($s2)
    lui $v1, 0x80                        # 0x00800000
    and $v0, $v0, $v1
    beq $v0, $zero, 19f
     nop
    lhu $v0, 0xBA0($s2)
    beq $v0, $zero, 27f
     nop
    lhu $v0, 0xBA2($s2)
    beq $v0, $zero, 27f
     nop
19:
    lbu $v0, 0xBCC($s2)
    srl $a0, $v0, 4
    bne $a0, $zero, 23f
     sll $v1, $s1, 16
    lw $v0, 0xB88($s2)
    sltu $v1, $zero, $v1
    srl $v0, $v0, 7
    andi $v0, $v0, 0x1
    or $v0, $v0, $v1
    beq $v0, $zero, 21f
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
20:
    jal ModelShow
     addiu $a1, $s2, 0x3F8
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 20b
     addu $a0, $s0, $zero
    j 27f
     nop
21:
    addu $a0, $s0, $zero
22:
    lbu $a2, 0xBB7($s2)
    addiu $a1, $s2, 0x38
    jal ModelRowShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 22b
     addu $a0, $s0, $zero
    j 27f
     nop
23:
    lw $v0, 0xB88($s2)
    sltu $v1, $zero, $v1
    srl $v0, $v0, 7
    andi $v0, $v0, 0x1
    or $v0, $v0, $v1
    beq $v0, $zero, 25f
     sll $v1, $a0, 3
    lui $v0, %hi(rider_shades)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades)($v0)
    sb $v0, 0x42C($s2)
    lui $v0, %hi(rider_shades+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x1)($v0)
    sb $v0, 0x42D($s2)
    lui $v0, %hi(rider_shades+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x2)($v0)
    sb $v0, 0x42E($s2)
    lui $v0, %hi(rider_shades+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x4)($v0)
    sb $v0, 0x430($s2)
    lui $v0, %hi(rider_shades+0x5)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x5)($v0)
    sb $v0, 0x431($s2)
    lui $v0, %hi(rider_shades+0x6)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x6)($v0)
    addu $s0, $zero, $zero
    sb $v0, 0x432($s2)
    addu $a0, $s0, $zero
24:
    jal LitSingleShow
     addiu $a1, $s2, 0x3F8
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 24b
     addu $a0, $s0, $zero
    j 27f
     nop
25:
    lui $v0, %hi(rider_shades)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades)($v0)
    sb $v0, 0x6C($s2)
    lui $v0, %hi(rider_shades+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x1)($v0)
    sb $v0, 0x6D($s2)
    lui $v0, %hi(rider_shades+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x2)($v0)
    sb $v0, 0x6E($s2)
    lui $v0, %hi(rider_shades+0x4)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x4)($v0)
    sb $v0, 0x70($s2)
    lui $v0, %hi(rider_shades+0x5)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x5)($v0)
    sb $v0, 0x71($s2)
    lui $v0, %hi(rider_shades+0x6)
    addu $v0, $v0, $v1
    lbu $v0, %lo(rider_shades+0x6)($v0)
    addu $s0, $zero, $zero
    sb $v0, 0x72($s2)
    addu $a0, $s0, $zero
26:
    lbu $a2, 0xBB7($s2)
    addiu $a1, $s2, 0x38
    jal LitModelShow
     addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 26b
     addu $a0, $s0, $zero
27:
    lbu $v0, 0x76($s5)
    beq $v0, $zero, 28f
     nop
    lbu $a0, 0xBB8($s2)
    jal MusicStopChannel
     addu $a1, $zero, $zero
    j 55f
     nop
28:
    lbu $v1, 0xBD0($s2)
    beql $v1, $zero, 31f
     lui $v1, 0x1                         # 0x00010000
    beq $v1, $zero, 47f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 29f
     addiu $a0, $s2, 0x434
    li $a1, 0x1B
    addu $a2, $zero, $zero
    lbu $v1, 0xBB8($s2)
    li $a3, 0x2
    li $v0, 0x80
    sw $v0, 0x14($sp)
    jal SoundAtPitchedWithVolume
     sw $v1, 0x10($sp)
    lh $v0, 0xB9A($s2)
    slti $v0, $v0, 0x78
    bne $v0, $zero, 47f
     addu $a0, $s2, $zero
    jal RumbleKeep
     li $a1, 0x9
    j 47f
     nop
29:
    slti $v0, $v1, 0x9
    beq $v0, $zero, 47f
     slti $v0, $v1, 0x5
    bne $v0, $zero, 47f
     nop
    lh $v0, 0xB9A($s2)
    beq $v0, $zero, 30f
     addiu $a0, $s2, 0x434
    li $a1, 0x24
    addu $a2, $zero, $zero
    lbu $v1, 0xBB8($s2)
    li $a3, 0x2
    li $v0, 0x80
    sw $v0, 0x14($sp)
    jal SoundAtPitchedWithVolume
     sw $v1, 0x10($sp)
    lh $v0, 0xB9A($s2)
30:
    slti $v0, $v0, 0x1E
    bne $v0, $zero, 47f
     addu $a0, $s2, $zero
    jal RumbleKeep
     li $a1, 0xA
    j 47f
     nop
31:
    lw $v0, 0xB84($s2)
    and $v0, $v0, $v1
    beq $v0, $zero, 32f
     li $v1, 0x4
    lbu $v0, 0xBCC($s2)
    andi $v0, $v0, 0xF
    bne $v0, $v1, 46f
     nop
32:
    lw $v0, 0xB88($s2)
    andi $v0, $v0, 0x6
    beq $v0, $zero, 33f
     nop
    addu $a0, $s2, $zero
    jal RumbleKeep
     li $a1, 0x8
    addiu $a0, $s2, 0x434
    li $a1, 0x6
    addu $a2, $zero, $zero
    lbu $v1, 0xBB8($s2)
    li $a3, 0x2
    li $v0, 0x80
    sw $v0, 0x14($sp)
    jal SoundAtPitchedWithVolume
     sw $v1, 0x10($sp)
    j 47f
     nop
33:
    lw $v0, 0x44C($s2)
    mult $v0, $v0
    lw $v0, 0x450($s2)
    mfhi $a2
    mflo $a3
    nop
    nop
    mult $v0, $v0
    lw $v0, 0x454($s2)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0xB0($sp)
    sw $t1, 0xB4($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0xB0($sp)
    lw $t1, 0xB4($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lbu $v1, 0x5F($s5)
    addu $s0, $v0, $zero
    li $v0, 0x1
    bne $v1, $v0, 35f
     lui $v0, 0x576                       # 0x05760000
    sra $s0, $s0, 12
    slti $v0, $s0, 0x81
    beql $v0, $zero, 34f
     li $s0, 0x80
34:
    lbu $v0, 0xBC7($s2)
    beq $v0, $zero, 36f
     nop
    addiu $s0, $s0, -0x40
    nor $v0, $zero, $s0
    sra $v0, $v0, 31
    j 36f
     and $s0, $s0, $v0
35:
    ori $v0, $v0, 0x19F1
    mult $s0, $v0
    sra $v0, $s0, 31
    mfhi $t1
    sra $v1, $t1, 6
    subu $s0, $v1, $v0
    slti $v0, $s0, 0x61
    beql $v0, $zero, 36f
     li $s0, 0x60
36:
    lbu $v0, 0xBCC($s2)
    andi $v1, $v0, 0xF
    sltiu $v0, $v1, 0xC
    beq $v0, $zero, 37f
     sll $v0, $v1, 2
    lui $at, %hi(RiderBuildBody_table)
    addu $at, $at, $v0
    lw $v0, %lo(RiderBuildBody_table)($at)
    jr $v0
     nop
37:
    lw $a0, 0x44C($s2)
    lw $a1, 0x454($s2)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lh $v1, 0xA94($s2)
    lh $a0, 0xA90($s2)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    addu $v1, $v1, $a0
    subu $v1, $a1, $v1
    andi $a1, $v1, 0xFFF
    slti $v0, $a1, 0x801
    bne $v0, $zero, 38f
     li $v0, 0x1000
    subu $a1, $v0, $a1
38:
    lui $at, %hi(D_820BB2A0)
    ldc1 $f0, %lo(D_820BB2A0)($at)       # 256.0
    mtc1 $a1, $f2
    nop
    cvt.d.w $f2, $f2
    div.d $f2, $f2, $f0
    addiu $a0, $s2, 0x434
    lbu $v0, 0xBB8($s2)
    neg.d $f2, $f2
    cvt.s.d $f2, $f2
    mfc1 $a2, $f2
    nop
    j 45f
     li $a1, 0x1
39:
    addiu $a0, $s2, 0x434
    j 44f
     li $a1, 0x2
40:
    addiu $a0, $s2, 0x434
    j 44f
     li $a1, 0x3
41:
    addiu $a0, $s2, 0x434
    j 44f
     li $a1, 0x4
42:
    slti $v0, $s0, 0x41
    bne $v0, $zero, 43f
     addiu $a0, $s2, 0x434
    addu $a0, $s2, $zero
    jal RumbleKeep
     li $a1, 0x7
    addiu $a0, $s2, 0x434
43:
    li $a1, 0x5
44:
    lbu $v0, 0xBB8($s2)
    addu $a2, $zero, $zero
45:
    li $a3, 0x2
    sw $s0, 0x14($sp)
    jal SoundAtPitchedWithVolume
     sw $v0, 0x10($sp)
    j 47f
     nop
46:
    lbu $a0, 0xBB8($s2)
    jal MusicStopChannel
     addu $a1, $zero, $zero
47:
    lw $v0, 0xB84($s2)
    andi $v0, $v0, 0x2000
    bne $v0, $zero, 55f
     addu $s1, $zero, $zero
    addu $s3, $zero, $zero
    addiu $s5, $s5, 0x30
    lui $s7, 0xFFFE                      # 0xFFFE0000
    li $s6, 0x1
    addiu $s0, $sp, 0x58
    lui $s4, %hi(spray_corners)
    addiu $s4, $s4, %lo(spray_corners)
48:
    addu $a0, $s4, $zero
    addiu $a1, $s2, 0x3F8
    jal PointThroughXform
     addu $a2, $s0, $zero
    addu $a0, $s2, $zero
    lhu $a2, 0xB94($s2)
    addu $a1, $s5, $zero
    jal GroundFindCell
     addu $a3, $s0, $zero
    addu $a0, $s5, $zero
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    addu $a2, $s0, $zero
    jal GroundHeightGet
     lui $a3, 0x10                        # 0x00100000
    lw $v1, 0x4($s0)
    addu $v1, $v1, $s7
    slt $v1, $v1, $v0
    beq $v1, $zero, 49f
     sllv $v0, $s6, $s3
    or $s1, $s1, $v0
49:
    addiu $s0, $s0, 0xC
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x4
    bne $v0, $zero, 48b
     addiu $s4, $s4, 0xC
    lw $v0, 0x44C($s2)
    mult $v0, $v0
    lw $v0, 0x450($s2)
    mfhi $a2
    mflo $a3
    nop
    nop
    mult $v0, $v0
    lw $v0, 0x454($s2)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0xB0($sp)
    sw $t1, 0xB4($sp)
    addu $t1, $a3, $a1
    sltu $v0, $t1, $a1
    addu $t0, $a2, $a0
    addu $t0, $t0, $v0
    addu $a0, $t0, $zero
    addu $a1, $t1, $zero
    lw $t0, 0xB0($sp)
    lw $t1, 0xB4($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    sra $s4, $v0, 16
    beq $s4, $zero, 55f
     addiu $s4, $s4, -0x1
    slti $v0, $s4, 0x9
    beql $v0, $zero, 50f
     li $s4, 0x8
50:
    andi $v0, $s1, 0x3
    beq $v0, $zero, 52f
     andi $v0, $s1, 0xC
    beq $v0, $zero, 51f
     nop
    jal RandomNext
     nop
    lw $v1, 0x58($sp)
    lw $s0, 0x64($sp)
    andi $s3, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s3
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x5C($sp)
    lw $s1, 0x68($sp)
    subu $a0, $a0, $s1
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x88($sp)
    lw $a0, 0x60($sp)
    lw $s0, 0x6C($sp)
    j 53f
     subu $a0, $a0, $s0
51:
    jal RandomNext
     nop
    lw $v1, 0x58($sp)
    lw $s0, 0x64($sp)
    andi $s3, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s3
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x5C($sp)
    lw $s1, 0x68($sp)
    subu $a0, $a0, $s1
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x88($sp)
    lw $a0, 0x60($sp)
    lw $s0, 0x6C($sp)
    subu $a0, $a0, $s0
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s1, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s1, 0x8C($sp)
    addu $s0, $s0, $v1
    jal RandomNext
     sw $s0, 0x90($sp)
    lw $v1, 0x58($sp)
    lw $s0, 0x64($sp)
    andi $s3, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s3
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x5C($sp)
    lw $s1, 0x68($sp)
    subu $a0, $a0, $s1
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x98($sp)
    lw $a0, 0x60($sp)
    lw $s0, 0x6C($sp)
    j 54f
     subu $a0, $a0, $s0
52:
    beq $v0, $zero, 55f
     nop
    jal RandomNext
     nop
    lw $v1, 0x70($sp)
    lw $s0, 0x7C($sp)
    andi $s3, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s3
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x74($sp)
    lw $s1, 0x80($sp)
    subu $a0, $a0, $s1
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x88($sp)
    lw $a0, 0x78($sp)
    lw $s0, 0x84($sp)
    subu $a0, $a0, $s0
53:
    nop
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s1, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s1, 0x8C($sp)
    addu $s0, $s0, $v1
    jal RandomNext
     sw $s0, 0x90($sp)
    lw $v1, 0x70($sp)
    lw $s0, 0x7C($sp)
    andi $s3, $v0, 0xFF
    subu $v1, $v1, $s0
    mult $v1, $s3
    li $a2, 0x0
    li $a3, 0xFF
    mfhi $a0
    mflo $a1
    jal __divdi3
     nop
    lw $a0, 0x74($sp)
    lw $s1, 0x80($sp)
    subu $a0, $a0, $s1
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s0, $s0, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s0, 0x98($sp)
    lw $a0, 0x78($sp)
    lw $s0, 0x84($sp)
    subu $a0, $a0, $s0
54:
    nop
    mult $a0, $s3
    li $a2, 0x0
    li $a3, 0xFF
    addu $s1, $s1, $v1
    mfhi $a0
    mflo $a1
    nop
    nop
    jal __divdi3
     sw $s1, 0x9C($sp)
    addu $s0, $s0, $v1
    sw $s0, 0xA0($sp)
    addiu $a0, $sp, 0x88
    addiu $a1, $sp, 0x98
    lbu $v0, 0xBCC($s2)
    addiu $a2, $s2, 0x44C
    addu $a3, $s4, $zero
    andi $v0, $v0, 0xF
    jal BoardSprayMake
     sw $v0, 0x10($sp)
55:
    lw $ra, 0xD8($sp)
    lw $s7, 0xD4($sp)
    lw $s6, 0xD0($sp)
    lw $s5, 0xCC($sp)
    lw $s4, 0xC8($sp)
    lw $s3, 0xC4($sp)
    lw $s2, 0xC0($sp)
    lw $s1, 0xBC($sp)
    lw $s0, 0xB8($sp)
    jr $ra
     addiu $sp, $sp, 0xE0
.section .rodata.RiderBuildBody_table, "a", @progbits
RiderBuildBody_table:
    .word 37b
    .word 37b
    .word 37b
    .word 39b
    .word 40b
    .word 41b
    .word 42b
    .word 37b
    .word 37b
    .word 37b
    .word 40b
    .word 39b
