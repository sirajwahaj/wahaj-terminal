"""Exercise real ZLE keystrokes with a private clipboard, not the desktop."""
import os, pty, select, shutil, sys, tempfile, time
from pathlib import Path

with tempfile.TemporaryDirectory() as home:
    root = Path(home)
    base = root / ".local/wahaj-terminal"
    base.mkdir(parents=True)
    shutil.copy("capture.pl", base)
    shutil.copy("clipboard.zsh", base)
    (root / ".zshrc").write_text("""
bindkey -e
PS1='READY> '
source ~/.local/wahaj-terminal/clipboard.zsh
_wt_clip() { command cat > "$HOME/clip"; }
""")
    if len(sys.argv) > 2:
        (root / ".zshenv").write_text(f"""
module_path=({sys.argv[2]}/usr/lib/*/zsh/5.9)
fpath=({sys.argv[2]}/usr/share/zsh/functions/**/*(/N))
""")
    pid, fd = pty.fork()
    if not pid:
        os.environ.update(HOME=home, ZDOTDIR=home, TERM="xterm")
        os.execv(sys.argv[1], [sys.argv[1], "-i"])
    def read_until(marker):
        data = b""
        end = time.time() + 6
        while marker not in data:
            if time.time() > end:
                raise RuntimeError(data[-800:])
            if select.select([fd], [], [], .1)[0]:
                data += os.read(fd, 8192)
        return data
    def send(data):
        os.write(fd, data)
    def copy(keys, expected):
        send(keys)
        read_until(b"Copied")
        actual = (root / "clip").read_bytes()
        assert actual == expected, (actual, expected)
    try:
        read_until(b"READY>")
        send(b"echo hello\r")
        read_until(b"READY>")
        time.sleep(.3)
        copy(b"\x1bc", b"echo hello")
        copy(b"\x1bo", b"hello\n")
        copy(b"\x1bb", b"echo hello\nhello\n")
        send(b"printf '\\033[31mred\\033[0m\\n'; echo error >&2; false\r")
        read_until(b"READY>")
        copy(b"\x1bo", b"red\nerror\n")
        send(b"echo $?\r")
        read_until(b"READY>")
        copy(b"\x1bo", b"1\n")
        copy(b"unfinished\x03", b"unfinished")
        send(b"\x07")
        read_until(b"READY>")
        send(b"sleep 20\r")
        time.sleep(.3)
        send(b"\x03")
        read_until(b"READY>")
        send(b" echo private\r")
        read_until(b"READY>")
        send(b"\x1bo")
        read_until(b"No completed output")
        print("PASS: command, output, both, Ctrl+C copy/interrupt, privacy")
    finally:
        os.close(fd)
        os.waitpid(pid, 0)
