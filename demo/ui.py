"""Tiny adb UI driver: ui.py <cmd> [args]. Commands: ls, tap LABEL, wait LABEL [secs], gone LABEL [secs], type TEXT, key CODE, xy X Y, swipe X1 Y1 X2 Y2 [ms]."""
import re, subprocess, sys, time, html

def sh(*a):
    """Runs an adb shell command and returns its output."""
    return subprocess.run(["adb", "shell", *a], capture_output=True, text=True).stdout

def nodes():
    """Returns (label, x, y, class, checked, password) for every on-screen node."""
    for _ in range(3):
        sh("uiautomator", "dump", "/sdcard/ui.xml")
        x = sh("cat", "/sdcard/ui.xml")
        if "<hierarchy" in x:
            break
    out = []
    for m in re.finditer(r'<node [^>]*>', x):
        n = m.group(0)
        g = lambda k: html.unescape((re.search(k + r'="([^"]*)"', n) or [None, ""])[1])
        label = (g("text") + " " + g("content-desc")).strip()
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
        if b:
            x1, y1, x2, y2 = map(int, b.groups())
            out.append((label, (x1 + x2) // 2, (y1 + y2) // 2, g("class"), g("checked"), g("password") == "true"))
    return out

def find(label, exact=False):
    """Returns the centre of the first node whose label matches."""
    for l, x, y, c, ch, *_ in nodes():
        if (l == label) if exact else (label in l):
            return x, y
    return None

def wait(label, secs=15, present=True):
    """Waits until a label appears, or disappears when present is False."""
    end = time.time() + secs
    while time.time() < end:
        if (find(label) is not None) == present:
            return True
        time.sleep(0.7)
    return False

def fill(index, text):
    """Clears the index-th text field on screen and types text into it."""
    fill_form([text], start=index)


def _escape(text):
    return re.sub(r"([\\'\"`$&|;<>()*?!~#])", r"\\\1", text).replace(" ", "%s")


def fill_form(values, start=0, screen=None):
    """Types values into consecutive text fields from start, moving between them with Tab.

    Reads the screen once; pass screen (a nodes() result) to skip that read too.
    """
    fields = [(x, y, l, pw) for l, x, y, c, ch, pw in (screen or nodes()) if "EditText" in c]
    x, y, _, _ = fields[start]
    cmds = [f"input tap {x} {y}", "sleep 0.4"]
    for i, value in enumerate(values):
        field = fields[start + i] if start + i < len(fields) else None
        if i:
            previous = fields[start + i - 1]
            cmds.append("input keyevent KEYCODE_TAB" + (" KEYCODE_TAB" if previous[3] else ""))
        if field and field[2]:
            cmds += ["input keyevent KEYCODE_MOVE_END", "input keyevent" + " KEYCODE_DEL" * (len(field[2]) + 2)]
        cmds.append(f"input text {_escape(value)}")
    cmds.append("dumpsys input_method | grep -q mInputShown=true && input keyevent KEYCODE_BACK")
    sh("; ".join(cmds))


def main():
    """Runs one command from the command line."""
    cmd, *a = sys.argv[1:]
    if cmd == "ls":
        for l, x, y, c, ch, *_ in nodes():
            if l or "EditText" in c:
                print(f"{x},{y}\t{c.split('.')[-1]}\t{ch}\t{l[:70]!r}")
    elif cmd == "tap":
        exact = len(a) > 1 and a[1] == "exact"
        p = find(a[0], exact)
        if not p:
            sys.exit(f"not found: {a[0]}")
        sh("input", "tap", str(p[0]), str(p[1]))
        print("tapped", a[0], p)
    elif cmd == "wait":
        ok = wait(a[0], float(a[1]) if len(a) > 1 else 15)
        print("present" if ok else "TIMEOUT", a[0]); sys.exit(0 if ok else 1)
    elif cmd == "gone":
        ok = wait(a[0], float(a[1]) if len(a) > 1 else 15, present=False)
        print("gone" if ok else "TIMEOUT", a[0]); sys.exit(0 if ok else 1)
    elif cmd == "type":
        t = a[0].replace("%", r"\%").replace(" ", "%s").replace("'", r"\'").replace("&", r"\&").replace("(", r"\(").replace(")", r"\)")
        sh("input", "text", t)
    elif cmd == "fill":
        fill(int(a[0]), a[1])
        print("filled", a[0])
    elif cmd == "key":
        sh("input", "keyevent", a[0])
    elif cmd == "xy":
        sh("input", "tap", a[0], a[1])
    elif cmd == "swipe":
        sh("input", "swipe", *a[:4], a[4] if len(a) > 4 else "300")


if __name__ == "__main__":
    main()
