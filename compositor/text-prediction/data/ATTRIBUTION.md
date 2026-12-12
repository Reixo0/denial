# Word list attribution

`tools/build-dictionary` generates both lists from the sources below,
downloaded on 2026-10-24. It keeps words and frequencies, drops shortcuts
from one real word to another and drops unaccented twins of accented words.
Build commands are in the README.

## en.words.gz

- Source: AOSP LatinIME
  [`dictionaries/en_US_wordlist.combined.gz`](https://android.googlesource.com/platform/packages/inputmethods/LatinIME/+/refs/heads/main/dictionaries/en_US_wordlist.combined.gz)
- Source SHA-256:
  `0f78dd455b532be169a23f233227b811fabced4b5bd7fc9c40cc05839793bcbd`
- Generated SHA-256:
  `4dfa051c7d58f2965cc69ef6bd011e2c2c4a46716e067afded260097a82472cc`
- License: Apache License 2.0, Copyright The Android Open Source Project.
  The full text is in [`LICENSES/Apache-2.0.txt`](../../../LICENSES/Apache-2.0.txt).

## it.words.gz

- Source: AOSP LatinIME
  [`dictionaries/it_wordlist.combined.gz`](https://android.googlesource.com/platform/packages/inputmethods/LatinIME/+/refs/heads/main/dictionaries/it_wordlist.combined.gz)
  (Apache License 2.0, as above)
- Source SHA-256:
  `4ac1fa3b112130416843f5abc2a61fdbd2395a41fb6a719790cd7c45934218ec`
- Supplement: Hermit Dave's
  [FrequencyWords](https://github.com/hermitdave/FrequencyWords)
  [`content/2018/it/it_50k.txt`](https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/it/it_50k.txt),
  word counts from OpenSubtitles 2018
- Supplement SHA-256:
  `bb96cdcb56d28342c1e909db6b2525448b7767136b7e86a2ccc649a1be66fc19`
- Generated SHA-256:
  `0dba149885e1e76521c7023020c684a9d670d8f84d496efb66656587a3631aba`
- License: the supplement is
  [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), so Denial
  distributes `it.words.gz` under CC BY-SA 4.0. The full text is in
  [`LICENSES/CC-BY-SA-4.0.txt`](../../../LICENSES/CC-BY-SA-4.0.txt).

### Denial modifications to the supplement

Words LatinIME lacks were added with frequencies fitted to LatinIME's scale,
less a fixed penalty. Words with apostrophes, letters Italian does not use,
endings that are not Italian, English words, and unaccented spellings of
accented words were left out.

## en-corpus.next.gz

- Source: Leipzig Corpora Collection, English web corpus
  `eng-com_web-public_2018_1M.tar.gz` (1M sentences),
  https://downloads.wortschatz-leipzig.de/corpora/eng-com_web-public_2018_1M.tar.gz,
  downloaded on 2026-12-12
- Source SHA-256:
  `de8849fe30c7d5bf3502f620093232f4dceca10a6ac19a9ad49f474b62df0a5f`
- Generated SHA-256:
  `f00f672e822f70bf2d45994e8712e01ee1499e728c50cde12f3464b434561560`
- License: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), as the
  collection's terms give it for downloaded corpora
  (https://wortschatz.uni-leipzig.de/en/usage). Citation: D. Goldhahn,
  T. Eckart, U. Quasthoff: Building Large Monolingual Dictionaries at the
  Leipzig Corpora Collection: From 100 to 200 Languages. LREC 2012.
- Built by `tools/build-language-pack` with `--next-only` against
  `en.words.gz`: for the 20 000 most common previous words, the six
  likeliest next words seen at least three times. Only word pairs are kept,
  no sentences.

## es.dkl

The Spanish keyboard language pack, installed with Denial as
`/usr/share/denial/keyboard/languages/es.dkl`. Built by
`tools/build-language-pack packs/es.spec` on 2026-12-12; its own
`[credits]` section repeats this.

- Words: AOSP LatinIME
  [`dictionaries/es_wordlist.combined.gz`](https://android.googlesource.com/platform/packages/inputmethods/LatinIME/+/refs/heads/main/dictionaries/es_wordlist.combined.gz)
  (Apache License 2.0), supplemented from Hermit Dave's
  [FrequencyWords](https://github.com/hermitdave/FrequencyWords)
  `content/2018/es/es_50k.txt` (OpenSubtitles 2018,
  [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)), through
  `tools/build-dictionary`; the word list is distributed under CC BY-SA 4.0.
- Next words: Leipzig Corpora Collection, Spanish web corpus
  `spa_web_2016_1M.tar.gz` (1M sentences),
  https://downloads.wortschatz-leipzig.de/corpora/spa_web_2016_1M.tar.gz,
  downloaded on 2026-12-12, SHA-256
  `5698726a7f77cd430e64a383c84f8e60fbbbcae2053ee79602b90fe2dffb62e3`,
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/); only word pairs
  and their counts ship. Citation as for `en-corpus.next.gz`.
- Generated SHA-256:
  `0103396c57f226face2fa5fb5fb54fcd68a9fcf625d2e5257fd209ac694f2381`
- License: Apache-2.0 AND CC-BY-SA-4.0 AND CC-BY-4.0.
