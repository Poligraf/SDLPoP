# check_buttons.py <game|menu> <run folder>: reads the probe log the host build wrote and checks what each button did.
import re, sys, os
name, d = sys.argv[1], sys.argv[2]
F = {}
for l in open(os.path.join(d, 'log'), errors='replace'):
    m = re.match(r'probe (\d+) (.*)', l)
    if m: F[int(m.group(1))] = {k: int(v) for k, v in re.findall(r'(\w+)=(-?\d+)', m.group(2))}
rc = open(os.path.join(d, 'rc')).read().strip()
bad = []
def need(ok, what):
    print('  %s %s' % ('ok  ' if ok else 'FAIL', what))
    if not ok: bad.append(what)
def at(f, k): return F[f][k] if f in F else None
def rng(a, b, k): return [F[f][k] for f in range(a, b + 1) if f in F]
if len(F) < 100: need(False, 'the game ran (%d probe frames; %s)' % (len(F), rc)); sys.exit(1)
if name == 'game':
    need(at(98, 'level') == 1 and all(v == 0 for v in rng(90, 99, 'cx')) and len(set(rng(90, 99, 'x'))) == 1, 'level 1 started, kid standing still before any button')
    need(all(v == -1 for v in rng(102, 106, 'sh')) and at(112, 'sh') == 0, 'A: the game sees Shift (the action key) while held, and only then')
    need(all(v == -1 for v in rng(122, 126, 'cx')) and all(v == -1 for v in rng(122, 126, 'cy')) and at(140, 'dir') == -1 and at(140, 'x') < at(119, 'x') - 5,
         'B: jump left (control left+up, kid faces left and is %s px to the left)' % (at(119, 'x') - at(140, 'x')))
    need(all(v == 1 for v in rng(172, 176, 'cx')) and all(v == -1 for v in rng(172, 176, 'cy')) and at(190, 'dir') == 0 and at(190, 'x') > at(169, 'x') + 3,
         'C: jump right (control right+up, kid faces right and is %s px to the right)' % (at(190, 'x') - at(169, 'x')))
    sv = os.path.join(d, 'QUICKSAVE.SAV')
    need(os.path.exists(sv) and os.path.getsize(sv) > 100, 'D: quicksave wrote QUICKSAVE.SAV (%s bytes)' % (os.path.getsize(sv) if os.path.exists(sv) else 0))
    moved = at(299, 'x'); saved = at(224, 'x')
    need(moved is not None and moved != saved and at(310, 'x') == saved, 'E: quickload put the kid back (saved x=%s, moved to x=%s, after load x=%s)' % (saved, moved, at(310, 'x')))
    need(all(v == 0 for v in rng(331, 339, 'cx')) and all(v == 0 for v in rng(331, 339, 'sh')) and len(set(rng(331, 339, 'x'))) == 1, 'F: not used, does nothing (and breaks nothing)')
    need(any(v == 1 for v in rng(351, 354, 'cx')), 'arrow right: control right')
    need(any(v == -1 for v in rng(371, 374, 'cx')), 'arrow left: control left')
    need(any(v == -1 for v in rng(391, 394, 'cy')), 'arrow up: control up')
    need(any(v == 1 for v in rng(411, 414, 'cy')), 'arrow down: control down')
    need(at(425, 'menu') == 0, 'the pause menu stayed closed through all of it')
else:
    m = lambda f: at(f, 'menu')
    need(m(98) == 0 and m(102) != 0 and at(102, 'paused') == 1, 'Start (1): opens the pause menu (and pauses)')
    need(m(122) == 0, 'Start (1): closes it again')
    need(m(142) != 0, 'Select (I): pauses / opens the pause menu')
    need(m(162) == 0, 'Start: closes it')
    need(m(172) != 0 and m(192) == 0, 'player 2 Start (2): opens, then closes')
    need(m(202) != 0 and m(222) == 0, 'player 2 Select (9): opens, then closes')
    need(m(232) != 0 and m(242) == 0, 'A in the menu: chooses RESUME, the menu closes')
    need(m(262) != 0, 'Start: menu open again for the quit path')
    last = max(F)
    need(rc == 'rc=0' and 330 <= last <= 345, 'down x6, A on QUIT GAME, A to confirm: the game exits cleanly (last frame %d, %s)' % (last, rc))
print('  %s: %s' % (name, 'FAILED (%d)' % len(bad) if bad else 'all ok'))
sys.exit(1 if bad else 0)
