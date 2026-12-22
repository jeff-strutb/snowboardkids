#!/usr/bin/env python3
"""filing.py: the filing rules, checked on what a commit adds or changes.

Every decompiled routine carries one header, the same in the C and the
assembly (which copies it from the C):

    @routine <address> <Name>         where it lies in the program
    WHAT IT DOES:                     its purpose, in game terms
    HOW:                              how it does it
    Entry:  Exit:                     its inputs and its outputs

In C the header is the comment block directly above the definition; in the
assembly it is the run of `#` lines directly above the section. A routine is
filed by responsibility (src/sbk/<area>/, asm/sbk/<area>/), never in a file
named for an address, a lot or a range.

The assembly is symbolic: no operand is a raw address, data is not typed in,
and an instruction kept as .word says beside it what it is. In C, a long list
of numbers is the ROM's data and does not belong there either.

No byte of the ROM's data is committed: build/, references/ and the staged
compiler, ROM and save images and any other binary file but a picture are
refused.

The hook judges only the files a commit adds or changes, so a backlog never
blocks an unrelated commit.

    filing.py              the index (pre-commit hook)
    filing.py FILE...      these files of the work tree
Exit 1 when anything is found.
"""
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TAG = re.compile(r'@routine\b\s*(\S*)\s*(\S*)')
NEED = ('WHAT IT DOES:', 'HOW:', 'Entry:', 'Exit:')
ADDR_NAME = re.compile(r'(?i)(^|[^0-9a-f])(0x)?80[0-9a-f]{4,6}([^0-9a-f]|$)|^(func|sub|fn)_[0-9a-f]{4,}|'
                       r'^(slice|batch|bank|chunk|lot|part|object|segment|file|misc)_?\d+\.\w+$')
CODE_DIRS = ('src/sbk/', 'asm/sbk/', 'src/sbk2/', 'asm/sbk2/')
NEVER_DIRS = ('build/', 'references/', 'tools/toolchains/')
NEVER_EXT = ('.z64', '.n64', '.v64', '.rom', '.bin', '.eep', '.sra', '.fla', '.mpk')
PICTURES = ('.png', '.jpg', '.jpeg', '.gif')
RAW = re.compile(r'\b0x[8-9A-Ba-b][0-9A-Fa-f]{7}\b')
DATA = re.compile(r'^\s*\.(word|half|short|long|byte|ascii|asciz|asciiz|float|double|incbin|space)\b\s*(.*)$')
NUMBERS = re.compile(r'\{((?:\s*[-+]?(?:0[xX][0-9A-Fa-f]+|\d+\.?\d*)[uUlLfF]*\s*,){48,})')
CCOMMENT = re.compile(r'/\*.*?\*/|//[^\n]*', re.S)


def git(*a):
    return subprocess.run(['git', '-C', ROOT] + list(a), capture_output=True).stdout


def header_block(lines, i, asm):
    """the comment block that holds line i (the @routine line)"""
    lo = hi = i
    if asm:
        while lo > 0 and lines[lo - 1].startswith('#'):
            lo -= 1
        while hi + 1 < len(lines) and lines[hi + 1].startswith('#'):
            hi += 1
    else:
        while lo > 0 and '/*' not in lines[lo]:
            lo -= 1
        while hi + 1 < len(lines) and '*/' not in lines[hi]:
            hi += 1
    return '\n'.join(lines[lo:hi + 1])


def raw_operand(line):
    """what a line of assembly holds that is not symbolic, or None"""
    code, _, note = line.partition('#')
    m = DATA.match(code)
    if m:
        if m.group(1) == 'word' and re.fullmatch(r'\d+b|[A-Za-z_]\w*(\+0x[0-9A-F]+)?', m.group(2).strip()):
            return None                                 # a jump table's entry
        if m.group(1) == 'word' and re.fullmatch(r'0x[0-9A-F]{8}', m.group(2).strip()) and note.strip():
            return None                                 # an instruction the assembler spells otherwise
        return 'data typed in'
    m = RAW.search(code)
    return 'raw address %s' % m.group(0) if m else None


def check(rel, data, added):
    if rel.startswith(NEVER_DIRS):
        return ['%s: %s is never committed' % (rel, next(d for d in NEVER_DIRS if rel.startswith(d)))]
    ext = os.path.splitext(rel)[1].lower()
    if ext in NEVER_EXT:
        return ['%s: a ROM, save or data image is never committed' % rel]
    if b'\0' in data and ext not in PICTURES:
        return ['%s: a binary file; the game\'s data stays in the user\'s ROM' % rel]
    if not rel.startswith(CODE_DIRS):
        return []
    bad = []
    if added and ADDR_NAME.search(os.path.basename(rel)):
        bad.append('%s: named for an address or a lot; file by responsibility' % rel)
    asm = ext in ('.s', '.inc')
    if not (asm or ext in ('.c', '.h')):
        return bad
    text = data.decode('utf-8', 'replace')
    lines, seen = text.splitlines(), {}
    if not asm and NUMBERS.search(CCOMMENT.sub(' ', text)):
        bad.append('%s: a long list of numbers; the game\'s data stays in the user\'s ROM' % rel)
    for i, line in enumerate(lines):
        if asm:
            why = raw_operand(line)
            if why:
                bad.append('%s:%d: %s: %s' % (rel, i + 1, why, line.strip()[:100]))
        m = TAG.search(line)
        if not m:
            continue
        if not re.fullmatch(r'[0-9A-F]{8}', m.group(1)) or not re.fullmatch(r'[A-Za-z_]\w*', m.group(2)):
            bad.append('%s:%d: @routine wants an address of eight capital hex digits and a name' % (rel, i + 1))
            continue
        where = '@routine ' + m.group(1)
        if where in seen:
            bad.append('%s:%d: %s also tagged at line %d' % (rel, i + 1, where, seen[where]))
        seen[where] = i + 1
        block = header_block(lines, i, asm)
        for need in NEED:
            if need not in block:
                bad.append('%s:%d: %s has no %s' % (rel, i + 1, where, need))
    return bad


def main(argv):
    bad = []
    if argv:
        for p in argv:
            bad += check(os.path.relpath(os.path.abspath(p), ROOT), open(p, 'rb').read(), True)
    else:
        def names(f):
            return [p for p in git('diff', '--cached', '--name-only', '--diff-filter=' + f, '-z').decode().split('\0') if p]
        added = set(names('AR'))
        for rel in names('ACMR'):
            bad += check(rel, git('show', ':' + rel), rel in added)
    for b in bad:
        print(b)
    if bad:
        print('filing: %d finding(s)' % len(bad), file=sys.stderr)
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
