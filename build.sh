#!/bin/sh
# Bundle yt2anki.py into a single executable, dist/yt2anki.
# ffmpeg and Node.js are not bundled and must be installed separately on the target machine.
set -eu
cd "$(dirname "$0")"

if [ ! -d .venv ]; then
    python3 -m venv .venv
    .venv/bin/pip install -q --upgrade pip
    .venv/bin/pip install -q pyinstaller yt-dlp yt-dlp-ejs spacy wordfreq anthropic genanki
    .venv/bin/python -m spacy download en_core_web_sm
fi

.venv/bin/pyinstaller --noconfirm --clean --onefile --name yt2anki \
    --collect-all en_core_web_sm \
    --collect-all spacy \
    --collect-all thinc \
    --collect-data wordfreq \
    --collect-all yt_dlp_ejs \
    --collect-data genanki \
    --copy-metadata spacy \
    --copy-metadata en_core_web_sm \
    yt2anki.py

echo "Done: dist/yt2anki"
