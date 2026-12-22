# The album: a menu of five or six entries before a model that turns to the
# viewer. The first five open a list each: the courses, the boards, the
# special ones, the tunes, which can be played, and one more list of courses.
# The sixth starts another scene. What the player has not won yet is dim.

.set noreorder
.set noat
.set nomacro

# @routine 8000DB70 AlbumPlayTune
# WHAT IT DOES: Plays a tune.
# HOW: Keeps its number for the time the menu starts it again, and holds that off for 40 frames.
# Entry: the album, the tune. Exit: nothing.
.section .text.AlbumPlayTune, "ax", @progbits
.globl AlbumPlayTune
AlbumPlayTune:
    addiu $sp, $sp, -0x18
    li $v0, 0x28
    lui $at, %hi(album_tune)
    sh $a1, %lo(album_tune)($at)
    sll $a1, $a1, 16
    sw $ra, 0x10($sp)
    sh $v0, 0x10($a0)
    sra $a0, $a1, 16
    li $a1, 0x80
    jal SongPlaySwelling
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000DBA8 AlbumListFadeOut
# WHAT IT DOES: Starts to fade the list's view out.
# HOW: Ten frames, which the caller waits for with fade_wait.
# Entry: the album. Exit: nothing.
.section .text.AlbumListFadeOut, "ax", @progbits
.globl AlbumListFadeOut
AlbumListFadeOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x1F8
    li $a1, 0xFF
    sw $ra, 0x14($sp)
    jal ViewFade
     li $a2, 0xA
    li $v0, 0xA
    sh $v0, 0x12($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000DBE0 AlbumListFadeIn
# WHAT IT DOES: Starts to fade the list's view in.
# HOW: As AlbumListFadeOut.
# Entry: the album. Exit: nothing.
.section .text.AlbumListFadeIn, "ax", @progbits
.globl AlbumListFadeIn
AlbumListFadeIn:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x1F8
    addu $a1, $zero, $zero
    sw $ra, 0x14($sp)
    jal ViewFade
     li $a2, 0xA
    li $v0, 0xA
    sh $v0, 0x12($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000DC18 AlbumMenuCount
# WHAT IT DOES: Tells how many entries the menu has.
# HOW: From the table of the two menus.
# Entry: the album. Exit: the count, 0 when there is no such menu.
.section .text.AlbumMenuCount, "ax", @progbits
.globl AlbumMenuCount
AlbumMenuCount:
    lb $v1, 0x2($a0)
    slti $v0, $v1, 0x2
    bne $v0, $zero, 1f
     sll $v0, $v1, 3
    j 2f
     addu $v0, $zero, $zero
1:
    lui $at, %hi(album_menus+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(album_menus+0x4)($at)
2:
    jr $ra
     nop

# @routine 8000DC44 AlbumMenuEntry
# WHAT IT DOES: Finds an entry of the menu.
# HOW: From the table of the two menus.
# Entry: the album, the entry's number. Exit: the entry, NULL when there is none.
.section .text.AlbumMenuEntry, "ax", @progbits
.globl AlbumMenuEntry
AlbumMenuEntry:
    lb $v1, 0x2($a0)
    slti $v0, $v1, 0x2
    beq $v0, $zero, 1f
     addu $a0, $zero, $zero
    sll $v1, $v1, 3
    lui $v0, %hi(album_menus)
    addiu $v0, $v0, %lo(album_menus)
    addu $v1, $v1, $v0
    lw $v0, 0x4($v1)
    slt $v0, $a1, $v0
    beq $v0, $zero, 1f
     nop
    lw $v1, 0x0($v1)
    sll $v0, $a1, 3
    addu $a0, $v1, $v0
1:
    jr $ra
     addu $v0, $a0, $zero

# @routine 8000DC88 AlbumModelMove
# WHAT IT DOES: Has the model do something.
# HOW: Hands it on; the last argument is only kept.
# Entry: the album, the motion, the one after it, how often, an argument nothing uses. Exit: nothing.
.section .text.AlbumModelMove, "ax", @progbits
.globl AlbumModelMove
AlbumModelMove:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    lhu $s1, 0x32($sp)
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sll $a3, $a3, 24
    sw $ra, 0x18($sp)
    lw $a0, 0x624($s0)
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    jal ActorPlayThen
     sra $a3, $a3, 24
    sh $s1, 0x14($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000DCD8 AlbumShow
# WHAT IT DOES: Shows the album in every frame: the model, the backdrop, and the menu while it is open.
# HOW: Starts the tune once its wait is over. The model is turned to the viewer. The chosen entry is bigger, grows
#   brighter and its picture moves; an entry that is left ends its move first.
# Entry: the album. Exit: nothing.
.section .text.AlbumShow, "ax", @progbits
.globl AlbumShow
AlbumShow:
    addiu $sp, $sp, -0xB8
    sw $s5, 0xA4($sp)
    addu $s5, $a0, $zero
    addiu $a0, $sp, 0x48
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $ra, 0xB4($sp)
    sw $fp, 0xB0($sp)
    sw $s7, 0xAC($sp)
    sw $s6, 0xA8($sp)
    sw $s4, 0xA0($sp)
    sw $s3, 0x9C($sp)
    sw $s2, 0x98($sp)
    sw $s1, 0x94($sp)
    jal memcpy
     sw $s0, 0x90($sp)
    lb $v1, 0x0($s5)
    li $v0, 0x7
    beq $v1, $v0, 13f
     nop
    lh $v0, 0x10($s5)
    bne $v0, $zero, 1f
     addu $v1, $v0, $zero
    lb $v1, 0x1($s5)
    li $v0, 0x5
    beq $v1, $v0, 2f
     addiu $a0, $sp, 0x28
    lui $a1, %hi(album_tune)
    lh $a1, %lo(album_tune)($a1)
    jal AlbumPlayTune
     addu $a0, $s5, $zero
    j 2f
     addiu $a0, $sp, 0x28
1:
    addiu $v0, $v1, -0x1
    sh $v0, 0x10($s5)
    addiu $a0, $sp, 0x28
2:
    lui $a3, %hi(album_viewer_distance)
    lw $a3, %lo(album_viewer_distance)($a3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0x4AA($s5)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x28
    lui $a0, %hi(album_model_x)
    lw $a0, %lo(album_model_x)($a0)
    lui $a1, %hi(album_model_z)
    lw $a1, %lo(album_model_z)($a1)
    lw $a2, 0x3C($sp)
    jal DirectionBetween
     lw $a3, 0x44($sp)
    addiu $s0, $sp, 0x48
    addu $a0, $s0, $zero
    addiu $v0, $v0, 0x1000
    jal TurnY
     andi $a1, $v0, 0xFFFF
    lui $v0, %hi(album_model_x)
    lw $v0, %lo(album_model_x)($v0)
    lui $v1, %hi(album_model_y)
    lw $v1, %lo(album_model_y)($v1)
    lui $a0, %hi(album_model_z)
    lw $a0, %lo(album_model_z)($a0)
    sw $v0, 0x5C($sp)
    sw $v1, 0x60($sp)
    sw $a0, 0x64($sp)
    lw $a0, 0x624($s5)
    jal ActorSetPlace
     addu $a1, $s0, $zero
    lw $a0, 0x624($s5)
    jal ActorUseFlatShadow
     nop
    lw $a0, 0x624($s5)
    jal ActorSetShadowHeight
     lw $a1, 0x60($sp)
    jal ActorStep
     lw $a0, 0x624($s5)
    jal ActorDraw
     lw $a0, 0x624($s5)
    li $a0, 0x1
    li $a1, 0x4
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addiu $a3, $s5, 0x5C8
    lb $v1, 0x0($s5)
    blez $v1, 13f
     slti $v0, $v1, 0x4
    bne $v0, $zero, 3f
     slti $v0, $v1, 0x7
    beq $v0, $zero, 13f
     slti $v0, $v1, 0x5
    bne $v0, $zero, 13f
     nop
3:
    lw $a0, 0xC($s5)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $fp, $zero, $zero
    li $t0, 0x6B8
    sw $t0, 0x84($sp)
    li $t0, 0x628
    addu $s6, $s5, $zero
    jal MessageFind
     sw $t0, 0x8C($sp)
    addu $s7, $v0, $zero
    jal MessageWidth
     addu $a0, $s7, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    srl $v0, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    subu $v1, $zero, $v1
    li $s0, 0xFF
    sw $s0, 0x10($sp)
    lbu $v0, 0x5($s5)
    addu $a1, $s7, $zero
    li $s2, 0x5
    li $s1, 0x2
    sll $a2, $v1, 16
    sw $s2, 0x18($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x14($sp)
    lw $a0, 0x8($s5)
    sra $a2, $a2, 16
    jal LettersWrite
     li $a3, -0x48
    lb $a1, 0x1($s5)
    addu $s3, $s6, $zero
    jal AlbumMenuEntry
     addu $a0, $s5, $zero
    lw $a0, 0xC($s5)
    lb $a1, 0x6($v0)
    addu $s4, $s3, $zero
    jal MessageFind
     addu $a2, $zero, $zero
    addu $s7, $v0, $zero
    jal MessageWidth
     addu $a0, $s7, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    srl $v0, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    sw $s0, 0x10($sp)
    lbu $v0, 0x5($s5)
    subu $v1, $zero, $v1
    addu $a1, $s7, $zero
    sll $a2, $v1, 16
    sw $s2, 0x18($sp)
    sw $s1, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v0, 0x14($sp)
    lw $a0, 0x8($s5)
    sra $a2, $a2, 16
    jal LettersWrite
     li $a3, 0x30
4:
    jal AlbumMenuCount
     addu $a0, $s5, $zero
    slt $v0, $fp, $v0
    beq $v0, $zero, 13f
     addu $a0, $s5, $zero
    jal AlbumMenuEntry
     addu $a1, $fp, $zero
    lb $v1, 0x766($s4)
    addu $s0, $v0, $zero
    bne $v1, $zero, 9f
     addu $v0, $v1, $zero
    li $v0, 0x4
    sb $v0, 0x766($s4)
    lb $v0, 0x1($s5)
    bne $fp, $v0, 5f
     nop
    lbu $v0, 0x760($s4)
    j 6f
     addiu $v0, $v0, 0x1
5:
    lb $v0, 0x760($s4)
    beq $v0, $zero, 7f
     addu $v1, $v0, $zero
    addiu $v0, $v1, 0x1
6:
    sb $v0, 0x760($s4)
    lb $v0, 0x760($s4)
7:
    lui $v1, %hi(album_icon_frame_count)
    lw $v1, %lo(album_icon_frame_count)($v1)
    slt $v0, $v0, $v1
    beql $v0, $zero, 8f
     sb $zero, 0x760($s4)
8:
    lb $v0, 0x760($s4)
    lui $at, %hi(album_icon_frames)
    addu $at, $at, $v0
    lbu $v0, %lo(album_icon_frames)($at)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    j 10f
     sh $v0, 0x630($s3)
9:
    addiu $v0, $v0, -0x1
    sb $v0, 0x766($s4)
10:
    lb $v0, 0x1($s5)
    bne $fp, $v0, 11f
     lui $a0, 0x95                        # 0x00950000
    li $v0, 0x370
    sh $v0, 0x634($s3)
    sh $v0, 0x632($s3)
    lw $v0, 0x748($s6)
    lui $v1, 0xF                         # 0x000F0000
    lui $t0, 0xFF                        # 0x00FF0000
    addu $v0, $v0, $v1
    sw $v0, 0x748($s6)
    slt $v0, $t0, $v0
    bnel $v0, $zero, 12f
     sw $t0, 0x748($s6)
    j 12f
     nop
11:
    li $v0, 0x400
    sh $v0, 0x634($s3)
    sh $v0, 0x632($s3)
    lw $v1, 0x748($s6)
    ori $a0, $a0, 0xFFFF
    lui $v0, 0xFFF1                      # 0xFFF10000
    addu $v1, $v1, $v0
    slt $a0, $a0, $v1
    bne $a0, $zero, 12f
     sw $v1, 0x748($s6)
    lui $v0, 0x96                        # 0x00960000
    sw $v0, 0x748($s6)
12:
    lhu $v0, 0x0($s0)
    sh $v0, 0x628($s3)
    lhu $v0, 0x2($s0)
    sh $v0, 0x62A($s3)
    lbu $v0, 0x5($s0)
    li $a0, 0x2
    li $a1, 0x4
    sb $v0, 0x63B($s3)
    lw $t0, 0x8C($sp)
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    lh $v0, 0x748($s6)
    addu $a3, $s5, $t0
    addiu $t0, $t0, 0x18
    sw $t0, 0x8C($sp)
    sb $v0, 0x63C($s3)
    andi $v0, $v0, 0xFF
    jal DrawAdd
     sh $v0, 0x638($s3)
    lhu $v0, 0x0($s0)
    addiu $s4, $s4, 0x1
    addiu $fp, $fp, 0x1
    sh $v0, 0x6B8($s3)
    lhu $v0, 0x2($s0)
    li $a0, 0x2
    li $a1, 0x5
    sb $zero, 0x6CB($s3)
    sh $v0, 0x6BA($s3)
    lh $v0, 0x748($s6)
    lw $t0, 0x84($sp)
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    addiu $s6, $s6, 0x4
    sb $v0, 0x6CC($s3)
    andi $v0, $v0, 0xFF
    sh $v0, 0x6C8($s3)
    lbu $v0, 0x7($s0)
    addu $a3, $s5, $t0
    addiu $t0, $t0, 0x18
    sw $t0, 0x84($sp)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    jal DrawAdd
     sh $v0, 0x6C0($s3)
    j 4b
     addiu $s3, $s3, 0x18
13:
    lw $ra, 0xB4($sp)
    lw $fp, 0xB0($sp)
    lw $s7, 0xAC($sp)
    lw $s6, 0xA8($sp)
    lw $s5, 0xA4($sp)
    lw $s4, 0xA0($sp)
    lw $s3, 0x9C($sp)
    lw $s2, 0x98($sp)
    lw $s1, 0x94($sp)
    lw $s0, 0x90($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 8000E154 AlbumFree
# WHAT IT DOES: Gives back what the album holds.
# HOW: Ends the model, frees the files and takes the three views off.
# Entry: the album. Exit: nothing.
.section .text.AlbumFree, "ax", @progbits
.globl AlbumFree
AlbumFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal ActorFree
     lw $a0, 0x624($s0)
    jal BlockFree
     lw $a0, 0x18($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x18($s0)
    lw $a0, 0x8($s0)
    jal BlockFree
     sw $v0, 0xC($s0)
    lw $a0, 0x5C4($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    lw $a0, 0x5F4($s0)
    jal BlockFree
     sw $v0, 0x5C4($s0)
    addiu $a0, $s0, 0x3D0
    jal ViewRemove
     sw $v0, 0x5F4($s0)
    jal ViewRemove
     addiu $a0, $s0, 0x20
    jal ViewRemove
     addiu $a0, $s0, 0x1F8
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000E1D0 AlbumOpen
# WHAT IT DOES: Opens the album once its files are there.
# HOW: Sets the two tile maps up, fades in and goes straight on to the menu.
# Entry: the album. Exit: nothing.
.section .text.AlbumOpen, "ax", @progbits
.globl AlbumOpen
AlbumOpen:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lw $a1, 0x5C4($s0)
    jal TileMapInit
     addiu $a0, $s0, 0x5C8
    lw $a1, 0x5F4($s0)
    jal TileMapInit
     addiu $a0, $s0, 0x5F8
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0xA
    addu $a0, $s0, $zero
    li $a1, 0x90
    li $a2, 0x90
    li $a3, -0x1
    jal AlbumModelMove
     sw $zero, 0x10($sp)
    li $v0, 0xA
    sh $v0, 0x12($s0)
    li $v0, 0x2
    sb $v0, 0x0($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000E240 AlbumFadeIn
# WHAT IT DOES: Waits until the menu has faded in after a list.
# HOW: The model comes back when it had turned away.
# Entry: the album. Exit: nothing.
.section .text.AlbumFadeIn, "ax", @progbits
.globl AlbumFadeIn
AlbumFadeIn:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    lh $v0, 0x12($s0)
    bne $v0, $zero, 2f
     addu $v1, $v0, $zero
    lw $v0, 0x624($s0)
    lh $v1, 0x16($v0)
    li $v0, 0x15B
    bne $v1, $v0, 1f
     li $v0, 0x2
    li $v0, -0x1
    sw $v0, 0x10($sp)
    li $a1, 0x15C
    li $a2, 0x90
    jal AlbumModelMove
     li $a3, 0x1
    li $v0, 0x2
1:
    j 3f
     sb $v0, 0x0($s0)
2:
    addiu $v0, $v1, -0x1
    sh $v0, 0x12($s0)
3:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000E2AC AlbumChoose
# WHAT IT DOES: Lets the player choose in the menu.
# HOW: The entries stand in two rows. The lower one has two entries in the first menu and three in the second, so the
#   steps between the rows differ. B closes the album; the sixth entry also fades the tune out.
# Entry: the album. Exit: nothing.
.section .text.AlbumChoose, "ax", @progbits
.globl AlbumChoose
AlbumChoose:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lbu $s2, 0x1($s1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 1f
     li $v0, 0x5
    j 14f
     sb $v0, 0x0($s1)
1:
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 3f
     lui $v0, 0x8                         # 0x00080000
    jal AlbumListFadeOut
     addu $a0, $s1, $zero
    lb $v1, 0x1($s1)
    li $v0, 0x5
    bne $v1, $v0, 2f
     addu $a0, $s1, $zero
    jal SongFadeOut
     li $a0, 0xA
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0xA
    addu $a0, $s1, $zero
2:
    li $a1, 0x15A
    li $a2, 0x15B
    li $v0, 0x14
    li $a3, 0x1
    jal AlbumModelMove
     sw $v0, 0x10($sp)
    li $a0, 0xD3
    li $v0, 0x3
    j 13f
     sb $v0, 0x0($s1)
3:
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     sll $v0, $s2, 24
    sra $v1, $v0, 24
    blez $v1, 9f
     slti $v0, $v1, 0x3
    bne $v0, $zero, 8f
     addiu $v0, $s2, -0x1
    slti $v0, $v1, 0x6
    beq $v0, $zero, 9f
     slti $v0, $v1, 0x4
    bne $v0, $zero, 9f
     addiu $v0, $s2, -0x1
    j 9f
     sb $v0, 0x1($s1)
4:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 5f
     sll $v0, $s2, 24
    sra $v1, $v0, 24
    bltz $v1, 10f
     slti $v0, $v1, 0x2
    bne $v0, $zero, 8f
     addiu $v0, $s2, 0x1
    slti $v0, $v1, 0x5
    beq $v0, $zero, 9f
     slti $v0, $v1, 0x3
    bne $v0, $zero, 9f
     addiu $v0, $s2, 0x1
    j 9f
     sb $v0, 0x1($s1)
5:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 6f
     sll $v0, $s2, 24
    sra $v1, $v0, 24
    slti $v0, $v1, 0x6
    beq $v0, $zero, 9f
     slti $v0, $v1, 0x3
    bne $v0, $zero, 9f
     addiu $v0, $s2, -0x2
    lb $v1, 0x2($s1)
    beq $v1, $zero, 9f
     sb $v0, 0x1($s1)
    j 8f
     addiu $v0, $s2, -0x3
6:
    lui $v0, 0x2                         # 0x00020400
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     sll $v0, $s2, 24
    sra $v0, $v0, 24
    beq $v0, $zero, 7f
     nop
    bltz $v0, 9f
     slti $v0, $v0, 0x3
    beq $v0, $zero, 9f
     nop
    lb $v0, 0x2($s1)
    bne $v0, $zero, 7f
     addiu $v0, $s2, -0x1
    sb $v0, 0x1($s1)
7:
    lbu $v0, 0x1($s1)
    addiu $v0, $v0, 0x3
8:
    sb $v0, 0x1($s1)
9:
    lb $v0, 0x1($s1)
    bgez $v0, 11f
     nop
10:
    sb $zero, 0x1($s1)
11:
    lb $s0, 0x1($s1)
    jal AlbumMenuCount
     addu $a0, $s1, $zero
    addiu $v0, $v0, -0x1
    slt $v0, $v0, $s0
    beq $v0, $zero, 12f
     nop
    jal AlbumMenuCount
     addu $a0, $s1, $zero
    addiu $v0, $v0, -0x1
    sb $v0, 0x1($s1)
12:
    lb $v1, 0x1($s1)
    sll $v0, $s2, 24
    sra $v0, $v0, 24
    beq $v1, $v0, 14f
     li $a0, 0x2B
13:
    jal SoundOnceFullLowEcho
     nop
14:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000E4CC AlbumLeaveMenu
# WHAT IT DOES: Goes to what was chosen once the menu has faded out.
# HOW: The sixth entry frees everything and starts its scene, any other makes the task of its list.
# Entry: the album. Exit: nothing.
.section .text.AlbumLeaveMenu, "ax", @progbits
.globl AlbumLeaveMenu
AlbumLeaveMenu:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lh $v0, 0x12($s0)
    bne $v0, $zero, 2f
     addu $v1, $v0, $zero
    lb $v1, 0x1($s0)
    li $v0, 0x5
    bne $v1, $v0, 1f
     addu $a1, $zero, $zero
    jal AlbumFree
     nop
    addu $a0, $zero, $zero
    jal CutsceneChoose
     li $a1, 0x2
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x64
    li $v0, 0x1
    sb $v0, 0x16($s0)
    li $v0, 0x7
    j 3f
     sb $v0, 0x0($s0)
1:
    lui $a0, %hi(AlbumListTask)
    addiu $a0, $a0, %lo(AlbumListTask)
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    li $v0, 0x4
    sb $zero, 0x3($s0)
    j 3f
     sb $v0, 0x0($s0)
2:
    addiu $v0, $v1, -0x1
    sh $v0, 0x12($s0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000E56C AlbumInList
# WHAT IT DOES: Waits for the list to close and shows the menu again.
# HOW: The list's end sets list_closed.
# Entry: the album. Exit: nothing.
.section .text.AlbumInList, "ax", @progbits
.globl AlbumInList
AlbumInList:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lb $v0, 0x3($s0)
    beq $v0, $zero, 1f
     nop
    jal TaskEndKind
     li $a0, 0x1
    jal AlbumListFadeIn
     addu $a0, $s0, $zero
    li $v0, 0x1
    sb $v0, 0x0($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000E5B0 AlbumClose
# WHAT IT DOES: Starts to close the album.
# HOW: Fades the whole screen out while the model turns away.
# Entry: the album. Exit: nothing.
.section .text.AlbumClose, "ax", @progbits
.globl AlbumClose
AlbumClose:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    jal SoundOnceFullLowEcho
     li $a0, 0xDB
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0xA
    addu $a0, $s0, $zero
    li $a1, 0x15A
    li $a2, 0x15B
    li $v0, -0x1
    li $a3, 0x1
    jal AlbumModelMove
     sw $v0, 0x10($sp)
    li $v0, 0xA
    sh $v0, 0x12($s0)
    li $v0, 0x6
    sb $v0, 0x0($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000E614 AlbumFadeOut
# WHAT IT DOES: Ends the scene once the screen has faded out.
# HOW: Two frames in, the tune starts to fade; at the end everything is given back.
# Entry: the album. Exit: 1 when the scene has ended.
.section .text.AlbumFadeOut, "ax", @progbits
.globl AlbumFadeOut
AlbumFadeOut:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lh $v1, 0x12($s0)
    li $v0, 0x8
    bne $v1, $v0, 1f
     nop
    jal SongFadeOut
     li $a0, 0x8
1:
    lh $v0, 0x12($s0)
    beq $v0, $zero, 2f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x12($s0)
    j 3f
     addu $v0, $zero, $zero
2:
    jal AlbumFree
     addu $a0, $s0, $zero
    lui $a0, %hi(AlbumEnd)
    jal SceneEnd
     addiu $a0, $a0, %lo(AlbumEnd)
    li $v0, 0x1
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000E680 AlbumScene
# WHAT IT DOES: The album's scene, first frame. It stands in a table of scenes.
# HOW: Takes its memory and tasks and sets the menu's tune.
# Entry: nothing. Exit: nothing.
.section .text.AlbumScene, "ax", @progbits
.globl AlbumScene
AlbumScene:
    addiu $sp, $sp, -0x28
    sw $ra, 0x20($sp)
    jal SceneGetMemory
     li $a0, 0xCC0
    li $a0, 0x40
    li $v0, 0x5
    li $a1, 0x4
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    lui $at, %hi(album_tune)
    sh $v0, %lo(album_tune)($at)
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    jal SoundOnceFullLowEcho
     li $a0, 0xD0
    lui $a0, %hi(AlbumSetUp)
    jal SceneSetStep
     addiu $a0, $a0, %lo(AlbumSetUp)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000E6E0 AlbumSetUp
# WHAT IT DOES: Sets the album up; also when the other scene is over.
# HOW: Asks for its files, fills in every sprite of the menu and the lists, makes the model and three views: one for
#   the model, one for the menu and one for the lists, and lights the model.
# Entry: nothing. Exit: nothing.
.section .text.AlbumSetUp, "ax", @progbits
.globl AlbumSetUp
AlbumSetUp:
    addiu $sp, $sp, -0x68
    sw $ra, 0x58($sp)
    sw $s5, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    jal SceneMemory
     sdc1 $f20, 0x60($sp)
    addu $s5, $v0, $zero
    sb $zero, 0x0($s5)
    jal ProgressStoryOver
     sb $zero, 0x1($s5)
    lui $a0, 0x68                        # 0x00680000
    addiu $a0, $a0, -0x480
    lui $a1, 0x68                        # 0x00680000
    addiu $a1, $a1, 0x4630
    ori $a2, $zero, 0xC010
    sb $v0, 0x2($s5)
    lui $v0, 0xFF                        # 0x00FF0000
    sw $v0, 0x4($s5)
    li $v0, -0x1
    sh $zero, 0x12($s5)
    sb $zero, 0x3($s5)
    sh $v0, 0x14($s5)
    jal LoadPacked
     sb $zero, 0x16($s5)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x5C4($s5)
    li $a0, 0x4
    jal MessageFileLoad
     sw $v0, 0x8($s5)
    li $a0, 0x8
    jal SpriteSheetLoad
     sw $v0, 0xC($s5)
    lui $a0, 0x68                        # 0x00680000
    addiu $a0, $a0, 0x4630
    lui $a1, 0x68                        # 0x00680000
    addiu $a1, $a1, 0x48B0
    li $a2, 0xD00
    jal LoadPacked
     sw $v0, 0x18($s5)
    addu $a1, $zero, $zero
    li $a3, 0x400
    li $t1, 0xFF
    li $t0, 0x96
    lui $t3, 0x96                        # 0x00960000
    li $t2, 0x4
    addu $a2, $s5, $zero
    addu $a0, $s5, $zero
    sw $v0, 0x5F4($s5)
1:
    sh $zero, 0x628($a0)
    sh $zero, 0x62A($a0)
    lw $v0, 0x18($s5)
    sh $zero, 0x630($a0)
    sh $a3, 0x632($a0)
    sh $a3, 0x634($a0)
    sh $zero, 0x636($a0)
    sh $t1, 0x638($a0)
    sb $zero, 0x63A($a0)
    sb $zero, 0x63B($a0)
    sb $t0, 0x63C($a0)
    sh $zero, 0x6B8($a0)
    sh $zero, 0x6BA($a0)
    sw $v0, 0x62C($a0)
    lw $v1, 0x18($s5)
    addu $v0, $s5, $a1
    addiu $a1, $a1, 0x1
    sh $zero, 0x6C0($a0)
    sh $a3, 0x6C2($a0)
    sh $a3, 0x6C4($a0)
    sh $zero, 0x6C6($a0)
    sh $t1, 0x6C8($a0)
    sb $zero, 0x6CA($a0)
    sb $zero, 0x6CB($a0)
    sb $t0, 0x6CC($a0)
    sw $v1, 0x6BC($a0)
    sw $t3, 0x748($a2)
    addiu $a2, $a2, 0x4
    sb $zero, 0x760($v0)
    sb $t2, 0x766($v0)
    slti $v0, $a1, 0x6
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x18
    li $a0, 0x2D
    jal ActorMakePlain
     addiu $a1, $s5, 0x3D0
    lui $a1, %hi(ground_pull_x)
    addiu $a1, $a1, %lo(ground_pull_x)
    sw $v0, 0x624($s5)
    lui $v0, 0x40                        # 0x00400000
    sw $v0, 0x0($a1)
    lui $v0, 0xFFC0                      # 0xFFC00000
    lui $at, %hi(ground_pull_y)
    sw $v0, %lo(ground_pull_y)($at)
    lui $at, %hi(ground_pull_z)
    sw $zero, %lo(ground_pull_z)($at)
    lw $a0, 0x624($s5)
    jal ActorSetPlace
     addiu $a1, $a1, -0x14
    addu $a1, $zero, $zero
    li $a0, 0xFF
    li $a2, 0x1A
    addu $v1, $s5, $zero
2:
    sh $zero, 0x76C($v1)
    sh $zero, 0x76E($v1)
    lw $v0, 0x18($s5)
    sh $zero, 0x774($v1)
    sh $a0, 0x776($v1)
    sb $zero, 0x778($v1)
    sb $zero, 0x779($v1)
    sh $zero, 0x91C($v1)
    sh $zero, 0x91E($v1)
    sw $v0, 0x770($v1)
    lw $v0, 0x18($s5)
    addiu $a1, $a1, 0x1
    sh $a2, 0x924($v1)
    sh $a0, 0x926($v1)
    sb $zero, 0x928($v1)
    sb $zero, 0x929($v1)
    sw $v0, 0x920($v1)
    slti $v0, $a1, 0x1B
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x10
    addu $a1, $zero, $zero
    li $t0, 0x2C
    li $a3, 0x2F
    li $a2, 0xFF
    li $a0, -0x8
    addu $v1, $s5, $zero
3:
    sh $a0, 0xACC($v1)
    sh $t0, 0xACE($v1)
    lw $v0, 0x18($s5)
    addiu $a0, $a0, 0x10
    addiu $a1, $a1, 0x1
    sh $a3, 0xAD4($v1)
    sh $a2, 0xAD6($v1)
    sb $zero, 0xAD8($v1)
    sb $zero, 0xAD9($v1)
    sw $v0, 0xAD0($v1)
    slti $v0, $a1, 0x5
    bne $v0, $zero, 3b
     addiu $v1, $v1, 0x10
    addiu $s2, $s5, 0x3D0
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    lw $t0, 0x18($s5)
    lw $t1, 0x18($s5)
    lw $t2, 0x18($s5)
    lw $t3, 0x18($s5)
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f20
    addu $a2, $zero, $zero
    li $a3, 0xE
    li $v0, 0xA
    li $v1, 0xFF
    sh $v0, 0xB24($s5)
    li $v0, -0x24
    sh $v0, 0xB2C($s5)
    li $v0, -0x10
    sh $v0, 0xB2E($s5)
    li $v0, 0x9
    sh $v0, 0xB34($s5)
    li $v0, 0x18
    sh $v1, 0xB26($s5)
    sh $v1, 0xB36($s5)
    li $v1, 0x28
    sh $v0, 0xB3C($s5)
    li $v0, 0x25
    sh $v0, 0xB44($s5)
    li $v0, 0x48
    sh $v0, 0xB48($s5)
    li $v0, 0x30
    sh $v0, 0xB50($s5)
    li $v0, -0x68
    sh $v0, 0xC98($s5)
    li $v0, 0x20
    sh $v0, 0xC9A($s5)
    li $v0, 0x1
    sh $v0, 0xC9C($s5)
    addiu $v0, $s5, 0xCA4
    sw $v0, 0xCA0($s5)
    li $v0, 0x1
    sh $zero, 0xB1C($s5)
    sh $zero, 0xB1E($s5)
    sb $zero, 0xB28($s5)
    sb $zero, 0xB29($s5)
    sb $zero, 0xB38($s5)
    sb $zero, 0xB39($s5)
    sh $v1, 0xB3E($s5)
    sh $v1, 0xB4A($s5)
    sw $t0, 0xB20($s5)
    sw $t1, 0xB30($s5)
    sw $t2, 0xB40($s5)
    sw $t3, 0xB4C($s5)
    jal ViewAdd
     sw $v0, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s2, $zero
    addu $a0, $s2, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $s4, -0x78
    li $s3, 0x9F
    li $s0, 0x77
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    lui $a1, 0x4220                      # 0x42200000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f0
    addu $a0, $s2, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x140                       # 0x01400000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0x4AA($s5)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addiu $s1, $s5, 0x20
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    li $a2, 0x1
    li $a3, 0xA
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    addiu $s0, $s5, 0x1F8
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0x2
    li $a3, 0xC
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    addu $a0, $s0, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    addu $a0, $s0, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x6F
    li $v0, -0x56
    sw $v0, 0x10($sp)
    li $v0, 0x6E
    sw $v0, 0x14($sp)
    li $v0, 0x46
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0x70
    jal ViewSetFadeColour
     li $a3, 0x80
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    lhu $a0, 0x4AA($s5)
    li $a1, 0x3
    addiu $a2, $s5, 0x5A8
    addiu $a3, $s5, 0x5C0
    li $v1, 0x7F
    li $v0, 0xFF
    sb $v0, 0x5A8($s5)
    sb $v0, 0x5A9($s5)
    sb $v0, 0x5AA($s5)
    li $v0, 0x3F
    sb $v0, 0x5B0($s5)
    sb $v0, 0x5B1($s5)
    sb $v0, 0x5B2($s5)
    li $v0, -0x7F
    sb $v0, 0x5BC($s5)
    li $v0, 0xD2
    sb $zero, 0x5AC($s5)
    sb $v1, 0x5AD($s5)
    sb $v1, 0x5AE($s5)
    sb $v1, 0x5B4($s5)
    sb $v1, 0x5B5($s5)
    sb $zero, 0x5B6($s5)
    sb $v1, 0x5BD($s5)
    sb $zero, 0x5BE($s5)
    sb $v1, 0x5B8($s5)
    sb $v1, 0x5B9($s5)
    sb $v1, 0x5BA($s5)
    sb $v0, 0x5C0($s5)
    sb $v0, 0x5C1($s5)
    jal ViewGroupSetLights
     sb $v0, 0x5C2($s5)
    lui $a1, %hi(album_tune)
    lh $a1, %lo(album_tune)($a1)
    jal AlbumPlayTune
     addu $a0, $s5, $zero
    lui $a0, %hi(AlbumRun)
    jal SceneSetStep
     addiu $a0, $a0, %lo(AlbumRun)
    lw $ra, 0x58($sp)
    lw $s5, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    ldc1 $f20, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8000EC98 AlbumRun
# WHAT IT DOES: Runs the album in every frame.
# HOW: By its state, then shows it. After the other scene it sets everything up anew.
# Entry: nothing. Exit: nothing.
# @table 8009DE90 AlbumRun_table
.section .text.AlbumRun, "ax", @progbits
.globl AlbumRun
AlbumRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lb $v1, 0x0($s0)
    sltiu $v0, $v1, 0x8
    beq $v0, $zero, 6f
     sll $v0, $v1, 2
    lui $at, %hi(AlbumRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(AlbumRun_table)($at)
    jr $v0
     nop
1:
    jal AlbumOpen
     addu $a0, $s0, $zero
    j 9f
     nop
2:
    jal AlbumFadeIn
     addu $a0, $s0, $zero
    j 9f
     nop
3:
    jal AlbumChoose
     addu $a0, $s0, $zero
    j 9f
     nop
4:
    jal AlbumLeaveMenu
     addu $a0, $s0, $zero
    j 9f
     nop
5:
    jal AlbumInList
     addu $a0, $s0, $zero
    j 9f
     nop
6:
    jal AlbumClose
     addu $a0, $s0, $zero
    j 9f
     nop
7:
    jal AlbumFadeOut
     addu $a0, $s0, $zero
    beq $v0, $zero, 9f
     nop
    j 10f
     nop
8:
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 10f
     nop
    lui $a0, %hi(AlbumSetUp)
    jal SceneSetStep
     addiu $a0, $a0, %lo(AlbumSetUp)
    j 10f
     nop
9:
    jal AlbumShow
     addu $a0, $s0, $zero
10:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.AlbumRun_table, "a", @progbits
AlbumRun_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b

# @routine 8000ED88 AlbumEnd
# WHAT IT DOES: Tells the parent scene that the album is closed.
# HOW: Leaves 1 as its result and sets the tune back.
# Entry: nothing. Exit: nothing.
.section .text.AlbumEnd, "ax", @progbits
.globl AlbumEnd
AlbumEnd:
    addiu $sp, $sp, -0x18
    li $v0, 0x5
    sw $ra, 0x10($sp)
    lui $at, %hi(album_tune)
    sh $v0, %lo(album_tune)($at)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000EDB0 AlbumLineWon
# WHAT IT DOES: Tells whether the player has won a line of the list.
# HOW: Each list asks the saved game in its own way. A tune needs a course, everything, or nothing.
# Entry: the line's number. Exit: 1 or 0.
# @table 8009DF38 AlbumLineWon_table
.section .text.AlbumLineWon, "ax", @progbits
.globl AlbumLineWon
AlbumLineWon:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lb $a1, 0x1($v0)
    andi $v1, $s0, 0xFF
    sll $v0, $v1, 1
    sll $a0, $a1, 3
    lui $at, %hi(album_lists)
    addu $at, $at, $a0
    lw $a0, %lo(album_lists)($at)
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $a0, $a0, $v0
    sltiu $v0, $a1, 0x6
    beq $v0, $zero, 7f
     sll $v0, $a1, 2
    lui $at, %hi(AlbumLineWon_table)
    addu $at, $at, $v0
    lw $v0, %lo(AlbumLineWon_table)($at)
    jr $v0
     nop
1:
    jal ProgressBoardOwned
     andi $a0, $s0, 0xFF
    j 8f
     andi $v0, $v0, 0xFF
2:
    jal ProgressRiderOpen
     andi $a0, $s0, 0xFF
    j 8f
     andi $v0, $v0, 0xFF
3:
    lb $v1, 0x7($a0)
    li $v0, -0x1
    beq $v1, $v0, 7f
     addu $a0, $v1, $zero
    li $v0, -0x2
    beq $v1, $v0, 6f
     andi $a0, $a0, 0xFF
    j 5f
     nop
4:
    andi $a0, $s0, 0xFF
5:
    jal ProgressCourseWon
     nop
    j 8f
     andi $v0, $v0, 0xFF
6:
    jal ProgressStoryOver
     nop
    j 8f
     andi $v0, $v0, 0xFF
7:
    li $v0, 0x1
8:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.AlbumLineWon_table, "a", @progbits
AlbumLineWon_table:
    .word 4b
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 6b

# @routine 8000EE88 AlbumListShow
# WHAT IT DOES: Shows a list in every frame.
# HOW: The cursor and the sign that leads back glow up and down, the one that is not chosen fades. Each line has a picture
#   and most a number; the special ones have a cover too. Below stand the chosen line's name and its stars, its three
#   skills or the buttons for its tune.
# Entry: the list. Exit: nothing.
.section .text.AlbumListShow, "ax", @progbits
.globl AlbumListShow
AlbumListShow:
    addiu $sp, $sp, -0x90
    sw $s5, 0x7C($sp)
    addu $s5, $a0, $zero
    sw $ra, 0x8C($sp)
    sw $fp, 0x88($sp)
    sw $s7, 0x84($sp)
    sw $s6, 0x80($sp)
    sw $s4, 0x78($sp)
    sw $s3, 0x74($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    jal SceneMemory
     sw $s0, 0x68($sp)
    addu $s4, $v0, $zero
    lb $v0, 0x1($s4)
    lb $a0, 0x0($s5)
    lui $v1, %hi(album_lists)
    addiu $v1, $v1, %lo(album_lists)
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sw $v0, 0x2C($sp)
    slti $v0, $a0, 0x5
    beq $v0, $zero, 37f
     nop
    blez $a0, 37f
     lui $a0, 0xFF                        # 0x00FF0000
    lw $v0, 0x10($s5)
    lw $v1, 0x14($s5)
    addu $v1, $v0, $v1
    slt $v0, $a0, $v1
    beq $v0, $zero, 1f
     sw $v1, 0x10($s5)
    lui $v0, 0xFFF1                      # 0xFFF10000
    j 2f
     sw $a0, 0x10($s5)
1:
    lui $v0, 0x77                        # 0x0077FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 3f
     lui $v0, 0x78                        # 0x00780000
    sw $v0, 0x10($s5)
    lui $v0, 0xF                         # 0x000F0000
2:
    sw $v0, 0x14($s5)
3:
    lw $v0, 0x8($s5)
    lw $v1, 0xC($s5)
    lui $a0, 0xFF                        # 0x00FF0000
    addu $v1, $v0, $v1
    slt $v0, $a0, $v1
    beq $v0, $zero, 4f
     sw $v1, 0x8($s5)
    lui $v0, 0xFFF1                      # 0xFFF10000
    j 5f
     sw $a0, 0x8($s5)
4:
    lui $v0, 0x77                        # 0x0077FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 6f
     lui $v0, 0x78                        # 0x00780000
    sw $v0, 0x8($s5)
    lui $v0, 0xF                         # 0x000F0000
5:
    sw $v0, 0xC($s5)
6:
    lb $v0, 0x1($s5)
    bne $v0, $zero, 7f
     lui $v0, 0xFFF1                      # 0xFFF10000
    j 8f
     sw $v0, 0x14($s5)
7:
    sw $v0, 0xC($s5)
8:
    lb $v1, 0x1($s4)
    li $v0, 0x3
    bne $v1, $v0, 9f
     li $t0, 0x7
    j 10f
     sw $t0, 0x34($sp)
9:
    sw $t0, 0x34($sp)
    li $t0, 0xF
10:
    sw $t0, 0x3C($sp)
    lw $t0, 0x2C($sp)
    lw $v0, 0x4($t0)
    blez $v0, 14f
     addu $s3, $zero, $zero
    li $fp, -0x1
    lui $s7, %hi(album_number_texts)
    addiu $s7, $s7, %lo(album_number_texts)
    li $s6, 0xB54
    addu $s1, $zero, $zero
    addu $s0, $s4, $zero
11:
    lw $t0, 0x2C($sp)
    lw $v0, 0x0($t0)
    addu $s2, $v0, $s1
    lb $v0, 0x5($s2)
    beq $v0, $fp, 13f
     andi $a0, $s3, 0xFF
    lbu $v0, 0x0($s2)
    lw $t0, 0x34($sp)
    lui $v1, %hi(album_number_palette)
    lw $v1, %lo(album_number_palette)($v1)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    addu $v0, $v0, $t0
    sh $v0, 0xB54($s0)
    lbu $v0, 0x1($s2)
    sh $v1, 0xB58($s0)
    lw $t0, 0x3C($sp)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    addu $v0, $v0, $t0
    sh $v0, 0xB56($s0)
    lb $v0, 0x5($s2)
    sll $v0, $v0, 2
    addu $v0, $v0, $s7
    lw $v0, 0x0($v0)
    jal AlbumLineWon
     sw $v0, 0xB5C($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 12f
     li $v0, 0xFF
    li $v0, 0x64
12:
    sh $v0, 0xB5A($s0)
    li $a0, 0x2
    li $a1, 0x4
    lui $a2, %hi(SmallLettersDrawDark)
    addiu $a2, $a2, %lo(SmallLettersDrawDark)
    jal DrawAdd
     addu $a3, $s4, $s6
    lw $t0, 0x2C($sp)
13:
    addiu $s6, $s6, 0xC
    addiu $s1, $s1, 0xC
    lw $v0, 0x4($t0)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 11b
     addiu $s0, $s0, 0xC
14:
    lb $v1, 0x2($s5)
    lw $t0, 0x2C($sp)
    lh $a0, 0x8($s5)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    lw $v1, 0x0($t0)
    sll $v0, $v0, 2
    sh $a0, 0xB26($s4)
    addu $s2, $v1, $v0
    lbu $v0, 0x0($s2)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0xB1C($s4)
    lbu $v0, 0x1($s2)
    lb $v1, 0x1($s4)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0xB1E($s4)
    li $v0, 0x3
    bne $v1, $v0, 15f
     li $v0, 0xA
    li $v0, 0xB
15:
    sh $v0, 0xB24($s4)
    lb $v0, 0x1($s5)
    bne $v0, $zero, 16f
     li $a0, 0x2
    li $a1, 0x4
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addiu $a3, $s4, 0xB1C
16:
    lb $v1, 0x1($s4)
    li $v0, 0x2
    bnel $v1, $v0, 17f
     sw $zero, 0x3C($sp)
    li $t0, 0x4
    sw $t0, 0x3C($sp)
    j 18f
     sw $t0, 0x34($sp)
17:
    sw $zero, 0x34($sp)
18:
    lw $t0, 0x2C($sp)
    lw $v0, 0x4($t0)
    blez $v0, 25f
     addu $s3, $zero, $zero
    li $t0, 0x91C
    sw $t0, 0x64($sp)
    addu $fp, $zero, $zero
    li $s7, 0x76C
    addu $s1, $s4, $zero
    addu $s6, $zero, $zero
    lw $t0, 0x2C($sp)
19:
    lw $v0, 0x0($t0)
    addu $s2, $v0, $s6
    lbu $v0, 0x0($s2)
    lw $t0, 0x34($sp)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    addu $v0, $v0, $t0
    sh $v0, 0x76C($s1)
    lbu $v0, 0x1($s2)
    lw $t0, 0x3C($sp)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    addu $v0, $v0, $t0
    sh $v0, 0x76E($s1)
    lbu $v0, 0x4($s2)
    andi $a0, $s3, 0xFF
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    jal AlbumLineWon
     sh $v0, 0x774($s1)
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 20f
     li $t0, 0xFF
    sh $t0, 0x776($s1)
    j 22f
     sb $zero, 0x779($s1)
20:
    lb $v0, 0x1($s4)
    li $t0, 0x2
    bne $v0, $t0, 21f
     li $v0, 0x64
    li $v0, 0x14
    li $t0, 0x96
    sb $v0, 0x779($s1)
    j 22f
     sh $t0, 0x776($s1)
21:
    sb $zero, 0x779($s1)
    sh $v0, 0x776($s1)
22:
    li $a0, 0x2
    li $a1, 0x4
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s4, $s7
    lb $v0, 0x1($s4)
    li $t0, 0x2
    bne $v0, $t0, 24f
     addu $s0, $s4, $fp
    lbu $v0, 0x0($s2)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0x91C($s0)
    lbu $v0, 0x1($s2)
    andi $a0, $s3, 0xFF
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    jal AlbumLineWon
     sh $v0, 0x91E($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 23f
     li $t0, 0xFF
    li $t0, 0x96
23:
    sh $t0, 0x926($s0)
    li $a0, 0x2
    lw $t0, 0x64($sp)
    li $a1, 0x4
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s4, $t0
24:
    lw $t0, 0x64($sp)
    addiu $fp, $fp, 0x10
    addiu $t0, $t0, 0x10
    sw $t0, 0x64($sp)
    lw $t0, 0x2C($sp)
    addiu $s7, $s7, 0x10
    addiu $s1, $s1, 0x10
    lw $v0, 0x4($t0)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 19b
     addiu $s6, $s6, 0xC
25:
    li $a0, 0x2
    li $a1, 0x4
    lh $v0, 0x10($s5)
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addiu $a3, $s4, 0xB2C
    jal DrawAdd
     sh $v0, 0xB36($s4)
    lb $a1, 0x2($s5)
    lw $t0, 0x2C($sp)
    lb $a0, 0x1($s5)
    sll $v0, $a1, 1
    addu $v0, $v0, $a1
    lw $v1, 0x0($t0)
    sll $v0, $v0, 2
    bne $a0, $zero, 36f
     addu $s2, $v1, $v0
    jal AlbumLineWon
     andi $a0, $a1, 0xFF
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 34f
     li $v0, 0x1
    lb $v1, 0x1($s4)
    beq $v1, $v0, 29f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 26f
     li $v0, 0x3
    beq $v1, $zero, 27f
     nop
    j 33f
     nop
26:
    beq $v1, $v0, 30f
     nop
    j 33f
     nop
27:
    lb $v0, 0x6($s2)
    blez $v0, 33f
     addu $s3, $zero, $zero
    li $s0, 0xACC
28:
    li $a0, 0x2
    li $a1, 0x4
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s4, $s0
    lb $v0, 0x6($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 28b
     addiu $s0, $s0, 0x10
    j 33f
     nop
29:
    jal BoardFirstQuality
     lbu $a0, 0x2($s5)
    lbu $a0, 0x2($s5)
    jal BoardSecondQuality
     andi $s1, $v0, 0xFF
    lbu $a0, 0x2($s5)
    jal BoardThirdQuality
     andi $s0, $v0, 0xFF
    addiu $a0, $s4, 0xCA4
    lui $a1, %hi(D_8009DF50)
    addiu $a1, $a1, %lo(D_8009DF50)
    addu $a2, $s1, $zero
    addu $a3, $s0, $zero
    andi $v0, $v0, 0xFF
    jal sprintf
     sw $v0, 0x10($sp)
    li $a0, 0x2
    li $a1, 0x4
    lui $a2, %hi(SmallLettersDraw)
    addiu $a2, $a2, %lo(SmallLettersDraw)
    j 32f
     addiu $a3, $s4, 0xC98
30:
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x8
    bne $v0, $zero, 31f
     li $v0, 0x30
    li $v0, 0x31
31:
    sh $v0, 0xB50($s4)
    li $a0, 0x2
    li $a1, 0x4
    lui $s0, %hi(SheetSpriteDraw)
    addiu $s0, $s0, %lo(SheetSpriteDraw)
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s4, 0xB48
    li $a0, 0x2
    li $a1, 0x4
    addu $a2, $s0, $zero
    addiu $a3, $s4, 0xB3C
32:
    jal DrawAdd
     nop
33:
    lb $a1, 0x2($s2)
    j 35f
     lb $a2, 0x3($s2)
34:
    li $a1, 0xC
    addu $a2, $zero, $zero
35:
    jal MessageFind
     lw $a0, 0xC($s4)
    li $v1, 0xFF
    sw $v1, 0x10($sp)
    sw $v1, 0x14($sp)
    li $v1, 0x5
    sw $v1, 0x18($sp)
    li $v1, 0x2
    sw $v1, 0x1C($sp)
    li $v1, 0x3
    sw $v1, 0x20($sp)
    lw $a0, 0x8($s4)
    addu $a1, $v0, $zero
    li $a2, -0x68
    jal LettersWrite
     li $a3, 0xC
36:
    li $a0, 0x2
    li $a1, 0x3
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addiu $a3, $s4, 0x5F8
37:
    lw $ra, 0x8C($sp)
    lw $fp, 0x88($sp)
    lw $s7, 0x84($sp)
    lw $s6, 0x80($sp)
    lw $s5, 0x7C($sp)
    lw $s4, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 8000F4BC AlbumListOpen
# WHAT IT DOES: Opens a list.
# HOW: Starts the fade and goes on to wait for it.
# Entry: the list. Exit: nothing.
.section .text.AlbumListOpen, "ax", @progbits
.globl AlbumListOpen
AlbumListOpen:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    li $v1, 0x1
    addu $a0, $v0, $zero
    jal AlbumListFadeIn
     sb $v1, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000F4F0 AlbumListWaitOpen
# WHAT IT DOES: Waits until the list has faded in.
# HOW: As AlbumFadeIn, for the list.
# Entry: the list. Exit: nothing.
.section .text.AlbumListWaitOpen, "ax", @progbits
.globl AlbumListWaitOpen
AlbumListWaitOpen:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lh $v0, 0x12($a0)
    bne $v0, $zero, 2f
     addu $v1, $v0, $zero
    lw $v0, 0x624($a0)
    lh $v1, 0x16($v0)
    li $v0, 0x15B
    bne $v1, $v0, 1f
     li $v0, 0x2
    li $v0, -0x1
    sw $v0, 0x10($sp)
    li $a1, 0x15C
    li $a2, 0x90
    jal AlbumModelMove
     li $a3, 0x1
    li $v0, 0x2
1:
    j 3f
     sb $v0, 0x0($s0)
2:
    addiu $v0, $v1, -0x1
    sh $v0, 0x12($a0)
3:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000F564 AlbumListMoveCourses
# WHAT IT DOES: Moves the cursor in the list of courses.
# HOW: Eight lines above and seven below; left and right go through all of them.
# Entry: the list. Exit: nothing.
.section .text.AlbumListMoveCourses, "ax", @progbits
.globl AlbumListMoveCourses
AlbumListMoveCourses:
    addiu $sp, $sp, -0x30
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     sw $ra, 0x28($sp)
    lb $v0, 0x2($a0)
    bne $v0, $zero, 1f
     addu $v1, $v0, $zero
    j 5f
     li $v0, 0xE
1:
    j 5f
     addiu $v0, $v1, -0x1
2:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     li $v0, 0xE
    lb $v1, 0x2($a0)
    bne $v1, $v0, 3f
     addu $a1, $v1, $zero
    j 11f
     sb $zero, 0x2($a0)
3:
    j 5f
     addiu $v0, $a1, 0x1
4:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     lui $v0, 0x2                         # 0x00020000
    lbu $a1, 0x2($a0)
    addiu $v0, $a1, -0x8
    sltiu $v0, $v0, 0x7
    beq $v0, $zero, 6f
     addiu $v0, $a1, -0x7
5:
    j 11f
     sb $v0, 0x2($a0)
6:
    bne $a1, $zero, 7f
     addiu $v0, $a1, 0x7
    lbu $v1, 0x2($a0)
    j 8f
     addiu $v0, $a1, 0x8
7:
    lbu $v1, 0x2($a0)
8:
    sb $v0, 0x3($a0)
    sb $v1, 0x4($a0)
    li $v0, 0x1
    j 11f
     sb $v0, 0x1($a0)
9:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 12f
     nop
    lb $v0, 0x2($a0)
    bne $v0, $zero, 10f
     addu $a1, $v0, $zero
    j 5b
     li $v0, 0x8
10:
    addiu $v0, $a1, -0x1
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x7
    bne $v0, $zero, 5b
     addiu $v0, $a1, 0x7
    lbu $v1, 0x2($a0)
    li $v0, 0x1
    sb $a1, 0x3($a0)
    sb $v0, 0x1($a0)
    addiu $v1, $v1, -0x7
    sb $v1, 0x4($a0)
11:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
12:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000F690 AlbumListMoveBoards
# WHAT IT DOES: Moves the cursor in the list of boards.
# HOW: Two rows of nine; left and right stay in the row.
# Entry: the list. Exit: nothing.
.section .text.AlbumListMoveBoards, "ax", @progbits
.globl AlbumListMoveBoards
AlbumListMoveBoards:
    addiu $sp, $sp, -0x28
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     sw $ra, 0x20($sp)
    lb $a1, 0x2($a0)
    bne $a1, $zero, 1f
     addu $v1, $a1, $zero
    j 4f
     li $v0, 0x8
1:
    li $v0, 0x9
    bne $a1, $v0, 4f
     addiu $v0, $v1, -0x1
    j 4f
     li $v0, 0x11
2:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 5f
     li $v0, 0x8
    lb $a1, 0x2($a0)
    bne $a1, $v0, 3f
     addu $v1, $a1, $zero
    j 8f
     sb $zero, 0x2($a0)
3:
    li $v0, 0x11
    bne $a1, $v0, 4f
     addiu $v0, $v1, 0x1
    li $v0, 0x9
4:
    j 8f
     sb $v0, 0x2($a0)
5:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 7f
     lui $v0, 0x2                         # 0x00020000
    lbu $v1, 0x2($a0)
    addiu $a1, $v1, -0x9
    andi $v0, $a1, 0xFF
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 6f
     addiu $v1, $v1, 0x9
    j 8f
     sb $a1, 0x2($a0)
6:
    lbu $v0, 0x2($a0)
    sb $v1, 0x3($a0)
    li $v1, 0x1
    sb $v1, 0x1($a0)
    j 8f
     sb $v0, 0x4($a0)
7:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     nop
    lbu $a1, 0x2($a0)
    sltiu $v0, $a1, 0x9
    bne $v0, $zero, 4b
     addiu $v0, $a1, 0x9
    lbu $v1, 0x2($a0)
    li $v0, 0x1
    sb $a1, 0x3($a0)
    sb $v0, 0x1($a0)
    addiu $v1, $v1, -0x9
    sb $v1, 0x4($a0)
8:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
9:
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000F7B0 AlbumListMoveSpecials
# WHAT IT DOES: Moves the cursor in the list of special boards.
# HOW: One row of nine; up and down both lead to the sign.
# Entry: the list. Exit: nothing.
.section .text.AlbumListMoveSpecials, "ax", @progbits
.globl AlbumListMoveSpecials
AlbumListMoveSpecials:
    addiu $sp, $sp, -0x28
    addu $a2, $a0, $zero
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 3f
     sw $ra, 0x20($sp)
    lb $v0, 0x2($a2)
    bne $v0, $zero, 1f
     addu $v1, $v0, $zero
    j 2f
     li $v0, 0x8
1:
    addiu $v0, $v1, -0x1
2:
    sb $v0, 0x2($a2)
    j 8f
     li $a0, 0x2B
3:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 6f
     li $v0, 0x8
    lb $v1, 0x2($a2)
    bne $v1, $v0, 4f
     addu $a0, $v1, $zero
    j 5f
     sb $zero, 0x2($a2)
4:
    addiu $v0, $a0, 0x1
    sb $v0, 0x2($a2)
5:
    j 8f
     li $a0, 0x2B
6:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    bne $v0, $zero, 7f
     lui $v0, 0x2                         # 0x00020400
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     nop
7:
    lbu $v0, 0x2($a2)
    lbu $a1, 0x2($a2)
    li $a0, 0x2B
    li $v1, 0x1
    sb $v1, 0x1($a2)
    sb $v0, 0x3($a2)
    sb $a1, 0x4($a2)
8:
    jal SoundOnceFullLowEcho
     nop
9:
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8000F884 AlbumListMoveTunes
# WHAT IT DOES: Moves the cursor in the list of tunes and plays the chosen one.
# HOW: Three rows of nine; left and right go through all of them. A tune makes the model dance with notes about it; one
#   that is not won yet is refused.
# Entry: the list. Exit: nothing.
.section .text.AlbumListMoveTunes, "ax", @progbits
.globl AlbumListMoveTunes
AlbumListMoveTunes:
    addiu $sp, $sp, -0x68
    sw $s0, 0x50($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    jal SceneMemory
     sw $s1, 0x54($sp)
    addiu $s3, $sp, 0x30
    addu $a0, $s3, $zero
    lui $a1, %hi(album_notes_place)
    addiu $a1, $a1, %lo(album_notes_place)
    addu $s1, $v0, $zero
    lb $v1, 0x1($s1)
    lb $a3, 0x2($s0)
    li $a2, 0xC
    sll $v1, $v1, 3
    sll $v0, $a3, 1
    lui $at, %hi(album_lists)
    addu $at, $at, $v1
    lw $v1, %lo(album_lists)($at)
    addu $v0, $v0, $a3
    sll $v0, $v0, 2
    jal memcpy
     addu $s2, $v1, $v0
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 2f
     lui $v0, 0x8                         # 0x00080000
    lbu $a0, 0x2($s0)
    jal AlbumLineWon
     nop
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 11f
     li $a0, 0x9
    lb $a1, 0x6($s2)
    jal AlbumPlayTune
     addu $a0, $s1, $zero
    lw $v0, 0x624($s1)
    lh $v1, 0x16($v0)
    li $v0, 0x92
    beq $v1, $v0, 1f
     ori $v0, $zero, 0xCCCC
    sw $v0, 0x14($sp)
    li $v0, 0x1
    sw $s3, 0x10($sp)
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    lw $a0, 0x624($s1)
    addu $a1, $zero, $zero
    li $a2, 0x9
    jal PuffMakeOn
     li $a3, -0x1
1:
    sw $zero, 0x10($sp)
    addu $a0, $s1, $zero
    li $a1, 0x92
    li $a2, 0x92
    jal AlbumModelMove
     li $a3, -0x1
    j 12f
     nop
2:
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     lui $v0, 0x4                         # 0x00040000
    lb $v0, 0x2($s0)
    bne $v0, $zero, 3f
     addu $v1, $v0, $zero
    j 6f
     li $v0, 0x1A
3:
    j 6f
     addiu $v0, $v1, -0x1
4:
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 7f
     li $v0, 0x1A
    lb $v1, 0x2($s0)
    bne $v1, $v0, 5f
     addu $a0, $v1, $zero
    j 10f
     sb $zero, 0x2($s0)
5:
    addiu $v0, $a0, 0x1
6:
    j 10f
     sb $v0, 0x2($s0)
7:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     lui $v0, 0x2                         # 0x00020000
    lbu $v1, 0x2($s0)
    addiu $a0, $v1, -0x9
    andi $v0, $a0, 0xFF
    sltiu $v0, $v0, 0x12
    beq $v0, $zero, 8f
     addiu $v1, $v1, 0x12
    j 10f
     sb $a0, 0x2($s0)
8:
    lbu $v0, 0x2($s0)
    sb $v1, 0x3($s0)
    li $v1, 0x1
    sb $v1, 0x1($s0)
    j 10f
     sb $v0, 0x4($s0)
9:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 12f
     nop
    lbu $a0, 0x2($s0)
    sltiu $v0, $a0, 0x12
    bne $v0, $zero, 6b
     addiu $v0, $a0, 0x9
    lbu $v1, 0x2($s0)
    li $v0, 0x1
    sb $a0, 0x3($s0)
    sb $v0, 0x1($s0)
    addiu $v1, $v1, -0x12
    sb $v1, 0x4($s0)
10:
    li $a0, 0x2B
11:
    jal SoundOnceFullLowEcho
     nop
12:
    lw $ra, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8000FA90 AlbumListMoveMoreCourses
# WHAT IT DOES: Moves the cursor in the last list.
# HOW: The same as AlbumListMoveCourses.
# Entry: the list. Exit: nothing.
.section .text.AlbumListMoveMoreCourses, "ax", @progbits
.globl AlbumListMoveMoreCourses
AlbumListMoveMoreCourses:
    addiu $sp, $sp, -0x30
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     sw $ra, 0x28($sp)
    lb $v0, 0x2($a0)
    bne $v0, $zero, 1f
     addu $v1, $v0, $zero
    j 5f
     li $v0, 0xE
1:
    j 5f
     addiu $v0, $v1, -0x1
2:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     li $v0, 0xE
    lb $v1, 0x2($a0)
    bne $v1, $v0, 3f
     addu $a1, $v1, $zero
    j 11f
     sb $zero, 0x2($a0)
3:
    j 5f
     addiu $v0, $a1, 0x1
4:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 9f
     lui $v0, 0x2                         # 0x00020000
    lbu $a1, 0x2($a0)
    addiu $v0, $a1, -0x8
    sltiu $v0, $v0, 0x7
    beq $v0, $zero, 6f
     addiu $v0, $a1, -0x7
5:
    j 11f
     sb $v0, 0x2($a0)
6:
    bne $a1, $zero, 7f
     addiu $v0, $a1, 0x7
    lbu $v1, 0x2($a0)
    j 8f
     addiu $v0, $a1, 0x8
7:
    lbu $v1, 0x2($a0)
8:
    sb $v0, 0x3($a0)
    sb $v1, 0x4($a0)
    li $v0, 0x1
    j 11f
     sb $v0, 0x1($a0)
9:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 12f
     nop
    lb $v0, 0x2($a0)
    bne $v0, $zero, 10f
     addu $a1, $v0, $zero
    j 5b
     li $v0, 0x8
10:
    addiu $v0, $a1, -0x1
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x7
    bne $v0, $zero, 5b
     addiu $v0, $a1, 0x7
    lbu $v1, 0x2($a0)
    li $v0, 0x1
    sb $a1, 0x3($a0)
    sb $v0, 0x1($a0)
    addiu $v1, $v1, -0x7
    sb $v1, 0x4($a0)
11:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
12:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000FBBC AlbumListChoose
# WHAT IT DOES: Lets the player go through a list.
# HOW: Each list has its own way to move. On the sign, A leaves the list and up or down goes back into it. B leaves it from
#   anywhere.
# Entry: the list. Exit: nothing.
# @table 8009DF78 AlbumListChoose_table
.section .text.AlbumListChoose, "ax", @progbits
.globl AlbumListChoose
AlbumListChoose:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $a1, %hi(pads_pressed)
    lw $a1, %lo(pads_pressed)($a1)
    addu $a0, $v0, $zero
    andi $v0, $a1, 0x4000
    beq $v0, $zero, 1f
     li $a2, 0x90
    li $a1, 0x90
    li $a3, -0x1
    li $v0, -0x1
    jal AlbumModelMove
     sw $v0, 0x10($sp)
    li $a0, 0x2E
    li $v0, 0x3
    j 12f
     sb $v0, 0x0($s0)
1:
    lb $v1, 0x1($s0)
    beq $v1, $zero, 2f
     li $v0, 0x1
    beq $v1, $v0, 8f
     andi $v0, $a1, 0x8000
    j 13f
     nop
2:
    lb $a0, 0x1($a0)
    sltiu $v0, $a0, 0x5
    beq $v0, $zero, 13f
     sll $v0, $a0, 2
    lui $at, %hi(AlbumListChoose_table)
    addu $at, $at, $v0
    lw $v0, %lo(AlbumListChoose_table)($at)
    jr $v0
     nop
3:
    jal AlbumListMoveCourses
     addu $a0, $s0, $zero
    j 13f
     nop
4:
    jal AlbumListMoveBoards
     addu $a0, $s0, $zero
    j 13f
     nop
5:
    jal AlbumListMoveSpecials
     addu $a0, $s0, $zero
    j 13f
     nop
6:
    jal AlbumListMoveTunes
     addu $a0, $s0, $zero
    j 13f
     nop
7:
    jal AlbumListMoveMoreCourses
     addu $a0, $s0, $zero
    j 13f
     nop
8:
    beq $v0, $zero, 9f
     li $a2, 0x90
    li $a1, 0x90
    li $a3, -0x1
    li $v0, 0x3
    sb $v0, 0x0($s0)
    li $v0, -0x1
    jal AlbumModelMove
     sw $v0, 0x10($sp)
    j 12f
     li $a0, 0x2E
9:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $a1, $v0
    beq $v0, $zero, 10f
     lui $v0, 0x2                         # 0x00020000
    lbu $v0, 0x3($s0)
    j 11f
     li $a0, 0x2B
10:
    ori $v0, $v0, 0x400
    and $v0, $a1, $v0
    beq $v0, $zero, 13f
     li $a0, 0x2B
    lbu $v0, 0x4($s0)
11:
    sb $zero, 0x1($s0)
    sb $v0, 0x2($s0)
12:
    jal SoundOnceFullLowEcho
     nop
13:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.AlbumListChoose_table, "a", @progbits
AlbumListChoose_table:
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b

# @routine 8000FD1C AlbumListClose
# WHAT IT DOES: Starts to close a list.
# HOW: Starts the fade and goes on to wait for it.
# Entry: the list. Exit: nothing.
.section .text.AlbumListClose, "ax", @progbits
.globl AlbumListClose
AlbumListClose:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal AlbumListFadeOut
     addu $a0, $v0, $zero
    li $v0, 0x4
    sb $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000FD50 AlbumListWaitClose
# WHAT IT DOES: Ends the list's task once it has faded out.
# HOW: Counts the album's fade_wait down.
# Entry: the list. Exit: 1 when the task has ended.
.section .text.AlbumListWaitClose, "ax", @progbits
.globl AlbumListWaitClose
AlbumListWaitClose:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    jal SceneMemory
     nop
    addu $a0, $v0, $zero
    lh $v0, 0x12($a0)
    beq $v0, $zero, 1f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x12($a0)
    j 2f
     addu $v0, $zero, $zero
1:
    jal TaskEnd
     nop
    li $v0, 0x1
2:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000FD98 AlbumListTask
# WHAT IT DOES: A list's task, first frame.
# HOW: The cursor starts on the first line at full light, the sign at its lowest.
# Entry: the list. Exit: nothing.
.section .text.AlbumListTask, "ax", @progbits
.globl AlbumListTask
AlbumListTask:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lui $a0, %hi(AlbumListEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(AlbumListEnd)
    lui $a0, %hi(AlbumListRun)
    addiu $a0, $a0, %lo(AlbumListRun)
    lui $v0, 0x78                        # 0x00780000
    sw $v0, 0x10($s0)
    lui $v0, 0xF                         # 0x000F0000
    sw $v0, 0x14($s0)
    lui $v0, 0xFF                        # 0x00FF0000
    sw $v0, 0x8($s0)
    lui $v0, 0xFFF1                      # 0xFFF10000
    sb $zero, 0x0($s0)
    sb $zero, 0x1($s0)
    sb $zero, 0x2($s0)
    jal TaskSetStep
     sw $v0, 0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000FE00 AlbumListRun
# WHAT IT DOES: Runs a list in every frame.
# HOW: By its state, then shows it.
# Entry: the list. Exit: nothing.
# @table 8009DF90 AlbumListRun_table
.section .text.AlbumListRun, "ax", @progbits
.globl AlbumListRun
AlbumListRun:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lb $v1, 0x0($s0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 6f
     sll $v0, $v1, 2
    lui $at, %hi(AlbumListRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(AlbumListRun_table)($at)
    jr $v0
     nop
1:
    jal AlbumListOpen
     addu $a0, $s0, $zero
    j 6f
     nop
2:
    jal AlbumListWaitOpen
     addu $a0, $s0, $zero
    j 6f
     nop
3:
    jal AlbumListChoose
     addu $a0, $s0, $zero
    j 6f
     nop
4:
    jal AlbumListClose
     addu $a0, $s0, $zero
    j 6f
     nop
5:
    jal AlbumListWaitClose
     addu $a0, $s0, $zero
    bne $v0, $zero, 7f
     nop
6:
    jal AlbumListShow
     addu $a0, $s0, $zero
7:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
.section .rodata.AlbumListRun_table, "a", @progbits
AlbumListRun_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b

# @routine 8000FEA0 AlbumListEnd
# WHAT IT DOES: Tells the menu that the list is closed.
# HOW: Called when the list's task has ended.
# Entry: nothing. Exit: nothing.
.section .text.AlbumListEnd, "ax", @progbits
.globl AlbumListEnd
AlbumListEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    li $v1, 0x1
    lw $ra, 0x10($sp)
    sb $v1, 0x3($v0)
    jr $ra
     addiu $sp, $sp, 0x18
