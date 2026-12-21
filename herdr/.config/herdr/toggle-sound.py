"""Toggle the sound setting in the linked Herdr config and reload it."""

import os
import re
import subprocess
import tempfile
import time
from pathlib import Path


def toggle(text):
    pattern = r"(?m)(^\[ui\.sound\]\n[ \t]*enabled[ \t]*=[ \t]*)(true|false)\b"
    match = re.search(pattern, text)
    if not match:
        raise ValueError("Expected enabled directly under [ui.sound]")
    enabled = match[2] == "false"
    return text[:match.start(2)] + str(enabled).lower() + text[match.end(2):], enabled


def replace(path, text):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as tmp:
        tmp.write(text)
        os.fchmod(tmp.fileno(), path.stat().st_mode & 0o777)
    Path(tmp.name).replace(path)


def main():
    herdr = os.environ["HERDR_BIN_PATH"]
    config = Path(__file__).resolve().with_name("config.toml")
    original = config.read_text()
    updated, enabled = toggle(original)
    replace(config, updated)
    try:
        subprocess.run([herdr, "server", "reload-config"], check=True, stdout=subprocess.DEVNULL)
    except (OSError, subprocess.CalledProcessError):
        if config.read_text() == updated:
            replace(config, original)
        raise
    print("Agent sounds on" if enabled else "Agent sounds muted", end="", flush=True)
    time.sleep(0.7)


if __name__ == "__main__":
    main()
