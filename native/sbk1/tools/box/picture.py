#!/usr/bin/env python3
"""picture.py: the original's display list at a retrace, as far as it can be judged without drawing it.

    python picture.py RETRACE [--script FILE]

Prints in order: each viewport, scissor and colour image that is set, each list of the program that is called by
name, each rectangle with the colours in force, and between them how many triangles were drawn.
"""
import argparse

import sbkbox


def walk(box):
    ram, names, segments, out = box.ram, box.names, [0] * 16, []
    state = dict(triangles=0, prim='-', fill='-')

    def where(a):
        return (segments[a >> 24 & 15] + (a & 0xffffff)) & 0x3fffff if a >> 28 != 8 else a & 0x3fffff

    def say(text):
        if state['triangles']:
            out.append('  %d triangles' % state['triangles'])
            state['triangles'] = 0
        out.append(text)

    def s16(a):
        return int.from_bytes(ram[a:a + 2], 'big', signed=True)

    def run(at, depth):
        while True:
            a, b = box.u32(at), box.u32(at + 4)
            at += 8
            op = a >> 24
            if op == 0x06:
                to = where(b)
                name = names.name.get(0x80000000 | to)
                if name:
                    say(name)
                if a >> 16 & 0xff:                      # a jump
                    at = to
                elif depth < 18:
                    run(to, depth + 1)
            elif op == 0xB8:
                return
            elif op == 0xBC and a & 0xff == 6:
                segments[(a >> 8 & 0xffff) >> 2] = b & 0x3fffff
            elif op == 0x03 and a >> 16 & 0xff == 0x80:
                v = where(b)
                sx, sy, tx, ty = s16(v) / 4, s16(v + 2) / 4, s16(v + 8) / 4, s16(v + 10) / 4
                say('viewport %g,%g to %g,%g' % (tx - sx, ty - sy, tx + sx, ty + sy))
            elif op == 0xED:
                say('scissor %g,%g to %g,%g' % tuple(v / 4 for v in (a >> 12 & 0xfff, a & 0xfff, b >> 12 & 0xfff, b & 0xfff)))
            elif op == 0xFF:
                say('colour image %06X' % where(b))
            elif op == 0xFA:
                state['prim'] = '%08X' % b
            elif op == 0xF7:
                state['fill'] = '%08X' % b
            elif op in (0xF6, 0xE4, 0xE5):
                x1, y1, x0, y0 = (v / 4 for v in (a >> 12 & 0xfff, a & 0xfff, b >> 12 & 0xfff, b & 0xfff))
                say('%s %g,%g to %g,%g, %s' % ('fill' if op == 0xF6 else 'picture', x0, y0, x1, y1,
                                               'fill colour ' + state['fill'] if op == 0xF6 else 'primitive colour ' + state['prim']))
            elif op == 0xBF:
                state['triangles'] += 1
            elif op == 0xB1:
                state['triangles'] += 2
    run(box.picture[0] & 0x3fffff, 0)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('retrace', type=int)
    ap.add_argument('--script')
    a = ap.parse_args()
    box = sbkbox.Box(sbkbox.Script(a.script))
    while box.retrace < a.retrace and box.frame():
        pass
    print('retrace %d' % box.retrace)
    print('\n'.join(walk(box)))


if __name__ == '__main__':
    main()
