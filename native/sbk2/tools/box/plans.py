"""plans.py: what play.py plays. A plan is a generator of the game's steps; see play.py for what it is made of."""
import zlib


def seed(name):
    return zlib.crc32(name.encode())


def first_race(p):
    """START at the title, then A again and again: a new story, and its first course"""
    yield from p.to_title()
    yield from p.tap('START')
    yield from p.through('RaceSceneRun')
    yield from p.race(0.6)
    yield from p.through('TownUpdate')
    yield from p.wait(120)


def story(course, wild=0.6):
    """everything opened by the title's code; out of the town to a course"""
    def plan(p):
        p.course = course
        yield from p.to_title()
        yield from p.title_code()
        yield from p.through('RaceSceneRun', town='out')
        yield from p.race(wild)
        yield from p.through('TownUpdate', 'RaceSceneRun', 'CreditsUpdate')
        yield from p.wait(120)
    return plan


def extra(door, course):
    def plan(p):
        p.course = course
        yield from p.to_title()
        yield from p.title_code()
        yield from p.through('RaceSceneRun', town=door)
        yield from p.race(0.8)
        yield from p.through('TownUpdate')
        yield from p.wait(120)
    return plan


def house(door):
    """into a house and about in it"""
    def plan(p):
        yield from p.to_title()
        yield from p.title_code()
        yield from p.through('TownUpdate')
        yield from p.walk(door)
        yield from p.wait(60)
        for i in range(250):
            yield from p.tap(p.random.choice(('A', 'A', 'A', 'DR', 'DL', 'DU', 'DD', 'B')), rest=8)
    return plan


def versus(players, course):
    """several players: the title's code, then the second line of the story's page"""
    def plan(p):
        p.course, p.players = course, players
        yield from p.to_title()
        yield from p.title_code()
        yield from p.wait(3)
        yield from p.tap('DD')
        yield from p.tap('A')
        yield from p.through('RaceSceneRun')
        yield from p.race(0.6)
        yield from p.through('RiderChoiceUpdate')
        yield from p.wait(60)
    return plan


def lesson(p):
    """the title's second line"""
    yield from p.to_title()
    yield from p.tap('DD')
    yield from p.tap('A')
    yield from p.through('RaceSceneRun')
    yield from p.race(0.3)
    yield from p.through('TitleMenuUpdate')
    yield from p.wait(60)


def options(p):
    """the title's third line, and all about in it"""
    yield from p.to_title()
    yield from p.tap('DD')
    yield from p.tap('DD')
    yield from p.tap('A')
    yield from p.until('OptionsRun')
    yield from p.wait(30)
    for _ in range(200):
        yield from p.tap(p.random.choice(('A', 'DD', 'DD', 'DU', 'DR', 'DL')), rest=8)


PLANS = {
    'first-race': ('a new story, its first race and what follows', 1, first_race),
}
for _c in range(12):
    PLANS['story-%02d' % _c] = ('the story, course %d' % _c, 1, story(_c))
for _d, _c in ((2, 13), (5, 14), (8, 12)):
    PLANS['extra-%d' % _c] = ('the game of course %d, from the town' % _c, 1, extra(_d, _c))
for _d in (0, 1, 3, 4, 6, 9):           # (nothing in the game makes door 7)
    PLANS['house-%d' % _d] = ('in at door %d of the town' % _d, 1, house(_d))
for _n, _c in ((2, 0), (3, 4), (4, 5), (2, 7), (4, 14)):
    PLANS['versus-%d-%02d' % (_n, _c)] = ('%d players on course %d' % (_n, _c), _n, versus(_n, _c))
PLANS['lesson'] = ('the lesson, course 15', 1, lesson)
PLANS['options'] = ('the options', 1, options)
