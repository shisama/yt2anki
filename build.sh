#!/bin/sh
# Bundle yt2anki.py into a single executable, dist/yt2anki.
# ffmpeg and Node.js are not bundled and must be installed separately on the target machine.
set -eu
cd "$(dirname "$0")"

if [ ! -d .venv ]; then
    # yt-dlp-ejs needs Python 3.10+; override with e.g. PYTHON=python3.12 ./build.sh
    PYTHON="${PYTHON:-python3}"
    "$PYTHON" -c 'import sys; sys.exit(sys.version_info < (3, 10))' ||
        { echo "Python 3.10+ is required (set PYTHON=/path/to/python3.x)" >&2; exit 1; }
    "$PYTHON" -m venv .venv
    .venv/bin/pip install -q --upgrade pip
    .venv/bin/pip install -q pyinstaller yt-dlp yt-dlp-ejs spacy wordfreq cmudict anthropic genanki
    .venv/bin/python -m spacy download en_core_web_sm
fi

.venv/bin/pyinstaller --noconfirm --clean --onefile --name yt2anki \
    --collect-all en_core_web_sm \
    --collect-all spacy \
    --collect-all thinc \
    --collect-data wordfreq \
    --collect-all yt_dlp_ejs \
    --collect-data genanki \
    --collect-data cmudict \
    --copy-metadata cmudict \
    --copy-metadata spacy \
    --copy-metadata en_core_web_sm \
    yt2anki.py

echo "Done: dist/yt2anki"
