# Where each course's files lie in the cartridge, and what is known of a course
# beside them. Files are packed; the loader gets where one starts and ends and
# how long it is unpacked. The files all courses share are here too.

.set noreorder
.set noat
.set nomacro

# @routine 80055D10 CourseFactsFind
# WHAT IT DOES: Finds what is known of a course: where its goal is and more.
# HOW: A table of 16.
# Entry: the course. Exit: its record.
.section .text.CourseFactsFind, "ax", @progbits
.globl CourseFactsFind
CourseFactsFind:
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    subu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $v1, %hi(course_facts)
    addiu $v1, $v1, %lo(course_facts)
    jr $ra
     addu $v0, $v0, $v1

# @routine 80055D34 CourseLoadFirstFile
# WHAT IT DOES: Loads the first of a course's three packed files.
# HOW: Looks it up in its table and asks for it.
# Entry: the course. Exit: the memory it goes to.
.section .text.CourseLoadFirstFile, "ax", @progbits
.globl CourseLoadFirstFile
CourseLoadFirstFile:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lui $a0, %hi(course_first_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(course_first_files)($a0)
    lui $a1, %hi(course_first_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(course_first_files+0x4)($a1)
    lui $a2, %hi(course_first_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(course_first_files+0x8)($a2)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055D7C CourseLoadSecondFile
# WHAT IT DOES: Loads the second of a course's three packed files.
# HOW: Looks it up in its table and asks for it.
# Entry: the course. Exit: the memory it goes to.
.section .text.CourseLoadSecondFile, "ax", @progbits
.globl CourseLoadSecondFile
CourseLoadSecondFile:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lui $a0, %hi(course_second_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(course_second_files)($a0)
    lui $a1, %hi(course_second_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(course_second_files+0x4)($a1)
    lui $a2, %hi(course_second_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(course_second_files+0x8)($a2)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055DC4 CourseLoadPlainFile
# WHAT IT DOES: Loads the one file of a course that is not packed.
# HOW: Looks it up in its table and asks for it.
# Entry: the course. Exit: the memory it goes to.
.section .text.CourseLoadPlainFile, "ax", @progbits
.globl CourseLoadPlainFile
CourseLoadPlainFile:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 3
    sw $ra, 0x10($sp)
    lui $a0, %hi(course_plain_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(course_plain_files)($a0)
    lui $a1, %hi(course_plain_files+0x4)
    addu $a1, $a1, $v0
    jal LoadPlain
     lw $a1, %lo(course_plain_files+0x4)($a1)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055DF8 CourseLoadThirdFile
# WHAT IT DOES: Loads the third of a course's packed files, the largest.
# HOW: Looks it up in its table and asks for it.
# Entry: the course. Exit: the memory it goes to.
.section .text.CourseLoadThirdFile, "ax", @progbits
.globl CourseLoadThirdFile
CourseLoadThirdFile:
    addiu $sp, $sp, -0x18
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    sw $ra, 0x10($sp)
    lui $a0, %hi(course_third_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(course_third_files)($a0)
    lui $a1, %hi(course_third_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(course_third_files+0x4)($a1)
    lui $a2, %hi(course_third_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(course_third_files+0x8)($a2)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055E40 CourseFirstRecord
# WHAT IT DOES: Finds the first of three records the program holds for a course.
# HOW: A table of 16.
# Entry: the course. Exit: the record.
.section .text.CourseFirstRecord, "ax", @progbits
.globl CourseFirstRecord
CourseFirstRecord:
    sll $a0, $a0, 2
    lui $v0, %hi(course_first_records)
    addu $v0, $v0, $a0
    jr $ra
     lw $v0, %lo(course_first_records)($v0)

# @routine 80055E54 CourseSecondRecord
# WHAT IT DOES: Finds the second of three records the program holds for a course.
# HOW: A table of 16.
# Entry: the course. Exit: the record.
.section .text.CourseSecondRecord, "ax", @progbits
.globl CourseSecondRecord
CourseSecondRecord:
    sll $a0, $a0, 2
    lui $v0, %hi(course_second_records)
    addu $v0, $v0, $a0
    jr $ra
     lw $v0, %lo(course_second_records)($v0)

# @routine 80055E68 CourseThirdRecord
# WHAT IT DOES: Finds the third of three records the program holds for a course.
# HOW: A table of 16.
# Entry: the course. Exit: the record.
.section .text.CourseThirdRecord, "ax", @progbits
.globl CourseThirdRecord
CourseThirdRecord:
    sll $a0, $a0, 2
    lui $v0, %hi(course_third_records)
    addu $v0, $v0, $a0
    jr $ra
     lw $v0, %lo(course_third_records)($v0)

# @routine 80055E7C CommonLoadPlainFile
# WHAT IT DOES: Loads the file that is not packed and lies before those of the courses.
# HOW: Asks for a file that is not packed.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CommonLoadPlainFile, "ax", @progbits
.globl CommonLoadPlainFile
CommonLoadPlainFile:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0xB                         # 0x000B0000
    addiu $a0, $a0, 0x7E70
    lui $a1, 0xC                         # 0x000C0000
    jal LoadPlain
     addiu $a1, $a1, -0x63C0
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055EA4 CommonLoadPackedFile
# WHAT IT DOES: Loads the packed file that goes with CommonLoadPlainFile's; the same things use both.
# HOW: Asks for it by its place in the cartridge.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CommonLoadPackedFile, "ax", @progbits
.globl CommonLoadPackedFile
CommonLoadPackedFile:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x21                        # 0x00210000
    addiu $a0, $a0, 0x6290
    lui $a1, 0x22                        # 0x00220000
    addiu $a1, $a1, -0x7100
    jal LoadPacked
     li $a2, 0x5740
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055ED0 CourseThingsLoadLargeFile
# WHAT IT DOES: Loads the large packed file many things on a course are drawn from.
# HOW: Asks for it by its place in the cartridge.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CourseThingsLoadLargeFile, "ax", @progbits
.globl CourseThingsLoadLargeFile
CourseThingsLoadLargeFile:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x35                        # 0x00350000
    addiu $a0, $a0, -0x34B0
    lui $a1, 0x35                        # 0x00350000
    addiu $a1, $a1, -0x820
    jal LoadPacked
     li $a2, 0x5E28
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055EFC CourseThingsLoadSecondSmall
# WHAT IT DOES: Loads the second small packed file for things on a course.
# HOW: Asks for it by its place in the cartridge.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CourseThingsLoadSecondSmall, "ax", @progbits
.globl CourseThingsLoadSecondSmall
CourseThingsLoadSecondSmall:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x35                        # 0x00350000
    addiu $a0, $a0, -0x660
    lui $a1, 0x35                        # 0x00350000
    addiu $a1, $a1, 0x140
    jal LoadPacked
     li $a2, 0xE08
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055F28 CourseThingsLoadThirdSmall
# WHAT IT DOES: Loads the third small packed file for things on a course.
# HOW: Asks for it by its place in the cartridge.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CourseThingsLoadThirdSmall, "ax", @progbits
.globl CourseThingsLoadThirdSmall
CourseThingsLoadThirdSmall:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x35                        # 0x00350000
    addiu $a0, $a0, 0x140
    lui $a1, 0x35                        # 0x00350000
    addiu $a1, $a1, 0x5F0
    jal LoadPacked
     li $a2, 0x868
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055F54 CourseThingsLoadFourthSmall
# WHAT IT DOES: Loads the fourth small packed file for things on a course.
# HOW: Asks for it by its place in the cartridge.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CourseThingsLoadFourthSmall, "ax", @progbits
.globl CourseThingsLoadFourthSmall
CourseThingsLoadFourthSmall:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x35                        # 0x00350000
    addiu $a0, $a0, 0x5F0
    lui $a1, 0x35                        # 0x00350000
    addiu $a1, $a1, 0xC70
    jal LoadPacked
     li $a2, 0xA88
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80055F80 CourseThingsLoadFirstSmall
# WHAT IT DOES: Loads the first small packed file, which menus use too.
# HOW: Asks for it by its place in the cartridge.
# Entry: nothing. Exit: the memory it goes to.
.section .text.CourseThingsLoadFirstSmall, "ax", @progbits
.globl CourseThingsLoadFirstSmall
CourseThingsLoadFirstSmall:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, 0x35                        # 0x00350000
    addiu $a0, $a0, -0x820
    lui $a1, 0x35                        # 0x00350000
    addiu $a1, $a1, -0x660
    jal LoadPacked
     li $a2, 0x438
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
