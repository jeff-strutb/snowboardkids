"""MIPS decoder for the code this ROM holds: the R4300's integer, FP and
system instructions. decode(word, pc) gives an Ins; an encoding it does not
know comes back as mnemonic '.word'."""
REG = ('zero at v0 v1 a0 a1 a2 a3 t0 t1 t2 t3 t4 t5 t6 t7 '
       's0 s1 s2 s3 s4 s5 s6 s7 t8 t9 k0 k1 gp sp fp ra').split()
COP0 = ('Index Random EntryLo0 EntryLo1 Context PageMask Wired 7 BadVAddr Count EntryHi Compare Status '
        'Cause EPC PRId Config LLAddr WatchLo WatchHi XContext 21 22 23 24 25 PErr CacheErr TagLo TagHi '
        'ErrorEPC 31').split()
SPECIAL = {0: 'sll', 2: 'srl', 3: 'sra', 4: 'sllv', 6: 'srlv', 7: 'srav', 8: 'jr', 9: 'jalr', 12: 'syscall',
           13: 'break', 15: 'sync', 16: 'mfhi', 17: 'mthi', 18: 'mflo', 19: 'mtlo', 20: 'dsllv', 22: 'dsrlv',
           23: 'dsrav', 24: 'mult', 25: 'multu', 26: 'div', 27: 'divu', 28: 'dmult', 29: 'dmultu', 30: 'ddiv',
           31: 'ddivu', 32: 'add', 33: 'addu', 34: 'sub', 35: 'subu', 36: 'and', 37: 'or', 38: 'xor',
           39: 'nor', 42: 'slt', 43: 'sltu', 44: 'dadd', 45: 'daddu', 46: 'dsub', 47: 'dsubu', 52: 'teq',
           56: 'dsll', 58: 'dsrl', 59: 'dsra', 60: 'dsll32', 62: 'dsrl32', 63: 'dsra32'}
REGIMM = {0: 'bltz', 1: 'bgez', 2: 'bltzl', 3: 'bgezl', 16: 'bltzal', 17: 'bgezal'}
IMM = {8: 'addi', 9: 'addiu', 10: 'slti', 11: 'sltiu', 12: 'andi', 13: 'ori', 14: 'xori', 24: 'daddi', 25: 'daddiu'}
MEM = {32: 'lb', 33: 'lh', 34: 'lwl', 35: 'lw', 36: 'lbu', 37: 'lhu', 38: 'lwr', 39: 'lwu', 40: 'sb', 41: 'sh',
       42: 'swl', 43: 'sw', 46: 'swr', 47: 'cache', 49: 'lwc1', 53: 'ldc1', 57: 'swc1', 61: 'sdc1', 55: 'ld',
       63: 'sd', 26: 'ldl', 27: 'ldr', 44: 'sdl', 45: 'sdr', 48: 'll', 56: 'sc'}
FPU = {0: 'add', 1: 'sub', 2: 'mul', 3: 'div', 4: 'sqrt', 5: 'abs', 6: 'mov', 7: 'neg', 8: 'round.l', 9: 'trunc.l',
       12: 'round.w', 13: 'trunc.w', 14: 'ceil.w', 15: 'floor.w', 32: 'cvt.s', 33: 'cvt.d', 36: 'cvt.w', 37: 'cvt.l'}
CMP = 'f un eq ueq olt ult ole ule sf ngle seq ngl lt nge le ngt'.split()
FMT = {16: 's', 17: 'd', 20: 'w', 21: 'l'}
WIDTH = {'lb': 1, 'lbu': 1, 'sb': 1, 'lh': 2, 'lhu': 2, 'sh': 2, 'lw': 4, 'sw': 4, 'lwu': 4, 'lwc1': 4, 'swc1': 4,
         'ldc1': 8, 'sdc1': 8, 'ld': 8, 'sd': 8, 'lwl': 4, 'lwr': 4, 'swl': 4, 'swr': 4}
LOADS = {'lb', 'lbu', 'lh', 'lhu', 'lw', 'lwu', 'lwc1', 'ldc1', 'ld', 'lwl', 'lwr'}
STORES = {'sb', 'sh', 'sw', 'swc1', 'sdc1', 'sd', 'swl', 'swr'}


def s16(x):
    return x - 0x10000 if x & 0x8000 else x


class Ins:
    """m: mnemonic; rs, rt, rd: register numbers; imm: signed immediate;
    uimm: the raw 16 bits; target: a branch's or jump's address; args: the
    operands as text; kind: 'branch', 'jump', 'call', 'ret', 'load', 'store'
    or ''."""
    __slots__ = 'w pc m rs rt rd sa imm uimm target args kind fd fs ft'.split()

    def __repr__(self):
        return (self.m + ' ' + ', '.join(self.args)).strip()


def decode(w, pc=0):
    i = Ins()
    op = w >> 26
    i.w, i.pc = w, pc
    i.rs, i.rt, i.rd, i.sa = (w >> 21) & 31, (w >> 16) & 31, (w >> 11) & 31, (w >> 6) & 31
    i.fd, i.fs, i.ft = i.sa, i.rd, i.rt
    i.uimm = w & 0xffff
    i.imm = s16(i.uimm)
    i.target, i.kind = None, ''
    R, br = REG, (pc + 4 + i.imm * 4) & 0xffffffff
    lab = lambda t: 'L%08X' % t
    m, a = '.word', ['0x%08X' % w]
    if w == 0:
        m, a = 'nop', []
    elif op == 0:
        f = w & 63
        n = SPECIAL.get(f)
        if n in ('sll', 'srl', 'sra', 'dsll', 'dsrl', 'dsra', 'dsll32', 'dsrl32', 'dsra32'):
            if i.rs == 0:
                m, a = n, [R[i.rd], R[i.rt], str(i.sa)]
        elif n in ('sllv', 'srlv', 'srav', 'dsllv', 'dsrlv', 'dsrav'):
            if i.sa == 0:
                m, a = n, [R[i.rd], R[i.rt], R[i.rs]]
        elif n == 'jr':
            if w & 0x1fffc0 == 0:
                m, a, i.kind = n, [R[i.rs]], 'ret' if i.rs == 31 else 'jump'
        elif n == 'jalr':
            if w & 0x1f07c0 == 0:
                m, a, i.kind = n, ([R[i.rs]] if i.rd == 31 else [R[i.rd], R[i.rs]]), 'call'
        elif n in ('syscall', 'break'):
            m, a = n, [str((w >> 16) & 0x3ff)] if n == 'break' else []
            if (w >> 6) & 0x3ff:
                if n == 'break':
                    a = [str((w >> 16) & 0x3ff), str((w >> 6) & 0x3ff)]
                else:
                    m, a = '.word', ['0x%08X' % w]
        elif n == 'sync':
            m, a = n, []
        elif n in ('mfhi', 'mflo'):
            if w & 0x3ff07c0 == 0:
                m, a = n, [R[i.rd]]
        elif n in ('mthi', 'mtlo'):
            if w & 0x1fffc0 == 0:
                m, a = n, [R[i.rs]]
        elif n in ('mult', 'multu', 'div', 'divu', 'dmult', 'dmultu', 'ddiv', 'ddivu'):
            if w & 0xffc0 == 0:
                m, a = n, (['zero'] if 'div' in n else []) + [R[i.rs], R[i.rt]]
        elif n == 'teq':
            m, a = n, [R[i.rs], R[i.rt], str((w >> 6) & 0x3ff)]
        elif n and i.sa == 0:
            m, a = n, [R[i.rd], R[i.rs], R[i.rt]]
            if n in ('or', 'addu') and i.rt == 0 and n == 'or':
                m, a = 'move', [R[i.rd], R[i.rs]]
    elif op == 1 and i.rt in REGIMM:
        m, a, i.target, i.kind = REGIMM[i.rt], [R[i.rs], lab(br)], br, 'branch'
        if m.endswith('al'):
            i.kind = 'call'
    elif op in (2, 3):
        i.target = (pc + 4) & 0xf0000000 | (w & 0x3ffffff) << 2
        m, a, i.kind = ('j', [lab(i.target)], 'jump') if op == 2 else ('jal', ['0x%08X' % i.target], 'call')
    elif op in (4, 5, 20, 21):
        n = {4: 'beq', 5: 'bne', 20: 'beql', 21: 'bnel'}[op]
        m, a, i.target, i.kind = n, [R[i.rs], R[i.rt], lab(br)], br, 'branch'
        if op == 4 and i.rs == i.rt == 0:
            m, a = 'b', [lab(br)]
    elif op in (6, 7, 22, 23) and i.rt == 0:
        m, a, i.target, i.kind = {6: 'blez', 7: 'bgtz', 22: 'blezl', 23: 'bgtzl'}[op], [R[i.rs], lab(br)], br, 'branch'
    elif op in IMM:
        v = i.uimm if op in (12, 13, 14) else i.imm
        m, a = IMM[op], [R[i.rt], R[i.rs], ('0x%X' % v) if v >= 0 else '-0x%X' % -v]
    elif op == 15 and i.rs == 0:
        m, a = 'lui', [R[i.rt], '0x%X' % i.uimm]
    elif op in MEM:
        m = MEM[op]
        r = ('f%d' % i.rt) if m in ('lwc1', 'swc1', 'ldc1', 'sdc1') else ('0x%X' % i.rt if m == 'cache' else R[i.rt])
        a = [r, '%s(%s)' % (('0x%X' % i.imm) if i.imm >= 0 else '-0x%X' % -i.imm, R[i.rs])]
        i.kind = 'load' if m in LOADS else 'store' if m in STORES else ''
    elif op == 16:
        f = i.rs
        if f in (0, 1, 4, 5) and w & 0x7ff == 0:
            m, a = {0: 'mfc0', 1: 'dmfc0', 4: 'mtc0', 5: 'dmtc0'}[f], [R[i.rt], '$%d' % i.rd]
        elif w in (0x42000001, 0x42000002, 0x42000006, 0x42000008, 0x42000018):
            m, a = {1: 'tlbr', 2: 'tlbwi', 6: 'tlbwr', 8: 'tlbp', 24: 'eret'}[w & 63], []
    elif op == 17:
        f = i.rs
        if f in (0, 1, 2, 4, 5, 6) and w & 0x7ff == 0:
            m = {0: 'mfc1', 1: 'dmfc1', 2: 'cfc1', 4: 'mtc1', 5: 'dmtc1', 6: 'ctc1'}[f]
            a = [R[i.rt], ('$%d' if f in (2, 6) else 'f%d') % i.fs]
        elif f == 8 and i.rt < 4:
            m, a, i.target, i.kind = ('bc1f', 'bc1t', 'bc1fl', 'bc1tl')[i.rt], [lab(br)], br, 'branch'
        elif f in FMT:
            n, s = w & 63, FMT[f]
            if n >= 48 and i.fd == 0:
                m, a = 'c.%s.%s' % (CMP[n - 48], s), ['f%d' % i.fs, 'f%d' % i.ft]
            elif n in FPU:
                if n < 4:
                    m, a = '%s.%s' % (FPU[n], s), ['f%d' % i.fd, 'f%d' % i.fs, 'f%d' % i.ft]
                elif i.ft == 0:
                    m, a = '%s.%s' % (FPU[n], s), ['f%d' % i.fd, 'f%d' % i.fs]
    i.m, i.args = m, a
    return i
