# Arabic notes - CDL Prep

Read this before adding or changing an Arabic string in this app.

## What a pass on 20 December 2026 established, and what it did not

This app was checked structurally, not read through. Both statements are meant
literally, and the second one matters more.

VERIFIED, over 100% of the bank: 1,558 questions across the ten category files.
- Every question carries an Arabic stem and an Arabic choice for every English
  choice: 0 empty stems, 0 choice-count mismatches, 0 empty choices.
- Every question id has an Arabic explanation in `assets/questions/i18n/ar.json`:
  0 missing, 0 empty.
- Every number in every English stem and every English choice appears in the
  Arabic. 1,558 questions, 133 apparent mismatches, and every one of them was the
  Arabic dual - قدمان for "2 feet", ساعتان for "2 hours", يومان for "2 days",
  ضعيف for "2 times" - which is the correct way to write two in Arabic. Nothing
  numeric was dropped, and in a CDL app that is the check that matters: 26,001
  pounds, 10,000 pounds, 55 psi and 1.1 are the whole substance of the exam.
- The UI table `lib/core/l10n/strings.dart` has 206 keys in English and 206 in
  Arabic, at parity, no key on one side only.

NOT DONE: the 206 UI strings were not read against their English, and the 1,558
Arabic explanations were not read. A structural pass cannot tell a good
translation from a bad one - it can only tell you nothing was dropped, nothing is
empty, and the numbers survived. This app needs the reading pass, and it needs it
more than the others because the explanations are what a learner studies from.

## One string changed

The prefilled WhatsApp message carried the fleet's boilerplate defect: the
adjective مخصصة stranded at the end of the sentence with nothing to agree with,
and أنا قادم من تطبيق a calque of "I am coming from the app". Now أتواصل معكم من
تطبيق (X) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.

## A trap that cost three false positives in one night

The table writes some entries across two lines. A parser that reads one line at a
time reports those keys as missing, and adding them back breaks the build with
duplicate keys. In this app the first pass reported three keys missing from Arabic
and four missing from English; all seven were present, written across two lines.
Parse these tables as Dart.

## Gates

Not run for this pass: no Dart string changed except the support message, and the
toolchain was busy with the reading pass on the previous app. The structural
checks above were run as Python over the JSON and the Dart table.
