#!/usr/bin/env python3
"""Write the assembly decompilation: every routine as symbolic MIPS assembly.

    python3 tools/sbk/asmgen.py            write the tree, print a summary
    python3 tools/sbk/asmgen.py --check    write nothing; exit 1 if a file is stale

  asm/sbk/<area>/<file>.s        one for each C file: the original code of the
                                 routines the C file defines, in its order, each
                                 under the header the C has
  asm/sbk/library/*.s            Nintendo's library and the entry code
  build/sbk/asm/unfiled/*.s      game routines no C file has yet, one file for
                                 each object file of the original (not tracked)

A routine is a section of its own, .text.NAME. build.py puts it at the address
its header line gives (@routine, @library, @unfiled; @table for a jump table).
Branches go to local labels (3f is label 3 further on, 3b further back), calls
and data go by name, and a place inside a record or a table is the record's name
plus an offset. What a C file declares gives the size of each, by way of the
compiler. Jump tables are rebuilt from the labels.

Every instruction is put through llvm-mc and compared with the original's word.
One it would encode otherwise is written as .word, with the instruction beside it.
"""
import os
import re
import struct
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import codemap  # noqa: E402
import grade  # noqa: E402
import mips  # noqa: E402
import rom  # noqa: E402
import sym  # noqa: E402

UNFILED = os.path.join(rom.BUILD, 'asm', 'unfiled')
LIBRARY = os.path.join(rom.ASM, 'library')
TOP = '.set noreorder\n.set noat\n.set nomacro\n'

# The machine's registers and the few words the boot code leaves in low memory,
# by the names Nintendo's headers give them.
HARDWARE = dict(
    UT_VEC=0x80000000, XUT_VEC=0x80000080, ECC_VEC=0x80000100, E_VEC=0x80000180,
    osTvType=0x80000300, osRomType=0x80000304, osRomBase=0x80000308, osResetType=0x8000030C, osCicId=0x80000310,
    osVersion=0x80000314, osMemSize=0x80000318, osAppNMIBuffer=0x8000031C,
    ASIC_STATUS=0xA5000508, ASIC_BM_STATUS=0xA5000510)
for _base, _names in (
        (0xA4040000, 'SP_MEM_ADDR SP_DRAM_ADDR SP_RD_LEN SP_WR_LEN SP_STATUS SP_DMA_FULL SP_DMA_BUSY SP_SEMAPHORE'),
        (0xA4080000, 'SP_PC'),
        (0xA4100000, 'DPC_START DPC_END DPC_CURRENT DPC_STATUS DPC_CLOCK DPC_BUFBUSY DPC_PIPEBUSY DPC_TMEM'),
        (0xA4300000, 'MI_MODE MI_VERSION MI_INTR MI_INTR_MASK'),
        (0xA4400000, 'VI_CONTROL VI_ORIGIN VI_WIDTH VI_INTR VI_CURRENT VI_BURST VI_V_SYNC VI_H_SYNC VI_LEAP VI_H_START '
                     'VI_V_START VI_V_BURST VI_X_SCALE VI_Y_SCALE'),
        (0xA4500000, 'AI_DRAM_ADDR AI_LEN AI_CONTROL AI_STATUS AI_DACRATE AI_BITRATE'),
        (0xA4600000, 'PI_DRAM_ADDR PI_CART_ADDR PI_RD_LEN PI_WR_LEN PI_STATUS PI_BSD_DOM1_LAT PI_BSD_DOM1_PWD '
                     'PI_BSD_DOM1_PGS PI_BSD_DOM1_RLS PI_BSD_DOM2_LAT PI_BSD_DOM2_PWD PI_BSD_DOM2_PGS PI_BSD_DOM2_RLS'),
        (0xA4700000, 'RI_MODE RI_CONFIG RI_CURRENT_LOAD RI_SELECT RI_REFRESH RI_LATENCY RI_RERROR RI_WERROR'),
        (0xA4800000, 'SI_DRAM_ADDR SI_PIF_ADDR_RD64B - - SI_PIF_ADDR_WR64B - SI_STATUS')):
    HARDWARE.update((n + '_REG', _base + 4 * k) for k, n in enumerate(_names.split()) if n != '-')
HARDWARE['ASIC_STATUS_REG'] = HARDWARE.pop('ASIC_STATUS')
HARDWARE['ASIC_BM_STATUS_REG'] = HARDWARE.pop('ASIC_BM_STATUS')
AT = {v: k for k, v in HARDWARE.items()}

# %hi and %lo the code map cannot pair. In the first, the lui in the delay slot
# of a branch-likely does not run when the branch is not taken.
PAIRS = {0x800AD6F8: 0x800AD70C}

# The library's files, by what a routine's name says it serves.
SERVES = (
    ('controller', 'Controllers, their paks and the serial interface.', r'(_*os)(Cont|Motor|Pfs|Pack|Si)|_MakeMotor'),
    ('video', 'The video interface and its manager.', r'_*osVi|viMgr'),
    ('cartridge', 'The cartridge interface and its manager.', r'_*os(Pi|EPi|DevMgr|CreatePi)'),
    ('video', '', r'osCreateVi'),
    ('rsp', 'Tasks for the signal processor.', r'_*osSp|_VirtualToPhysicalTask'),
    ('audio_interface', 'The audio interface.', r'_*osAi'),
    ('memory', 'Caches, address translation, copying and clearing.',
     r'_*os(Writeback|Inval|Map|Unmap|Virtual|Physical|Probe)|bcopy|bzero|memcpy|memset'),
    ('matrix', 'Matrices, projections and the sine and cosine.', r'gu[A-Z]|sinf|cosf'),
    ('text', 'Formatted text and strings.', r'.*[Pp]rintf|str[a-z]+$|_Printf|_Litob|_Ldtob|proutSprintf'),
    ('long_long', '64 bit arithmetic for a compiler that has none.', r'__u?ll_'),
    ('kernel', 'Threads, messages, events, interrupts and timers.', r'_*os'),
)
UNKNOWN = ('unidentified', 'Library routines not yet matched with one of Nintendo\'s names.')


def llvm_mc():
    for p in ('/opt/homebrew/opt/llvm/bin/llvm-mc', '/usr/local/opt/llvm/bin/llvm-mc'):
        if os.path.exists(p):
            return p
    return 'llvm-mc'


MC = [llvm_mc(), '--arch=mips', '--mcpu=mips3', '--filetype=obj']


def fail(msg):
    raise SystemExit('asmgen: ' + msg)


# ---------------------------------------------------------------- instructions

def reg(r):
    return '$' + r


def plain(i, imm=None):
    """an instruction as llvm-mc reads it, addresses left as numbers.
    imm: what stands for the immediate."""
    a = []
    for x in i.args:
        m = re.match(r'(-?0x[0-9A-F]+)\((\w+)\)$', x)
        if m:
            a.append('%s(%s)' % (imm or m.group(1), reg(m.group(2))))
        elif x in mips.REG or re.match(r'f\d+$', x):
            a.append(reg(x))
        else:
            a.append(x)
    if imm and '(' not in a[-1]:
        a[-1] = imm
    if i.m == 'addiu' and i.rs == 0 and not imm:
        return 'li %s, %s' % (a[0], a[2])
    return (i.m + ' ' + ', '.join(a)).strip()


def moves(i):
    return i.kind == 'branch' or i.m in ('j', 'jal', 'bltzal', 'bgezal')


def refused(texts):
    """{text: word} -> the texts llvm-mc does not turn into their word"""
    todo, bad = sorted(texts), set()
    with tempfile.TemporaryDirectory() as d:
        s, o = os.path.join(d, 'a.s'), os.path.join(d, 'a.o')
        while True:
            open(s, 'w').write(TOP + '\n'.join(todo) + '\n')
            p = subprocess.run(MC + ['-o', o, s], capture_output=True, text=True)
            err = {int(n) - 4 for n in re.findall(r'a\.s:(\d+):\d+: (?:error|warning)', p.stderr)}
            if not err:
                break
            bad |= {todo[k] for k in err}
            todo = [t for k, t in enumerate(todo) if k not in err]
        if p.returncode:
            fail('llvm-mc: ' + p.stderr[:400])
        t = grade.Obj(open(o, 'rb').read()) if todo else None
    got = struct.unpack_from('>%dI' % len(todo), t.section('.text')) if todo else ()
    return bad | {t for t, w in zip(todo, got) if texts[t] != w}


def number(v):
    """a constant's upper half as what it is part of"""
    return '0x%08X' % (v & 0xffffffff)


# ---------------------------------------------------------------- names

class Names:
    """How each address is called, seen from one C file."""

    def __init__(self, tagged):
        self.t = sym.table()
        self.code = {}
        for f in codemap.load():
            self.code[f.va] = tagged.get(f.va) or self.t.name.get(f.va) or 'func_%08X' % f.va
        self.code[rom.BASE] = 'entry'
        self.extra, self.sizes, self.all = {}, {}, []

    def learn(self, found):
        """found: {C file: {name: size}}"""
        for path, names in found.items():
            r = []
            for n, z in names.items():
                va = self.t.resolve(n)
                if va is not None and z:
                    r.append((va, z, n))
            self.sizes[path] = r
            self.all += r

    def of(self, va, path=None):
        if va in self.code:
            return self.code[va]
        if va in self.t.name:
            return self.t.name[va]
        if va in AT:
            return AT[va]
        for where in (self.sizes.get(path, ()), self.all):
            hold = [(v, z, n) for v, z, n in where if v <= va < v + z]
            if hold:
                v, _, n = max(hold, key=lambda h: (h[0], h[1], h[2]))
                n = self.t.name.get(v, n)
                return n if v == va else '%s+0x%X' % (n, va - v)
        for v, n in AT.items():
            if v <= 0x80000180 and v < va < v + 16:
                return '%s+0x%X' % (n, va - v)
        return 'D_%08X' % va


EXTERN = re.compile(r'^\s*extern\s+([^;{}"]*);', re.M)
INCLUDE = re.compile(r'^\s*#\s*include\s+"([^"]+)"', re.M)
COMMENT = re.compile(r'/\*.*?\*/|//[^\n]*', re.S)


def declared(path, seen=None):
    """names of the data a C file declares, its headers' included: {name: what to take the size of}"""
    seen = set() if seen is None else seen
    if path in seen or not os.path.exists(path):
        return {}
    seen.add(path)
    s, out = COMMENT.sub(' ', open(path, encoding='utf-8').read()), {}
    for h in INCLUDE.findall(s):
        for d in (os.path.dirname(path), os.path.join(rom.SRC, 'include')):
            out.update(declared(os.path.join(d, h), seen))
    for body in EXTERN.findall(s):
        p = re.search(r'\(\s*\*\s*(\w+)\s*((?:\[[^\]]*\])*)\s*\)', body)
        if p:
            parts = [p.group(1) + p.group(2)]
        elif '(' in re.sub(r'\[[^\]]*\]', '', body):
            continue
        else:
            parts = body.split(',')
        for x in parts:
            m = re.search(r'(\w+)\s*((?:\[[^\]]*\]\s*)*)$', x.strip())
            if m:
                out[m.group(1)] = m.group(1) + ('[0]' if re.match(r'\[\s*\]', m.group(2)) else '')
    return out


def measure(path):
    """-> {name: size} of what a C file declares, from the compiler's own sizeof"""
    names = declared(path)
    if not names:
        return {}
    fd, c = tempfile.mkstemp(suffix='.c')
    os.close(fd)
    try:
        s = open(path, encoding='utf-8').read()
        s += '\nunsigned int asmgen_sizes[] = { 0x5B4B1D50, %s };\n' % ', '.join('sizeof(%s)' % x for x in names.values())
        open(c, 'w', encoding='utf-8').write(s)
        o, _ = grade.compile_c(c)
        if o is None:
            return {}
        d = o.section('.data')
        k = d.find(struct.pack('>I', 0x5B4B1D50))
        return dict(zip(names, struct.unpack_from('>%dI' % len(names), d, k + 4))) if k >= 0 else {}
    finally:
        os.unlink(c)


# ---------------------------------------------------------------- a routine

class Writer:
    def __init__(self, names):
        self.n = names
        self.fs = codemap.load()
        self.pairs = {}
        self.inner = {}                      # labels other routines branch to
        for f in self.fs:
            for i in f.ins:
                if moves(i) and not f.va <= i.target < f.va + f.size and i.target not in names.code:
                    g = codemap.containing(i.target)
                    self.inner[i.target] = '%s_plus_%X' % (names.code[g.va], i.target - g.va)
        self.kept = self.choose()
        self.words = 0
        self.floats = {}

    def refs(self, f):
        """-> ({index of a low half: address}, {index of its lui: address}). What
        lies below the program and is no known place is a constant."""
        if f.va in self.pairs:
            return self.pairs[f.va]
        refs, his = dict(f.refs), dict(f.his)
        at = {i.pc: k for k, i in enumerate(f.ins)}
        for h, l in PAIRS.items():
            if h in at:
                a = ((f.ins[at[h]].uimm << 16) + f.ins[at[l]].imm) & 0xffffffff
                his[at[h]] = refs[at[l]] = a
        for k, i in enumerate(f.ins):                       # the disk drive's registers, past the map's range
            if i.m == 'lui' and i.uimm == 0xA500 and k not in his:
                for j in range(k + 1, min(k + 9, len(f.ins))):
                    x = f.ins[j]
                    if x.m in mips.WIDTH and x.rs == i.rt and (0xA5000000 + x.imm) in AT:
                        his[k] = refs[j] = 0xA5000000 + x.imm
                        break
                    if i.rt in (x.rt, x.rd) and x.kind != 'store':
                        break
        low = {a for k, a in refs.items() if a < rom.BASE and (f.ins[k].m == 'addiu' and a not in AT)}
        refs = {k: a for k, a in refs.items() if a not in low}
        his = {k: a for k, a in his.items() if a not in low}
        self.pairs[f.va] = refs, his
        return refs, his

    def choose(self):
        """the instructions llvm-mc encodes as the original has them"""
        texts = {}
        for f in self.fs:
            for i in f.ins:
                if not moves(i) and i.m != '.word':
                    texts[plain(i)] = i.w
        bad = refused(texts)
        return {t for t in texts if t not in bad}

    def constant(self, f, k):
        """what a lui that is no address loads"""
        i = f.ins[k]
        v = i.uimm << 16
        for x in f.ins[k + 1:k + 8]:
            if x.m == 'ori' and x.rs == i.rt:
                return number(v | x.uimm)
            if x.m == 'mtc1' and x.rt == i.rt:
                n = x.pc + 4
                pair = any(y.m == 'mtc1' and y.rt == 0 and y.fs == x.fs - 1 for y in f.ins[k:k + 10]) and x.fs & 1
                return repr(struct.unpack('>d', struct.pack('>II', v, 0))[0]) + ', a double' if pair else \
                    '%.9gf' % struct.unpack('>f', struct.pack('>I', v))[0]
            if i.rt in (x.rs, x.rt):
                break
        return number(v)

    def routine(self, f, path=None, head=()):
        """-> the lines of one routine"""
        refs, his = self.refs(f)
        name = self.n.code[f.va]
        end = f.va + f.size
        to = {i.target for i in f.ins if moves(i) and f.va < i.target < end}
        to |= {f.va for i in f.ins if moves(i) and i.kind != 'call' and i.m != 'jal' and i.target == f.va}
        tables = {}
        for k, va, ts in f.tables:
            good = []
            for x in ts:
                if not f.va <= x < end:
                    break
                good.append(x)
            tables.setdefault(va, good)
            to |= set(good)
        lab = {va: str(k) for k, va in enumerate(sorted(to), 1)}
        tname = {}
        for k, va in enumerate(sorted(tables), 1):
            tname[va] = self.n.t.name.get(va) or name + '_table' + (str(k) if len(tables) > 1 else '')
        out = ['']
        out += ['# ' + x if x else '#' for x in head]
        out += ['# @table %08X %s' % (va, tname[va]) for va in sorted(tables)]
        out += ['.section .text.%s, "ax", @progbits' % name, '.globl ' + name, name + ':']
        ref = lambda va: tname.get(va) or self.n.of(va, path)
        slot = False
        for k, i in enumerate(f.ins):
            if i.pc in self.inner:
                out += ['.globl ' + self.inner[i.pc], self.inner[i.pc] + ':']
            if i.pc in lab:
                out.append(lab[i.pc] + ':')
            note = ''
            if i.m == '.word':
                t, note, self.words = '.word 0x%08X' % i.w, 'an encoding of its own', self.words + 1
            elif moves(i):
                if i.target in lab and i.m != 'jal':
                    where = lab[i.target] + ('f' if i.target > i.pc else 'b')
                else:
                    where = self.inner.get(i.target) or self.n.code.get(i.target)
                    if where is None:
                        fail('%08X goes to %08X, which has no name' % (i.pc, i.target))
                t = plain(i, where)
            elif plain(i) not in self.kept:
                t, note, self.words = '.word 0x%08X' % i.w, plain(i), self.words + 1
                if k in refs or k in his:
                    note += ', of ' + ref(refs.get(k) or his.get(k))
            elif k in his:
                t = 'lui %s, %%hi(%s)' % (reg(i.args[0]), ref(his[k]))
            elif k in refs:
                t = plain(i, '%%lo(%s)' % ref(refs[k]))
                if i.m == 'lwc1' and rom.TEXT_END <= refs[k] < rom.IMAGE_END and rom.TEXT_END and self.literal(refs[k]):
                    note = '%.9gf' % struct.unpack('>f', rom.bytes_(refs[k], 4))[0]
            else:
                t = plain(i)
                if i.m == 'lui':
                    note = self.constant(f, k)
                elif i.m in ('mfc0', 'mtc0', 'dmfc0', 'dmtc0'):
                    note = mips.COP0[i.rd]
            out.append('    ' + (' ' if slot else '') + (t if not note else '%-36s # %s' % (t, note)))
            slot = moves(i) or i.kind in ('jump', 'call', 'ret')
        for va in sorted(tables):
            out += ['.section .rodata.%s, "a", @progbits' % tname[va], tname[va] + ':']
            out += ['    .word %sb' % lab[x] for x in tables[va]]
        return out

    @staticmethod
    def literal(va):
        return 0x800E0580 <= va < 0x800E1C00                # the game's pooled constants


# ---------------------------------------------------------------- the files

def comment_at(s, k):
    """the text of the comment that holds position k, without its frame"""
    a, b = s.rfind('/*', 0, k), s.find('*/', k)
    out = []
    for x in s[a + 2:b].split('\n'):
        out.append(re.sub(r'^\s*\*? ?', '', x).rstrip())
    while out and not out[0]:
        out.pop(0)
    while out and not out[-1]:
        out.pop()
    return out


def opening(s):
    """a C file's own first comment"""
    m = re.match(r'\s*/\*', s)
    if not m or '@routine' in s[:s.find('*/')]:
        return []
    return comment_at(s, m.end())


def generate():
    """-> ({path: text}, summary)"""
    by, where, tagged, sources = codemap.by_va(), {}, {}, []
    for path in grade.sources():
        s = open(path, encoding='utf-8').read()
        mine = []
        for m in grade.TAG.finditer(s):
            va, name = int(m.group(1), 16), m.group(2)
            if va not in by:
                print('asmgen: %s: no routine starts at %08X' % (os.path.relpath(path, rom.ROOT), va), file=sys.stderr)
            elif va in where:
                print('asmgen: %08X is in %s and in %s' % (va, where[va], os.path.relpath(path, rom.ROOT)), file=sys.stderr)
            else:
                where[va], tagged[va] = os.path.relpath(path, rom.ROOT), name
                mine.append((va, comment_at(s, m.start())))
        sources.append((path, opening(s), mine))
    names = Names(tagged)
    with ThreadPoolExecutor(10) as p:
        names.learn(dict(zip([x[0] for x in sources], p.map(measure, [x[0] for x in sources]))))
    w = Writer(names)
    files, count = {}, {}

    def put(path, head, routines, kind):
        text = ['# ' + x if x else '#' for x in head] + ['', TOP.rstrip()]
        for f, src, block in routines:
            text += w.routine(f, src, block)
            n = count.setdefault(kind, [0, 0])
            n[0], n[1] = n[0] + 1, n[1] + f.size
        files[path] = '\n'.join(text) + '\n'

    for path, head, mine in sources:
        if mine:
            rel = os.path.relpath(path, rom.SRC)[:-2] + '.s'
            put(os.path.join(rom.ASM, rel), head, [(by[va], path, b) for va, b in mine], 'filed')
    lib, objs = {}, {}
    for f in codemap.load():
        if f.va in where:
            continue
        if f.va == rom.BASE:
            put(os.path.join(LIBRARY, 'entry.s'), ['Where the console starts the program.'], [(f, None, [
                '@library %08X entry' % f.va, 'Clears the memory the program expects empty, sets the stack and goes to the game.'])], 'library')
        elif f.lib:
            n = names.code[f.va]
            file = UNKNOWN[0] if sym.TOKEN.match(n) else next((s for s, _, rx in SERVES if re.match(rx, n)), UNKNOWN[0])
            lib.setdefault(file, []).append((f, None, ['@library %08X %s' % (f.va, n)]))
        else:
            objs.setdefault(f.obj, []).append((f, None, ['@unfiled %08X %s' % (f.va, names.code[f.va])]))
    about = {s: t for s, t, _ in reversed(SERVES)} | dict([UNKNOWN])
    for file, rs in lib.items():
        put(os.path.join(LIBRARY, file + '.s'), [about[file], 'Nintendo\'s library, outside the count.'], rs, 'library')
    for o, rs in objs.items():
        put(os.path.join(UNFILED, 'object_%03d.s' % o), ['Routines of object file %d that no C file has yet.' % o], rs, 'unfiled')
    return files, count, w.words


def on_disk():
    return {os.path.join(d, f) for top in (rom.ASM, UNFILED) for d, _, fs in os.walk(top) for f in fs if f.endswith('.s')}


def main():
    files, count, words = generate()
    old = on_disk()
    changed = [p for p, s in files.items() if p not in old or open(p, encoding='utf-8').read() != s]
    gone = sorted(old - set(files))
    if '--check' in sys.argv:
        tracked = [os.path.relpath(p, rom.ROOT) for p in changed + gone if p.startswith(rom.ASM)]
        print('asm/sbk:', 'agrees' if not tracked else 'STALE: ' + ', '.join(tracked[:20]))
        return bool(tracked)
    for p in changed:
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p + '.new', 'w', encoding='utf-8').write(files[p])
        os.replace(p + '.new', p)
    for p in gone:
        os.unlink(p)
    for k in ('filed', 'library', 'unfiled'):
        n, b = count.get(k, (0, 0))
        print('%-8s %5d routines %8d bytes' % (k, n, b))
    print('%d files, %d changed, %d removed; %d instructions kept as .word' % (len(files), len(changed), len(gone), words))
    return 0


if __name__ == '__main__':
    sys.exit(main())
