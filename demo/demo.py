"""Interactive helper for recording the Soundify demo: you drive the phone, it records and types."""
import json, os, random, re, string, subprocess, sys, termios, threading, time, tty, urllib.request
from pathlib import Path

import ui

HERE = Path(__file__).resolve().parent
CLIPS = HERE / "clips"
PKG = "ir.soundify.app"
MAIL_API = "https://api.seraph.click"
HELP = """
  r  start / stop recording a clip        f  fill the current screen (login, register or OTP)
  l  fill login                           g  fill register with a new random account
  o  fetch the email code and type it     c  reset the app to a fresh install
  j  join all clips into one video        x  delete all clips
  h  show this help                       q  quit and restore phone settings
"""


def load_env():
    """Reads KEY=VALUE lines from demo/.env into a dict, falling back to the environment."""
    env = dict(os.environ)
    path = HERE / ".env"
    if path.exists():
        for line in path.read_text().splitlines():
            if "=" in line and not line.lstrip().startswith("#"):
                k, v = line.split("=", 1)
                env.setdefault(k.strip(), v.strip())
    return env


def adb(*args):
    """Runs adb with the given arguments and returns stdout."""
    return subprocess.run(["adb", *args], capture_output=True, text=True).stdout.strip()


def log(msg):
    """Prints a status line that stays readable while the terminal is in raw mode."""
    sys.stdout.write(f"\r\033[K{msg}\r\n")
    sys.stdout.flush()


class Recorder:
    """Records numbered clips into demo/clips, chaining 3-minute screenrecord parts so a clip has no length limit."""

    def __init__(self, part_secs=180):
        CLIPS.mkdir(exist_ok=True)
        self.part_secs = part_secs
        self.proc = None
        self.thread = None
        self.stopping = False
        self.parts = []
        self.local = None
        self.started = 0.0

    @property
    def active(self):
        return self.thread is not None

    def next_path(self):
        n = len(list(CLIPS.glob("clip_*.mp4"))) + 1
        return CLIPS / f"clip_{n:02d}.mp4"

    def start(self):
        self.local = self.next_path()
        self.parts, self.stopping = [], False
        self.started = time.time()
        self.thread = threading.Thread(target=self._loop, daemon=True)
        self.thread.start()
        log(f"\033[1;31m● recording {self.local.name}\033[0m  (r to stop)")

    def _loop(self):
        while not self.stopping:
            remote = f"/sdcard/{self.local.stem}_part{len(self.parts)}.mp4"
            self.parts.append(remote)
            self.proc = subprocess.Popen(
                ["adb", "shell", "screenrecord", "--bit-rate", "8000000", "--time-limit", str(self.part_secs), remote],
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL,
            )
            self.proc.wait()

    def stop(self):
        if not self.thread:
            return
        self.stopping = True
        adb("shell", "pkill", "-INT", "screenrecord")
        self.thread.join()
        self.thread = None
        time.sleep(1)
        self._save()

    def _save(self):
        tmp = CLIPS / "parts"
        tmp.mkdir(exist_ok=True)
        pulled = []
        for remote in self.parts:
            dest = tmp / Path(remote).name
            adb("pull", remote, str(dest))
            adb("shell", "rm", remote)
            if dest.exists():
                pulled.append(dest)
        if len(pulled) == 1:
            pulled[0].rename(self.local)
        elif pulled:
            lst = tmp / "list.txt"
            lst.write_text("".join(f"file '{p.name}'\n" for p in pulled))
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0",
                            "-i", str(lst), "-c", "copy", str(self.local)])
        for f in tmp.iterdir():
            f.unlink()
        tmp.rmdir()
        secs = time.time() - self.started
        if self.local.exists():
            log(f"saved clips/{self.local.name} ({secs:.0f}s)")
        else:
            log("clip could not be saved")

    def toggle(self):
        self.stop() if self.active else self.start()


class MailBox:
    """Reads verification codes from the seraph.click temp-mail API."""

    def __init__(self, key):
        self.key = key

    def _get(self, path):
        req = urllib.request.Request(MAIL_API + path, headers={"X-API-Key": self.key, "User-Agent": "soundify-demo/1.0"})
        with urllib.request.urlopen(req, timeout=15) as r:
            return json.load(r)["result"]

    def code(self, address, since, wait=60):
        """Returns the 6-digit code from the newest email to address received after since."""
        end = time.time() + wait
        while time.time() < end:
            items = [m for m in self._get(f"/emails/{address}").get("items", []) if m["receivedAt"] >= since - 5]
            if items:
                mail = self._get(f"/inbox/{max(items, key=lambda m: m['receivedAt'])['id']}")
                body = " ".join(str(mail.get(k) or "") for k in ("text", "textContent", "html", "htmlContent"))
                body = body.translate(str.maketrans("۰۱۲۳۴۵۶۷۸۹", "0123456789"))
                found = re.findall(r"(?<!\d)\d{6}(?!\d)", re.sub(r"<[^>]+>", " ", body))
                if found:
                    return found[0]
            time.sleep(3)
        return None


class Demo:
    """Maps single keys to recording and form-filling actions."""

    def __init__(self, env):
        self.env = env
        self.rec = Recorder()
        self.mail = MailBox(env.get("MAIL_API_KEY", ""))
        self.opened = time.time()
        self.touches = adb("shell", "settings", "get", "system", "show_touches")
        self.autofill = adb("shell", "settings", "get", "secure", "autofill_service")
        adb("shell", "settings", "put", "system", "show_touches", "1")
        adb("shell", "settings", "put", "secure", "autofill_service", "null")

    def restore(self):
        self.rec.stop()
        adb("shell", "settings", "put", "system", "show_touches", self.touches or "0")
        if self.autofill and self.autofill != "null":
            adb("shell", "settings", "put", "secure", "autofill_service", self.autofill)
        else:
            adb("shell", "settings", "delete", "secure", "autofill_service")

    def screen(self):
        nodes = ui.nodes()
        labels = " ".join(n[0] for n in nodes)
        if "ساخت حساب" in labels:
            return "register", labels, nodes
        if "تأیید ایمیل" in labels or "کد ۶ رقمی" in labels:
            return "otp", labels, nodes
        if "ورود به Soundify" in labels:
            return "login", labels, nodes
        return "other", labels, nodes

    def fill_login(self, nodes=None):
        if not self.env.get("DEMO_EMAIL") or not self.env.get("DEMO_PASS"):
            return log("set DEMO_EMAIL and DEMO_PASS in demo/.env")
        ui.fill_form([self.env["DEMO_EMAIL"], self.env["DEMO_PASS"]], screen=nodes)
        log(f"login filled for {self.env['DEMO_EMAIL']}")

    def fill_register(self, nodes=None):
        tag = "".join(random.choices(string.ascii_lowercase + string.digits, k=5))
        email, password = f"demo.{tag}@seraph.click", f"Demo{tag}2026"
        ui.fill_form([f"Demo {tag}", f"demo_{tag}", email, password, password], screen=nodes)
        self.opened = time.time()
        log(f"register filled: {email} / {password}")

    def fill_otp(self, labels=None):
        labels = labels if labels is not None else self.screen()[1]
        m = re.search(r"[\w.+-]+@[\w-]+\.[\w.]+", labels)
        if not m:
            return log("no email address on screen")
        if not self.mail.key:
            return log("set MAIL_API_KEY in demo/.env")
        log(f"waiting for the code sent to {m.group(0)} …")
        try:
            code = self.mail.code(m.group(0), self.opened)
        except Exception as e:
            return log(f"mail API error: {e}")
        if not code:
            return log("no code arrived within 60s")
        adb("shell", "input", "text", code)
        log(f"code {code} typed")

    def fill_current(self):
        kind, labels, nodes = self.screen()
        if kind == "register":
            self.fill_register(nodes)
        elif kind == "otp":
            self.fill_otp(labels)
        elif kind == "login":
            self.fill_login(nodes)
        else:
            log("no login, register or OTP screen showing")

    def reset_app(self):
        if self.rec.active:
            return log("stop recording first")
        adb("shell", "am", "force-stop", PKG)
        ok = "Success" in adb("shell", "pm", "clear", "--user", "0", PKG)
        adb("shell", "pm", "grant", PKG, "android.permission.POST_NOTIFICATIONS")
        log("app reset to a fresh install" if ok else "could not clear app data")

    def join(self):
        clips = sorted(CLIPS.glob("clip_*.mp4"))
        if not clips:
            return log("no clips yet")
        lst = CLIPS / "list.txt"
        lst.write_text("".join(f"file '{c.name}'\n" for c in clips))
        out = HERE / f"soundify-demo-{time.strftime('%Y%m%d-%H%M%S')}.mp4"
        r = subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0",
                            "-i", str(lst), "-c", "copy", str(out)], capture_output=True, text=True)
        lst.unlink()
        log(f"joined {len(clips)} clips into demo/{out.name}" if r.returncode == 0 else f"ffmpeg failed: {r.stderr.strip()}")

    def clear_clips(self):
        if self.rec.active:
            return log("stop recording first")
        for c in CLIPS.glob("clip_*.mp4"):
            c.unlink()
        log("clips deleted")

    def handle(self, key):
        actions = {
            "r": self.rec.toggle, "f": self.fill_current, "l": self.fill_login, "g": self.fill_register,
            "o": self.fill_otp, "c": self.reset_app, "j": self.join, "x": self.clear_clips,
            "h": lambda: [log(line) for line in HELP.strip("\n").splitlines()],
        }
        if key in actions:
            threading.Thread(target=self._run, args=(actions[key],), daemon=True).start()

    def _run(self, action):
        try:
            action()
        except Exception as e:
            log(f"error: {e}")


def main():
    """Runs the key loop until q or Ctrl+C."""
    if "device" not in adb("get-state"):
        sys.exit("No phone connected over adb.")
    demo = Demo(load_env())
    print(HELP)
    fd = sys.stdin.fileno()
    old = termios.tcgetattr(fd)
    try:
        tty.setcbreak(fd)
        while True:
            key = sys.stdin.read(1).lower()
            if key in ("q", "\x03"):
                break
            demo.handle(key)
    except KeyboardInterrupt:
        pass
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old)
        print("\nrestoring phone settings …")
        demo.restore()


if __name__ == "__main__":
    main()
