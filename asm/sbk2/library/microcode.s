# Programs of the signal processor, which runs them in a memory of its own.
# To the main processor they are data.

.set noreorder
.set noat
.set nomacro

# Loads a task and starts it. The game gives it to every task.
# @microcode 800845F0 rspbootTextStart
.section .text.rspbootTextStart, "ax", @progbits
.globl rspbootTextStart
rspbootTextStart:
    .word 0x09000419  # j 0x1064
    .word 0x20010FC0  # addi at, zero, 0xFC0
    .word 0x8C220010  # lw v0, 0x10(at)
    .word 0x20030F7F  # addi v1, zero, 0xF7F
    .word 0x20071080  # addi a3, zero, 0x1080
    .word 0x40870000  # mtc0 a3, SP_MEM_ADDR
    .word 0x40820800  # mtc0 v0, SP_DRAM_ADDR
    .word 0x40831000  # mtc0 v1, SP_RD_LEN
    .word 0x40043000  # mfc0 a0, SP_DMA_BUSY
    .word 0x1480FFFE  # bne a0, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x0D00040F  # jal 0x103C
    .word 0x00000000  # nop
    .word 0x00E00008  # jr a3
    .word 0x40803800  # mtc0 zero, SP_SEMAPHORE
    .word 0x40082000  # mfc0 t0, SP_STATUS
    .word 0x31080080  # andi t0, t0, 0x80
    .word 0x15000002  # bne t0, zero, 3 words on
    .word 0x00000000  # nop
    .word 0x03E00008  # jr ra
    .word 0x40803800  # mtc0 zero, SP_SEMAPHORE
    .word 0x34085200  # ori t0, zero, 0x5200
    .word 0x40882000  # mtc0 t0, SP_STATUS
    .word 0x0000000D  # break 0
    .word 0x00000000  # nop
    .word 0x8C220004  # lw v0, 0x4(at)
    .word 0x30420002  # andi v0, v0, 0x2
    .word 0x10400007  # beq v0, zero, 8 words on
    .word 0x00000000  # nop
    .word 0x0D00040F  # jal 0x103C
    .word 0x00000000  # nop
    .word 0x40025800  # mfc0 v0, DPC_STATUS
    .word 0x30420100  # andi v0, v0, 0x100
    .word 0x1C40FFED  # bgtz v0, 18 words back
    .word 0x00000000  # nop
    .word 0x8C220018  # lw v0, 0x18(at)
    .word 0x8C23001C  # lw v1, 0x1C(at)
    .word 0x2063FFFF  # addi v1, v1, -0x1
    .word 0x401E2800  # mfc0 fp, SP_DMA_FULL
    .word 0x17C0FFFE  # bne fp, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x40800000  # mtc0 zero, SP_MEM_ADDR
    .word 0x40820800  # mtc0 v0, SP_DRAM_ADDR
    .word 0x40831000  # mtc0 v1, SP_RD_LEN
    .word 0x40043000  # mfc0 a0, SP_DMA_BUSY
    .word 0x1480FFFE  # bne a0, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x0D00040F  # jal 0x103C
    .word 0x00000000  # nop
    .word 0x09000402  # j 0x1008
    .word 0x00000000  # nop
    .word 0x00000000  # nop

# The first part of the audio program; the rest lies in the data behind it.
# @microcode 800846C0 aspMainTextStart
.section .text.aspMainTextStart, "ax", @progbits
.globl aspMainTextStart
aspMainTextStart:
    .word 0x20180360  # addi t8, zero, 0x360
    .word 0x20170F90  # addi s7, zero, 0xF90
    .word 0x8C3C0030  # lw gp, 0x30(at)
    .word 0x8C3B0034  # lw k1, 0x34(at)
    .word 0x40055800  # mfc0 a1, DPC_STATUS
    .word 0x30A40001  # andi a0, a1, 0x1
    .word 0x10800006  # beq a0, zero, 7 words on
    .word 0x30A40100  # andi a0, a1, 0x100
    .word 0x10800004  # beq a0, zero, 5 words on
    .word 0x00000000  # nop
    .word 0x40045800  # mfc0 a0, DPC_STATUS
    .word 0x30840100  # andi a0, a0, 0x100
    .word 0x1C80FFFD  # bgtz a0, 2 words back
    .word 0x00000000  # nop
    .word 0x0D000454  # jal 0x1150
    .word 0x00000000  # nop
    .word 0x2002000F  # addi v0, zero, 0xF
    .word 0x20010320  # addi at, zero, 0x320
    .word 0xAC200000  # sw zero, 0x0(at)
    .word 0x1C40FFFE  # bgtz v0, 1 words back
    .word 0x2042FFFF  # addi v0, v0, -0x1
    .word 0x40023000  # mfc0 v0, SP_DMA_BUSY
    .word 0x1440FFFE  # bne v0, zero, 1 words back
    .word 0x201D0380  # addi sp, zero, 0x380
    .word 0x40803800  # mtc0 zero, SP_SEMAPHORE
    .word 0x8FBA0000  # lw k0, 0x0(sp)
    .word 0x8FB90004  # lw t9, 0x4(sp)
    .word 0x001A0DC2  # srl at, k0, 23
    .word 0x302100FE  # andi at, at, 0xFE
    .word 0x239C0008  # addi gp, gp, 0x8
    .word 0x237BFFF8  # addi k1, k1, -0x8
    .word 0x23BD0008  # addi sp, sp, 0x8
    .word 0x23DEFFF8  # addi fp, fp, -0x8
    .word 0x00011020  # add v0, zero, at
    .word 0x84420010  # lh v0, 0x10(v0)
    .word 0x00400008  # jr v0
    .word 0x00000000  # nop
    .word 0x0000000D  # break 0
    .word 0x1FC0FFF2  # bgtz fp, 13 words back
    .word 0x00000000  # nop
    .word 0x1B600005  # blez k1, 6 words on
    .word 0x00000000  # nop
    .word 0x0D000454  # jal 0x1150
    .word 0x00000000  # nop
    .word 0x09000435  # j 0x10D4
    .word 0x00000000  # nop
    .word 0x34014000  # ori at, zero, 0x4000
    .word 0x40812000  # mtc0 at, SP_STATUS
    .word 0x0000000D  # break 0
    .word 0x00000000  # nop
    .word 0x1000FFFF  # b 0 words back
    .word 0x00000000  # nop
    .word 0x23E50000  # addi a1, ra, 0x0
    .word 0x001C1020  # add v0, zero, gp
    .word 0x23630000  # addi v1, k1, 0x0
    .word 0x2064FEC0  # addi a0, v1, -0x140
    .word 0x18800002  # blez a0, 3 words on
    .word 0x20010380  # addi at, zero, 0x380
    .word 0x20030140  # addi v1, zero, 0x140
    .word 0x207E0000  # addi fp, v1, 0x0
    .word 0x0D000461  # jal 0x1184
    .word 0x2063FFFF  # addi v1, v1, -0x1
    .word 0x201D0380  # addi sp, zero, 0x380
    .word 0x00A00008  # jr a1
    .word 0x00000000  # nop
    .word 0x40043800  # mfc0 a0, SP_SEMAPHORE
    .word 0x1480FFFE  # bne a0, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x40042800  # mfc0 a0, SP_DMA_FULL
    .word 0x1480FFFE  # bne a0, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x40810000  # mtc0 at, SP_MEM_ADDR
    .word 0x40820800  # mtc0 v0, SP_DRAM_ADDR
    .word 0x40831000  # mtc0 v1, SP_RD_LEN
    .word 0x03E00008  # jr ra
    .word 0x00000000  # nop
    .word 0x40043800  # mfc0 a0, SP_SEMAPHORE
    .word 0x1480FFFE  # bne a0, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x40042800  # mfc0 a0, SP_DMA_FULL
    .word 0x1480FFFE  # bne a0, zero, 1 words back
    .word 0x00000000  # nop
    .word 0x40810000  # mtc0 at, SP_MEM_ADDR
    .word 0x40820800  # mtc0 v0, SP_DRAM_ADDR
    .word 0x40831800  # mtc0 v1, SP_WR_LEN
    .word 0x03E00008  # jr ra
    .word 0x00000000  # nop
    .word 0x3323FFFF  # andi v1, t9, 0xFFFF
