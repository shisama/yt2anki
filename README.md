# yt2anki

Picks English words worth learning from a YouTube video's English subtitles and builds an Anki deck (`.apkg`) for Japanese learners.

Each card contains:

- Front: the word and the sentence from the video where it was used (with the word highlighted)
- Back: pronunciation (IPA), part of speech and the Japanese meaning that fits the context, a Japanese translation of the sentence, a screenshot of that scene, and a link to that moment in the video

## Requirements

- Python 3
- [ffmpeg](https://ffmpeg.org/) (for screenshots)
- Node.js 22 or later (used by yt-dlp to solve YouTube's JS challenges)
- The `ANTHROPIC_API_KEY` environment variable

```sh
brew install ffmpeg node
pip install yt-dlp spacy wordfreq cmudict anthropic genanki
python -m spacy download en_core_web_sm
export ANTHROPIC_API_KEY=...
```

## Usage

```sh
python yt2anki.py "https://www.youtube.com/watch?v=..."
```

If you omit the URL, you will be prompted for it. The file `anki_<video ID>.apkg` is created in the current directory; it is then imported into Anki automatically (see below). The deck is named `YouTube::<video title>`.

### Options

| Option | Default | Description |
| --- | --- | --- |
| `--level` | `b2` | Your CEFR level (`a1`–`c2`). Only words **above** this level are extracted (see below) |
| `--max-zipf` | from `--level` | Upper limit on word frequency ([Zipf value](https://github.com/rspeer/wordfreq)). Lower values keep only harder words. Used for words missing from the CEFR lists; if given explicitly it also caps listed words |
| `--limit` | `60` | Maximum number of candidates |
| `--sync` | off | After importing, sync with AnkiWeb (AnkiConnect only; Anki must be signed in to AnkiWeb) |
| `--no-import` | off | Only write the `.apkg` file; don't import it into Anki |

### CEFR levels

Word levels come from the [CEFR-J Wordlist](https://github.com/openlanguageprofiles/olp-en-cefrj) (A1–B2) and the Octanove Vocabulary Profile (C1–C2, CC BY-SA 4.0), downloaded to `~/.cache/yt2anki/` on first run. A word is kept only if its level is above `--level`. Words missing from the lists (rare words, names of things, etc.) are kept if their Zipf value is at most the cap implied by `--level` (a1 5.6, a2 5.1, b1 4.6, b2 4.2, c1 3.7, c2 3.2). If the lists can't be downloaded, only the Zipf cap is used.

### Importing into Anki

After the deck is built, it is imported automatically:

1. If Anki is running with the [AnkiConnect](https://ankiweb.net/shared/info/2055492159) add-on (code `2055492159`), the deck is imported silently.
2. Otherwise the `.apkg` is opened with the OS default app (Anki's import dialog appears).

## Building a single executable

```sh
./build.sh
./dist/yt2anki "https://www.youtube.com/watch?v=..."
```

This uses PyInstaller to create `dist/yt2anki` (about 110 MB). Python, the libraries, and the spaCy model are bundled, but ffmpeg, Node.js, and `ANTHROPIC_API_KEY` are still required on the machine that runs it. It only runs on the OS and CPU it was built on (e.g. macOS on Apple Silicon).

## How it works

1. Downloads the English subtitles (manual subtitles preferred, auto-generated otherwise) and the video at 720p or lower with yt-dlp
2. Splits the subtitles into sentences and lemmatizes them with spaCy. Selects candidates by excluding proper nouns, stop words, and common words
3. Adds context-appropriate meanings, IPA, and Japanese translations with the Claude API (`claude-haiku-5-5`), and filters out proper nouns and subtitle mis-transcriptions
4. Extracts each word's scene with ffmpeg and builds the deck with genanki

If you re-run on the same video, notes already imported into Anki are updated rather than duplicated.

## Cost estimate

About 20,000 tokens for 60 words (mostly output). If the external commands (ffmpeg, node) are missing, the program exits before calling the API.
