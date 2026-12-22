# What a rider can do: his own numbers and his board's, turned into what the
# ride works with.

.set noreorder
.set noat
.set nomacro

# @routine 80058690 RiderSetStats
# WHAT IT DOES: Works out a rider's numbers for the ride.
# HOW: Each of the four large ones is a base and a share of up to 100 hundredths. A rider the computer plays (by_computer) gets one of them fixed.
# Entry: the rider. Exit: nothing.
.section .text.RiderSetStats, "ax", @progbits
.globl RiderSetStats
RiderSetStats:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x7A($v0)
    li $v0, 0xB
    bne $v1, $v0, 1f
     addu $a0, $zero, $zero
    lui $v1, %hi(one_rider_stats)
    addiu $v1, $v1, %lo(one_rider_stats)
    j 2f
     sll $v0, $a0, 1
1:
    lbu $v0, 0xBBB($s0)
    lbu $a0, 0xBB9($s0)
    sll $v1, $v0, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 1
    lui $v0, %hi(board_rider_stats)
    addiu $v0, $v0, %lo(board_rider_stats)
    addu $v1, $v1, $v0
    sll $v0, $a0, 1
2:
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $a1, $v0, $v1
    lbu $a0, 0x0($a1)
    lui $a2, 0x51EB                      # 0x51EB851F
    ori $a2, $a2, 0x851F
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 7
    subu $v0, $v0, $a0
    sll $v1, $v0, 3
    subu $v1, $v1, $v0
    sll $v0, $v1, 5
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    addu $v1, $v1, $a0
    mult $v1, $a2
    lui $a0, 0xE                         # 0x000EB333
    ori $a0, $a0, 0xB333
    sra $v1, $v1, 31
    mfhi $a3
    sra $v0, $a3, 5
    subu $v0, $v0, $v1
    addu $v0, $v0, $a0
    sw $v0, 0xAA0($s0)
    lbu $v0, 0x1($a1)
    addiu $v0, $v0, 0x19
    sb $v0, 0xAC0($s0)
    lbu $v0, 0x2($a1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xAC1($s0)
    lbu $v1, 0x3($a1)
    sll $v1, $v1, 15
    mult $v1, $a2
    lbu $a0, 0xBC7($s0)
    sra $v1, $v1, 31
    mfhi $a3
    sra $v0, $a3, 5
    subu $v0, $v0, $v1
    addiu $v0, $v0, 0x1000
    beq $a0, $zero, 3f
     sw $v0, 0xAB0($s0)
    ori $v0, $zero, 0xC000
    sw $v0, 0xAB0($s0)
3:
    lbu $v1, 0x4($a1)
    sll $v1, $v1, 14
    mult $v1, $a2
    sra $v1, $v1, 31
    mfhi $a3
    sra $v0, $a3, 5
    subu $v0, $v0, $v1
    addiu $v0, $v0, 0x3000
    sw $v0, 0xAB4($s0)
    lbu $v1, 0x5($a1)
    sll $v1, $v1, 17
    mult $v1, $a2
    lui $a0, 0x2                         # 0x00028000
    ori $a0, $a0, 0x8000
    sra $v1, $v1, 31
    mfhi $a3
    sra $v0, $a3, 5
    subu $v0, $v0, $v1
    addu $v0, $v0, $a0
    sw $v0, 0xABC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058804 RiderTopSpeed
# WHAT IT DOES: Works out the top speed of a rider on a board, for a menu to show.
# HOW: The first of the numbers RiderSetStats works out, and by the same table.
# Entry: the rider, the board. Exit: the speed.
.section .text.RiderTopSpeed, "ax", @progbits
.globl RiderTopSpeed
RiderTopSpeed:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    sw $ra, 0x18($sp)
    jal SceneMemory
     addu $s0, $a1, $zero
    lbu $v1, 0x7A($v0)
    li $v0, 0xB
    bne $v1, $v0, 1f
     sll $v0, $s0, 3
    lui $v1, %hi(one_rider_stats)
    addiu $v1, $v1, %lo(one_rider_stats)
    j 2f
     addu $s1, $zero, $zero
1:
    subu $v0, $v0, $s0
    sll $v0, $v0, 2
    subu $v0, $v0, $s0
    sll $v0, $v0, 1
    lui $v1, %hi(board_rider_stats)
    addiu $v1, $v1, %lo(board_rider_stats)
    addu $v1, $v0, $v1
2:
    sll $v0, $s1, 1
    addu $v0, $v0, $s1
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    lbu $a0, 0x0($v0)
    lui $a1, 0x51EB                      # 0x51EB851F
    ori $a1, $a1, 0x851F
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 7
    subu $v0, $v0, $a0
    sll $v1, $v0, 3
    subu $v1, $v1, $v0
    sll $v0, $v1, 5
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    addu $v1, $v1, $a0
    mult $v1, $a1
    lui $a0, 0xE                         # 0x000EB333
    ori $a0, $a0, 0xB333
    sra $v1, $v1, 31
    mfhi $a2
    sra $v0, $a2, 5
    subu $v0, $v0, $v1
    addu $v0, $v0, $a0
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
