#!/usr/bin/env python3
"""Regenerates demo.gif and demo.zh-CN.gif from what git-hex really prints.

Only needed after changing the card. Needs Pillow, and the DejaVu and Noto CJK
fonts where Debian puts them. Dates are fixed, so the hashes never change.
"""
import hashlib, os, pty, re, subprocess, sys, tempfile, unicodedata
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = "/usr/share/fonts/"
SIZE, COLS, ROWS = 20, 80, 25
CELL_W, CELL_H, PAD = 12, 27, 22
BG, FG = "#16181d", "#d5d9e0"
COLOURS = {"31": "#f0716b", "32": "#7fc977", "33": "#e5b95c", "36": "#62b8c9"}
DIM = "#868d99"
START = 1798624800  # 2026-12-30 10:00 UTC
MESSAGE = "fix: final fix, really"

mono = ImageFont.truetype(FONTS + "truetype/dejavu/DejaVuSansMono.ttf", SIZE)
bold = ImageFont.truetype(FONTS + "truetype/dejavu/DejaVuSansMono-Bold.ttf", SIZE)
sans = ImageFont.truetype(FONTS + "truetype/dejavu/DejaVuSans.ttf", SIZE + 4)
cjk = ImageFont.truetype(FONTS + "opentype/noto/NotoSansCJK-Regular.ttc", SIZE, index=2)
cjk_bold = ImageFont.truetype(FONTS + "opentype/noto/NotoSansCJK-Bold.ttc", SIZE, index=2)


def run(repo, env, *args):
    """Runs a command on a pseudo-terminal, as a person would see it."""
    out = b""
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(repo)
        os.execvpe(args[0], args, env)
    while True:
        try:
            chunk = os.read(fd, 4096)
        except OSError:
            break
        if not chunk:
            break
        out += chunk
    os.waitpid(pid, 0)
    return out.decode().replace("\r", "").rstrip("\n").split("\n")


def number(git_hex, repo, env):
    line = subprocess.run([git_hex, "--oneline", "--lang", "en"], cwd=repo, env=env,
                          capture_output=True, text=True, check=True).stdout
    return int(re.search(r"#(\d+)", line).group(1))


def record(lang):
    """A bad omen, then an amend that turns it into a good one."""
    git_hex = os.path.join(ROOT, "git-hex")
    with tempfile.TemporaryDirectory() as home:
        env = dict(PATH=ROOT + ":" + os.environ["PATH"], HOME=home, TERM="xterm-256color",
                   LC_ALL="C.UTF-8", GIT_CONFIG_NOSYSTEM="1", GIT_PAGER="cat",
                   GIT_AUTHOR_NAME="demo", GIT_AUTHOR_EMAIL="demo@example.com",
                   GIT_COMMITTER_NAME="demo", GIT_COMMITTER_EMAIL="demo@example.com",
                   GIT_AUTHOR_DATE=f"{START} +0000", GIT_COMMITTER_DATE=f"{START} +0000")
        repo = os.path.join(home, "repo")

        def git(*args, at=START):
            return subprocess.run(["git", *args], cwd=repo, check=True, capture_output=True,
                                  text=True, env=dict(env, GIT_COMMITTER_DATE=f"{at} +0000")).stdout

        subprocess.run(["git", "init", "-q", "-b", "main", repo], env=env, check=True)
        git("config", "hexcommit.lang", lang)
        path = os.path.join(repo, "app.js")
        open(path, "w").write("retry(1)\n")
        git("add", "app.js")
        git("commit", "-qm", "init")
        base = git("rev-parse", "HEAD").strip()
        open(path, "w").write("retry(3)\n")

        # Find two moments whose hashes tell the story: 47 Exhausted, 11 Peace.
        git("add", "app.js")
        tree = git("write-tree").strip()
        who = f"demo <demo@example.com>"
        moments = {}
        for at in range(START, START + 100000):
            body = (f"tree {tree}\nparent {base}\nauthor {who} {START} +0000\n"
                    f"committer {who} {at} +0000\n\n{MESSAGE}\n").encode()
            digest = hashlib.sha1(b"commit %d\0" % len(body) + body).hexdigest()
            ones = [bin(int(digest[:5], 16) >> 2 >> s & 7).count("1") for s in (15, 12, 9, 6, 3, 0)]
            figure = "".join(str(n % 2) for n in ones)
            moving = sum(n in (0, 3) for n in ones)
            want = {"010110": 47, "111000": 11}.get(figure)
            if want and moving == 1 and want not in moments and (want == 47 or 47 in moments):
                moments[want] = at
            if len(moments) == 2:
                break

        git("reset", "-q")
        run(repo, env, "git-hex", "install")
        first = ["git", "commit", "-am", MESSAGE]
        again = ["git", "commit", "--amend", "--no-edit"]
        shown = []
        for args, want in ((first, 47), (again, 11)):
            shown.append(run(repo, dict(env, GIT_COMMITTER_DATE=f"{moments[want]} +0000"), *args))
            assert number(git_hex, repo, env) == want
    return [(f'git commit -am "{MESSAGE}"', shown[0]), ("git commit --amend --no-edit", shown[1])]


def width(ch):
    # Terminals disagree about the hexagram itself, it always comes last.
    return 2 if unicodedata.east_asian_width(ch) in "WF" else 1


def draw_line(draw, y, text):
    x, colour, strong = PAD, FG, False
    for part in re.split(r"(\x1b\[\d*m)", text):
        code = re.fullmatch(r"\x1b\[(\d*)m", part)
        if code:
            code = code.group(1)
            if code in ("", "0"):
                colour, strong = FG, False
            elif code == "1":
                strong = True
            elif code == "2":
                colour = DIM
            else:
                colour = COLOURS[code]
            continue
        for ch in part:
            if ch == "━":  # drawn by hand, so the strokes join like in a terminal
                draw.rectangle([x, y + 12, x + CELL_W - 1, y + 16], fill=colour)
            elif 0x4DC0 <= ord(ch) <= 0x4DFF:
                draw.text((x, y - 3), ch, font=sans, fill=colour)
            elif width(ch) == 2:
                draw.text((x + 2, y - 3), ch, font=cjk_bold if strong else cjk, fill=colour)
            else:
                draw.text((x, y + 1), ch, font=bold if strong else mono, fill=colour)
            x += CELL_W * width(ch)


def frame(lines, cursor):
    image = Image.new("RGB", (COLS * CELL_W + 2 * PAD, ROWS * CELL_H + 2 * PAD), BG)
    draw = ImageDraw.Draw(image)
    assert len(lines) <= ROWS, len(lines)
    for i, line in enumerate(lines):
        draw_line(draw, PAD + i * CELL_H, line)
    if cursor:
        plain = re.sub(r"\x1b\[\d*m", "", lines[-1])
        x = PAD + CELL_W * sum(map(width, plain))
        y = PAD + (len(lines) - 1) * CELL_H
        draw.rectangle([x, y + 1, x + CELL_W - 2, y + 23], fill=FG)
    return image


def render(lang, target):
    prompt = "\x1b[32m$\x1b[0m "
    screen, frames, times = [], [], []

    def show(lines, ms, cursor=True):
        frames.append(frame(lines, cursor))
        times.append(ms)

    for command, output in record(lang):
        show(screen + [prompt], 700)
        for end in range(3, len(command), 3):
            show(screen + [prompt + command[:end]], 90)
        show(screen + [prompt + command], 450)
        screen = screen + [prompt + command] + output
        show(screen + [prompt], 3600)
        print("\n".join(re.sub(r"\x1b\[\d*m", "", line) for line in screen[-len(output):]))
    times[-1] = 4000
    # Where GIFs do not play by themselves, the first frame is all people see.
    frames.insert(0, frames[-1])
    times.insert(0, 1500)

    # One shared palette from the richest frame, so colours never flicker.
    palette = frames[-1].quantize(64, dither=Image.Dither.NONE)
    flat = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
    flat[0].save(target, save_all=True, append_images=flat[1:], duration=times, loop=0, optimize=True)
    frames[-1].save(sys.argv[1] + "/" + os.path.basename(target) + ".png") if len(sys.argv) > 1 else None
    print(target, os.path.getsize(target) // 1024, "KB", sum(times) / 1000, "s")


here = os.path.dirname(os.path.abspath(__file__))
render("en", os.path.join(here, "demo.gif"))
render("zh", os.path.join(here, "demo.zh-CN.gif"))
