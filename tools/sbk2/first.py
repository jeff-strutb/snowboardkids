"""The first game's tools, set to work on this game.

first.module('equiv') gives tools/sbk/equiv.py as a module of its own, whose
`import rom`, `import codemap` and so on have found this game's files. What
does not hold for this game is then replaced in it by the tool that asked.
"""
import importlib.util
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SBK = os.path.join(os.path.dirname(HERE), 'sbk')


def paths():
    """this game's tools first, then the first game's"""
    sys.path[:] = [HERE, SBK] + [p for p in sys.path if p not in (HERE, SBK)]


def module(name):
    full = 'sbk_' + name
    if full not in sys.modules:
        paths()
        import rom
        assert rom.GAME == 'sbk2'
        spec = importlib.util.spec_from_file_location(full, os.path.join(SBK, name + '.py'))
        m = sys.modules[full] = importlib.util.module_from_spec(spec)
        for n in ('codemap', 'grade', 'infer', 'sym', 'mips'):      # found while this game's directory comes first
            importlib.import_module(n)
        spec.loader.exec_module(m)
        paths()                                 # it put its own directory in front
    return sys.modules[full]
