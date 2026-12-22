"""plans.py: what play.py plays. A plan is a generator of the game's frames; see play.py for what it is made of."""
import zlib


def seed(name):
    return zlib.crc32(name.encode())


def begin(p, characters=(0,), code=False):
    yield from p.to_title()
    if code:
        yield from p.title_code()
    yield from p.new_game(len(characters))
    yield from p.riders_pick(list(characters))


def race(course, character=0, board=0, level=0, code=False, wild=0.4):
    def plan(p):
        yield from begin(p, (character,), code)
        yield from p.mode(0)
        yield from p.course(course)
        yield from p.boards([board], [level])
        yield from p.race(wild)
        yield from p.after('GameSelectRun')
    return plan


def group(course, characters, code=False, wild=0.4):
    """several players, with the laps to choose switched on at the title's third line"""
    def plan(p):
        yield from p.to_title()
        yield from p.title(2)
        yield from p.until('OptionsRun')
        yield from p.wait(30)
        yield from p.tap('DL')
        for _ in range(3):
            yield from p.tap('DD')
        yield from p.leave('OptionsRun', 'A')
        yield from p.until('TitleRun')
        while p.work(0):
            yield
        if code:
            yield from p.title_code()
        yield from p.new_game(len(characters))
        yield from p.riders_pick(characters)
        yield from p.course(course)
        yield from p.boards([0, 1, 2, 0])
        yield from p.until('LapChoiceRun')
        yield from p.wait(30)
        yield from p.pick(lambda: p.var('lap_count', 2), 1)
        yield from p.tap('A')
        yield from p.race(wild)
        yield from p.after('RiderSelectRun', 'TitleRun', 'DemoSceneRun')
    return plan


def trial(p):
    """twice on a course against the clock (too slowly for the run to be kept: no ghost rides the second time)"""
    yield from begin(p, (1,))
    for _ in range(2):
        yield from p.mode(2)
        yield from p.course(9)
        yield from p.boards()
        yield from p.race(0.1)
        yield from p.after('GameSelectRun')


def ghost(p):
    """twice against the clock with a calm hand, and a time to beat that he can: the first run is kept, and its
    ghost rides the second time; then both saved to the pak and loaded, and a third time against the ghost from there"""
    yield from begin(p, (1,))

    def once():
        yield from p.mode(2)
        yield from p.course(9)
        yield from p.boards()
        yield from p.race(0, during=lambda p: p.at_race % 10 != 1 and p.at_race > 20)
        yield from p.after('GameSelectRun')
        p.said('the kept run: %d words' % p.s(p.va['save_records'] + 0x232 + 4 * 8, 2))
    yield from p.until('GameSelectRun')
    p.set('save_records[0].trial_times[9][0].minutes', 3)       # (the time to beat; it is 40 seconds or so)
    yield from once()
    yield from once()
    yield from save_and_load(p, 1)
    yield from once()


def skill(which, course):
    def plan(p):
        yield from begin(p, (2,))
        yield from p.mode(1)
        yield from p.until('SkillMenuRun')
        yield from p.wait(40)
        yield from p.pick(lambda: p.var('skill_game', 1), which)
        yield from p.leave('SkillMenuRun', 'A')
        yield from p.course(course)
        yield from p.boards()
        yield from p.race(0.6)
        yield from p.after('SkillMenuRun', 'GameSelectRun')
    return plan


def shop(p):
    """money from a race, then the shop: boards looked at and painted; none is bought"""
    yield from begin(p, (3,))
    yield from p.mode(0)
    yield from p.course(9)
    yield from p.boards()
    yield from p.race(0.1)
    yield from p.after('GameSelectRun')
    yield from p.mode(3)
    yield from p.mash(5000, ('A', 'A', 'A', 'DD', 'DU', 'DL', 'B'), 8)


def lessons_try(p):
    yield from p.to_title()
    yield from p.title(1)
    yield from p.until('TitleSecondMenuRun')
    yield from p.wait(30)
    yield from p.tap('A')
    yield from p.lessons(0.3)


def lessons_show(p):
    yield from p.to_title()
    yield from p.title(1)
    yield from p.until('TitleSecondMenuRun')
    yield from p.wait(30)
    yield from p.tap('DD')
    yield from p.tap('A')
    yield from p.mash(9000, ('A', 'A', 'DD', 'DD', 'DU', ''), 40)


def pak(p):
    """the pak's notes with START held at the start, the pak empty; then the screen that saves"""
    p.hold('START')
    yield from p.until('PakNotesPickJob')
    p.hold()
    yield from p.mash(900, ('A', 'DL', 'DR', 'DD', 'DU', 'B'), 8)
    for _ in range(200):
        if p.step() in ('LogoFirstShow', 'DemoSceneRun', 'DemoSceneInit', 'DemoSceneWait'):
            break
        yield from p.tap('B', rest=4)
        yield from p.tap('DR', rest=4)
        yield from p.tap('A', rest=4)
    yield from begin(p, (0,))
    yield from p.mode(4)
    yield from p.mash(2500, ('A', 'A', 'DU', 'DD', 'B'), 10)


def erase(p):
    """notes of other games on the pak, two of them erased; then this game to be saved, for which the rest leaves no room"""
    p.hold('START')
    yield from p.until('PakNotesPickJob')
    p.hold()
    yield from p.wait(60)
    yield from p.tap('DL', rest=20)
    yield from p.tap('A', rest=20)
    for down in (1, 2):
        yield from p.until('PakNotesPickNote')
        for _ in range(down):
            yield from p.tap('DD', rest=12)
        yield from p.tap('A', rest=20)
        yield from p.until('PakNotesPickReply')
        yield from p.tap('DL', rest=20)
        yield from p.tap('A', rest=20)
        yield from p.until('PakNotesAskSure')
        yield from p.tap('DU', rest=20)
        yield from p.tap('A', rest=30)
    yield from p.until('PakNotesPickNote')
    yield from p.tap('B', rest=20)
    yield from p.tap('DR', rest=20)
    yield from p.tap('A', rest=20)
    yield from begin(p, (1,))
    yield from p.mode(4)
    yield from p.until('PakSaveAsk')
    yield from p.wait(30)
    yield from p.tap('DU', rest=10)
    yield from p.mash(1500, ('A',), 40)


erase.notes = [(0, 0, 3, 'ALPHA'), (0, 1, 7, 'BETA2'), (0, 2, 1, 'GAMMA'), (0, 3, 10, 'DELTA'), (0, 6, 2, 'OMEGA')]


def won(course, sets, end):
    """a race that is won: from its start on the player is in the last lap, and so rides one lap to the others' several"""
    def plan(p):
        yield from begin(p, (0,))
        yield from p.until('GameSelectRun')
        for name, value in sets:
            p.set(name, value)
        yield from p.mode(0)
        yield from p.course(course)
        yield from p.boards()
        ahead = []

        def lap(p):
            if not ahead and p.step() == 'RaceRun':
                ahead.append(1)
                p.set('riders[0].lap', p.var('lap_count', 2) - 1)
        yield from p.race(0.1, during=lap)
        yield from p.after(*end, limit=2500)
        p.hold()
        yield from p.until('GameSelectRun', limit=20000)
    return plan


def buy(p):
    """boards bought and painted, with money given; then saved to the pak, and the game loaded from it"""
    yield from begin(p, (3,))
    yield from p.until('GameSelectRun')
    p.set('riders[0].money', 90000)
    yield from p.mode(3)
    for entry, down in ((0, 1), (0, 2), (1, 0)):         # to buy, to buy, to paint
        yield from p.until('ShopEntriesRun')
        yield from p.wait(50)
        yield from p.pick(lambda: p.var('shop_menu_choice', 1), entry)
        yield from p.leave('ShopEntriesRun', 'A')
        yield from p.until('ShopListRun')
        yield from p.wait(50)
        for _ in range(down):
            yield from p.tap('DD', rest=20)
        for i in range(60):                             # a kind, the level up from there, yes
            if p.step() == 'ShopEntriesRun':
                break
            if p.step() == 'ShopListRun' and p.var('menu_question_step', 2) == 2 + down:
                yield from p.tap('A', rest=14)
            elif p.step() == 'ShopListRun' and p.var('menu_question_step', 2) >= 2:
                yield from p.tap('DD', rest=14)
            else:
                yield from p.tap('A' if i < 40 else 'B', rest=14)
        yield from p.leave('ShopListRun', 'B', rest=20)
    yield from p.until('ShopEntriesRun')
    yield from p.leave('ShopEntriesRun', 'B', rest=20)
    yield from save_and_load(p)


def save_and_load(p, character=3):
    yield from p.mode(4)
    yield from p.until('PakSaveAsk')
    yield from p.wait(30)
    yield from p.tap('DU', rest=10)
    yield from p.tap('A', rest=10)
    yield from p.after('TitleRun', press='A', every=30)
    yield from p.wait(60)
    yield from p.new_game(1)
    yield from p.riders_pick([character])
    yield from p.until('GameSelectRun')
    yield from p.wait(120)
    p.said('money loaded: %d' % p.rider(0, 0xC))


def save(p):
    """a race's money saved to an empty pak, the game loaded from it"""
    yield from begin(p, (1,))
    yield from p.until('GameSelectRun')
    p.set('riders[0].money', 1234)
    yield from save_and_load(p)


def monkey(p):
    """anything pressed at any time"""
    yield from p.to_title()
    if seed(p.name) & 1:
        yield from p.title_code()
    yield from p.mash(9000, ('A', 'A', 'A', 'A', 'B', 'START', 'DU', 'DD', 'DL', 'DR', 'Z', 'CU', 'CD', ''), 6, pads=p.pads)


PLANS = {}
for n in (9, 0, 1, 2, 3, 4):
    PLANS['race%d' % n] = ('a race on course %d against the computer' % n, 1, race(n, (n + 1) % 5, n % 3))
PLANS['race5'] = ('a race on course 5, by the hidden rider', 1, race(5, 5, 0, code=True))
PLANS['race6'] = ('a race on course 6, on one of the better boards', 1, race(6, 2, 1, 2, code=True))
PLANS['race8'] = ('a race on course 8, on a special board', 1, race(8, 4, 3, 1, code=True))
PLANS['trial'] = ('the time trial twice; no run is kept', 1, trial)
PLANS['skill0'] = ('the first skill game', 1, skill(0, 9))
PLANS['skill1'] = ('the second skill game', 1, skill(1, 0))
PLANS['skill2'] = ('the third skill game', 1, skill(2, 7))
PLANS['shop'] = ('a race, then the shop: boards looked at and painted, none bought', 1, shop)
PLANS['lessons-try'] = ('the lessons, tried', 1, lessons_try)
PLANS['lessons-show'] = ('the lessons, shown', 1, lessons_show)
PLANS['pak'] = ('the Controller Pak\'s screens', 1, pak)
PLANS['two'] = ('two players on course 9', 2, group(9, [0, 1]))
PLANS['three'] = ('three players on course 1', 3, group(1, [4, 2, 0]))
PLANS['four'] = ('four players on course 6', 4, group(6, [3, 1, 2, 4], code=True))
for n in range(1, 5):
    PLANS['monkey%d' % n] = ('anything pressed at any time, %d pads' % n, n, monkey)
ALL_BUT_9 = [('save_records[0].best_place[%d]' % n, 1) for n in range(5)]
PLANS['won9'] = ('course 9 won with all others won before: the first scene of reward', 1, won(9, ALL_BUT_9, ['LevelSceneShow']))
PLANS['won5'] = ('course 5 won: the second scene of reward', 1, won(5, [('save_records[0].courses_open', 1)], ['LevelSceneShow']))
PLANS['won6'] = ('course 6 won: the ending', 1, won(6, [('save_records[0].courses_open', 2)], ['EndingScreenRun', 'LevelSceneShow']))
PLANS['buy'] = ('boards bought and painted with money given, saved to the pak and loaded', 1, buy)
PLANS['save'] = ('a game saved to the pak and loaded from it', 1, save)
PLANS['ghost'] = ('the time trial with the first run kept: its ghost, and the ghost from the pak', 1, ghost)
PLANS['erase'] = ('notes of other games on the pak, two erased; no room to save this game beside them', 1, erase)
