//! What comes next, and the user's own words.
//!
//! The keyboard sends the words before the cursor with every question. Once
//! per finished word (a question for an empty word) the history learns the
//! pair it ends with, and the word itself when the word list lacks it. Next
//! words come from those pairs first, then from a small built-in seed.
//!
//! Everything learned stays on the device, in the file deniald gives it;
//! hidden and sensitive editors never ask, so passwords are never learned.

use std::collections::HashMap;

/// The previous-word key of a sentence start.
pub const SENTENCE_START: &str = ".";

/// A learned word the word list lacks counts as a word from this many uses.
pub const USER_WORD_USES: u32 = 2;

/// Learned pairs per previous word, and user words, kept at most.
const MAX_PAIRS_PER_WORD: usize = 24;
const MAX_PREVIOUS_WORDS: usize = 4000;
const MAX_USER_WORDS: usize = 4000;

/// Built-in next words, best first, per previous word.
pub const ENGLISH_SEED: &str = include_str!("../data/en.next");

#[derive(Default)]
pub struct History {
    /// Previous word (lowercase, or [SENTENCE_START]) -> next word as
    /// written -> uses.
    pairs: HashMap<String, HashMap<String, u32>>,
    /// Words the word list lacks, as written -> uses.
    words: HashMap<String, u32>,
    seed: HashMap<String, Vec<String>>,
    changed: bool,
}

fn lower(word: &str) -> String {
    word.to_lowercase()
}

/// A word worth learning: letters, apostrophes and hyphens, with a letter.
fn learnable(word: &str) -> bool {
    let chars = word.chars().count();
    (1..=32).contains(&chars)
        && word.chars().any(char::is_alphabetic)
        && word
            .chars()
            .all(|c| c.is_alphabetic() || c == '\'' || c == '-')
}

impl History {
    pub fn with_seed(seed: &str) -> Self {
        let mut history = Self::default();
        history.add_seed(seed);
        history
    }

    /// Adds another language's next words: `previous<TAB>next...`, best
    /// first. Words of a seed added earlier come first.
    pub fn add_seed(&mut self, seed: &str) {
        for line in seed.lines() {
            if line.is_empty() || line.starts_with('#') {
                continue;
            }
            let mut fields = line.split('\t');
            let Some(previous) = fields.next() else {
                continue;
            };
            let next = self.seed.entry(lower(previous)).or_default();
            for word in fields {
                if !word.is_empty() && !next.iter().any(|known| known == word) {
                    next.push(word.to_owned());
                }
            }
        }
    }

    /// Forgets every seed; what was learned stays.
    pub fn clear_seed(&mut self) {
        self.seed.clear();
    }

    /// Seeded next words after `previous` that start with `prefix`
    /// (ignoring case and accents), best first.
    pub fn seeded_after(&self, previous: &str, prefix: &str) -> Vec<&str> {
        let Some(prefix) = crate::lexicon::key_of(prefix) else {
            return Vec::new();
        };
        self.seed
            .get(&lower(previous))
            .into_iter()
            .flatten()
            .filter(|word| crate::lexicon::key_of(word).is_some_and(|key| key.starts_with(&prefix)))
            .map(String::as_str)
            .collect()
    }

    /// Reads a file written by [History::serialize]; bad lines are skipped.
    pub fn load_learned(&mut self, text: &str) {
        for line in text.lines() {
            let fields: Vec<&str> = line.split('\t').collect();
            match fields.as_slice() {
                ["p", previous, next, uses] => {
                    if let Ok(uses) = uses.parse::<u32>() {
                        self.pairs
                            .entry((*previous).to_owned())
                            .or_default()
                            .insert((*next).to_owned(), uses);
                    }
                }
                ["w", word, uses] => {
                    if let Ok(uses) = uses.parse::<u32>() {
                        self.words.insert((*word).to_owned(), uses);
                    }
                }
                _ => {}
            }
        }
    }

    pub fn serialize(&self) -> String {
        let mut out = String::from("# Denial keyboard: learned word pairs (p) and words (w)\n");
        let mut pairs: Vec<_> = self.pairs.iter().collect();
        pairs.sort_by(|a, b| a.0.cmp(b.0));
        for (previous, next) in pairs {
            let mut next: Vec<_> = next.iter().collect();
            next.sort_by(|a, b| b.1.cmp(a.1).then(a.0.cmp(b.0)));
            for (word, uses) in next {
                out.push_str(&format!("p\t{previous}\t{word}\t{uses}\n"));
            }
        }
        let mut words: Vec<_> = self.words.iter().collect();
        words.sort_by(|a, b| b.1.cmp(a.1).then(a.0.cmp(b.0)));
        for (word, uses) in words {
            out.push_str(&format!("w\t{word}\t{uses}\n"));
        }
        out
    }

    /// Something was learned since the last call.
    pub fn take_changed(&mut self) -> bool {
        std::mem::take(&mut self.changed)
    }

    /// The word list's opinion is `known`: learns `word` after `previous`
    /// ([SENTENCE_START] at a sentence start), and the word itself when the
    /// list lacks it. Returns true when that made it a user word.
    pub fn learn(&mut self, previous: &str, word: &str, known: bool) -> bool {
        if !learnable(word) {
            return false;
        }
        let previous = if previous == SENTENCE_START {
            SENTENCE_START.to_owned()
        } else if learnable(previous) {
            lower(previous)
        } else {
            String::new()
        };
        if !previous.is_empty() {
            if self.pairs.len() >= MAX_PREVIOUS_WORDS && !self.pairs.contains_key(&previous) {
                self.forget_rarest_previous();
            }
            let next = self.pairs.entry(previous).or_default();
            // A capital that only starts the sentence is not the word's.
            *next.entry(word.to_owned()).or_insert(0) += 1;
            if next.len() > MAX_PAIRS_PER_WORD {
                if let Some(rarest) = next
                    .iter()
                    .min_by(|a, b| a.1.cmp(b.1).then(b.0.cmp(a.0)))
                    .map(|(word, _)| word.clone())
                {
                    next.remove(&rarest);
                }
            }
            self.changed = true;
        }
        if known {
            return false;
        }
        if self.words.len() >= MAX_USER_WORDS && !self.words.contains_key(word) {
            if let Some(rarest) = self
                .words
                .iter()
                .min_by(|a, b| a.1.cmp(b.1).then(b.0.cmp(a.0)))
                .map(|(word, _)| word.clone())
            {
                self.words.remove(&rarest);
            }
        }
        let uses = self.words.entry(word.to_owned()).or_insert(0);
        *uses += 1;
        self.changed = true;
        *uses == USER_WORD_USES
    }

    fn forget_rarest_previous(&mut self) {
        if let Some(rarest) = self
            .pairs
            .iter()
            .min_by_key(|(_, next)| next.values().sum::<u32>())
            .map(|(previous, _)| previous.clone())
        {
            self.pairs.remove(&rarest);
        }
    }

    /// The user's own words: used often enough, missing from the word list.
    pub fn user_words(&self) -> impl Iterator<Item = (&str, u32)> {
        self.words
            .iter()
            .filter(|(_, uses)| **uses >= USER_WORD_USES)
            .map(|(word, uses)| (word.as_str(), *uses))
    }

    pub fn is_user_word(&self, word: &str) -> bool {
        self.words
            .get(word)
            .is_some_and(|uses| *uses >= USER_WORD_USES)
    }

    /// Learned next words after `previous` that start with `prefix`
    /// (ignoring case), most used first.
    pub fn learned_after(&self, previous: &str, prefix: &str) -> Vec<(String, u32)> {
        let prefix = lower(prefix);
        let mut found: Vec<(String, u32)> = self
            .pairs
            .get(&lower(previous))
            .into_iter()
            .flatten()
            .filter(|(word, _)| lower(word).starts_with(&prefix))
            .map(|(word, uses)| (word.clone(), *uses))
            .collect();
        found.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(&b.0)));
        found
    }

    /// Up to `count` words to offer after `previous` (lowercase or
    /// [SENTENCE_START]); `fallback` fills in when nothing is known.
    pub fn next(&self, previous: &str, count: usize, fallback: &[&str]) -> Vec<String> {
        let key = if previous == SENTENCE_START {
            SENTENCE_START.to_owned()
        } else {
            lower(previous)
        };
        let mut out: Vec<String> = Vec::with_capacity(count);
        let push = |word: &str, out: &mut Vec<String>| {
            if out.len() < count && !out.iter().any(|known| known.eq_ignore_ascii_case(word)) {
                out.push(word.to_owned());
            }
        };
        for (word, _) in self.learned_after(&key, "") {
            push(&word, &mut out);
        }
        for word in self.seed.get(&key).into_iter().flatten() {
            push(word, &mut out);
        }
        for word in fallback {
            push(word, &mut out);
        }
        if key == SENTENCE_START {
            for word in &mut out {
                let mut chars = word.chars();
                if let Some(first) = chars.next() {
                    *word = first.to_uppercase().chain(chars).collect();
                }
            }
        }
        out
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn learned_pairs_come_before_the_seed_and_survive_a_reload() {
        let mut history = History::with_seed("thank\tyou\tgod\n");
        assert_eq!(history.next("thank", 3, &["the"]), ["you", "god", "the"]);
        history.learn("thank", "goodness", true);
        history.learn("thank", "goodness", true);
        assert_eq!(history.next("Thank", 2, &[]), ["goodness", "you"]);
        let text = history.serialize();
        let mut again = History::with_seed("");
        again.load_learned(&text);
        assert_eq!(again.next("thank", 1, &[]), ["goodness"]);
    }

    #[test]
    fn a_word_the_list_lacks_becomes_a_user_word_after_two_uses() {
        let mut history = History::default();
        assert!(!history.learn("hi", "Reixo", false));
        assert!(!history.is_user_word("Reixo"));
        assert!(history.learn("hey", "Reixo", false));
        assert!(history.is_user_word("Reixo"));
        assert!(!history.learn("hello", "12345", false));
    }

    #[test]
    fn seeds_of_two_languages_merge_and_match_a_prefix() {
        let mut history = History::with_seed("ich\tbin\thabe\n");
        history.add_seed("ich\tweiß\tbin\n");
        assert_eq!(history.next("Ich", 3, &[]), ["bin", "habe", "weiß"]);
        assert_eq!(history.seeded_after("ich", "wei"), ["weiß"]);
        history.clear_seed();
        assert!(history.next("ich", 3, &[]).is_empty());
    }

    #[test]
    fn a_sentence_start_capitalizes_its_words() {
        let history = History::with_seed(".\ti\tthe\n");
        assert_eq!(history.next(SENTENCE_START, 2, &[]), ["I", "The"]);
    }
}
