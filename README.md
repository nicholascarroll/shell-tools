# shell-tools

Miscellaneous Unix shell tools

## n-gpg.sh

Encrypt and decrypt GNU PGP encrypted text without touching disk.

-e encrypt  
-d decrypt  

It is a thin shell wrapper around the two core gpg invocations:
```
gpg --symmetric --armor
gpg --quiet --decrypt
```
It improves argument handling, GPG_TTY detection and error handling.


Usage: 

```
echo "-----BEGIN PGP MESSAGE-----

jA0ECQMI5HwlankiraHp0kgB6Mks7lWNBmvhrMUD9sbzoG2rMr13WtybQB7nX3jm
Ted4hUzQKpsYEbk+0NBAJyswwr08bMY4MhyFt3g8ifxw5LdOtij3YGA=
=4KSY
-----END PGP MESSAGE-----
" | n-gpg.sh -d     # password is secret
```


## n-table-convert.sh

Convert CSV, TSV, or JSON data into an aligned Markdown or Org mode table.

The input format is auto-detected.  JSON can be an array of objects,
an array of arrays, a single object, or JSON Lines.

Alignment is done by `n-table-align.awk`, which must be in the same
directory or on `PATH`. JSON input requires `jq`.

Usage:
```
cat data.csv  | n-table-convert.sh --md > table.md
cat data.tsv  | n-table-convert.sh --org > table.org
cat data.json | n-table-convert.sh --md > table.md
```

## n-table-align.awk

Align Markdown or Org mode tables.

Number columns get right aligned.

Usage:
```
awk -f n-table-align.awk file.md  > out.md
n-table-align.awk file.md > out.md
cat notes.org | n-table-align.awk > out.org
```

## n-renumber.awk

Renumbers numbered lists to sequential in Markdown or Org.

Usage: same as n-table-align.awk.

## n-gpt.sh

Pipe text through GPT API with an instruction. Each call is kept in
`~/chats/last.eld`; `-c` continues it, or a chat FILE, as a conversation,
and a continued `last.eld` becomes a chat of its own, named from its date
and first instruction. Chats are Lisp data, to read and edit by hand
(Emacs reads them with `read`); the format is specified in `CHATS.md` of
shell.nicks.house, whose `n-gpt.sh` works the same way.

Usage: 
```
echo "hello" | n-gpt.sh "translate to Spanish"
n-gpt.sh -c "explain that"
n-gpt.sh -c ~/chats/2026-10-08-1530-translate-to-spanish "and in French?"
```

Needs curl, jq and awk, and `OPENAI_API_KEY`. Tests: `sh tests/n-gpt-test.sh`.

## n-thai-zw.sh

Insert U+200B ZERO WIDTH SPACE between Thai words, so the text looks
unchanged but word motion, word wrap and tag lookup see word boundaries.
The LLM (via n-gpt.sh) proposes the boundaries; its output is accepted
only if removing them gives back the input byte for byte. On any
failure the text is passed through unchanged. Lines that already
contain U+200B are left alone.

Usage:
```
n-thai-zw.sh lesson.txt > annotated.txt
n-thai-zw.sh -i lesson.txt          # in place
n-thai-zw.sh -f -i lesson.txt       # redo existing boundaries
```
In emil: mark a region, `Ctrl-u Alt-|` `n-thai-zw.sh`.

## n-thai-vocab.sh

Build a personal Thai-English vocabulary from what you read. Takes
annotated Thai text, sends the words not yet in `~/thai/dict.tsv` to
the LLM in batches, validates the entries (Thai headword, Paiboon
romanization, short English definition), adds them, re-sorts the
dictionary and rebuilds `~/thai/tags`, so `M-.` on a Thai word in emil
jumps to its entry. New words are also appended to
`~/thai/acquired.log` with the date and source.

Usage:
```
n-thai-vocab.sh -s "chapter 3" < annotated.txt
n-thai-vocab.sh -n < annotated.txt   # list unknown words only
n-thai-vocab.sh -R                   # check, sort, dedupe, re-index
```
In emil: mark a region, `Alt-|` `n-thai-vocab.sh -s "chapter 3"`.
The new entries and a summary appear in `*Shell Output*`.

The dictionary is replaced atomically; if it is open in emil, emil
asks before saving over the change. See the header of each script for
environment variables.

## n-fetch-md.sh

Fetch a webpage and translate it to Markdown using Pandoc.
Lossy with respect to HTML and Javascript.

Usage: 
```

```


## Licence

[0BSD](LICENSE).
