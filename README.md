# Sentiment Analysis of Algerian Dialect in R

## Overview

This report classifies sentences written in Algerian dialect as Positive, Negative, or Neutral.

## Data

The dataset is an Excel file (Workbook1.xlsx) containing about 1,000 rows. Each row includes:

- The word or phrase.
- Its polarity: Positive, Negative, or Neutral.
- Its score: from −3 to +3.

## Preprocessing

- Remove diacritics.
- Normalize letters (أ إ آ ← ا، ى ← ي، ة ← ه).
- Remove missing rows and duplicate words.

## Sentence Analysis with the Lexicon

- Split the sentence into words, checking phrases first (up to 4 words).
- If a word is not found, try it without "ال", "ها", or "ه".
- Unknown words receive a score of 0.
- Sum the scores: positive sum → Positive, negative sum → Negative, zero → Neutral.

Example: "ولد الحرام" → ولد = 0, الحرام = −3 → Negative.



## Limitations

- Negation, sarcasm, and context are not understood.
- Unknown words have no effect, so a sentence may appear neutral only because it is unknown.
- Stripping "ها" or "ه" can sometimes produce another word.

## Conclusion and Future Work

The lexicon approach is simple and easy to understand, and its result depends on the richness of the lexicon. Improvements include adding new words, handling negation, and collecting labeled sentences to train a model on full sentences.
