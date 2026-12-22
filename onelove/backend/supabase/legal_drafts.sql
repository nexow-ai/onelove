-- DRAFTS for local development and the shared development project. A lawyer has not seen them.
-- Never run this in production: there, a migration publishes the approved texts, and until it does
-- nobody can sign up. [BRACKETS] mark what is missing. Lines that start with "# " are headings.
insert into public.legal_texts (kind, version, language, published_at, body) values
('terms', 'draft-1', 'en', '2026-12-21', $text$DRAFT. Not approved by a lawyer. For testing only.

# Who we are
OneLove is run by [COMPANY NAME], [ADDRESS], [TAX ID]. Write to us at [CONTACT EMAIL].

# Who can join
You have to be 18 or older. One account per person, and it has to be you. We can ask you to prove your age.

# Your videos
Every video is recorded live in the app. Your videos stay yours. You allow us to store them, prepare them for playback and show them to other people in OneLove, for as long as they are in your account. We don't use them in advertising without asking you first.

# How matching works
People with the fewest views per day come first in the feed. You match when you both like a video of each other. Without Premium you have one active match at a time, and other matches wait until you end it. We don't promise that you will match with anyone.

# Be decent
No harassment, threats, hate, nudity, scams, advertising, or pretending to be someone else. Don't record or share what other people show you. Don't film anyone who hasn't agreed to it, and never anyone under 18.

# If someone breaks these rules
We can remove a video or suspend an account. We tell you why, and you can ask a person to look at it again at [CONTACT EMAIL]. [LAWYER: complaint process and out-of-court settlement under the Digital Services Act]

# Your safety
We don't run background checks. Meet in public and tell a friend. If you are in danger, call 112.

# Leaving
You can stop at any time and delete your account. [How to delete it: add when it exists]

# Premium
[Price, renewal, cancellation and right of withdrawal: add before Premium is sold]

# Liability, law and courts
[LAWYER. Your rights as a consumer in the country you live in always apply.]

# Changes
If these terms change, we show you the new ones and ask you again.$text$),

('privacy', 'draft-1', 'en', '2026-12-21', $text$DRAFT. Not approved by a lawyer. For testing only.

# Who is responsible
[COMPANY NAME], [ADDRESS]. For anything about your data: [PRIVACY EMAIL]. [Data protection officer, if required]

# What we use, and why
To run your account, because you asked us to: your email address, birthdate, profile, videos, what you say in them, your likes and your matches.
To show people near you: your approximate location. Others see a distance in whole kilometres, never where you are.
To keep the feed fair and OneLove safe, which is our legitimate interest: which videos you watched and for how long, reports, and technical logs.
If you sign in with Apple or Google, they tell us your email address. Google also sends your name and picture. We don't show them to anyone.

# Things that need your explicit yes
Using your face and voice to suggest matches. We ask for that separately, and OneLove works without it.
Your gender and who you want to meet can say something about your sexual orientation. We ask before you fill them in. [Add when the app asks for them]

# What other people see
Your videos, first name, age, city, distance, and what you put in your profile. Never your birthdate, email address, exact location or score. If you like someone who hasn't liked you back, we don't tell them.

# Who helps us
Companies that store or process data for us, under contract: [LIST OF PROCESSORS AND COUNTRIES]. We keep your data in the European Union. [Confirm for every processor; explain any exception]
We don't sell your data.

# How long we keep it
For as long as you have an account. After you delete it, your videos leave the feed immediately and everything else is gone within 30 days, except what the law makes us keep. [LAWYER: retention periods, including the record of your consents]
If you tell us you are under 18, we lock the account and don't keep your birthdate. [Period after which the locked account is deleted]

# Decisions made by software
Software decides the order of the feed and helps us find videos that break the rules. A person can review any decision to remove a video or suspend you.

# Your rights
You can see, correct, download, move or delete your data, limit or object to how we use it, and take back a yes at any time. Write to [PRIVACY EMAIL]. You can also complain to the Spanish data protection authority, the AEPD, at aepd.es.

# Changes
If something important changes, we show you the new version before it applies.$text$),

('biometric_matching', 'draft-1', 'en', '2026-12-21', $text$DRAFT. Not approved by a lawyer. For testing only.

# What we'd do
Software turns your videos into two lists of numbers: one for how you look, one for how you sound. We compare them with those of other people who said yes, to pick a Soul-mate for each other.

# What we won't do
Use them to identify you, sell them, or show them to anyone. [LAWYER: confirm legal basis and wording for biometric data]

# If you say no
Nobody gets you as their Soul-mate pick, and you don't get one. Everything else works the same.

# If you change your mind
Turn it off in your profile. We delete both lists and stop comparing. [Add how long this takes]$text$);
