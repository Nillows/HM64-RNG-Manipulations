# HM64 Power Nut Tool v32.65

A timing aid for catching the **Power Nut** from the ocean pier in **Harvest Moon 64 (USA, NTSC)** on a real N64.

Open the site and you land on the **hub** (`index.html`). Pick the morning's weather (sunny, rainy or snowy), tick what
is true of your game file (winter, the horse, spring of year 1, married or wife left, a baby and its age) and three
buttons open that file's pages:

- **Lucky Timer**: watch your dog, line the app up with it, and get counted down to the frame to press B on.
- **Casting tables**: the same data as a list, for when you only want a stopwatch.
- **Practice** (part of the Lucky Timer since v32.52): the real tool on a TV that plays a real dog from the lab, with no
  console.

Each page is for one game file. It runs in your browser, needs no install and sends nothing anywhere. As it opens it loads
that file's cast tables from the lab's data sites (1–9 MB on a sunny or rainy file, 36–108 MB on a snowy one), so it needs
the internet to start (since v32.65 every tool page; until v32.60 the tables sat inside the page and a saved page worked offline).

There are three help pages: the **Guide** (`guide.html`: setting up each game file, the route, the beach), **Not
working?** (`not-working.html`: what to check) and **How it works** (`how-it-works.html`: the forest pictures). The
**fingerprints** page (`fingerprints.html`, v32.31) shows what every tick box does to the random numbers, frame by frame
(click a line: what draws numbers there; click where two lines meet: where they part, touch and stay in lockstep,
v32.33). Your keys,
timing, practice drills and attempt count live on the **Settings** page (`settings.html`); see
[Settings](#settings-your-keys-timing-and-practice-in-one-place).

<img src="media/hub.png" width="620" alt="The hub in three steps: which Power Nut, your game file, start">

<sub><b>The hub (28 December 2026)</b> has three steps: which Power Nut, your game file, start. The game file is asked in plain questions (the weather, the horse, who is at home, the season), and a question that changes nothing for your file is not asked. The answers open the same pages as the tick boxes did; where this text says <i>tick</i> or <i>untick</i>, choose that answer: <i>Spring of year 1</i> unticked is <i>Later, not winter</i>.<br><b>How it grew.</b> Under the intro, one small link: <i>What problem does this solve?</i> (its own page,
<code>problem.html</code>, which ends at the deck page, below). Since v32.38 the deck and the fingerprints are not in any
page's header: they are found where they are explained (the problem page, and How it works). As it opens (Sunny, only <i>Spring of year 1</i> ticked) = Sunny → No horse. Ready today: <b>Sunny → No horse</b>, <b>Sunny → Horse</b>
(tick <i>I own the horse</i>), <b>Rainy → No horse</b> and <b>Rainy → Horse</b> (pick <i>Rainy</i> as the weather; v32.18), each with
Casting tables, a Lucky Timer and Practice. Since v32.29 also <b>Married, no horse</b>, sunny and rainy (tick <i>Married</i>);
since v32.37 <b>Married, horse</b>, sunny and rainy, and, sunny with the horse, a <b>walking</b> or a <b>crawling baby</b>;
since v32.38, sunny, a <b>lying baby</b> with the horse (affection under 50, or 200 +) and a <b>walking baby without the horse</b>;
since v32.39 a <b>crawling baby without the horse</b>; since v32.40 a <b>lying baby without the horse</b> (affection under 50,
or 200 +) and <b>No horse, after spring of year 1</b> (untick <i>Spring of year 1</i>; married with no baby opens the same pages),
and the sunny horse tables re-made with the corrected dog-watch; since v32.41 the <b>rainy babies</b>: walking and crawling,
with and without the horse, and the lying baby (one table for both moods; without the horse the hub opens the same pages);
since v32.42 the four older rainy files (no horse, horse, married with and without the horse) on corrected tables;
since v32.43 every rainy file with every recorded Power Nut checked from the middle and the south of the pier end;
since v32.44 the sunny tables drop the Power Nuts that bite after the dog has left the screen, as the rainy ones do, and
since v32.45 a sunny Lucky Timer locks in your dog when it leaves the screen, as a rainy one does.
Since v32.46 the weather is a choice of <b>Sunny</b>, <b>Rainy</b> or <b>Snowy</b> (until v32.45 a <i>Rainy morning</i> tick box), with a
<b>Winter</b> box that only a sunny morning uses (snow is always winter, and it never rains in winter), and a <b>sunny
winter morning</b> has pages of its own, without and with the horse; every other winter file has its place on the hub,
marked <i>Being collected</i> ([Winter mornings](#winter-mornings-v3246)). Since v32.47 the sunny winter <b>horse + walking baby</b> too, since v32.48 the <b>horse + crawling baby</b>, since v32.49 the <b>horse + lying baby, affection under 50</b>, since v32.50 the <b>horse + lying baby, affection
200 +</b> and the <b>walking, crawling and lying (affection under 50) babies without the horse</b>, and since v32.54
the <b>lying baby, affection 200 +, without the horse</b>: every sunny winter file. Since v32.55 the first
<b>snowy</b> files: <b>no horse</b> and <b>horse</b> ([Snowy mornings](#snowy-mornings-v3255)), and since v32.56
the <b>horse + walking baby</b> and the <b>horse + crawling baby</b>, since v32.57 the <b>horse + lying baby, affection under 50</b>, since v32.58 the <b>crawling baby</b> and the <b>lying baby, affection under 50</b> without the horse and the <b>horse + lying baby, affection 200 +</b>, since v32.59 the <b>lying baby, affection 200 +, without the horse</b>, and since v32.60 the <b>walking baby without the horse</b>: every snowy file. Since v32.61 every <b>rainy</b> file has tables re-made at the lab's standard: every dog line, every cast frame to 120 s cast on its own line and followed to 180 s ([The rainy files at the lab's standard](#the-rainy-files-at-the-labs-standard-v3261)). Since v32.62 so has every <b>sunny</b> spring–autumn file with the ranch open (the horse, no horse after spring of year 1, and all eight babies), with the ranch's animals in the line matching ([The sunny ranch-open files at the lab's standard](#the-sunny-ranch-open-files-at-the-labs-standard-v3262)). Since v32.63 so has every <b>sunny winter</b> file ([The sunny winter files at the lab's standard](#the-sunny-winter-files-at-the-labs-standard-v3263)). Since v32.64 so has every <b>snowy</b> file ([The snowy files at the lab's standard](#the-snowy-files-at-the-labs-standard-v3264)). Since v32.65 so have the last two, the <b>sunny spring-of-year-1 files without the horse</b> (single and married): every table on the site is now made the same way ([The last two files at the lab's standard](#the-last-two-files-at-the-labs-standard-v3265)).
Since v32.32 three more boxes, so every game file the lab knows of has its place: <b>Spring of year 1</b> (on as the hub opens;
it counts only for a sunny file without the horse: untick it for any other season or year, where the ranch is open),
<b>Wife left</b> (the game places neither wife nor baby, so the hub opens the single file's pages) and <b>Baby</b> (its age, and
for a lying baby its affection: 50–199 rolls nothing, so the hub opens the married file's pages). A box that changes nothing
for your file greys out and says why. Since v32.41 every game file the lab knows of has its pages. The hub remembers your ticks, and a link like <code>…/#sunny-horse</code> opens it on
that file. Every page is beach-lineup2: the dog left
in the far south-west corner of the beach; you pick your tables by your game file. Under the buttons: <b>Guide</b> and
<b>Not working?</b>, both opened on the game file you ticked.</sub>

**The idea in four sentences.** Every random event in the game comes from one random number generator, and the dog on
the beach is a readout of where that generator is. An emulator lab has recorded every dog path ("line"), and for every
cast frame up to 120 s after Jack reaches the end of the pier, every bite and what it catches. The page shows you the dog
the lab expects and lets you line it up with the dog on your TV. Then it tells you when to press B and when to let go.

Every percentage on the pages is a share of the lab's plays of the route that land the Nut;
[How the odds are worked out](#how-the-odds-are-worked-out) says how.

---

## The problem it solves: top-decking one card
Catching the Power Nut is like drawing one card you picked beforehand — the ace of spades, say — from a shuffled deck of
51. But you cannot draw whenever you like. You draw by casting: the game frame you press B on (1/30 s) picks the cast, and
with it every bite that will come. Then you hold B and wait. Each bite gives you 0.33 s to let go of B and pull in; let go
early, late, or hold on through it, and that card is gone. Which bite is your card, you cannot see.

The deck never holds still. Every frame it reshuffles with the game's random number, so a cast one frame earlier or later
is another cast with other bites. Each arrival at the beach hands you a different deck (a different dog line), and you get
one cast from it: whatever that cast brings, the next try is a new arrival and a new deck. Cast blind and your card comes up
a few times in a hundred at best (the Power Nut is the 1st bite on 1.8% of the cast frames of the most common dog line; 1 in
51 is the game's base chance per catch).

The tool is a way around that: by watching the dog it works out which deck you are holding and how far it has shuffled,
counts you down to the frame to press B on, and tells you which bite to let go at — for the Power Nut, or a big fish,
whenever you need it. (This explainer is also a page of its own on the site:
[problem.html](https://nillows.github.io/HM64-RNG-Manipulations/problem.html), linked from the hub.)

![The problem: the frame you press B on picks the cast; each bite gives 0.33 s to let go; one cast per attempt](media/problem_deck.svg)

**Try it:** the site's **[deck page](https://nillows.github.io/HM64-RNG-Manipulations/deck.html)** (`deck.html`) plays
this as a card game. Pick your goal card and stack the deck; the 51 cards lie face down. Press **Start** when Jack stops
at the pier, then **press and hold the deck** (or Space) to cast. The moment you press is a game frame, and you get the
real cast the lab recorded on that frame of a real dog line (Sunny · No horse, casts up to 40 s after Jack stops, at the
game's own speed). Each bite lights one face-down card for 0.33 s and the big card you hold glows with it; the big card
is your bobber, so you watch one spot as you watch the float on the TV. **Let go while it is lit** to catch that card.
Let go at any other time and the line comes back empty. One cast per attempt: *Try again* is a new arrival with another
dog line, and no cast in 40 s means Jack lies down.

Two tick boxes: *Use the tool* shows what knowing the frame and the bite does. *Show RNG speed* turns the cards face up
and deals them anew at every step of the random number: once per game frame while Jack stands at the pier (30 a second),
three times per frame while the line is in the water (the game rolls a 1-in-401 bite check every frame,
`getRandomNumberInRange(0, 400)`, which calls `rand()` twice: 90 a second, plus the dog's own). The cards flicker, so it
is off by default.

<img src="media/deck_page.png" width="760" alt="The deck page: the line in the water, the 2nd bite lighting a face-down card, the tool saying let go now">

<sub><b>The deck page</b> with <i>Use the tool</i> ticked, the line in the water: bite 2 of this cast lights one of the 51
face-down cards for 0.33 s and the big card glows with Jack's rod dipping on it, and the tool says let go now (before the cast it counts you down to the frame to press on, with
a strip of the next cast frames: green = let go at the 1st bite, gold = hold the 1st and let go at the 2nd).</sub>

<img src="media/deck_rng.png" width="760" alt="The deck page with show RNG speed: the 51 cards face up, the line in the water">

<sub><b>Show RNG speed</b>, the line in the water: the 51 cards face up, dealt anew at every step of the random number — 3 per
game frame now, 90 a second (1 per frame, 30 a second, while Jack stands at the pier).</sub>

---

## Contents
**What problem does it solve? [Top-decking one card](#the-problem-it-solves-top-decking-one-card).** **Only want a stopwatch? Start with [Optimal Blind Casting](#optimal-blind-casting).** **Want to try it first, with no
console? [Practice](#practice-try-it-without-a-console).** **How can a dog tell you when to cast? [How it works: a
leaf in a forest](#how-it-works-a-leaf-in-a-forest).** **Why do the tick boxes matter, and which ones will come?
[The tick boxes: each game file's fingerprint](#the-tick-boxes-each-game-files-fingerprint), and the
[fingerprints page](https://nillows.github.io/HM64-RNG-Manipulations/fingerprints.html).** **Where do the numbers come from? [How the odds are worked
out](#how-the-odds-are-worked-out).** **Your keys, timing and practice? [Settings](#settings-your-keys-timing-and-practice-in-one-place).** **Something wrong? The site's [Not working?](https://nillows.github.io/HM64-RNG-Manipulations/not-working.html) page.**

1. [Quick start](#1-quick-start)
   · [Settings: your keys, timing and practice in one place](#settings-your-keys-timing-and-practice-in-one-place)
2. [Setting up the game file](#2-setting-up-the-game-file)
3. [The route](#3-the-route)
4. [What the app starts with](#4-what-the-app-starts-with)
5. [Layer 1 — the histogram and its cast suggestion](#5-layer-1--the-histogram-and-its-cast-suggestion)
6. [Layer 2 — find your dog and tune it to your N64](#6-layer-2--find-your-dog-and-tune-it-to-your-n64)
7. [Layer 3 — Freestyle: choose your own cast](#7-layer-3--freestyle-choose-your-own-cast)
8. [Ending an attempt, results and reports](#8-ending-an-attempt-results-and-reports)
9. [Practice drills](#9-practice-drills)
10. [Every setting, explained](#10-every-setting-explained)
11. [Keys and feedback](#11-keys-and-feedback)

---

## 1. Quick start
1. Open the hub on a computer (or on a phone or a tablet: the tool then has [touch buttons](#on-a-phone-or-a-tablet-2026-12-28)), answer its questions about your game file
   (as it opens: Sunny → No horse) and press **Lucky Timer**. It loads 1–9 MB (36–108 MB on a snowy file) and takes a few seconds.
2. Make the game file described in section 2 (or get a copy of one).
3. Nothing to set up: the page opens ready (section 4).
4. Play: walk the route (section 3) and **tap Space once the moment Jack stops at the end of the pier**. Click the dog
   card that matches your TV, tune it with **[ ]**, and cast on one of its bars (sections 6–7). Cast and reel on the
   controller; the keyboard is only for the tool.

Not working? Every tool page has a **Not working?** button in its footer: a short checklist, each item linked to its
answer on the site's [Not working?](https://nillows.github.io/HM64-RNG-Manipulations/not-working.html) page. The setup and the route of sections 2–3 are on the
[Guide](https://nillows.github.io/HM64-RNG-Manipulations/guide.html); the pictures of [How it works](#how-it-works-a-leaf-in-a-forest) have
[a page of their own](https://nillows.github.io/HM64-RNG-Manipulations/how-it-works.html) too.

<img src="media/app_notworking.png" width="700" alt="The Not working? checklist over the Lucky Timer, and the footer with Guide and Not working?">

<sub><b>Not working?</b> on the Lucky Timer; the Casting tables have the same button. The fold at the top
lists what this page's game file needs; each line opens its answer on the Not working? page in a new tab, so the attempt on
the page is kept. <b>Guide</b> next to it opens the guide on this game file's setup.</sub>

<img src="media/guide.png" width="620" alt="The guide page: your game file's setup, the route, the beach">

<sub><b>The guide page</b> (<code>guide.html</code>, linked from the hub and every tool page) is the whole way with clips: the day before, the route, the beach,
finding and tuning the dog, the cast, the bite, and what comes after. Its game file picker opens on yours. Its top bar leads to the other two help pages.</sub>

<img src="media/notworking_page.png" width="620" alt="The Not working? page: your game file, then one answer per problem">

<sub><b>The Not working? page</b> (<code>not-working.html</code>) names the game file it is for (the one you ticked on the hub, or the
tool page you came from) and links back to its setup; one answer per problem, most common first. <b>How it works</b>
(<code>how-it-works.html</code>) is the pictures of the section below, with a line each.</sub>
No tool at all? [Optimal Blind Casting](#optimal-blind-casting) below tells you, from what the dog does in the first 10 s, when to cast.
No console to hand? [Practice](#practice-try-it-without-a-console) runs the real Lucky Timer on a TV that plays a real dog line, in the browser.

---

## Settings: your keys, timing and practice in one place
The site's **Settings** page (`settings.html`; the hub's *Settings* button, *Settings* in every tool page's footer) holds
everything about **you** that the pages use, so it is set once and shared: the Lucky Timer (and its Practice) and the
Casting tables all read it and all add what they measure to it (the same records the Lucky Timer has always kept, so nothing
of yours is lost).

Since 28 December 2026 the page shows one part at a time (Keys · Your timing · Sound and taps · Practice · Console · Your data); the
count of attempts stands at the top.

- **Your attempts:** one count for every page. Each Lucky Timer attempt started at the end of the pier (logged or not) and
  each whole attempt in Practice adds one; the count starts from the attempts already on record. The hub shows it on
  its Settings button.
- **Your timing:** the timing picture (each dot is something measured about you: left early, right late, top steady,
  bottom loose), the four numbers the tool uses (start taps, B press on CAST, bite taps, how much you vary) and **Set by
  hand**: start-tap delay (+ learn from your bite taps), cast-cue correction (your B-press habit), timing spread. What only
  a page with the dog tables can learn (the clock shift from your bite taps, how well your console's offset is known, where
  your casts landed) is shown as the Lucky Timer last worked it out. Practice's whole attempt measures your tap when
  Jack stops; after 5 of them it can set your start-tap delay.
- **Practice:** since v32.52 the drills run in the Lucky Timer's [Practice](#practice-try-it-without-a-console) (a link
  here opens the last Lucky Timer page you used). What they measure stays here: **Cast + bite** (your presses on CAST:
  pulses at −1.5 / −1 / −0.5 s, optionally a moving cast line) and **Bite** (your reactions: hold and let go, or tap), with
  their histograms, your median and spread, *Copy to my hand-set values*, *Forget* and the drills' options.
- **Your keys:** the start key, the dog's facing keys (arrows / W A S D), every animation key with its share of the dog's
  wait, the card-timing keys; the Lucky Timer's refusals (keys the tool itself uses).
- **Cues and the cast tap:** sound with the visual cues; the optional cast tap and its precision.
- **Your console:** the frame period (NTSC N64 = 33.430 ms; anything else gets a warning with a one-click fix) and the
  stock bite-tap delay.
- **Your data:** *Export to a file* / *Import from a file*.

**On the website** every page shares one store, and a change on the Settings page reaches an open Lucky Timer tab at
once. **A page opened from a folder on your computer** keeps its own store (the browser keeps each file
apart), so move your settings with a file: export on the Settings page, then on the local page click *⇅ Settings file* in
its footer (only a page opened from a folder shows it) and import it (or the other way round).

<img src="media/settings.png" width="760" alt="The Settings page: the attempt count, the timing picture and the four numbers">

<sub><b>Settings</b>: one attempt count for every page, the timing picture and the four numbers the pages use, with what
the Lucky Timer last learned from attempts.</sub>


---

## Optimal Blind Casting
No live tool needed, only a stopwatch and your eyes. Start the stopwatch the moment Jack stops at the end of the pier
(where you would tap Space, section 3.5) and watch the dog for 10 seconds. If it starts one of these, press **B at the
time shown — anywhere within half a second of it** — and let go of B as the line says.

- If you see **wiggle-bum** facing **↙ down-left** at **0.5–2 s**, cast at **62.4 s** for **28%** (1 in 3.6) — let go at the 1st bite · push ↘ at 33 s.
- If you see **flapper** facing **↙ down-left** at **4–6 s**, cast at **62.4 s** for **27%** (1 in 3.7) — let go at the 1st bite · push ↘ at 33 s.
- If you see **flapper** facing **↙ down-left** at **2–4 s**, cast at **22.2 s** for **12%** (1 in 8.3) — let go at the 1st bite.
- If you see **sit** facing **↗ up-right** at **8–10 s**, cast at **22.2 s** for **13%** (1 in 7.9) — let go at the 1st bite.
- If you see **rollover** facing **↙ down-left** at **8–10 s**, cast at **30.2 s** for **12%** (1 in 8.5) — hold the 1st bite, let go at the 2nd.
- If you see **smell** facing **→ right** at **2–4 s**, cast at **61.5 s** for **30%** (1 in 3.3) — let go at the 1st bite · push ↘ at 33 s.
- If you see **shoulder-sitting** facing **→ right** at **6–8 s**, cast at **61.5 s** for **30%** (1 in 3.3) — let go at the 1st bite · push ↘ at 33 s.
- If you see **run** facing **↘ down-right** at **2–4 s**, cast at **12.8 s** for **13%** (1 in 7.6) — hold the 1st bite, let go at the 2nd.
- If you see **walk** facing **↘ down-right** at **4–6 s**, cast at **12.8 s** for **13%** (1 in 7.6) — hold the 1st bite, let go at the 2nd.
- If you see **none of these** by 10 s, cast at **63.0 s** for **8.7%** (1 in 12) — let go at the 1st bite · push ↘ at 33 s.
- Not watching the dog at all: cast at **63.0 s** for **10%** (1 in 9.8) — let go at the 1st bite · push ↘ at 33 s.

**Push ↘ at 33 s:** a cast after 40 s needs one push of the stick **down-right** at about 33 s, or Jack lies down at
40 s (section 3.6). Never push after you have cast. **Hold the 1st bite, let go at the 2nd** = keep B held through the
first bite and let go when the second one comes.

The odds are the share of the lab's arrivals on this route (the file in section 2, no sparrows at the door) that show
the sign and land the Power Nut with B pressed anywhere in that second, every frame of the second alike (more in
[How the odds are worked out](#how-the-odds-are-worked-out)); 1 in 51 (2%) is the game's base chance per catch.
Emulator data. With **sparrows at the door** (section 3.2) the dog lines are different: use the app's list with the
Sparrows box ticked.

<img src="media/app_blind.png" width="700" alt="The Optimal Blind Casting tab of the Dog reference">

<sub><b>The same list in the app</b>: the first tab of the <b>Casting tables</b> page (hub → Sunny → No horse). Space starts its stopwatch when
Jack stops; click a row and it counts down to that cast. The Harbingers tab has the same signs with a cast aimed to a
fraction of a second.</sub>

### On a sunny morning: one table for the whole pier end (zones measured v32.27–v32.28; one table since v32.36)
The end of the pier has three camera zones (North / Middle / South, set by your 2nd cut: game frames 1–3 / 4–8 / 9–11 of
the pier window). A dog that walks off the camera's grid stops drawing random numbers, so the same cast can catch something
else from another zone. Every cast was recorded from the north end. The lab then cast again, from the middle and from the
south end, every recorded cast whose dog comes near a tile the zones see differently (22,814 casts without the horse, 21,058
with it; each held as long as its recording) and a check sample of the rest (2,567 casts: every one exactly as recorded).

| cast frames with a Power Nut on bites 1–6 | no horse | horse |
|---|---|---|
| North (the recording) | 16,941 | 22,310 |
| Middle, on the dog lines that reach it | 15,901 of 15,901 recorded | 21,286 of 21,287 |
| South, on the dog lines that reach it | 15,889 of 15,901 | 21,262 of 21,287 |
| hold from all three (the table since v32.36) | 16,929 (v32.45: 16,772, below) | 22,285 |
| a fish in the zone (middle / south) | 0 / 12 | 1 / 25 |
| not proven | 0 | 0 |

So on a sunny morning the Power Nut bars are nearly the same wherever Jack stops: of 16,941 Nut cast frames (no horse)
12 come only from the north end and the middle, of 22,310 (horse) 25, and no Power Nut exists only in the middle or the
south. **Since v32.36 the sunny pages have one table**, the row "hold from all three": the 2nd-cut setting, the zone
picker and the zone marks are gone, and where Jack stops on the pier end does not matter. It leaves out 0.07% (no horse)
and 0.11% (horse) of the Nut frames, for a simpler tool: the project's rule is that 99% counts as 100% when the rest
would only add settings for the player to worry about. Later bites (fish) still differ on about 1 cast frame in 20 from
the middle or the south, mostly on casts more than a minute after READY; the pages show the recorded ones.

The Lucky Timer opens on **Any**: best cast 20.07 s after Jack stops, 11.0% (no horse), 19.76 s, 11.3% (horse); with the
sparrows at the door 22.06 s, 11.5% and 21.80 s, 11.8%. Each first-step preset (Clean / Small fix / Big fix) has its own.

### On a rainy morning (v32.19; one table for the whole pier end since v32.34)
In the rain the dog walks far, and **a dog that walks off the camera's grid stops drawing random numbers**: off the grid
the game no longer lets it decide anything. The camera follows Jack, so from v32.23 to v32.33 the rainy pages had a table
for each camera zone of the pier end (North / Middle / South, picked by your 2nd cut), and the lab cast the rainy casts
again from the middle and the south.

**Since v32.34 where Jack stops no longer matters.** A closer look at the lab's data (2026-11-29) found that most of what
the zones added (85–93%) were Power Nuts that bite **after the dog has left the grid**. Such a Nut depends on the exact frame
your dog walks off, and that frame moves with where your dog lies inside its tile: dog spots 0.4 units apart already lose
such a Nut in 12–30% of cases, while every Nut before the dog leaves held on every spot the lab tried. So the rainy
tables now leave out every Power Nut that bites after the dog has left the grid seen from any of the three zones, and once
those are out the zones hardly differ:

| cast frames with a Power Nut on bites 1–6 | no horse | horse | married |
|---|---|---|---|
| v32.33: the table that holds from all three zones | 13,729 | 9,446 | 13,176 |
| v32.34: the same without the Nuts after the dog left the grid (the tables until v32.41) | 13,077 | 8,983 | 12,715 |
| what a zone's own table would have added to it then (North / Middle / South) | +208 / +362 / +220 | +201 / +285 / +152 | +553 / +420 / +282 |
| v32.42: the corrected tables ([below](#the-four-older-rainy-files-corrected-v3242); the married pages use the single files') | 12,348 | 8,583 | 12,348 |
| v32.43: every recorded Power Nut checked (the tables until v32.60; [below](#every-recorded-power-nut-checked-v3243)) | 12,557 | 8,728 | 12,557 |
| **v32.61: re-made at the lab's standard** (the tables now; [below](#the-rainy-files-at-the-labs-standard-v3261)) | **13,041** | **8,961** | **13,041** |

That is 2–4% of the Power Nut frames, not worth a second setting, so the **2nd-cut buttons are gone from the rainy
pages**: the Lucky plan keeps only your first step (Any / Clean / Small fix / Big fix), and the Casting tables and Dog
practice have one table. A recorded Nut that bites after the dog has left shows as *fish for now* and stays out of the
odds, like a Nut that does not come from every part of the pier end; the ones that hold for every dog spot come back when
the lab has cast them again with the dog's departure in view. On the Lucky Timer the dog card now says when the dog has
left the grid ([section 6](#6-layer-2--find-your-dog-and-tune-it-to-your-n64)).

The rain spreads the plays over more dog lines, so not knowing the line is worth less (the best blind cast is about 6%),
but the Power Nut often comes on a **later bite** and in **wider runs** of cast frames, and many signs in the first 10 s
name a line or a family of sister lines (lines that have become the same dog). The rainy Casting tables use release rules
up to the **6th bite** and casts up to **120 s** after Jack stops. Rainy → No horse, timing spread ±150 ms
(Rainy → Horse has its own, nearly identical list):

- If you see **flapper** facing **↘ down-right** at **6–8 s**, cast at **31.1 s** for **30%** (1 in 3.3) — let go at the 1st bite (about 35 s).
- If you see **Idle** facing **↘ down-right** at **8–10 s**, cast at **31.1 s** for **28%** (1 in 3.5) — let go at the 1st bite (about 35 s).
- If you see **Idle** facing **↖ up-left** at **0.5–2 s**, cast at **85.9 s** for **20%** (1 in 5.0) — hold the first 2 bites, let go at the **3rd** (about 101 s) · push ↘ at 33 and 67 s.
- If you see **mess** facing **↖ up-left** at **4–6 s**, cast at **85.9 s** for **20%** (1 in 5.0) — hold the first 2 bites, let go at the **3rd** (about 101 s) · push ↘ at 33 and 67 s.
- If you see **run** facing **↙ down-left** at **0.5–2 s**, cast at **35.2 s** for **20%** (1 in 5.0) — let go at the 1st bite (about 48 s).
- If you see **sniff-standing** facing **↙ down-left** at **4–6 s**, cast at **78.4 s** for **20%** (1 in 5.0) — hold the 1st bite, let go at the **2nd** (about 100 s) · push ↘ at 33 and 67 s.
- If you see **shoulder-standing** facing **↙ down-left** at **6–8 s**, cast at **78.4 s** for **20%** (1 in 5.0) — hold the 1st bite, let go at the **2nd** (about 100 s) · push ↘ at 33 and 67 s.
- If you see **sprint** facing **↘ down-right** at **2–4 s**, cast at **4.6 s** for **23%** (1 in 4.3) — hold the first 2 bites, let go at the **3rd** (about 26 s).
- If you see **bork** facing **↘ down-right** at **4–6 s**, cast at **20.6 s** for **20%** (1 in 5.1) — hold the first 4 bites, let go at the **5th** (about 53 s).
- If you see **smell** facing **↙ down-left** at **4–6 s**, cast at **24.3 s** for **18%** (1 in 5.4) — let go at the 1st bite (about 30 s).
- If you see **none of these** by 10 s, cast at **54.2 s** for **7.7%** (1 in 13) — let go at the 1st bite (about 56 s) · push ↘ at 33 s.

The app's list has 25 signs; these are its first ten. **Let go at the 5th** = keep B held while the rod dips four times
and let go on the fifth: count carefully. A cast after 73 s needs a second push at about 67 s, after 106 s a third at
about 100 s.

**If you know the line** (the *First 10 seconds, by line* tab, or the Lucky Timer's dog cards), the common rainy lines
have far better casts — Rainy → No horse, ±150 ms, B aimed at the cast time (v32.34: only Power Nuts that bite before
the dog leaves the grid; L16, for one, used to show a cast at 107.6 s whose Nut came after its dog had walked off):

| line | how often | the dog from the moment you stop (s) | best cast | let go at | Nut bite | Power Nut |
|---|---|---|---|---|---|---|
| L1 | 5.0% | bork ↙ 0.0, stand ↙ 1.1, sit ↙ 1.6, stand ↙ 1.9 | 9.8 s | 2nd | ~26 s | 52% |
| L2 | 3.9% | Idle ↗ 0.0, sit ↗ 0.3, shoulder-sitting ↗ 0.6, sit ↗ 2.0 | 33.5 s | 1st | ~35 s | 28% |
| L3 | 3.9% | run ↘ 0.0, Idle ↘ 0.8, sniff-standing ↘ 1.6, Idle ↘ 3.2 | 31.1 s | 1st | ~35 s | 46% |
| L4 | 3.8% | sit ↙ 0.0, Idle ↙ 0.5, mess ↙ 0.9, Idle ↙ 2.9 | 46.2 s | 1st | ~54 s | 32% |
| L5 | 3.0% | wiggle-bum ↙ 0.0, Idle ↙ 0.5, bork ↙ 1.3, stand ↙ 3.6 | 7.6 s | 2nd | ~18 s | 26% |
| L6 | 2.7% | bark ↙ 0.0, Idle ↙ 1.0, run ↙ 1.4, Idle ↙ 1.9 | 35.4 s | 1st | ~48 s | 38% |
| L7 | 2.3% | sit ↗ 0.0, shoulder-sitting ↗ 1.1, sit ↗ 3.2, shoulder-sitting ↗ 4.7 | 15.9 s | 6th | ~52 s | 34% |
| L8 | 2.2% | shoulder-standing ↙ 0.0, Idle ↗ 0.5, Idle ↗ 0.9, bork ↗ 1.6 | 19.4 s | 2nd | ~52 s | 35% |
| L9 | 2.2% | Idle ↗ 0.0, bark ↗ 0.1, Idle ↗ 1.3, sit ↗ 2.9 | 48.4 s | 1st | ~55 s | 65% |
| L10 | 2.2% | bark ↙ 0.0, Idle ↙ 0.6, shoulder-standing ↙ 1.3, Idle ↙ 2.3 | 78.5 s | 2nd | ~101 s | 42% |
| L11 | 2.2% | bark ↙ 0.0, Idle ↙ 0.6, Idle ↖ 1.7, stand ↖ 2.1 | 86.2 s | 3rd | ~101 s | 42% |
| L12 | 2.2% | walk ↘ 0.0, Idle ↘ 0.5, bork ↘ 1.6, stand ↘ 3.3 | 96.8 s | 2nd | ~123 s | 34% |
| L13 | 2.2% | Idle ↙ 0.0, Idle ↗ 0.1, stand ↗ 0.5, Idle ↗ 2.0 | 46.0 s | 1st | ~55 s | 42% |
| L14 | 2.1% | Idle ↙ 0.0, Idle ↘ 0.1, run ↘ 0.4, sprint ↘ 2.6 | 4.7 s | 3rd | ~26 s | 39% |
| L15 | 2.0% | Idle ↙ 0.0, walk ↙ 1.6, run ↙ 2.7, sprint ↙ 4.4 | 11.9 s | 1st | ~15 s | 35% |
| L16 | 1.9% | mess ↙ 0.0, Idle ↙ 0.8, Idle ↑ 1.5, run ↑ 1.9 | 12.2 s | 1st | ~14 s | 30% |

The rainy Casting tables have a **Wide windows** tab for this: per line, every run of 3 or more game frames in a row
(0.1 s and up) in which at least half of the line's arrivals catch the Nut on the same bite, with its cast and odds — the
long runs of one colour the Lucky Timer shows for a tuned dog (the longest: L58: 48.07–48.67 s, ×19 frames, the 1st bite, 64%; L9: 21.06–21.40 s, ×11 frames, the 1st bite, 62%; L29: 21.16–21.50 s, ×11 frames, the 1st bite, 62%).

<img src="media/app_wide.png" width="700" alt="The Wide windows tab of the rainy Casting tables">

<sub><b>Wide windows</b> (Rainy → No horse; the picture is from v32.19, its runs have changed since): per line its dog's first moves, the run of frames (green = 1st bite,
gold = 2nd, purple = 3rd, red = 4th, orange = 5th, blue = 6th; ×n = frames in a row), the cast, the bite to let go at and when it comes, the odds.</sub>

### Married, no horse (v32.29)
Tick **Married** on the hub (and pick **Rainy** if it rains). The married files have pages of their own, built the same
way as the single files' and with the same three buttons: Casting tables, Lucky Timer and Practice, sunny and rainy.
The file is the single no-horse file with Jack married and no baby yet (section 2).

**Why a married file needs its own tables.** Being married does not change the random numbers on the way to the pier: in
the game's code every wife stands still in the house until 8:00 and draws nothing, and on the lab's reference route the
married files reach READY at the same draw as the single files. Most dog lines are the single file's (117 of 120 sunny,
93 of 99 rainy: the same dog to 170 s, and L1 is the single file's L1 at the same moment), but after the cast 5–8% of the
casts bite differently, so a married file has tables of its own. **Why is settled since v32.30: the dog's spot, not the
marriage.** The married files these pages were made from had their dog saved 1.8 units from the single files' spot (same
tile). The lab's save generator then made married files that differ from the single file only by the marriage, dog on the
same spot: they draw the same random number as the single file on every frame to 170 s after READY, on 9 of 9 route
timings ([the fingerprints](#the-tick-boxes-each-game-files-fingerprint)). So a married file with its dog on the single
file's spot needs no tables of its own.
The lab's file is married to Karen; any wife should give the same tables, but only Karen was run.

**The pier zones, measured.** Both married files were recorded from the north end of the pier and then cast again from the
middle and the south (zone run of 2026-11-27, Scott's M4 and the PC; both machines' checks equal row for row; the rainy
column is the v32.29–v32.33 state, before the rainy pages went to one table):

| cast frames with a Power Nut on bites 1–6 | married, sunny | married, rainy |
|---|---|---|
| North (the recording) | 16,784 | 16,470 |
| Middle, on the dog lines that reach it | 15,756 of 15,756 recorded | 13,754 (with 1,204 Nut frames that exist only there) |
| South, on the dog lines that reach it | 15,744 of 15,756 | 13,182 (with 1,308 only there) |
| hold from all three (Not sure) | 16,772 | 13,176 |
| a fish in the zone (middle / south) | 0 / 12 | 1,333 / 2,152 |
| not proven in the zone yet (shown as fish) | 0 | 857 + 126 (L14) per zone |

On the **sunny** married file nothing is left unproven: about 38,000 recorded casts were cast again from the middle and the
south, and all 1,004 check casts of the ones the tables copy from the recording came out exactly as recorded. As on the
single file, the Power Nut bars hardly depend on the zone; later bites differ on 5.5% of the cast frames in the middle and
8.5% in the south. Since v32.36 the sunny married page has one table (16,772 Power Nut frames: 12 north- and middle-only
frames left out, 0.07%); its Lucky Timer opens on Any with its best cast at 20.07 s after Jack stops (11.0%; with the
sparrows 22.06 s, 11.7%).

On the **rainy** married file every dog line was cast from every zone it can stand in, and the check casts came out as
recorded (1,771 of 1,771) on every line but one. Two things are not proven outside the north end yet and show as fish
there, out of the odds:
- **857 Power Nut frames per zone**, most of them late bites 90–160 s after READY that lie past the measured part of their
  cast. On the single rainy files a second lab run (the gap campaign) settled exactly these; the married one has not run yet.
- **Dog line L14** (2% of the plays). From the middle and the south its dog is another dog 1.6 s after READY: the lab's check
  of its no-cast dog from there matched the recording in 1 of 223 moments of the first 8 s, and its casts from there came
  out as recorded in 2 of 1,358. So in those two zones L14 keeps only the casts measured on it (marked *not proven here*);
  until v32.29 the table builder would have copied its recorded casts there and handed its measurements to 7 sister lines
  that share its cast states, which the new build no longer does.

From v32.34 to v32.41 the rainy married page had one table (12,715 Power Nut frames: those that hold wherever Jack stops
and bite before the dog leaves the grid, see [On a rainy morning](#on-a-rainy-morning-v3219-one-table-for-the-whole-pier-end-since-v3234));
the 857 late frames and L14 away from the north end stayed fish there, and its Lucky Timer opened on Any at 21.1 s after
Jack stops (7.4%). **Since v32.42** the rainy married pages use the single files' corrected tables, with the Power Nuts
after the dog leaves the grid on either dog spot left out ([below](#the-four-older-rainy-files-corrected-v3242)): married,
no horse 12,348 Power Nut frames, Any 27.81 s · 7.5%; since v32.43 12,557, Any 27.81 s · 7.5%
([below](#every-recorded-power-nut-checked-v3243)).

**What you cast into (v32.2).** Every row has a small picture of its window: the cast histogram of that row's arrivals
from 2 s before the window to 2 s after, one column per game frame (1/30 s). Green = the Nut on the 1st bite, gold =
the Nut on the 2nd bite if you hold the 1st, the blue band = the second you press B in, the white line = the row's odds.
Click it for the close-up: the same histogram large, with a readout under the mouse, and below it every dog line of the
row (heaviest first) with its own Nut frames. A dense block of tall bars across the window means most presses in that
second land on a Nut frame; a few tall spikes with gaps (the "run" / "walk" rows) mean the odds come from single frames,
so the second you press in matters more. Each game file's page draws its own, from its own tables.

<img src="media/app_blind_window.png" width="700" alt="The close-up of one Optimal Blind Casting window">

<sub><b>The close-up</b> of the wiggle-bum row (Sunny → No horse): cast anywhere in 61.9–62.9 s, let go at the 1st bite, 28%.</sub>

**Dig into a window (v32.4).** In the close-up, **click a candle**: the chart keeps only the arrivals that make up that
candle (the dog lines, at the timings, that have a Nut in that frame) and shows where else *their* Nut frames are — its
neighbours show the double or triple it sits in, and every candle those arrivals can't reach disappears, as on the Lucky
Timer's freestyle once it knows your dog. The clicked candle itself reads **100% by definition** (only the arrivals with a
Nut there are kept, like filtering a class to the students who got question 5 right: question 5 is then 100%); the
chart labels it so, with the share of the row it held. The news is in the *other* candles. The list under the chart shows each line's
share of the row, how many points of the window's odds it adds, its odds if you are on it, and its runs of Nut frames.
<kbd>←</kbd> <kbd>→</kbd> step one game frame, <kbd>Esc</kbd> clears (a second <kbd>Esc</kbd> closes). Tick **keep every
candle when I click** for the other view: every candle stays and the dog lines without a Nut there dim.

<img src="media/app_blind_candle.png" width="700" alt="A clicked candle: only the arrivals that make it up, the rest of the candles gone">

**Click a line** (in the list or its label on the left): the chart shows only that line (with the box ticked: its part
of every candle is drawn white), and its **timings** are listed. A timing is the same dog line reached a little earlier or later along the route, so at your stop its dog
is a few frames ahead or behind and its Nut frames move with it. Each timing on its own has exact Nut frames — single
frames, doubles, triples — the same groups freestyle shows on the Lucky Timer once the dog is tuned. Click a timing and the
chart shows only its exact Nut frames, each at 100% (▲ and white outlines mark them too). Blind casting cannot know your timing, which is why a line's bars
in the strip are fractions; the timings show what they are made of.

<img src="media/app_blind_timings.png" width="700" alt="A focused dog line and its timings with their exact Nut frames">

**Try it: change the inputs (v32.5).** The close-up's **Try it** button opens a test bench for the row's number. Change
**your press** — anywhere in a window of any width, or aimed at a moment with a spread (a bell curve, ±0–300 ms) — slide
**where** you press, pick **which bite** you let go at, and tick off **dog lines** (what watching the dog does: it rules
lines out). The candles and the odds follow live, and a line under the controls says how the number is made: each
candle = the sum, over the lines that count, of the line's share × the share of its timings with a Nut in that frame; the
odds = those candles averaged over the window, or weighted by the bell curve around the aim (the white line shows that
number for every aim). With the row's own inputs it gives the row's odds exactly.

<img src="media/app_try.png" width="700" alt="The close-up with Try it open: an aimed press with a spread">

<sub><b>Try it</b> on the wiggle-bum row: aimed at 62.38 s with a ±100 ms spread instead of "anywhere in the second". The
blue glow is the press's bell curve, the white line the odds for every aim (best aim on this chart: 62.58 s, 31%).</sub>

---

### Married with the horse, and the first babies (v32.37)
Tick **Married** and **I own the horse** (and pick **Rainy** if it rains): since v32.37 that file has its pages, sunny and
rainy. Sunny with the horse, the **Baby** box also opens pages for a **walking** baby (120 days or more) and a **crawling**
baby (30–119 days). Each is built like the other files and opens on **Any** (one table for the whole pier end):

| file | dog lines | Power Nut cast frames (bites 1–6) | built from | Lucky Timer, Any (sparrows at the door) |
|---|---|---|---|---|
| ☀ married + horse | 170 | 24,075 (v32.44; 24,379 until v32.43) (since v32.40: the single horse file's corrected tables, below) | v32.37: its own dog-watch, casts to 120 s and a zone run; since v32.40 the horse file's re-run, casts to 80 s | 19.77 s · 11.1% (21.83 s · 12.6%) |
| ☂ married + horse | 68 | 8,728 (since v32.42: the single horse file's corrected tables, below; v32.42: 8,583) | v32.37: its own dog-watch, casts to 120 s and a zone run; since v32.42 the horse file's re-run and its Nut check | 27.81 s · 7.8% |
| ☀ married + horse + walking baby | 79 | 11,177 (v32.44; 11,185 until v32.43) | dog-watch, casts to 120 s; no zone run (below) | 20.63 s · 12.3% (20.49 s · 11.2%) |
| ☀ married + horse + crawling baby | 269 | 33,846 (v32.44; 33,850 until v32.43) | the same | 16.28 s · 9.3% (12.64 s · 11.1%) |

**No pier-zone run for the baby files.** On the four sunny files the lab cast from all three spots on the end of the pier,
where Jack stops changed 12–41 of 17,000–22,000 Power Nut cast frames (0.07–0.19%). The project's rule is that 99% counts as
100% when the rest would only add settings, so a new sunny file's tables are its recording (made with Jack at the north end)
and its pages come as soon as its casts are in. The rainy files keep their check: in the rain the zones differ on 3–4% of
the casts before the dog leaves.

### Three more sunny babies (v32.38)
Since v32.38 a sunny morning also has pages for a **lying baby with the horse**, affection under 50 or 200 + (a lying baby
with affection 50–199 rolls nothing: it opens the married + horse pages), and for a **walking baby without the horse** (any
day after spring of year 1, so the ranch is open). They are built like the v32.37 baby files: one table from the lab's
recording, no zone run. **Casts run from READY to 80 s.** On a sunny morning nearly every dog has settled or left by then
(on the four sunny files cast to 120 s, the casts after 80 s held 2–6 of 3,100–3,700 Power Nut casts), so since 2026-11-29
the lab stops sunny files at 80 s; the tools show where the cast data ends.

| file | dog lines | Power Nut cast frames (bites 1–6, casts to 80 s) | built from |
|---|---|---|---|
| ☀ married + horse + lying baby, affection under 50 | 226 | 30,480 (v32.44; 30,495 until v32.43) | dog-watch, casts to 80 s (bites to 140 s); the recording |
| ☀ married + horse + lying baby, affection 200 + | 183 | 25,822 | the same |
| ☀ married, no horse + walking baby | 106 | 14,999 | the same |
| ☀ married, no horse + crawling baby (v32.39) | 230 | 29,572 (v32.44; 29,578 until v32.43) | the same |

Put any farm animals inside the night before (the lab's files have none outside): an animal out on the farm can come on
screen and draw random numbers on the way. The hub's setup says so on every baby file.

### Every sunny file, and the horse tables corrected (v32.40)
Since v32.40 every sunny file has pages: a **lying baby without the horse** (affection under 50, or 200 +; 50–199 rolls
nothing) and **no horse after spring of year 1** (the ranch is open: its people and animals are set up as Jack passes and
draw 8 more random numbers). Married with no baby draws like the single file on every frame (a wife draws nothing; 9 route
timings), so for a married file without the horse after spring of year 1 the hub opens the single file's pages, as it does
for a wife who left. Built like v32.38's files: one table from the recording, casts to 80 s.

| file | dog lines | Power Nut cast frames (bites 1–6, casts to 80 s) | Lucky Timer, Any (sparrows at the door) |
|---|---|---|---|
| ☀ married, no horse + lying baby, affection under 50 | 202 | 26,637 | 15.38 s · 10.3% (14.76 s · 10.7%) |
| ☀ married, no horse + lying baby, affection 200 + | 221 | 29,106 | 15.41 s · 10.8% (15.19 s · 12.1%) |
| ☀ no horse, after spring of year 1 (married with no baby too) | 146 | 20,430 | 19.79 s · 11.3% (22.06 s · 12.8%) |
| ☀ horse, re-made (married + horse too) | 170 | 24,075 (v32.44; 24,379 until v32.43) | 19.77 s · 11.1% (21.83 s · 12.6%); before: 19.76 s · 11.3% (21.80 s · 11.8%) |

**The horse tables, corrected.** The re-run casts-fix-horse (2026-12-01) did the sunny horse file's dog-watch again with
the fixed join, and cast only the cast states the run of 2026-11-23 had not cast: 0.8% of the 407,490 cast frames to 80 s.
The other 99.2% reuse a cast of the old run with the same cast state. Checked: every frame's bites equal the row it comes
from, and the re-run's own dog-watch casts (28,932) equal the table. The old join was off by more than "slightly": 47% of
the plays sit on other dog lines than the old tables had them (on the main route 137 dog lines instead of 124; L1 11% →
8%). The best plain cast hardly moved (19.77 s, 11.1% instead of 11.3%); what changed is which dog you see and how likely
it is, and that is what the Lucky Timer tunes on. Married + horse draws the single horse file's numbers on every frame, so
since v32.40 it uses these tables too, as its page said it would. Both are now the recording, casts to 80 s, like every
newer sunny file. The rainy fix files (horse, no horse) followed in v32.42 ([below](#the-four-older-rainy-files-corrected-v3242)).

### The rainy babies (v32.41)
Since v32.41 the rainy babies have pages: pick **Rainy**, tick **Married** and set the **Baby** box. Each is built like
the rainy married + horse file (v32.37): the lab's recording, casts to 120 s, every recorded Power Nut cast again from the
middle and the south of the pier end, and only the Power Nuts that come on the same bite wherever Jack stops and before
the dog leaves the camera's grid; one table, the dog's exit marked beside its card. The numbers below are v32.43's, where
every cast frame has its own result from the middle and the south ([below](#every-recorded-power-nut-checked-v3243));
v32.41: 14,329, 24,604, 20,626, 12,096 and 34,197 Power Nut frames.

| file | dog lines | Power Nut cast frames (bites 1–6) | Lucky Timer, Any |
|---|---|---|---|
| ☂ married + horse + walking baby | 105 | 14,595 (17,241 recorded; 14,983 hold wherever Jack stops; 388 more bite after the dog leaves the grid) | 27.78 s · 8.5% |
| ☂ married + horse + crawling baby | 186 | 24,952 (29,648 recorded; 25,545 hold wherever Jack stops; 593 more bite after the dog leaves the grid) | 27.98 s · 6.7% |
| ☂ married + horse + lying baby (under 50 and 200 +; without the horse too) | 157 | 20,999 (24,865 recorded; 21,595 hold wherever Jack stops; 596 more bite after the dog leaves the grid) | 20.64 s · 6.7% |
| ☂ married, no horse + walking baby | 91 | 12,335 (15,602 recorded; 12,694 hold wherever Jack stops; 359 more bite after the dog leaves the grid) | 27.80 s · 8.7% |
| ☂ married, no horse + crawling baby | 264 | 34,511 (44,763 recorded; 35,711 hold wherever Jack stops; 1,200 more bite after the dog leaves the grid) | 27.58 s · 6.9% |

**One lying baby table.** In the rain a lying baby's two moods (affection under 50 and 200 +) meet again before Jack reaches
the end of the pier on the lab's route, and so does the lying baby with and without the horse: after that they draw the
same random numbers on every frame the lab checked (to 170 s). So one table serves all four, and for a rainy lying baby
without the horse the hub opens the horse file's pages, with a note. On some other route timings they do not meet
(the fingerprints page: 7 or 8 of 9). The walking and crawling babies without the horse meet the horse files on fewer
timings (7 of 9, 5 of 8), so the lab ran them on their own.

**The Nut check.** The old zone runs cast every recorded cast from the middle and the south of the pier end; since
2026-11-29 (wave 2) the lab casts only the recorded Power Nut casts there, held to the Nut: 2,274–4,294 jobs, 14,255–25,133
casts per file, every job in and identical where two machines cast it. A Power Nut counts when it holds from all three
spots; for everything else the recording stands (it is not a Nut either way).

**The dog-watch's own casts, checked against the tables.** The full-day run casts each cast state once and fills every
other frame with the same cast hash from that cast. On rain a cast hash can miss something: a few dog-watch casts on two
lines with the same hash gave two different futures. So v32.41 compares every dog-watch cast (cast frames 0.1–40 s, on its
own line) with the table: 326,153 casts, 5 different, none of them with a Power Nut on either side. The 35 frames
involved (one cast hash each, on every line that carries it) are taken out of the tables as frames without a cast.

**Smaller pages.** Since v32.41 a page's tables are stored compressed inside the page and unpacked as it opens (fflate,
MIT License): still one file that worked offline then (since v32.55 to v32.65 the tables moved out of the pages, file by file, to data sites the pages load from), the same tables, about a quarter of the size. The whole site went from
1,175 MB (v32.40) to about 450 MB with the five new files, under GitHub Pages' 1 GB.

### The four older rainy files, corrected (v32.42)
Since v32.42 **Rainy → No horse**, **Rainy → Horse** and the two rainy married files are on corrected tables. The re-runs
casts-fix-nohorse and casts-fix-horse (2026-11-29 to 12-01) did each file's dog-watch again with the fixed join and cast
only the cast states the run of 2026-11-23 had not cast (under 2% of the cast frames); every other frame reuses a cast of
the old run with the same cast state, as the sunny horse file did in v32.40. Checked: every frame's bites equal the row
they come from, and the re-runs' own dog-watch casts (45,893 and 44,002) equal the tables but 2 and
3 (rain on a cast state, below). Unlike the sunny horse file, the rainy dog lines hardly moved with the fix:
L1 is the same dog with the same share (5.0%), and the Lucky Timer's best plain cast stays at 27.81 s.

| file | dog lines | Power Nut cast frames (bites 1–6) | Lucky Timer, Any |
|---|---|---|---|
| ☂ no horse (and married, no horse) | 99 | 12,348 (16,823 recorded; 13,302 hold wherever Jack stops; 954 more bite after the dog leaves the grid) | 27.81 s · 7.5% |
| ☂ horse (and married + horse) | 68 | 8,583 (11,036 recorded; 9,234 hold wherever Jack stops; 651 more bite after the dog leaves the grid) | 27.81 s · 7.8% |

Until v32.41: no horse 13,077, horse 8,983, married no horse 12,715, married + horse 8,827 Power Nut frames.

**The Nut check, frame by frame.** The pier-zone check zones-fix2 (2026-12-02, all three machines) cast every recorded
Power Nut of every dog line again from the middle and the south: 27,660 casts on no horse,
18,407 on horse. It showed that two dog lines in the same cast state at the north end can still bite
differently from the middle and the south: on no horse, line L56 (0.9% of the plays) against its sister lines on 117 cast
states. So since v32.42 each cast frame keeps its own result from the middle and the south (until now one cast of a cast
state stood for every frame in that state). The recorded Power Nuts the check did not cast again show as fish:
1,670 cast frames per zone on no horse and 807 on horse, most of them later in the cast than the lab's
recording of it; a later check can cast the rest of them (663 and 326) and add them back. (Done in v32.43, for all of
them: [below](#every-recorded-power-nut-checked-v3243).)

**The married files.** A wife draws nothing, so a married file draws the single file's numbers on every frame until its
dog walks off the camera's grid; the lab's married saves have their dog 1.8 units from the single files' spot, and that
moves the moment. The married pages use the single files' tables under their own names, and a Power Nut counts only if it
bites before the dog leaves the grid on both spots: the single file's (its recording and the Nut check) and the married
file's (its recording of 2026-11-25 / 27, matched line by line by the dog with no cast). Since v32.42 that match also
takes the lines whose two dogs part when one of them walks off the grid (6 of 99 lines on no horse, 2 of 68 on horse):
their traces are equal up to that moment.

**Rain on a cast state.** As in v32.41, a cast state that the dog-watch cast with two different futures is taken out of
the tables (no data on those frames); since v32.42 also every frame of a cast state whose dog-watch cast disagrees with
the table (7 frames on each file, none with a Power Nut).

### Every recorded Power Nut checked (v32.43)
Since v32.43 every rainy file has **every recorded Power Nut of every dog line cast again from the middle and the south**
of the pier end, and every cast frame keeps its own result. The second Nut check (2026-12-03 / 04, on two of the lab's
three machines) did it in two waves: 9,398 casts for what the first checks had left unproven (the two older files' late
Power Nuts, and the babies' frames the shared-cast rule could not decide), then 147,013 casts that gave each baby file's
cast frames a result of their own. Every planned cast is in (13 skipped: before Jack can stand there), and both machines'
gates equal the first check's.

| file | dog lines | Power Nut cast frames (bites 1–6) | Lucky Timer, Any |
|---|---|---|---|
| ☂ no horse (and married, no horse) | 99 | 12,557 (16,823 recorded; 13,601 hold wherever Jack stops; 1,044 more bite after the dog leaves the grid) | 27.81 s · 7.5% |
| ☂ horse (and married + horse) | 68 | 8,728 (11,036 recorded; 9,446 hold wherever Jack stops; 718 more bite after the dog leaves the grid) | 27.81 s · 7.8% |
| ☂ married + horse + walking baby | 105 | 14,595 (17,241 recorded; 14,983 hold wherever Jack stops; 388 more bite after the dog leaves the grid) | 27.78 s · 8.5% |
| ☂ married + horse + crawling baby | 186 | 24,952 (29,648 recorded; 25,545 hold wherever Jack stops; 593 more bite after the dog leaves the grid) | 27.98 s · 6.7% |
| ☂ married + horse + lying baby (under 50 and 200 +; without the horse too) | 157 | 20,999 (24,865 recorded; 21,595 hold wherever Jack stops; 596 more bite after the dog leaves the grid) | 20.64 s · 6.7% |
| ☂ married, no horse + walking baby | 91 | 12,335 (15,602 recorded; 12,694 hold wherever Jack stops; 359 more bite after the dog leaves the grid) | 27.80 s · 8.7% |
| ☂ married, no horse + crawling baby | 264 | 34,511 (44,763 recorded; 35,711 hold wherever Jack stops; 1,200 more bite after the dog leaves the grid) | 27.58 s · 6.9% |

Until v32.43 (v32.41 / v32.42): no horse 12,348, horse 8,583, babies 14,329, 24,604,
20,626, 12,096 and 34,197 Power Nut frames.
No recorded Power Nut on bites 1–6 shows as *not proven* any more; what stays a fish is a Power Nut that comes differently
from the middle or the south, or bites after the dog leaves the grid.

**What the check found.** The late Power Nuts are the fragile ones: of the recorded Power Nuts that bite 60–80 s after the
cast, 56% come differently from the middle and 79% from the south, against 1% and 2% for those in the first 20 s (all
seven files together; the longer after the cast, the longer the dog has had to part from the recording). Most of the
frames v32.42 showed as not proven were of that kind: of the 1,670 on no horse,
209 became Power Nuts and the rest fish (horse: 145 of
807). On the babies the shared-cast rule of v32.41 (one middle / south cast for all the frames of a
cast state) had kept 619 Power Nut frames that do not hold from the middle or the south of their own
dog line (7, 120, 13, 5 and 474; most on the crawling baby without the horse, most in
the first 40 s): they are fish now, and the frames' own casts give back Power Nuts the shared rule had lost. The Lucky
Timer's best casts stay where they were (the same timing and the same odds to a tenth of a percent on all nine pages).

### Sunny tables follow the rainy dog rule (v32.44, v32.45)
Since v32.44 the sunny tables drop the same kind of Power Nut the rainy ones do: **a Power Nut that bites after the dog has
walked off the camera's grid shows as a fish.** A dog off the grid draws no random numbers, and the moment it walks off
depends on exactly where your dog lies in its tile, so such a Nut comes for some players and not for others. The lab checks
each file against every run it has for it: its recording, its pier-zone runs (Jack stopped in the middle or at the south
end) and the other dog spot (the married files' dog lies 1.76 units from the single file's, in the same tile). These
unreliable Power Nuts made the tool more complicated for no gain, so they are gone.

| file | Power Nut cast frames (bites 1–6) | dropped | when the dog had left |
|---|---|---|---|
| ☀ horse (and married + horse) | 24,075 (was 24,379) | 304 | 102 Nuts on bites 1–3 (30–62 s after READY) and 174 late ones (bites 5–6, 142–150 s) come after the married file's dog has left; 28 first-bite Nuts (31–38 s) come after the dog leaves with Jack at the south end |
| ☀ married + horse + walking baby | 11,177 (was 11,185) | 8 | first-bite Nuts at 31–37 s, after the dog leaves with Jack at the south end |
| ☀ married + horse + crawling baby | 33,846 (was 33,850) | 4 | the same, 28–35 s |
| ☀ married + horse + lying baby, affection under 50 | 30,480 (was 30,495) | 15 | the same, 27–32 s |
| ☀ married, no horse + crawling baby | 29,572 (was 29,578) | 6 | one Nut, the 6th bite (130–139 s), after the dog leaves in the recording |
| ☀ no horse, spring of year 1 (v32.45) | 16,772 (was 16,929) | 157 | late Nuts (bites 5–6, 142–155 s) that come after the married file's dog has left; v32.44 had not paired this file's dog lines with the married file's (its 2026-11-20 recording keeps them in another zip) |

The other six sunny tables have no such Power Nut on any run the lab has for them. The Lucky Timer's plans stay the same
apart from two Big fix cards: horse (and married + horse) 26.91 s → 19.79 s, still 12.2%; married + horse + crawling baby
10.4% → 10.3% (10.56 → 10.55 s); v32.45 changes no card. **Since v32.45 the sunny tables also carry the dog's exit
moments** (from the same runs), so a sunny Lucky Timer, like a rainy one, says when your dog has left the viewing screen
and locks in the dog you chose and its timing for the rest of the attempt.

### Winter mornings (v32.46)
Since v32.46 the hub asks for the morning's **weather**: **Sunny**, **Rainy** or **Snowy** (until v32.45 a *Rainy morning*
tick box; a stored rainy pick opens as Rainy). A sunny morning has one more box, **Winter**. Snow falls only in winter and
rain never does (the game's weather code), so Snowy ticks Winter by itself and Rainy greys it out. In winter
**Spring of year 1** greys out too: it is not spring.

**Why winter needs tables of its own.** In winter no sparrows come to the farm and the ranch's animals stay in the barn, so
the farm and the ranch draw other random numbers than on any other sunny morning, and every dog line after them is
another. With no sparrows, nothing on the route tells menus 0–4 from 5–6 frames late: like the rainy pages, a winter page
has **one table for menus 0–6 frames late and no Sparrows box**. Married with no baby at home, or a lying baby with
affection 50–199, opens the single file's pages: on the winter files the lab found single, married and such a baby draw the
same numbers on all 9 route timings it checked (a wife draws nothing). The lab's winter files are winter 16 of year 2; with
the horse it is a grown horse (a pony grows up after 20 days, and the game moves a pony with other rolls). Like every
sunny file, the casts reach 80 s after Jack stops, and a Power Nut that bites after the dog has walked off the camera's grid
would show as a fish (on these two files none does).

<img src="media/hub_winter.png" width="620" alt="The hub on a sunny winter morning with the horse">

<sub><b>The hub on a sunny winter morning with the horse.</b> With the horse, the season only asks whether it is winter. On a
rainy or a snowy morning it is not asked: it never rains in winter, and snow is always winter.</sub>

| ☀ winter file | dog lines | cast frames 0.1–80 s | Power Nut cast frames (bites 1–6) | after the dog left | Lucky Timer: Any (best cast after Jack stops) |
|---|---:|---:|---:|---:|---|
| no horse (single, married, lying baby 50–199, wife left) | 62 | 148,614 | 7,998 | 0 | 36.91 s, 11.5% |
| horse (the same) | 82 | 196,554 | 10,904 | 0 | 20.12 s, 11.2% |
| horse + walking baby (v32.47) | 119 | 285,243 | 17,301 | 0 | 19.41 s, 11.6% |
| horse + crawling baby (v32.48) | 213 (212 cards: one rare line is the same dog as another) | 510,561 | 28,082 | 0 | 18.37 s, 9.2% |
| horse + lying baby, affection under 50 (v32.49) | 198 | 474,606 | 25,541 | 0 | 15.38 s, 10.3% |
| horse + lying baby, affection 200 + (v32.50) | 180 | 431,460 | 23,131 | 0 | 15.36 s, 10.9% |
| no horse + walking baby (v32.50) | 119 | 285,243 | 17,479 | 0 | 19.39 s, 11.0% |
| no horse + crawling baby (v32.50) | 239 | 572,883 | 30,326 | 0 | 18.37 s, 9.1% |
| no horse + lying baby, affection under 50 (v32.50) | 230 | 551,310 | 29,924 | 0 | 15.41 s, 10.0% |
| no horse + lying baby, affection 200 + (v32.54) | 185 | 443,445 | 23,863 | 0 | 14.69 s, 10.5% |

All were recorded with the dog-watch fix (zigzag-4f2): the dog lines on Thomas's M4, the casts by Scott's M4 and the PC
(2026-12-04/05). A baby file is married with the baby at home (married to Karen, as on the summer baby pages); the
lab's winter babies: walking 128 days, crawling 60, lying 10 days with affection 20 or 230. The pages' cast data was checked against the lab's raw rows (0 differences), and the dog's exit
moments come from the same runs, so the winter Lucky Timer says when your dog has left the viewing screen and locks it in.

**Snowy files:** no horse and horse have pages since v32.55, horse + walking baby and horse + crawling baby since v32.56, horse + lying baby (affection under 50) since v32.57, no horse + crawling baby, no horse + lying baby (affection under 50) and horse + lying baby (affection 200 +) since v32.58, no horse + lying baby (affection 200 +) since v32.59, no horse + walking baby since v32.60 ([Snowy mornings](#snowy-mornings-v3255)): every snowy file has its pages. Since v32.64 their tables are re-made at the lab's standard ([The snowy files at the lab's standard](#the-snowy-files-at-the-labs-standard-v3264)).

### Snowy mornings (v32.55)
Snow falls only in winter, and the snowflakes falling at the pier draw random numbers all the time (about 96 a second;
a sunny morning about 34). Which flake is where is part of what the dog does next, so a snowy file has tables of its own,
built in a way of their own:

- **The dog lines** were recorded again with the snowflakes' state in the line matching (the dog-watch fix zigzag-4f3,
  2026-12-07/08). Without it, a quarter to a third of the routes joined to a snowy dog line did something else than the
  line.
- **The casts** (every cast frame from 0.1 to 80 s after Jack stops, on every dog line) were worked out by the lab's
  simulator of the beach, started from the emulator's own state; 1 cast in 25 was also played on the emulator, and every
  such pair agrees (no horse 29,139; horse 36,257; horse, walking baby 44,399; horse, crawling baby 75,903; horse, lying baby (under 50) 59,978; no horse, crawling baby 93,082; no horse, lying baby (under 50) 66,435; horse, lying baby (200 +) 64,458; no horse, lying baby (200 +) 70,788; no horse, walking baby 48,835). Casts during which the game's stay-awake push comes were played on the emulator.
- **Where Jack stands decides what the dog does.** The game moves, animates and draws the dog only while it is on the
  camera's visibility grid, and the pier end has six such grids (two per zone, north, middle and south; which one you get
  depends on the camera's path to the pier, not only on the spot). A snowy dog's random numbers depend on that, so every
  Power Nut was checked from every grid: a Nut the dog would lose from some spot (it leaves or comes back to the screen at
  another moment before the bite, or the check cannot tell because the dog is right at the grid's edge) is not shown as a
  Nut. The pages keep one table for the whole pier end.
- **Played back on the emulator as you would play it** (random routes, spots and cast frames, against the finished
  tables): no horse: 400 random mornings, 200 mornings on Power Nut frames (205 Power Nut bites, every one caught); horse: 400 random mornings, 200 mornings on Power Nut frames (208 Power Nut bites, every one caught); horse, walking baby: 400 random mornings, 200 mornings on Power Nut frames (206 Power Nut bites, every one caught); horse, crawling baby: 400 random mornings, 200 mornings on Power Nut frames (207 Power Nut bites, every one caught); horse, lying baby (under 50): 400 random mornings, 200 mornings on Power Nut frames (209 Power Nut bites, every one caught); no horse, crawling baby: 400 random mornings, 200 mornings on Power Nut frames (209 Power Nut bites, every one caught); no horse, lying baby (under 50): 400 random mornings, 200 mornings on Power Nut frames (209 Power Nut bites, every one caught); horse, lying baby (200 +): 400 random mornings, 200 mornings on Power Nut frames (206 Power Nut bites, every one caught); no horse, lying baby (200 +): 400 random mornings, 200 mornings on Power Nut frames (204 Power Nut bites, every one caught); no horse, walking baby: 400 random mornings, 200 mornings on Power Nut frames (207 Power Nut bites, every one caught). No morning failed: every Power Nut the page showed came on the same bite, and on the table's own
  camera grid every bite came as the page showed it.

The table below is the first stage (v32.55 to v32.63: casts to 80 s on the dog lines of 99% of mornings). The tables since v32.64 are in [The snowy files at the lab's standard](#the-snowy-files-at-the-labs-standard-v3264).

| ❄ snowy file | dog lines | cast frames 0.1–80 s | Power Nut cast frames (bites 1–6) | Nuts left out by the check from every grid | after the dog left | Lucky Timer: Any (best cast after Jack stops) |
|---|---:|---:|---:|---:|---:|---|
| no horse | 398 | 738,276 | **55,172** | 7,456 | 332 | 0.57 s, 3.6% |
| horse | 474 | 922,845 | **71,756** | 6,894 | 67 | 0.55 s, 3.6% |
| horse, walking baby | 550 | 1,128,987 | **87,463** | 8,868 | 78 | 4.95 s, 3.4% |
| horse, crawling baby | 949 | 1,929,585 | **153,049** | 13,075 | 685 | 1.50 s, 3.3% |
| horse, lying baby (under 50) | 851 | 1,526,889 | **121,278** | 10,757 | 346 | 3.98 s, 3.3% |
| no horse, crawling baby | 1,194 | 2,370,633 | **182,104** | 22,251 | 799 | 1.37 s, 3.1% |
| no horse, lying baby (under 50) | 890 | 1,689,885 | **129,514** | 16,042 | 391 | 3.14 s, 3.2% |
| horse, lying baby (200 +) | 889 | 1,646,739 | **131,158** | 11,071 | 124 | 3.96 s, 3.3% |
| no horse, lying baby (200 +) | 983 | 1,802,544 | **138,026** | 16,952 | 691 | 1.27 s, 3.3% |
| no horse, walking baby | 645 | 1,239,249 | **92,967** | 12,106 | 354 | 3.78 s, 3.4% |

The odds are lower than on a sunny winter morning, although a larger share of the cast frames is a Power Nut: a snowy
state almost never repeats, so two neighbouring cast frames go separate ways and the Nut frames stand alone instead of in
runs, and with your timing spread a plan catches fewer of them. Each frame's table is exact.

**The tables come from a second site.** A snowy cast state almost never repeats, so a snowy file's tables are many times
a sunny one's (winter no horse: 546 MB as the sunny pages store them). A snowy page loads them when it opens (about
18–48 MB until v32.63, 36–108 MB since v32.64; a progress line shows it, checked against its checksum) from GitHub Pages sites of their own
(`Nillows/hm64-snow-1` to `Nillows/hm64-snow-6`), and the dog of a line the first time a card shows it. The snowy pages need the internet to start.

### The last two files at the lab's standard (v32.65)
The two sunny files for spring of year 1 without the horse (the ranch closed: single, and married with no baby) are now one
recording each at the lab's standard, like every other file on the site: every dog line, every cast frame from 0.1 to
120 s after READY cast on its own dog line and followed to 90 / 140 / 180 s, by the lab's simulator with 1 cast in 25 cast
again on the emulator and no difference; a Power Nut counts only if it holds from every camera grid of the pier end and
bites before the dog first leaves the grid, on either of the two dog spots the lab recorded (the single file's and the
married file's). 600 mornings per table were played on the emulator against the finished tables.

Nothing had to be corrected: the new recordings found exactly the dog lines of the earlier tables, each as often as before,
and **every cast frame that was a Power Nut is one still, and no other is** (compared cell by cell, 431,640 cast frames per
file: every Power Nut bite is the same bite at the same moment). What differs is only how far a cast's later bites are followed:
on about one cast frame in six one table's list of bites is the other's with later fish bites added (mostly the new one's,
which follows a cast to 90 / 140 / 180 s by the standard).

| file | dog lines | cast frames 0.1–120 s | recorded Power Nut cast frames | fish: the dog's grid differs by spot | fish: after the dog left on the other dog spot | **Power Nut cast frames** (casts at 0–40 / 40–80 / 80–120 s) | v32.64 |
|---|---:|---:|---:|---:|---:|---|---:|
| ☀ no horse (spring of year 1) | 120 | 431,640 | 16,827 | 12 | 43 | **16,772** (10,371 / 6,387 / 14) | 16,772 |
| ☀ married, no horse (spring of year 1) | 120 | 431,640 | 16,784 | 12 | 0 | **16,772** (10,371 / 6,387 / 14) | 16,772 |

These two pages now load their cast data from `Nillows/hm64-data-1` too, as every tool page does, and need the internet to start.

### The snowy files at the lab's standard (v32.64)
The ten snowy files are now one recording each at the lab's standard, like the rainy (v32.61), the sunny ranch-open (v32.62)
and the sunny winter files (v32.63): **every** dog line (7,823 in the ten files; before: the lines of 99% of mornings),
every cast frame from 0.1 to 120 s after READY cast on its own dog line (80 s before) and followed to 90 / 140 / 180 s;
28,139,331 casts by the lab's simulator, 1 in 25 (1 in 100 for the casts added in December) cast again on the emulator with no
difference. A Power Nut counts only if it holds from every camera grid of the winter pier end (six) and bites before the dog
first leaves the grid. 600 mornings per table were then played on the emulator against the finished tables: no bite came
otherwise than the table says, and every one of the 2,088 Power Nuts the tables promised on the Nut mornings was caught.

Snow keeps giving Power Nuts as long as you wait: the casts at 80–120 s hold about as many Nut frames as those at 40–80 s
(the third and second number of each row), where a sunny morning has next to none after 80 s. So the snowy tables now
have about twice the Power Nut cast frames they had.

One rule is stricter than before: a dog that walks off the camera's grid and comes back counts as gone from its first exit
(after it, what the dog does depends on its exact spot in its tile). The earlier tables took such a dog's later exit.

| ❄ snowy file | dog lines | cast frames 0.1–120 s | recorded Power Nut cast frames | fish: the dog's grid differs by spot | fish: the dog too close to Jack for the check | fish: after the dog left | **Power Nut cast frames** (casts at 0–40 / 40–80 / 80–120 s) | v32.63 (casts to 80 s, 99% of mornings) |
|---|---:|---:|---:|---:|---:|---:|---|---|
| no horse | 398 | 1,431,606 | 133,492 | 18,952 | 1,036 | 1,487 | **112,017** (30,286 / 40,754 / 40,977) | 55,172 of 738,276 |
| horse | 474 | 1,704,978 | 159,480 | 16,604 | 909 | 906 | **141,061** (36,960 / 51,568 / 52,533) | 71,756 of 922,845 |
| horse, walking baby | 550 | 1,978,350 | 184,998 | 18,700 | 1,455 | 1,422 | **163,421** (42,658 / 59,527 / 61,236) | 87,463 of 1,128,987 |
| horse, crawling baby | 949 | 3,413,553 | 321,203 | 28,923 | 2,030 | 3,712 | **286,538** (75,146 / 105,314 / 106,078) | 153,049 of 1,929,585 |
| horse, lying baby (under 50) | 851 | 3,061,047 | 288,610 | 24,890 | 1,909 | 3,531 | **258,280** (67,118 / 95,196 / 95,966) | 121,278 of 1,526,889 |
| horse, lying baby (200 +) | 889 | 3,197,733 | 301,468 | 26,908 | 1,847 | 3,459 | **269,254** (70,118 / 98,886 / 100,250) | 131,158 of 1,646,739 |
| no horse, walking baby | 645 | 2,320,065 | 216,635 | 27,958 | 1,560 | 2,497 | **184,620** (48,694 / 67,247 / 68,679) | 92,967 of 1,239,249 |
| no horse, crawling baby | 1,194 | 4,294,818 | 405,289 | 50,582 | 3,273 | 5,412 | **346,022** (93,194 / 127,217 / 125,611) | 182,104 of 2,370,633 |
| no horse, lying baby (under 50) | 890 | 3,201,330 | 301,072 | 37,581 | 2,390 | 4,535 | **256,566** (68,466 / 94,539 / 93,561) | 129,514 of 1,689,885 |
| no horse, lying baby (200 +) | 983 | 3,535,851 | 332,615 | 42,485 | 2,769 | 5,576 | **281,785** (75,521 / 104,011 / 102,253) | 138,026 of 1,802,544 |

The cast tables come from six GitHub Pages sites now (`Nillows/hm64-snow-1` to `-6`; 36–108 MB for the bites of a
file when its page opens). One file's bites are over the 100 MiB GitHub takes for a single file, so they are stored in two
pieces that the page joins and then checks as one file. The Lucky Timer's and the Casting tables' odds are worked out in
the page from these tables, so they changed with them; the earlier section's "Any" column is the earlier tables'.

### The sunny winter files at the lab's standard (v32.63)
The ten sunny winter files are now one recording each at the lab's standard, like the rainy (v32.61) and the sunny ranch-open
files (v32.62): every dog line, every cast frame from 0.1 to 120 s after READY cast on its own dog line (80 s before) and
followed to 90 / 140 / 180 s; 5,852,319 casts by the lab's simulator, 1 in 25 cast again on the emulator with no difference;
a Power Nut counts only if it holds from every camera grid of the pier end (six on a sunny morning) and bites before the dog
leaves the grid. 600 mornings per table were played on the emulator against the finished tables.

Nothing had to be corrected here: in winter no animal is out on the ranch, and the new dog-watches found exactly the dog
lines of the earlier tables, each as often as before. What changes is small: the casts at 80–120 s (the third number of
each row) and the Power Nut frames that do not hold from every camera grid (fish now; these tables did not have that check).

| file | dog lines | cast frames 0.1–120 s | recorded Power Nut cast frames | fish: the dog's grid differs by spot | **Power Nut cast frames** (casts at 0–40 / 40–80 / 80–120 s) | v32.62 (casts to 80 s) |
|---|---|---|---|---|---|---|
| ☀ winter, no horse | 62 | 223,014 | 8,033 | 0 | **8,033** (5,045 / 2,961 / 27) | 7,998 |
| ☀ winter, horse | 82 | 294,954 | 10,946 | 4 | **10,942** (6,911 / 3,998 / 33) | 10,904 |
| ☀ winter, married, no horse + walking baby | 119 | 428,043 | 17,525 | 24 | **17,501** (11,108 / 6,360 / 33) | 17,479 |
| ☀ winter, married + horse + walking baby | 119 | 428,043 | 17,349 | 29 | **17,320** (11,355 / 5,930 / 35) | 17,301 |
| ☀ winter, married + horse + lying baby, affection 200 + | 180 | 647,460 | 23,122 | 12 | **23,110** (14,541 / 8,551 / 18) | 23,131 |
| ☀ winter, married, no horse + lying baby, affection 200 + | 185 | 665,445 | 23,847 | 25 | **23,822** (15,176 / 8,630 / 16) | 23,863 |
| ☀ winter, married + horse + lying baby, affection under 50 | 198 | 712,206 | 25,524 | 16 | **25,508** (16,249 / 9,245 / 14) | 25,541 |
| ☀ winter, married, no horse + lying baby, affection under 50 | 230 | 827,310 | 29,915 | 34 | **29,881** (19,094 / 10,759 / 28) | 29,924 |
| ☀ winter, married + horse + crawling baby | 213 | 766,161 | 28,079 | 5 | **28,074** (18,050 / 9,988 / 36) | 28,082 |
| ☀ winter, married, no horse + crawling baby | 239 | 859,683 | 30,318 | 12 | **30,306** (19,375 / 10,893 / 38) | 30,326 |

These pages now load their cast data from `Nillows/hm64-data-1` too, and need the internet to start.

### The sunny ranch-open files at the lab's standard (v32.62)
On a sunny spring–autumn morning with the ranch open (you own the horse, or spring of year 1 is over), a few animals are out
on the ranch as Jack passes. The lab's line matching did not read them, so its dog-watch treated some mornings as one although
a ranch animal was at another point of its animation, and their random numbers part from there. An audit that replayed every
route alone (2026-12-13) found this on all ten such tables and on no other. Since v32.62 the ten are one recording each, made
at the lab's standard with every animal that is out on the ranch in the line matching (zigzag-4f4):

- **every dog line** of the file, and **every cast frame from 0.1 to 120 s** after READY cast on its own dog line (80 s
  before on eight of the ten), followed to 90 / 140 / 180 s; 6,658,047 casts by the lab's simulator, 1 in 25 cast again on the
  emulator with no difference;
- **a Power Nut counts only if it holds from every camera grid of the pier end** (six on a sunny morning; simulated) and
  bites before the dog leaves the grid (the horse file: on either recorded dog spot);
- the same audit on the new dog-watches: 0 wrongly joined mornings; and 600 mornings per table played on the emulator against
  the finished tables (6,000): no difference, all 2,000 table Nuts of the Nut mornings caught.

| file | dog lines | cast frames 0.1–120 s | recorded Power Nut cast frames | fish: the dog's grid differs by spot | fish: after the dog left | **Power Nut cast frames** (casts at 0–40 / 40–80 / 80–120 s) | v32.61 | mornings that were on another dog line |
|---|---|---|---|---|---|---|---|---|
| ☀ no horse, after spring of year 1 | 146 | 525,162 | 20,490 | 28 | 0 | **20,462** (13,045 / 7,371 / 46) | 20,430 | 0.55% |
| ☀ horse (married + horse too) | 170 | 611,490 | 24,254 | 29 | 38 | **24,187** (15,284 / 8,855 / 48) | 24,075 | 0.53% |
| ☀ married + horse + walking baby | 79 | 284,163 | 11,118 | 9 | 0 | **11,109** (6,831 / 4,249 / 29) | 11,177 | 9.72% |
| ☀ married, no horse + walking baby | 106 | 381,282 | 15,048 | 12 | 0 | **15,036** (9,736 / 5,265 / 35) | 14,999 | 1.97% |
| ☀ married + horse + lying baby, affection 200 + | 202 | 726,594 | 28,190 | 19 | 0 | **28,171** (18,675 / 9,470 / 26) | 25,822 | 0.69% |
| ☀ married, no horse + lying baby, affection under 50 | 202 | 726,594 | 26,632 | 20 | 0 | **26,612** (17,546 / 9,038 / 28) | 26,637 | 4.39% |
| ☀ married, no horse + lying baby, affection 200 + | 221 | 794,937 | 29,108 | 35 | 0 | **29,073** (18,996 / 10,045 / 32) | 29,106 | 3.05% |
| ☀ married + horse + lying baby, affection under 50 | 226 | 812,922 | 30,492 | 19 | 0 | **30,473** (20,125 / 10,322 / 26) | 30,480 | 2.47% |
| ☀ married, no horse + crawling baby | 230 | 827,310 | 29,559 | 10 | 0 | **29,549** (19,483 / 10,031 / 35) | 29,572 | 0.28% |
| ☀ married + horse + crawling baby | 269 | 967,593 | 33,791 | 4 | 0 | **33,787** (22,313 / 11,434 / 40) | 33,846 | 0.19% |

The last column is how much of each file's mornings the earlier tables showed with another line's dog and bites. One table
also gained dog lines: married + horse + lying baby, affection 200 + has 202 (183 before); the 19 new ones carry 0.15% of
its mornings and had no table. Casting past 80 s adds very few Power Nuts on a sunny morning, as the third number of each
row shows. These pages now load their cast data like the snowy and rainy ones, from `Nillows/hm64-data-1`, and need the
internet to start.

### The rainy files at the lab's standard (v32.61)
Until v32.60 the rainy tables were put together from several lab runs: casts shared between dog lines wherever a short
fingerprint of the game's state matched, Nut checks cast from the middle and the south of the pier end, and dog lines made
before the lab's line matching read the falling rain drops' timers. Since v32.61 every rainy file is one recording made
the same way, the lab's standard for every game file from now on:

- **every dog line** of the file (none left out as too rare), found with the rain drops' timers in the line matching
  (two mornings are one dog line only if every drop is at the same point of its animation);
- **every cast frame from 0.1 to 120 s after READY, cast on its own dog line**: no cast is borrowed from another line or
  from another frame. A cast in the first 40 s is followed to 90 s after READY, a cast at 40–80 s to 140 s, a cast at
  80–120 s to 180 s;
- the casts are run by the lab's **simulator** of the game's beach, and 1 cast in 25 is run again on the emulator:
  137,578 such pairs on the seven rainy recordings, none different (3,507,075 casts in all);
- a Power Nut counts only if it holds from **all three camera grids** of the rainy pier end (north, middle, south: the
  simulator follows the dog's place on each grid for every cast frame with a recorded Power Nut) and bites **before the dog
  leaves the grid** (no horse and horse: on either of the two dog spots the lab recorded, the single file's and the married
  file's, as since v32.42).

| ☂ file | dog lines | cast frames 0.1–120 s | with a recorded Power Nut (bites 1–6) | fish from another grid / dog too close to Jack | after the dog left | **Power Nut cast frames** | v32.60 |
|---|---:|---:|---:|---:|---:|---:|---:|
| no horse (and married, no horse) | 99 | 356,103 | 16,553 | 3,066 / 28 | 418 | **13,041** | 12,557 |
| horse (and married + horse) | 68 | 244,596 | 10,904 | 1,632 / 8 | 303 | **8,961** | 8,728 |
| married, no horse, walking baby | 91 | 327,327 | 15,340 | 2,866 / 26 | 146 | **12,302** | 12,335 |
| married + horse, walking baby | 105 | 377,685 | 16,977 | 2,225 / 26 | 154 | **14,572** | 14,595 |
| married + horse, lying baby | 157 | 564,729 | 24,510 | 3,199 / 80 | 308 | **20,923** | 20,999 |
| married + horse, crawling baby | 188 | 676,236 | 29,503 | 3,721 / 74 | 255 | **25,453** | 24,952 |
| married, no horse, crawling baby | 267 | 960,399 | 44,521 | 8,349 / 304 | 609 | **35,259** | 34,511 |

The married files without a baby use their single file's table, as before. What changed against v32.60, cast frame by cast
frame (the first six bites of each): most cells are the same or one table simply follows the cast longer than the other;
the cells where a bite itself differs are few — per file, with in brackets how many of them the lab had also run on the
emulator (every one of those came out as the new table says): no horse (and married, no horse) 179 (9); horse (and married + horse) 115 (4); married, no horse, walking baby 190 (8); married + horse, walking baby 220 (12); married + horse, lying baby 258 (11); married + horse, crawling baby 357 (19); married, no horse, crawling baby 562 (29). On rainy no horse 76 mornings (0.9%)
had also been put on a neighbouring dog line, which the new dog lines put right.

Checks: for each of the seven recordings, 400 random mornings and 200 mornings on the table's Power Nut frames played on
the emulator from the save to the cast and held, against the new table: no failure, every one of the
1,425 Power Nut bites of the Nut mornings caught. The rainy pages now load their cast data
the way the snowy pages do (one file for the bites, the dog after the cast line by line as the Lucky Timer needs it),
132 MB for the seven recordings. The example casts quoted in the rainy sections above are from the tables of
their version; the pages always show the current tables.

### Which tables are corrected (the dog-watch fix of 2026-11-28)
On 2026-11-28 the lab found that its dog-watch joined some routes whose futures differ (the morning's spawn variants on
sunny mornings with the ranch open, the falling rain drops on rainy ones) and fixed it (zigzag-4f2). The dog lines and the
casts were always right; what the old join puts off is **how often each dog line comes up** (on the sunny horse file by
47% of the plays: v32.40, above). Each page says so
in its needs list until its re-run is in:

| file | tables | corrected by |
|---|---|---|
| ☀ no horse, ☀ married, no horse | not affected (spring of year 1 without the horse: no spawn variants on the route) | – |
| ☀ horse | **corrected** (v32.40: the re-run casts-fix-horse, 2026-12-01). Re-made at the lab's standard with the ranch's animals in the line matching (v32.62). | – |
| ☀ married + horse | **corrected** (v32.40: the single horse file's corrected tables; it draws the same numbers on every frame). Re-made at the lab's standard with the ranch's animals in the line matching (v32.62). | – |
| ☀ married + horse + walking / crawling baby | **corrected** (recorded 2026-11-28/29 with the fix). Re-made at the lab's standard with the ranch's animals in the line matching (v32.62). | – |
| ☀ married + horse + lying baby (under 50, 200 +); ☀ married, no horse + walking / crawling baby | **corrected** (recorded 2026-11-29/30 with the fix). Re-made at the lab's standard with the ranch's animals in the line matching (v32.62). | – |
| ☀ married, no horse + lying baby (under 50, 200 +); ☀ no horse, after spring of year 1 (v32.40) | **corrected** (recorded 2026-11-29 to 12-01 with the fix). Re-made at the lab's standard with the ranch's animals in the line matching (v32.62). | – |
| ☂ no horse | **corrected**, and re-made at the lab's standard (v32.61: recorded 2026-12-13 to 12-16, rain drops' timers in the line matching) | – |
| ☂ horse | **corrected**, and re-made at the lab's standard (v32.61) | – |
| ☂ married, no horse | **corrected** (v32.61: the single no-horse file's table at the lab's standard; the same numbers on every frame until its dog leaves the grid) | – |
| ☂ married + horse | **corrected** (v32.61: the single horse file's table at the lab's standard; the same, until its dog leaves the grid) | – |
| ☂ married + horse + walking / crawling / lying baby; ☂ married, no horse + walking / crawling baby | **corrected**, and re-made at the lab's standard (v32.61) | – |
| ☀ winter, no horse; ☀ winter, horse (v32.46); ☀ winter, horse + walking baby (v32.47); ☀ winter, horse + crawling baby (v32.48); ☀ winter, horse + lying baby, affection under 50 (v32.49); ☀ winter, horse + lying baby 200 +, no horse + walking / crawling / lying < 50 baby (v32.50); ☀ winter, no horse + lying baby 200 + (v32.54) | **corrected** (recorded 2026-12-04 to 07 with the fix) | – |
| ❄ no horse; ❄ horse (v32.55); ❄ horse + walking baby; ❄ horse + crawling baby (v32.56); ❄ horse + lying baby, affection under 50 (v32.57); ❄ no horse + crawling baby, ❄ no horse + lying baby, affection under 50, ❄ horse + lying baby, affection 200 + (v32.58); ❄ no horse + lying baby, affection 200 + (v32.59); ❄ no horse + walking baby (v32.60) | **corrected** (recorded 2026-12-08/09 with the snow fix zigzag-4f3) | – |

Every file collected from now on is recorded with the fix. (site.json keeps the same list per set, key `tables`.)

## How it works: a leaf in a forest
The tool has to find one moment to press B among billions of possible game states. The easiest way to see how is a picture:
a forest. Every picture below is drawn from the lab's own records ([how they are made](#how-the-pictures-are-made)).

**The forest.** Every random thing in the game (the dog's next move, when a fish bites, what it is) comes from one number,
the random number generator. Each time anything asks for a random number, that number steps to a new value, one of about
4.3 billion (−2,147,483,648 to +2,147,483,647). Picture all its possible histories as a forest: as wide as all those values
and as tall as the game has been running. The cast that lands the Power Nut is one leaf on one low branch of one tree.

![A leaf in a forest](media/forest_1_canopy.svg)

**Why not search down from the leaf?** You could start at the leaf and follow its branch down to its trunk. But at every
fork it could have come either way, so you end with a handful of possible trunks and how likely each is: odds, not an
answer. The picture is a real case: the most common dog line of Sunny → Horse (L1), traced back through every play the
lab made, comes from all 7 menu timings (2%, 13%, 18%, 24%, 34%, 6%, 3%).

![Searching down from the leaf](media/forest_2_backwards.svg)

**Why branches merge.** 1 + 2 = 3 and 2 + 1 = 3: different ways in, one answer, and once you have the 3 you can forget how
it was written. In the game the answer is a pair: the random number's value and the dog's state (where it is and what it
is doing). There are only so many pairs, so sooner or later two different routes land on exactly the same one, and from
there everything is the same (the lab checks it: casts from different routes of one dog line catch the same thing). The
one thing that can still differ is *when* each route got there. That is why a dog line comes in at several timings, and
why the search runs from the bottom up: going up, every merge removes branches; going down, every fork adds them. The
picture shows real merges on Sunny → Horse: plays with menus 0, 3 and 5 frames late all become L1, joining its path at
+14, +19 and +33 frames (the most common moment for each).

![Why branches merge](media/forest_2b_merge.svg)

**So the tool grows the forest from the bottom up.** Switching the N64 on sets the number to 0 on every console: one seed
for every forest. The title screen and the menus draw 499 numbers by the time the house loads on the fastest menus, and
one more for each frame you are late. The tables cover menus 0 to 6 game frames late, so the trunk splits into a crown of
just **7 main branches** (the house loads at draw 499 to 505). Slower menus grow 9 more branches that the tables leave
out, and that is what keeps the forest small enough to grow completely. On a sunny morning two of the 7 can be told apart
by eye: menus 5 or 6 frames late put **two sparrows by the farm door** ([3.2](#32-sparrows-at-the-door)), and those two
branches have their own table. No sparrows come out in the rain, so the rainy tables keep all 7 together.

![One seed, a crown of 7](media/forest_3_crown7.svg)

**Sunlight: how fast a screen draws numbers.** Every screen draws random numbers at a rate of its own, even when nothing
special is happening. That rate is the forest's sunlight (nothing to do with the game's weather). Count the numbers drawn
against the clock and you get a straight line on a slope: the steeper the slope, the more sunlight. On a sunny morning the
slope is gentle and almost the same everywhere, about one number per game frame, the game's own clock; the horse file
draws a few more (2 on the farm, 4 at the crossroads, 4 on the ranch) although the horse never comes on screen. A *rainy*
morning is the steep one: outdoors the rain draws 13 to 19 numbers a frame, about 400 to 565 a second, so READY comes at
draw 10,593 instead of 1,259. The walk and the clock are the same; the ground under them is not. That is why every game
file needs its own tables.

The slope is also what lets plays be joined. While you travel, you choose how long you stand on each slope (every turn,
wait and cut), so two plays can drift apart. On the pier the slope is steady, and two plays that stand on the same line
are the same play at different times: the panel on the right shows two real ones, 14 game frames apart.

![Sunlight: each screen's draw rate as a slope](media/forest_4_sunlight.svg)

**Three crowns on each branch.** Nobody walks frame-perfect, so the tables also cover a little slack after the menus: the
turns in the house (up to 4 game frames), the turn at the crossroads (up to 3) and the beach (your first step, up to 15;
the first cut, 1; the cut onto the pier, an 11-frame window). That is 34 game frames, about 1.1 s, over three places.
Each of the 7 branches forks again at each place, and branches from different crowns grow into each other: counted over
all 7 there are 19 farm, 54 ranch and 50 beach states, not 33 / 116 / 114.

![Each branch splits three more times](media/forest_5_three_crowns.svg)

**The pier: same ground, different time.** From the moment the dog wakes (Jack at the bottom of the back wall) nothing Jack
does touches the random numbers any more. The slope is as steady as it gets: exactly one number per game frame, plus the
draws the dog makes, and those are decided by the dog's own state. So from then until you cast, a branch is fully
described by two things: the random number's value **x** and the dog's state **y** (where it is, what it is doing, the
timer on what it is doing). The next frame's x and y follow from this frame's, and so on: a pair has exactly one future.
Two plays that show the same pair are the same branch, and a play that reaches that pair a few frames later is the same
branch, later.

Written as **key : value** (the random number : the dog), real pairs from Sunny → Horse look like this (in every one the
dog still stands where it was left):

```
  569421077: standing, facing 0, timer 2    L1 as Jack stops (draw 1,253)
  -76265430: standing, facing 0, timer 1    L1 1 frame later (draw 1,254: the clock)
 -117721573: standing, facing 0, timer 0    L1 2 frames later (draw 1,255)
 -169427722: standing, facing 0, timer 10   L1 3 frames later (draw 1,258: the clock + 2 for the dog's choice)
 -117721573: barking, facing 0, timer 2     L2 as Jack stops (draw 1,255)
  297534865: digging, facing 0, timer 10    L3 as Jack stops (draw 1,257)
```

Two rows share the key -117721573 but not the value: L1 two frames after it stops, with the dog standing, and L2 as it
stops, with the dog barking. Those are two different branches. It takes the key and the value together to make a branch.

The picture shows two real plays of L1 on Sunny → Horse. A cut onto the pier early and stopped with x = 569,421,077
(draw 1,253 since power-on). B came by a different route and stopped 14 frames later, at draw 1,271. Fourteen frames
before it stopped, while Jack was still walking along the pier, B passed through exactly A's pair (the first row above),
and from there the two are one branch.

![One future, once the slope is steady](media/forest_6b_one_future.svg)

On a rainy morning the ground never quite settles: raindrops keep drawing numbers as they start and stop, so the rain is
a third part of the pair. At READY that changed nothing the lab could find (casts re-made from other plays of the same
line gave the same bites every time: 178 checks on the horse file, 223 without). After a cast, though, two runs can meet
on the same key and value with different rain and part again. That happened at about 1 in 65 of the bite states the rainy
runs saw more than once (none on the sunny runs), so since v32.18 the cast pack compares the whole recorded future of
every bite and keeps those apart: every one of the 325,948 rainy casts it was built from reads back exactly.

**Group the branches by shape.** This is why so few branches are left. On Sunny → Horse the lab's 280,387,008 ways to play
the route merge into 35,200 different plays on the beach and 1,952 different arrivals at READY, and most of those are
**the same branch, started a few frames later**: the same dog doing the same things. Keep one of each and 1,952 arrivals
become **156 dog lines** (92% of the arrivals were copies). Fold in the lines that become the same dog after a few
seconds (sister lines) and a normal morning has **21 shapes** to tell apart, a sparrow morning 16. Your N64 is on one of
these branches too, perhaps a few frames higher or lower than the tables' copy: that is what the tuner below is for.

![Group the branches by shape](media/forest_6_pier.svg)

**The leaves: only a cast grows them.** The branch you watch before you cast has no leaves. Casting bends it: the line in
the water draws random numbers of its own, and the branch that grows from that bend decides when a fish bites and what it
is. So you do not cast *at* a leaf. You cast at the moment that grows one, like an interception.

The picture shows it on L1 of Sunny → No horse, with two real casts one game frame apart. In all three rows the branch is
the same up to 16.23 s. With no cast it never grows a leaf. A cast at 16.23 s bends it into a branch whose first bite, at
37.9 s, is **the Power Nut**. A cast one game frame later, at 16.26 s, gives a small fish at 28.4 s.

![The leaves: only a cast grows them](media/forest_7_leaves.svg)

Mark every cast moment that grows a leaf and you get the strip at the bottom of the picture, which is what the app's bars
show: **green** = the Nut on the first bite, **gold** = on the second (hold the first), **purple** = on the third (later
bites: red, orange, blue). L1 has 22 green, 43 gold and 2 purple in its first 40 s.

**Describing your dog describes your branch.** What the dog does after Jack stops is the shape of your branch, and each
move you key narrows it down. On Sunny → No horse, after the dog's first move 6 lines still have L1's shape, after two
moves 2, after four only L1.

![Describing the dog](media/forest_8_describe.svg)

**The tuner: how far along you are.** Knowing the branch is not yet knowing the moment: your N64 can be a few frames ahead
of or behind the tables' copy (each line comes in at about 10 timings). The tuner (<kbd>[</kbd> <kbd>]</kbd>, one game
frame per press) slides the app's branch until your dog turns at the very moment the card does. Because you and the
tables stand on the same ground, time is the only thing that can differ: match the dog's turns and everything after them
matches, including which cast moments grow leaves.

![The tuner](media/forest_9_tuner.svg)

**L1 across game files: two cubes.** Every game file that changes the random numbers before the pier needs tables of its
own: the weather, the horse, and later a marriage and a baby. Horse × married × baby makes a cube with 8 corners, and the
weather makes it two cubes: 16 game files in all (redrawn for v32.38, v32.39, v32.40 and v32.41). A corner with **B** but not **M** is a wife who left
with the baby: the game places neither, so it draws like the single file and uses its tables. The baby corner stands for five
babies (lying with affection under 50, 50–199 or 200 +, crawling, walking); its dots show which have tables (green ready,
orange being collected, grey later): all five, sunny and rainy, with and without the horse (sunny since v32.40, rainy since
v32.41; a lying baby with affection 50–199 draws like the married file, and in the rain the lying baby without the horse
uses the horse file's tables).
Each corner shows its L1 (the most common dog line). Being married does not move it: on all four married files L1 is the
single file's L1, every move of the dog and every leaf in the first 40 s, at the same moment and with the same share of the
plays (14% sunny and 8% sunny with the horse since its tables were corrected in v32.40, 5% rainy). Sunny with and without the horse share the **same L1 branch**: every move of the dog and every leaf, 3 game frames
earlier on the horse file. Rainy with and without the horse share one L1 too, and **at the same moment**, because the
rain swallows the horse's two extra numbers on the farm. Each raindrop that is not falling rolls the dice every frame (one
in five starts it) and a drop that starts rolls twice more for where it lands, so the rain reads the numbers in chunks of
changing size, and two runs that are two numbers apart soon fall into step. It is the Kruskal count card trick, where two
people counting through one deck from different starting cards end up on the same card. It happens on most paths, not
all: about 85% of the rainy horse file's plays end on a dog line the no-horse file also has, at the same moment, 7% on one
a few frames apart and the rest elsewhere, so each rainy file still has its own tables. Rain also spreads the plays over
more lines: the rainy L1 holds only 5% of them (sunny: 8–14%), 20 lines hold half and 50–51 hold 90%. In the hub you still
just tick what is true of your file.

![L1 across game files: two cubes](media/forest_10_cubes.svg)

**The cubes' fingerprints, frame by frame** (v32.38; on the site's How it works page you click a corner's picture, and every corner of a cube opens the same picture with its own line picked): ☀ [the sunny cube](https://nillows.github.io/HM64-RNG-Manipulations/fingerprints.html#w=sunny&c=nh-closed.single,nh-closed.married,nh-open.left-baby,nh-open.baby,horse.single,horse.married,horse.left-baby,horse.baby&b=all&s=far) · ☂ [the rainy cube](https://nillows.github.io/HM64-RNG-Manipulations/fingerprints.html#w=rainy&c=nh.single,nh.married,nh.left-baby,nh.baby,horse.single,horse.married,horse.left-baby,horse.baby&b=all&s=far). All eight corners are on one picture, every baby too, so you see where they share a line, where they part and where they meet again; click a line for what it is.

<a id="how-the-pictures-are-made"></a>The pictures before the cubes are drawn from one run, Sunny → Horse of 2026-11-23, made before
the dog-watch's join was fixed: they show how a run works, and their counts are that run's. The horse file's tables since v32.40
come from the corrected run (L1 8% instead of 11%); the cubes show the tables in use.

**How the pictures are made.** `tools/forest_facts.py` reads the lab's runs into one
facts file and `tools/forest_svg.py` draws every picture from it, so when new tables come in (married with the horse and a baby next) the
same two commands redraw them with the new numbers (v32.29: `forest_facts.py --update … --routes` turns a
collected game file into a filled corner).

---

## The tick boxes: each game file's fingerprint
The hub asks what is true of your game file. Each tick box stands for something in the save that *might* change which
random numbers the route draws before you cast. If it does, the file needs tables of its own; if it does not, it can use
another file's. To tell which is which, the lab made the game files itself: its save generator grows every combination
from two real saves (no horse / horse) and lets the game save each one at bedtime, the way you would. Then it played every
file down the same route from power-on and wrote down where the random number stood after every frame, until 170 s after
READY: 68 game files, and each of the 34 sunny ones a second time with the sparrows at the door (v32.31).

**Sunlight and fingerprints.** *Sunlight* is how many random numbers a screen draws by itself ([the forest](#how-it-works-a-leaf-in-a-forest)).
Count them screen by screen and every file has a **fingerprint**: a row of numbers, one per screen, and where the random
number stands when Jack reaches the end of the pier (READY). A few rows (the [fingerprints page](https://nillows.github.io/HM64-RNG-Manipulations/fingerprints.html) has all of them):

| game file | house | farm | crossroads | ranch | beach to READY | at READY | the next 170 s |
|---|---:|---:|---:|---:|---:|---:|---:|
| ☀ no horse, spring of year 1 (the **base**: today's Sunny → No horse) | 206 | 133 | 118 | 115 | 189 | 1,259 | 5,972 |
| ☀ the base with sparrows at the door | 206 | **145** | 118 | 115 | 189 | 1,271 | 5,994 |
| ☀ no horse, after spring of year 1 (ranch open) | 206 | 133 | 118 | **123** | 191 | 1,269 | 5,794 |
| ☀ horse | 206 | **135** | 118 | **123** | 189 | 1,269 | 5,832 |
| ☀ horse, sparrows at the door | 206 | **145** | 118 | **129** | 189 | 1,285 | 5,968 |
| ☀ no horse, ranch open, sparrows at the door | 206 | **145** | 118 | **129** | 189 | 1,285 | 5,968 |
| ☀ no horse, lying baby, affection under 50 | **400** | 137 | 118 | 123 | 185 | 1,461 | 5,930 |
| ☀ no horse, crawling baby | **522** | 129 | 118 | 125 | 183 | 1,575 | 5,934 |
| ☀ no horse, walking baby | **230** | 133 | 118 | 125 | 183 | 1,287 | 6,004 |
| ☔ no horse or horse | 206 | **2,317** | **2,206** | **2,155** | **3,211** | 10,593 | 94,996 |

Each number is counted on the screen that is loaded when it is drawn. Two files are **one table** only if their random
number is equal on *every* frame. Equal rows are not enough: ranch open and the horse both reach READY at 1,269, but they
part again on the beach. And unequal rows can still end as one line: the last two sunny rows above part on the farm and
are equal again 1.2 s later, for good.

**The tick boxes, one by one.** What each one is in the game (from the game's code), what it does on the route, and what
it means for the tables:

| tick box | in the game | on the route | tables |
|---|---|---|---|
| **Weather: Rainy** (on the hub; a tick box until v32.45) | the weather | From the farm on, raindrops fall on every outdoor screen. Every drop that is not falling rolls the dice each frame (one in five starts it, and a drop that starts rolls twice more for where it lands): about 17× the sunlight, 23 → 397 numbers a second on the farm. The house is indoors: the same in sun and rain. | Its own tables. |
| **I own the horse** (on the hub) | the pony on the farm | Sunny: 2 more on the farm, and the ranch is open (8 more as it loads). Rain: the pony's numbers are swallowed by the rain; the two lines meet again 3.3 s after the farm loads. | Its own tables (sunny). Rainy too: the two lines meet on most route timings, not all (8 of 9). |
| **Spring of year 1** (on the hub, for files without the horse) | from spring day 3 of year 1, with no horse, the horse offer waits at the ranch | The ranch's people and animals are not set up: 8 fewer numbers as the ranch loads. | The Sunny → No horse pages are this file. After spring of year 1 (ranch open) it needs the ranch-open tables: Sunny → No horse, after spring of year 1 (v32.40). |
| **Married** (on the hub) | a wife | None. Every wife stands still in the house until 8:00 and draws nothing. | The single file's tables, if the dog lies on the same 32 × 32 tile (see [Married, no horse](#married-no-horse-v3229)). |
| **Wife left** (on the hub) | she left with the baby | None: the game places neither wife nor baby. | The single file's tables (the hub opens them). |
| **Baby: lying, crawling, walking** (on the hub: its age) | under 30 days / 30–119 / 120 + | Draws from its first frame in the house: lying +190 or +194, crawling +316, walking +24 numbers there. Downstream every screen shifts by a few. | Its own tables per age: sunny all ready (v32.40), rainy being collected. In the rain, the same baby with and without the horse meet again before READY. |
| **Baby's affection** (on the hub, with the age: lying baby only) | under 50 / 50–199 / 200 + | Read only by a lying baby, once per animation: under 50 and 200 + roll one number each time, 50–199 rolls none. | 50–199 = no baby. Under 50 and 200 + part 4.8 s into the house: their own tables when sunny; in the rain they meet again before READY. |
| **Sparrows at the door** (on the page, sunny) | the morning's sparrow roll (menus 5–6 frames late) | The pair by the farm door draws on the farm: +12 without the horse, +10 with it (both land on 145). Where the ranch is open (the horse, or no horse after spring of year 1) it also adds 6 on the ranch. | Its own table (on every sunny page). With the door pair, a file without the horse after spring of year 1 meets the horse's line for good, 2.9 s after the farm loads (one route timing so far). |
| **Winter** (on the hub, v32.46; for a sunny morning) | the season | No sparrows come to the farm and the ranch's animals stay in the barn: the farm and the ranch draw other numbers than on any other sunny morning. | Its own tables: one per file over menus 0–6 frames late (no sparrows), as rain. No horse and horse ready (v32.46), horse + walking baby (v32.47), horse + crawling baby (v32.48), horse + lying baby with affection under 50 (v32.49), horse + lying baby with affection 200 + and the walking, crawling and lying (affection under 50) babies without the horse (v32.50), the lying baby with affection 200 + without the horse (v32.54): every sunny winter file. |
| **Weather: Snowy** (on the hub, v32.46) | snow, which falls only in winter | The falling snowflakes draw random numbers on every outdoor screen: about 96 a second at the pier (a sunny morning about 34, the rain about 559). | Its own tables: no horse, horse ready (v32.55, [Snowy mornings](#snowy-mornings-v3255)), horse + walking baby and horse + crawling baby (v32.56), horse + lying baby, affection under 50 (v32.57), no horse + crawling baby, no horse + lying baby (affection under 50) and horse + lying baby (affection 200 +) (v32.58), no horse + lying baby (affection 200 +) (v32.59), no horse + walking baby (v32.60): every snowy file. |
| the season (no box but Winter) | spring, summer, autumn | Nothing, except spring of year 1 without a horse (above). | Winter: the Winter box (above). |

### Melody and counterpoint: the fingerprints page (v32.31)
[![The route's fingerprints: melody and counterpoint. Sunny above, rainy below; click to open the page](media/fingerprints_preview.png)](https://nillows.github.io/HM64-RNG-Manipulations/fingerprints.html)

<sub><b>Click the picture</b> to open the <a href="https://nillows.github.io/HM64-RNG-Manipulations/fingerprints.html">fingerprints page</a>
(<code>fingerprints.html</code>): every layer, 30 frames a second; point at a frame for every line's step, click a line
or a meeting point for the details.</sub>

Think of the route as a piece of music. The plain file (no horse, single, spring of year 1) is the **melody**, drawn as
the flat gold line. Every tick box is a **counterpoint** played against it: a second voice that walks the same sequence of
random numbers at its own pace. The height of a line is the interval to the melody: how many numbers it is ahead (above)
or behind (below) at that frame, on a symmetric-log scale. Lines that stand on the same step of the sequence get the same
next number, and only they touch: that is **consonance**, and the page draws them as one branch (thicker for more files,
gold while the melody is in it). The frame one of them draws a number the other does not, the branch splits: **dissonance**.
A green ring is where two lines meet for good (equal on every frame to 170 s after READY, so the dog does the same from
there on); a small dot is a passing touch (the same step for a moment, but what draws numbers differs, so they part again;
gold when one of the two is the melody).

The page lays every combination on top of each other, as layers you switch on and off (v32.33: one bar of settings
above the picture, the picture on the left, a panel on the right with two tabs, **Lines** and **Details**):

- **The bar:** **sunny / rainy** (the two cubes), the **sparrows** (the far pair, at the door, or both; sunny only), the
  **baby's age and mood** (lying with affection under 50, 50–199 or 200 +, crawling, walking, or all five) and which line is
  the melody.
- **The grid is the hub's tick boxes** (the Lines tab). Columns: no horse in spring of year 1 (ranch closed), no horse
  later (ranch open), horse; in the rain there is no ranch split, so two columns. Rows: single, married, wife left,
  married + a baby, wife left + a baby. Presets: the cube's corners, one column, everything, only the melody. Under the
  grid, the lines on the picture (click a name to open that line).
- **Each box shows its tables:** ready (on the hub), being collected, or later. A dashed chip means the file draws like
  another one on every frame and would use its tables; a dotted chip means it meets another file's line for good before
  READY (on the lab's route timing).
- **Any line can be the melody** (the menu in the bar), so you can measure the horse against ranch open, or one baby
  against another.
- **Zoom** with the wheel or the buttons (house, farm, …, the bite window). Zoomed in, every frame that draws a number gets
  a dot. **Point at a frame** for each line's step in the sequence and its interval to the melody.
- **Click a line** (v32.32; v32.33: in the Details tab on the right) for that line at that frame: its name (every layer
  that draws like it, and its game files), where it is (the screen, how long Jack has been on it, its step in the sequence
  and its interval to the melody) and what is drawing numbers there. The game's clock draws one number every game update
  (30 a second, `mainLoop.c`): that is the sunlight every screen starts from. Everything else on the screen comes on top,
  counted for that frame, the last second and the whole screen, next to the plain file. Below that, what draws numbers on
  that screen for that file, from the game's code: the baby and its affection in the house, the wife (nothing), the
  sparrows and the pony on the farm, the drops in the rain, the ranch open or closed, the dog on the beach. **←** **→** move
  the frame (Shift: 10), Esc clears it, and the address keeps it, so a link opens on the same line and frame. **Compare
  with** opens the line against any other line shown.
- **Click where two lines meet** (v32.33): a white diamond (where they part), a small dot (a touch) or a green ring (where
  they meet for good). The Details tab shows the two lines, where they part and whether they ever meet for good (frame,
  VI, screen), the gap between them over the frames on the picture, their steps and draws frame by frame around the
  clicked one (green rows: the same step, so the same next number), and every frame on the picture where they touch.
  From a ring on: **in lockstep** — how the gap closed (the last frames it changed, and what each drew), the step they
  both stand on, and for the next frames the count both draw and the values of the game's `rand()` both get. They stay
  together because both stand on the same step and everything that draws numbers (the clock, the dog, the drops) does the
  same thing in both; a touch has the same step but not the same game, so they part again. The address keeps the pair
  (`q=<line>.<line>.<frame>`).
- **The cubes** on [How it works](https://nillows.github.io/HM64-RNG-Manipulations/how-it-works.html) open it too: click a
  corner and the page opens on that file (on a baby corner, pick the age on the page).

<img src="media/fingerprints_info.png" width="760" alt="The fingerprints page: the horse file with the sparrows at the door clicked 3.1 s into the farm; the Details tab on the right">

<sub><b>Click a line.</b> The horse file with the sparrows at the door, clicked 3.1 s after the farm loads: 145 numbers on
the farm (the plain file 133: +12), of which the clock is 125 (the farm loads for 50 frames without a game update); the
door pair and the pony draw the rest.</sub>

<img src="media/fingerprints_meet.png" width="760" alt="The fingerprints page: a ring clicked, the rainy walking-baby files with and without the horse meeting for good on the crossroads">

<sub><b>Click where two lines meet (v32.33).</b> Rainy, married + a walking baby, without and with the horse: they part on
the farm's first live frame (the pony's numbers), touch now and then as the drops roll, and meet for good on the
crossroads at frame 397: both on step 3,361, and from frame 398 on both draw the same count every frame and get the same
`rand()` values (the table), to the end of the trace.</sub>

What the layers show, on the lab's reference route:

- **Sunny lines move in parallel.** A tick box acts in a few places only: a baby in the house (from its first frame), the
  horse and the sparrows on the farm's first live frame, ranch open as the ranch loads. Between those places every sunny
  line draws exactly what the melody draws, a few numbers ahead: from the farm to READY each one differs from the melody
  on at most 14 of the 580 frames (on the crossroads, on none).
- **In the bite window they zigzag.** From READY on, each line's own numbers send the dog its own way, so the sunny lines
  draw differently on 460–700 of the 5,100 frames, cross the melody again and again for a single frame (the gold dots), and
  never meet it for good.
- **Rain is counterpoint from the farm on.** The drops roll every frame, so a rainy line that is a few numbers off draws
  differently on most frames and zigzags around the others. Rain also pulls lines together: the horse meets the melody
  3.3 s after the farm loads, the same baby with and without the horse meet before READY (lying 200 + 1.8 s after the farm
  loads, crawling 2.2 s, walking 6.3 s, lying under 50 on the beach), and the two lying moods meet 3.0 s after the farm
  loads without the horse, on the beach with it.
- **The sparrows at the door swallow the horse's numbers.** With the door pair, a file without the horse after spring of
  year 1 and a file with the horse meet for good 2.9 s after the farm loads (the same happens to the crawling baby, 1.1 s
  after the ranch loads). Without the sparrows they never meet. This is one route timing so far.
- **At READY 24 lines are left:** 11 sunny ones with the far sparrows, 9 with the door pair, 4 rainy ones. Every other file
  rides on one of them.

**Why the sunlight "locks in" at the beach.** From READY every sunny line draws about 35 numbers a second, and every rainy
line about 559, whatever the tick boxes say. The beach and the weather set the sunlight; a tick box only moves *where in
the sequence* a line stands when it gets there. That is why one beach and one dog give different dog lines on different
files: the same machine, started from a different number. And it is why the lab can tell whether two files share a table
by watching the random number alone, frame by frame.

**How sure this is.** The layers are one route timing, the lab's reference route. On other timings a meeting can come out
differently, so the lab played 26 of the files again on 8 more timings. Married, wife left, a lying baby with affection
50–199 and the season join the single line on 9 of 9. The rainy meetings hold on most but not all timings: horse and no
horse 8 of 9, lying under 50 and 200 + 8 of 9, a lying baby with and without the horse 7 of 9, walking 7 of 9, crawling 5
of 8. The sparrow-door meetings are not tested on other timings yet. Where two lines do not meet, they are other tables, so
those files get their own. Since v32.32 the hub has all of these boxes; since v32.41 every file has its
pages. A tick box the lab found to draw nothing points at the file without it: wife left
opens the single file's pages, a lying baby with affection 50–199 the married file's, and since v32.40 married without the
horse after spring of year 1 the single file's (in spring of year 1 married keeps pages of its own, made from a save whose
dog lay 1.8 units away; married with the horse uses the horse file's tables since v32.40); the season has no box.

<a id="how-the-fingerprints-are-made"></a>**How the fingerprints page is made.** The traces are in `data/fingerprint/`:
one file per game file, the random number's position after every frame from power-on (the lab's
`savegen_fingerprint.py trace`), and in `data/fingerprint/sparrow/` the same files with the morning's sparrow roll set to
the door pair at the house load (`tools/fingerprint_sparrow_all.py`; each file is first played as it is, and must give its
own trace on every frame). `tools/fingerprint_layers.py` turns them into `webapp/assets/fingerprint_layers.json`: files
that are equal on every frame share one line, every pair of lines gets the frame it parts and the frame it meets again for
good, and every box of the grid gets its files and its tables. The site build puts the page together from that file. Two
lines **meet** only if they are equal from that frame to the very end: two different states can share the random
number's position for a moment, and part again. A parting shorter than 3 game frames (6 VIs) gets no mark (married and
single part for one VI on the farm). v32.30's single branch map is still in `media/fingerprint_branches.svg`
(`tools/fingerprint_branches.py`).

---

## How the odds are worked out
Plain English first; every percentage on every page comes from these steps.

**1. One random number generator, acted out by the dog.** Every random thing in the game — the dog's next move, when a
fish bites, what it is — comes from one random number generator. The dog draws from it all the time, so what it does on
the beach is a readout of where the generator is. The lab runs the real game in an emulator, so it can replay any moment
exactly and record what happens.

**2. The lab plays your route thousands of ways — the weights.** Nobody plays frame-perfect, so the lab played the route
the way a good player might, in every combination: mashing the menus at 5 to 15 presses a second (every rhythm), turning in
the house and at the crossroads at any moment that still reaches the next screen within a few frames of the fastest,
taking the first beach cut on its frame or the next, starting on the beach up to half a second late, and cutting onto the pier anywhere across it. On Sunny → No
horse that comes to 30,976 different plays on the beach, each standing for its share of every menu rhythm and turn that leads to it. Each play ends on one **dog line** (one path of the generator, which the dog acts out) reached
at one **timing** (the same line a few frames earlier or later). That pair is an **arrival**. Every choice counts as equally
likely within its window, so an arrival's **weight** is simply the share of all those plays that reach it.
Picture a pachinko machine: each turn you take a frame early or late is a pin, the dog lines are the cups at the bottom, and
a line's weight is how full its cup gets. On Sunny → No horse there are 84 dog lines; the most common holds 14% of the plays,
6 lines hold half of them, 19 hold 90%, and a line comes in about 10 timings.
- The weights are not measured on real players. If you always mash at the same speed, some lines come up more for you
  than for "a good player"; the Lucky Timer learns that from your bite taps (Setup & review → *Your dog lines*).
- Plays slower than these windows are not in the tables at all; the tool calls such attempts **off the tables**. The
  sparrow mornings (menus 5–6 frames late, section 3.2) are a separate set of plays with their own table on a sunny
  morning; the rainy tables hold menus 0–6 frames late in one (no sparrows in the rain).
- Rainy mornings: 8,448 plays on the beach and 98 dog lines without the horse, 5,632 plays and 67 lines with it; the most
  common line holds 5%, 20 lines hold half the plays and 50 hold 90%. (Until v32.18 the tables listed 99 and 68: one line on
  each file was another line's exact copy one game frame apart, now folded into it; every play keeps its weight.)

**3. Every cast frame has a known outcome.** For every dog line and every cast frame (one per 1/30 s) up to 120 s after
Jack stops, the lab recorded every bite and what it catches if you let go there — about 89,000 casts for Sunny → No horse.
So once the line and the timing are known, each frame is a plain yes or no for the Power Nut: on the 1st bite (**green**), or
on the 2nd if you hold the 1st (**gold**).

**4. A bar is a share.** When the tool does not know your line, the bar (or candle) for one frame is the weighted share
of the arrivals still in play whose cast on that frame lands the Nut. "28%" means: of every way a player who saw this could
have got here, 28 in 100 (by weight) catch the Nut with a cast on that frame.

**5. Your press is never exact.** The odds of a cast blur those bars with your press, like aiming a dart: the board is the
bars, the spread is your hand. An aimed cast (Lucky Timer, the Dog reference's casts) uses a bell curve with the spread you
set: ±150 ms means about 2 presses in 3 land within 150 ms of the aim. A blind window ("anywhere in that second") averages
the 30 frames of the second, each alike.

**6. Watching the dog rules arrivals out.** Seeing a sign keeps only the arrivals whose dog shows it — that is all an
Optimal Blind Casting row is. The Lucky Timer's dog-watch keys work softly: each key multiplies every line by how well it
fits (a key the line's dog does not show ×0.02, a turn of its dog you did not key ×0.1), then everything is scaled back to
100%. That is Bayes' rule — weight before × fit = weight after — and it is exactly the % on a dog card.

**7. Knowing the dog leaves only your hands.** With the right line, tuned to the right frame, nothing is averaged any
more: the bars are yes or no. What is left is your press: a double (two neighbouring Nut frames, 67 ms) is worth about
**29%** with a spread of ±150 ms and about **47%** at ±60 ms. Steady hands are worth more than anything else.

**8. The yardstick.** 1 in 51 (2%) is the game's base chance per catch. Everything here is emulator data, checked frame by
frame against the game, not measured on a console; the lab also played simulated runners through the real app against the
emulator, and the odds shown were the odds they got.

See it move: **Casting tables → click a picture → Try it**, or **Practice** below.

---

## Practice: try it without a console
Since v32.52 practice is part of every **Lucky Timer** page: press **Practice** beside Start (or **P**). The hub's third
button, *Practice* in the footers and the old `dog-practice_<file>.html` addresses open it too. The small picture of Jack
becomes a TV — the end of the pier with Jack, and the dog in its lower-left corner (on your TV it sits at the lower-left
edge) — and **everything else on the screen is the real tool**: the histogram, the lamp, the dog-watch and its cards,
the Freestyle bars, the wide-windows table, the numbered bites and the countdown. The dog on the TV is a real dog line of
that game file, from the arrivals the tool itself weighs for the start at the end of the pier (by how often the route
reaches each one, or the one line you pick under **Dog**), at a real timing; after your cast it does what the lab
recorded for that cast frame, until it walks off the screen. Nothing in practice is logged, and the Lucky Timer learns
nothing from it about your attempts.

- **Whole attempt.** Jack walks to the end of the pier: tap your start key the moment he stops (READY: the tool's clock
  starts, as on the console). Key the dog, **Enter** for the top card, tune it with your tuning keys, **Enter** when it is
  in step. Wait for a wide window (the table beside the large dog), then **press and hold** your start key on it: here it
  is your B button, and Jack casts the moment it goes down. Hold through the outlined numbered bites and **let go** at LET
  GO NOW. The bites and the catch are the lab's record of the exact frame you cast on. The result card says which dog it
  was, whether you picked and tuned it right (in game frames), where your cast frame sat against that dog's Nut windows,
  how far into the bite's 334 ms window you let go, and every bite of that cast.
- **Read the dog.** Tap at READY, key the TV dog; **Enter** picks the top card (or click one). Right or wrong, with how
  sure the tool was.
- **Tune the dog.** The tool starts by itself at READY with your tap off by up to 150 ms, and picks the right dog: step its
  card until it turns with the TV dog, then **Enter**. Scored in game frames.
- **Cast + bite** and **Bite.** The CAST countdown drill and the bite reaction drill (on the Settings page from v32.16 to
  v32.51), now on the same TV.

**Tips.** As an attempt goes, a purple line in the practice bar explains the next step, and a purple frame marks the part of the page it uses: READY, the dog, the cards,
the tuning, the bars, the wide windows, the cast, the numbered bites, letting go. Switch them off with **Tips** in the
practice bar (or press *Tips off*) when you know the way.

**Your keys and records.** Practice uses the keys set on the [Settings](#settings-your-keys-timing-and-practice-in-one-place)
page. A whole attempt adds one to the shared attempt count; your tap when Jack stops is kept as a measure of your
start-tap delay, your release at a bite as a bite reaction and your presses in Cast + bite as cast presses (the same
records as before). Your practice results (last 30 of each) stay in your browser. While practice is on, the Lucky Timer
uses the start at the end of the pier (the TV starts there); the start you chose comes back when you leave practice.
Practice is played on the keyboard, or on the touch buttons of the phone view: a controller's B is the console's, not the page's.

<img src="media/practice_walk.png" width="760" alt="Practice: Jack walks to the end of the pier, the first tip in the practice bar">

<sub><b>Practice, a whole attempt</b> (Sunny → No horse): the practice bar with its drills, the TV with Jack walking to the
end of the pier, and the first tip: tap Space the moment he stops.</sub>

<img src="media/practice_bars.png" width="760" alt="Practice: the dog picked and tuned, its Nut bars and the wide windows still ahead">

<sub>The TV dog read and its card tuned: the histogram is that dog's Nut frames, the table beside the large dog the wide
windows still ahead, and the tip explains the bars.</sub>

<img src="media/practice_hold.png" width="760" alt="Practice: cast held, the numbered bites and the countdown">

<sub>Space held on a window: Jack has cast on the TV; the release lane numbers the cast's bites, the countdown says when
to let go.</sub>

<img src="media/practice_reveal.png" width="760" alt="Practice: the result card after a Power Nut">

<sub>The result card: the dog, the pick and the tuning, the cast frame against the Nut windows, the release, and every
bite of that cast from the lab.</sub>

---

## 2. Setting up the game file
This is the file for **Sunny → No horse** in the hub. **Sunny → Horse** is the same file with the horse, and **Rainy →
No horse** / **Rainy → Horse** the same files on a rainy morning (see below); other game files get their own tables and
their own list there.

The tables work on any morning that starts the game in the same position as the lab's file. If yours doesn't, the
tool's dog lines will not match your game.

**What your file needs:**
- **A sunny morning with no cutscene when you wake up.** Any such day works.
- **No horse yet.** Anything that moves on the route and is not in the lab's file (a horse, farm animals) can draw random
  numbers before the beach and send you down a different path.
- **Spring of year 1, from day 3 on** (not the Planting Festival on spring 8). On those sunny mornings a file without the
  horse has the horse-offer cutscene waiting at the ranch, which keeps the ranch's people and animals from being set up
  (the lab's file is such a morning). On any other sunny morning without the horse they are set up and draw random numbers,
  and these tables do not hold: use **Sunny → No horse, after spring of year 1** (v32.40; untick *Spring of year 1* on the
  hub). With the horse, or on a rainy morning, the date does not matter
  for this. Winter mornings have tables of their own: tick **Winter** on the hub (v32.46, [Winter mornings](#winter-mornings-v3246)).
- **The fishing rod in Jack's hand** (equipped), not in the rucksack. Without it, B does nothing at the pier.
- **The dog left on the beach, in the far south-west corner** (bottom-left on screen), not carried anywhere on the
  day you play. From the end of the pier it sits at the lower-left edge of the screen.

**How to make it:**
1. The day before: carry the dog to the beach, down to the lower edge of the sand and ↘ along that edge into the corner
   beside the pier. In the corner itself there is no room for the dog: take **one small step back** (push the stick gently
   ↖), touch ↘ to face the corner again and put it down with A. If nothing happens, take one more small step back. Then go
   straight home. The [Guide](https://nillows.github.io/HM64-RNG-Manipulations/guide.html#make) shows it in a clip.
2. Make sure the rod is in Jack's hand and you have no horse.
3. Go home, go to bed and save in the diary, in the **first diary slot** (the lab's file is there; another slot needs
   extra menu presses, which makes you later than the tables).
4. The next morning must be sunny, with no cutscene when you wake up. If it rains, pick **Rainy** as the weather on the hub and
   use the rainy pages (the same file, below), or reload the day before and try again.

**With a horse (Sunny → Horse).** The same file and the same route, with two differences. A file with the horse draws a
few more random numbers on the way although the horse never comes on screen: 2 more on the farm, and 8 more as the ranch
loads, because with a horse the ranch is open (the no-horse file of spring of year 1 has the horse offer waiting there,
which keeps the ranch's people and animals from being set up). So it needs the horse tables, not the no-horse ones. (Until
v32.29 this said "4 at the crossroads, 4 on the ranch": the same 10 numbers, but 4 of the ranch's were counted on the
screen before; [the fingerprints](#the-tick-boxes-each-game-files-fingerprint) count each number on the screen that is
loaded when it is drawn.) And the horse must stay out of sight: leave it on the farm far from the house door, where it never
comes on screen while Jack walks from the door to the farm exit (a horse on screen draws more random numbers and can
get in the way). The lab's file has the pony, not yet grown; a grown horse has not been tested.

**Married (Sunny → Married, no horse; Rainy → Married, no horse; v32.29).** The same file with Jack married and no baby
yet: tick **Married** on the hub. The lab's files are married to Karen, saved on an ordinary morning (no festival), with the
dog in the same corner. Every wife stands still in the house until 8:00 and draws no random numbers, so any wife should
work, but only Karen was run. Married with the horse has pages since v32.37 (sunny and rainy), and so do, on a sunny
morning with the horse, a walking baby (120 days or more; the lab's file is 150 days old) and a crawling baby (30–119 days;
the lab's file: 60 days); since v32.38 also, sunny, the lying baby with the horse (under 30 days, affection under 50 or 200 +;
the lab's files: 10 days old) and the walking baby without the horse, since v32.39 the crawling baby without the horse,
since v32.40 the lying baby without the horse (affection under 50 or 200 +; the lab's files: 10 days old); your wife and the
baby must be at home. Since v32.41 the rainy babies have pages too: walking and crawling with and without the horse, and the lying baby (one
table for both moods and, in the rain, with or without the horse).
Married with no baby, no horse, after spring of year 1: the hub opens the single file's pages (a wife draws nothing).
Married with the horse uses the single horse file's tables since v32.40. If your wife has left, tick **Wife left**: the game places neither wife nor baby in the
morning, and the lab's traces of such files draw the same random numbers as the single file on every frame (9 route
timings), so the hub opens the single pages (no dog-watch run of its own).

**On a rainy morning (Rainy → No horse, Rainy → Horse).** The same file and the same route on a morning when it rains: pick
**Rainy** as the weather on the hub. Outdoors the rain draws 13 to 19 random numbers a frame (READY comes at draw 10,593 instead of
1,259), so the rainy tables are other dog lines, and the sunny pages are wrong on a rainy morning (and the other way round).
No sparrows come to the farm in the rain, so nothing tells 0–4 from 5–6 frames late: the rainy pages have one table for menus
0–6 frames late and no sparrow box. With the horse, the two extra numbers the pony draws on the farm get swallowed by the
rain on most paths but not all (see [the cubes](#how-it-works-a-leaf-in-a-forest)), so the horse file has its own rainy
tables too. (The sunny horse file's extra numbers at the crossroads and the ranch are not drawn by the horse: on a sunny
morning a file without the horse gets the horse-offer cutscene at the ranch, which keeps the ranch's people and animals from
being set up. That cutscene needs sun, so in the rain both files set them up alike.) If the morning is sunny instead, the
same file works with the sunny pages.

**Is my file right?** At the end of the pier the dog belongs at the lower left, half under the black edge, beside the pier's
first post. The tables were made with the dog on that 32-unit tile of the beach. Tried in the emulator on 2026-12-27 with the
dog one or two tiles further back along the edge: on a sunny morning (no horse) all 28 of 28 random mornings still fitted a dog
line, at another timing, and all 60 of its winning casts tried still gave the Nut; on a rainy morning only 12 of 24 fitted
one. The tool checks itself, too: after a few attempts in which you tapped Space at a bite (sections 5 and 8), open Setup &
review → **"Is the app working?"**. If your bite taps keep fitting "no dog line" (shown as **off the tables**), your
file, your menu speed or your route does not match the lab's, and the tool's advice will not apply. Within the tile the exact spot
matters only now and then: the lab's files (their dogs 2.2 units apart on the same tile) share nearly all their dog lines,
and on those lines 97–99% of cast moments have the same bites. The rest differ where the dog walks off the screen a moment
earlier or later (off screen it stops drawing numbers): 99% of those differences on the sunny files and 94% on the rainy
ones line up with such a moment.

---

## 3. The route
Everything from power-on to the bottom of the beach's back wall decides which dog line you get, and the cut onto
the pier decides when you reach READY, so the route is played **as fast as possible** with the same turns every
time. Small hesitations are expected: the tables cover a range of human timings.

### 3.1 Power-on and menus
Turn the console on and **mash Start, then A**, through the title screen and the diary, to load your file as fast as
you can. The tables cover loading up to **4 game frames (about 0.13 s) later than the fastest possible**, and 5–6 frames
late with the sparrow table (next). On a rainy morning one table covers all of them (0–6 frames late).

![Power-on to the house: mash Start, then A](media/menus.gif)

<sub>Power-on to the house at full speed. The badge shows the button being pressed: mash **Start** through the logos and the title, then **A** through the diary.</sub>

### 3.2 Sparrows at the door
*Sunny mornings outside winter only: no sparrows come to the farm in the rain or in winter, and the rainy and winter pages
have no sparrow box.*

As Jack walks out of the house, look at the door: **two sparrows by the door** mean your menus were 5–6 frames late.
That morning has its own table (its own set of the lab's plays, section [How the odds are worked out](#how-the-odds-are-worked-out)). Tick **Sparrows at the door** on the page (or press **S**) before the pier. No sparrows
by the door: leave it unticked. (Sparrows also appear on some slower mornings that no table covers.)

The **Farm Timer** has the same box. There the sparrow mornings are not a table of their own: the box moves their dogs to the front of the cards, and the others back.

![The farm door on two mornings: no sparrows (left), two sparrows (right)](media/sparrows.png)

<sub>The same moment on the farm, as Jack steps out of the house, on two mornings. **Left:** menus 0–4 frames late, nothing by the door: leave the box off. **Right:** menus 5–6 frames late, two sparrows by the door (circled): tick **Sparrows at the door** or press **S**.</sub>

![The app with Sparrows at the door off and on](media/app_sparrows.png)

<sub><b>What the box changes in the app.</b> The sparrow mornings have their own table (menus 5–6 frames late, so the whole route runs a little later and the dog lines differ). Same page, same file: with the box off the best cast is <b>20.07 s</b> after READY at <b>11.0 %</b>; ticked (or <b>S</b>), the histogram is redrawn from the sparrow table and the best cast moves to <b>22.06 s</b> at <b>11.5 %</b>. A wrong box means the wrong table, so check the door every attempt.</sub>

### 3.3 General path (one held direction per screen)
- **House:** hold **up-left** through the fade-in, cut **down-left** around the table, then **down** out of the door.
- **Farm:** hold **left** to the exit.
- **Crossroads:** **left**, then cut **down-left**.
- **Ranch:** hold **down-right** to the beach. Keep holding it through the black screen into the beach.

<table>
<tr>
<td valign="top" width="50%"><img src="media/house.gif" width="400" alt=""><br><sub><b>House</b>: hold ↖ up-left while it fades in (Jack can't move for the first few seconds), ↙ down-left around the table, then ↓ down out of the door. You have about <b>4 game frames (0.13 s)</b> of slack here.</sub></td>
<td valign="top" width="50%"><img src="media/farm.gif" width="400" alt=""><br><sub><b>Farm</b>: one held ← left to the exit. Look at the door while it fades in (section 3.2).</sub></td>
</tr>
<tr>
<td valign="top" width="50%"><img src="media/crossroads.gif" width="400" alt=""><br><sub><b>Crossroads</b>: ← left, then ↙ down-left to the ranch. The farm and the crossroads together allow about <b>3 game frames (0.10 s)</b>.</sub></td>
<td valign="top" width="50%"><img src="media/ranch.gif" width="400" alt=""><br><sub><b>Ranch</b>: hold ↘ down-right and keep holding it through the black screen into the beach.</sub></td>
</tr>
</table>

<sub>The badge under each clip shows the stick direction held; it turns orange at each turn. Recorded in an emulator from power-on with the timings the tables were built on.</sub>

### 3.4 The beach: the zigzag
The beach is three legs and two turns. Never stop and never walk straight down.
1. **Down-right** (held from the ranch, through the fade-in). Jack starts moving about a second after the beach
   appears.
2. **First cut, down-left:** the moment Jack clears the **small wall**, on that game frame or the next. This is the
   "tight first turn". Then **hug the back wall** going down-left.
   - Turned a little late (Jack drifts off the wall)? Correct by pressing up a moment and carry on. It costs up to half
     a second, and the tables cover it: those are the **Small fix** and **Big fix** presets (section 5).
3. **Second cut, down-right, onto the pier:** anywhere across the pier's width. Where you cut decides where Jack stops
   at the end, and that does not matter: every page has one table that holds wherever he stops (rainy pages since
   v32.34, sunny since v32.36).
   - Cut outside the pier's window (too early or too late) and Jack does not make it onto the pier. That attempt is not
     in the tables: restart.
4. **Hold down-right** until Jack stops at the water at the end of the pier. He is now facing the sea, ready to cast.
   This moment is **READY**.

![The beach zigzag to READY](media/beach.gif)

<sub>The beach: keep ↘ through the fade-in, ↙ the moment Jack clears the small wall, slide down the back wall, ↘ onto the pier at the bottom of the wall, and hold it until Jack stops at the water: <b>READY</b>. The tables allow your first step up to <b>half a second</b> late; the cut onto the pier has a window of about <b>a third of a second</b> (11 game frames).</sub>

![The moment the dog wakes](media/dog_wake.png)

<sub><b>The moment the dog wakes.</b> The dog is asleep until the camera, following Jack, comes near it. On this route that happens when Jack reaches the bottom of the back wall, a frame or two before the cut onto the pier (the dog itself is still just off screen, by the pier's legs). Everything up to this moment decides your dog line: your first step, the first cut, and any fix along the wall, so if Jack drifts off the wall, fix it straight away: a fix only counts until here. After it, nothing Jack does changes the dog or the random numbers (checked frame by frame in the emulator); the cut onto the pier only changes when you reach READY, and the tables cover that. (A cut at the very start of the pier window wakes the dog a frame or two sooner; those runs are in the tables too.)</sub>

![Where Jack stops: Early, Middle, Late](media/pier_cuts.png)

<sub>Where the cut onto the pier leaves Jack at the dock end. The picture's labels are older (Early = near, upper edge; Late = far, lower edge, by the dog); any of them works: the tables hold wherever Jack stops (sunny pages since v32.36, rainy since v32.34).</sub>

### 3.5 Space at the end of the pier (the control)
**Tap Space once, the moment Jack stops at the water.** That one tap starts the tool's stopwatch. Everything after it,
including the dog cards, the cast cue and the bite calls, counts from that tap. The tool allows for your reaction time
and learns your personal delay from your bite taps over time.

![READY at the end of the pier, the dog at the lower left](media/ready.png)

<sub><b>READY</b>: Jack has stopped at the water, facing the sea: tap Space now. The dog (circled) sits at the lower-left edge of the screen, half under the black border. If yours is somewhere else, your file is not set up like the lab's (section 2).</sub>

From here the hands are split: the **controller** casts (B) and reels; the **keyboard** (on a phone: the touch buttons) is for the tool
(Space taps, the dog keys).

### 3.6 Stay awake
Jack lies down after **40 s** with no input. A red **WAKE JACK** line crosses the histogram 33.4 s after READY (and
every 33.4 s after that) while you are still waiting to cast. When it reaches the white line, push the stick
**down-right once**. That resets the nap timer and does not change the dog or the bites (measured in the lab). Never
push the stick after you have cast; fishing keeps him awake.

---

## 4. What the app starts with

![The Lucky Timer with numbered areas](media/app_front.png)

<sub><b>The Lucky Timer in an attempt</b> (28 December 2026). ① the histogram (section 5), before you know your dog a line on what will stand there · ② the lamp: what to do now, and the countdown · ③ the clock and the <b>six steps</b> of an attempt with their keys; the one you are at is lit; Start / Stop is in the first · ④ what came up: H / M / E · ⑤ the picture of Jack (in Practice: your TV) · ⑥ what you set before an attempt: Sparrows at the door, Freestyle, and the Practice button; under it the last attempt, <i>Your timing</i> and <i>Every key</i> · ⑦ the wide windows still ahead · ⑧ your dog's card, with its three tuning frames beside it while you line it up. The panels can be dragged into another order by their •••• grip.</sub>

<sub><b>Arranged anew on 28 December 2026.</b> While you look for your dog, the dog-watch shows its keys as pictures: which way it faces on the left, what it is doing where the keys are on the number pad. They light up as you press, and work with the mouse too; in the middle of the eight dogs stands an <b>8-way switch</b> to push. With Freestyle on, the panel <i>Lucky plan</i> (the app's own cast, section 5) is put away; switch Freestyle off to have it back. A low window gets a flatter histogram and one-line steps, so an attempt fits a laptop screen. The parts of <i>Setup &amp; review</i> have names in place of L1, L2, L4 and L5, which are also names of dog lines. Pictures further down that were made before still show the older arrangement; what they explain is unchanged.</sub>

A fresh browser opens the Lucky Timer ready:
- Route **Beach-lineup2 · dog on the beach** (the file in section 2), **Sparrows at the door** off.
- Start: **one Space tap when Jack stops at the end of the pier**. With this start the app offers no taps on the way in
  and hides **Pier only**; both come back only if you choose the fade-in start in Setup & review → The start tap.
- **Dog-watch on**, **5 dog cards**, the most likely dog **on the right**.
- **Freestyle on**: you choose the cast from your dog's bars (section 7). Switch it off (**Ctrl** or the box) for the
  app's own cast suggestion (section 5). Since v32.51 **Ctrl** in an attempt switches that attempt only: the next one
  starts in Freestyle again, unless you untick the box between attempts.
- Dog-watch animation keys: numpad **0** idle · **1** sit · **2** stand · **4** walk · **5** run · **6** sleep · **7** sniff ·
  **8** bark · **9** shoulder, plus **R** rollover · **F** flapper · **G** good-boy · **O** mess · **B** wiggle-bum.
- Front panels: picture of Jack · dog-watch, and with Freestyle off the Lucky plan between them (drag the •••• grips to reorder).

Everything can be changed, and the browser remembers your changes. If you opened an earlier build on the same site, its
stored settings win over these defaults; change them by hand, or clear the site's data in the browser to start fresh.

Your settings, practice data and attempt history are stored **in your own browser**, for this site. Nothing is sent
anywhere or shared with other players. Clearing the browser's site data resets the tool.

A copy saved with your browser (File → Save Page As…) keeps its own settings, separate from the website's, but like the
website's page it loads its cast tables from the internet when it opens.

The **Lucky Timer** page is the tool. The **Casting tables** page (a link in its footer and in the hub) is the Dog
reference, a printable manual method; its first tab is [Optimal Blind Casting](#optimal-blind-casting) (more in section 10).

---

## 5. Layer 1 — the histogram and its cast suggestion
This is the app's own cast suggestion: the best cast for "any dog this route can produce". It shows while
**Freestyle is off** (it is on by default: press **Ctrl** or untick the box).

**The page, top to bottom:** the histogram; the lamp; the clock and the six steps with Start / Stop and the result keys; the
panels, which you can drag into any order by their •••• grip: the picture of Jack with the Sparrows / Pier only /
Freestyle boxes under it, the Lucky plan (with Freestyle off), and the dog-watch.

**The histogram** scrolls from right to left like a rhythm game:
- The **white line** is *now*.
- The **bold blue CAST line** is when to press B. Press as it crosses the white line. The lamp, the countdown and the
  glow around the screen edge all hit zero at that same moment. If the tool has learned that you press late, the bold
  line sits that much early, and a dashed "ghost" line marks the unaltered moment.
- **Bars** show the chance of a Power Nut for a cast at each moment, coloured by the bite the Nut comes on: **green** =
  let go at the **1st** bite, **gold** = hold through the 1st bite and let go at the **2nd**, then one colour per
  bite: **purple** = the **3rd**, **red** = the **4th**, **orange** = the **5th**, **blue** = the **6th** or later
  (v32.21; freestyle also writes the bite number on every group of bite 3 and later, so a run like 6-6-6-5 reads as
  three blue bars and an orange one). A bar's height = the share of the arrivals still in play (weighted by how often the route reaches them) that land
  the Nut there, blurred by your press spread as a bell curve ([how](#how-the-odds-are-worked-out)).
- **ⓘ What the bars mean** (under the histogram, v32.5) says the same for the mode you are in right now: the app's odds,
  freestyle without a dog, or freestyle with your dog chosen.

<img src="media/app_bitecolours.png" width="731" alt="Freestyle on a rainy dog line: bars in the colour of their bite, with the bite number on bite 3 and later">
<sub>Freestyle on a rainy line (L11): green 1st bite, gold 2nd, red 4th, orange 5th, blue 6th and later (the 7 and 8 written on the bars).</sub>


*Preview a lucky attempt* (P), which played the cues of one winning attempt, is gone since v32.52: [Practice](#practice-try-it-without-a-console) plays a real dog on a TV with the real tool, and P opens it.

**The Lucky plan panel** shows the route name and **Cast at X after READY**, with − / + / best to move it, and
**Auto ✓ / Back to best** (lit when you moved something by hand: click it to go back to the best plan). It also has a
row of buttons describing your run, each with its own best cast and odds:
- **Your first step on the beach**: Any / **Clean** (tight first turn, no correction) / **Small fix** (a small correction,
  0.17–0.30 s late) / **Big fix** (a bigger one, 0.33–0.50 s late).

Where Jack stopped on the pier end (the old **2nd cut** row: North / Middle / South) is gone: every page has one table that
holds wherever he stops (the rainy pages had the row from v32.23 to v32.33, the sunny ones from v32.27 to v32.35; see
“On a sunny morning” and “On a rainy morning”).

Pick what you actually did if you know it, or leave Any: a preset only keeps the lab's plays that went that way, so its odds
are those plays' odds. With the
pier-end start the plain suggestion is roughly **20 s after your tap at about 11 %** (shown live in the app; it
depends on the presets).

![Clicking through the presets of the Lucky plan](media/app_presets.gif)

<sub><b>Each pick has its own best cast</b> (picture and figures from before v32.27; the 2nd-cut row it also shows is gone since v32.36). Any: <b>20.07 s · 11.0 %</b> → Clean: <b>36.96 s · 12.1 %</b> → Small fix: <b>20.14 s · 11.3 %</b> → Big fix: <b>36.77 s · 11.5 %</b>. The histogram is redrawn for every pick. If you are not sure how your run went, leave Any: it covers every timing in the tables.</sub>

**After the cast** the lamp reads the bites for you:
- **RELEASE** (e.g. **BITE 1 = NUT: RELEASE**, **RELEASE ON A BITE**) = let go of B at this bite.
- **KEEP HOLDING** / **HOLD · TAP THE BITE** / **HOLD → BITE 2** = hold B through this bite and tap Space as it bites.
  From the tap, the tool works out which frames and dog lines fit and forecasts the next bite.
- **DUD — RESET** = no Nut is left on this cast: reset and save the time.
- A **pink release line** shows the best moment to let go without looking (with its chance, "blind x %").

---

## 6. Layer 2 — find your dog and tune it to your N64
Once you have tapped Space at the end of the pier, the **dog-watch** panel opens with **cards**. Each card plays what
one dog line's dog is doing *right now*, with its share of the likelihood (e.g. "17 % L5 +3"): the line's weight × how
well it fits the keys you pressed, scaled so the cards add up to 100% ([how](#how-the-odds-are-worked-out)).
- "**+3**" means three "sister" lines have become the very same dog by now; they are shown on one card.

![Finding your dog: the TV and the app side by side](media/app_dogwatch.gif)

<sub><b>A real attempt, the TV and the app side by side</b> (the TV is the emulator running the same file and route; the close-up is the dog in the TV's lower-left corner). Space at READY; the cards play five dog lines; one arrow key as the dog turns (optional) and the matching card, L3, rises to the top on the right; click it; five presses of <b>[</b> line it up with the TV (−5 frames); the histogram now shows L3's own Power Nut cast frames.</sub>

**1. Choose your dog.** When a card does what the dog on your TV is doing, **click it** — or, when it is the most likely
card (the top one), press **Enter** (v32.5): no mouse needed. The other cards disappear and
the panel becomes the **calibration view**: your dog drawn large, with three frames of it underneath (one game frame
earlier, the tuned one, one later). The dog sits on the right by default (left / middle / right in Dog-watch options), so you can put it
nearest your TV.
- Wrong dog? **Backspace** (or click it again) gives you the row back.
- A card that clearly isn't your dog can be thrown out with its **×** (or **Delete** for the top card); Backspace or
  "Undo ×" brings it back.
- Optional, if you can't tell yet: key the dog's facing with the **arrow keys** (two keys = a diagonal) whenever it
  turns, and long animations on their keys (numpad 0 idle, 1 sit, 2 stand, 4 walk, 5 run, 6 sleep, 7 sniff, 8 bark,
  9 shoulder; R rollover, F flapper, G good-boy, O mess, B wiggle-bum). Each key re-weights the lines, so the right card
  rises to the top.

**2. Tune it.** A card plays at the tool's best guess of your timing, so it can run a little early or late. Press
**[** (earlier) and **]** (later) to move it one game frame (33 ms), or **Shift + [ / ]** for 10 frames, until the
large dog turns **exactly** with the dog on your TV, then press **Enter** (timing set). The three small frames show what one frame either way looks like. Practise this in [Practice](#practice-try-it-without-a-console) (its *Tune the dog* drill).

<img src="media/app_calibration.png" width="420" alt="The calibration view with numbered parts">

<sub><b>The calibration view.</b> ① your dog, large (it sits on the side the Dog-watch options set: right by default) · ② the same dog one game frame earlier, tuned, and one frame later · ③ how far you moved it (here −5 frames = −167 ms) · ④ [ earlier / later ], zero, Clear my pick (the same as the keys).</sub>

**3. The histogram changes.** With a dog chosen, the histogram stops showing odds for "any dog". It shows **that dog's
own Power Nut cast frames** as bars, at your tuned timing, and the cast suggestion re-aims to the best cast still
ahead, on any bite. In the lab's simulated runs, attempts with the right dog chosen got about 30 % instead of
about 12–13 % with no dog chosen: knowing the line takes the averaging over every other line away.

**After the cast, the cards stay lit:** the card plays its dog *after* a cast on one particular frame. A card that
stays in step with your dog for more than about 3 s is the frame you landed on. Click it to **lock** that frame
(**[ ]** step it). The lamp then calls the bites exactly from the lab record: **HOLD · NUT IS BITE 2**,
**LET GO AT BITE 1 · NUT**, or **NO NUT ON THIS CAST**. Neighbouring frames show the same dog for 1–3 s after the cast
and then part, so a card parting early just means "not this exact frame".

**When the dog leaves the grid (v32.34, rainy pages; v32.35: locked in).** In the rain the dog often walks off the
screen. Once it is off the camera's grid the game stops letting it decide anything, so it draws no random numbers, and
from then on the lab's dog and yours can play out differently. The app knows when that happens: before the cast at the
moment the lab saw that dog line leave with no cast, after the cast at the moment the dog leaves after a cast on that
frame (each the earliest the lab saw from any part of the pier end and for either dog spot it measured). Along the back
wall the dog leaves your TV picture about 2 s (running) to 4 s (walking) before it leaves the grid.

- **The dog you chose is locked in** at that moment, with its timing, for the rest of the attempt: the tuning buttons
  grey out, the card's **×** goes, **[ ]**, Shift, Enter, Backspace, Delete or a click change nothing more, and late
  arrow keys no longer drop it. After
  the cast it is the set line (as if you had pressed Enter): a frame you had set keeps it, otherwise its frame keeps
  following your cast tap and bite marks. The card goes on showing the dog, and beside it, where the other dogs stand
  while you are still choosing (left of it when the most likely dog sits on the right), the app says **Your dog has left
  the viewing screen** and *Locked in: L16 at the timing you lined up* (after the cast: *at the cast frame its card
  shows*). In Freestyle, before you cast, it adds: *If your dog is not synchronized, press Ctrl to turn off freestyle
  mode so you can cast at the most likely moment remaining in the dataset* (Ctrl or your own Freestyle key).
- **No dog chosen yet:** a card whose dog has left keeps its dog, and its text line says *left the viewing screen*; a
  dog that has left can no longer be picked. Once the most likely dog has left, the line under the cards says so (with
  the Freestyle advice, in Freestyle).

The bars and the lamp need no change: the rainy tables keep no Power Nut that bites after the dog has left.

<img src="media/app_dog_left.png" width="560" alt="The dog you chose after it has left the grid: the dog still on its card, the message beside it">

<sub><b>Rainy → No horse, Freestyle, L16 chosen</b> 4 s earlier, 2 s after its dog may have walked off the grid (15 s
after READY): the dog stays on its card, locked in; the message stands where the other dogs would be.</sub>

---

## 7. Layer 3 — Freestyle: choose your own cast
Freestyle is a separate mode for when your dog is chosen and tuned: **you** choose when to cast, from your dog's own
Power Nut frames. No reflex correction is needed, because the dog on screen and the dog on your TV are in step.

**Switch it on and off** with the **Freestyle** box or the **Ctrl** key (changeable). It works before or during an
attempt. **Since v32.51** the box is the setting and is on for everyone (v32.51 switched it back on once in every
browser); **Ctrl** during an attempt switches that attempt only, and the next attempt starts from the box again. Until
v32.50 a Ctrl in an attempt was kept for every later attempt: Freestyle then stayed off, and the app's own cast time
(which never goes past 40 s after READY) took over. Beside the box, pick the target: **Power Nut** (default), or large / medium / small fish.

**What you see** (with a dog chosen; without one the histogram asks you to click your dog):
- **Bars** = your dog's cast frames that catch the target, coloured by bite: **green** = the 1st bite after the cast is
  the catch, **gold** = hold through the 1st bite, the 2nd is the catch.
- **Doubles / triples** (marked **×2** with a band behind them) = two or three neighbouring frames that catch the target
  on the same bite at the same moment. They give you a wider window (67–100 ms instead of 33 ms), so they are the best
  targets.
- The lamp counts down: **NEXT DOUBLE · GREEN · 4.2 s**. For your dog's last double it says **LAST DOUBLE** and pulses
  red from 8 s before (with the glow setting on).
- **Threads:** under the bars is a thin **release lane**. Every bar has a thread from the bar down to the moment its
  catch can be reeled in. Once you pass a bar, its thread's top stays on the white line and the thread swings upright.
  **When it stands straight up, let go of B** (only if you cast on that bar). The lamp says it too: **GREEN THREAD · LET
  GO IN 1.2 s → LET GO NOW**.
  Don't want the lane? Untick **⚙ Options → Lucky Timer → Show the release window under the histogram** (v32.6; the button was called ⚙ Settings until v32.16): the
  lane and its threads go, the bars take the whole histogram as before the lane came, and the lamp still counts down to
  each let-go. In the app's own odds (no dog chosen) the same box hides the lane of bites after the cast with its
  release band.
- **WAKE JACK** lines keep coming every 33.4 s until you cast (section 3.6).
- **Wide windows still ahead (v32.51).** Beside the large dog, once you have chosen it and before you cast: a small
  table of your dog's wide windows that are still ahead of the white line, by size (**×4**, **×3**, **×2**, and **×5 +** on a
  line that has one). Each row shows the next one as its bars, in the colour of its bite (like the next piece in Tetris),
  when it comes, on which bite, and how many of that size are left. The counts drop as the white line passes them. If a
  triple or a quadruple is still coming, you can let a double go by and wait for the wider window.

<img src="media/app_widewindows.png" width="656" alt="The wide windows still ahead, beside the chosen dog">

<sub><b>Rainy → No horse, L1 chosen (v32.51).</b> Still ahead: two runs of 5 or more frames (the next, 10 frames on bite 2,
gold, in 5.2 s), two quadruples (the next on bite 4, red, in 65 s), seven triples and sixteen doubles.</sub>

![Freestyle with the Power Nut target, the large-fish target, and Freestyle off](media/app_targets.png)

<sub><b>The same dog (L3), three views.</b> Top: Freestyle, target <b>Power Nut</b>: only the frames that catch the Nut, doubles marked ×2. Middle: target <b>Large fish</b>: the frames that catch a large fish. Bottom: <b>Freestyle off</b> (Ctrl) with the dog still chosen: KNOWN LINE, the app's own cast moves to the best frame still ahead (here 25.77 s, 31.1 %).</sub>

**How to play it:**
- Watch the countdown, **press B on a bar**, ideally a double.
- **Simplest way, no keyboard needed:** cast in a **green** bar's window and let go at the **first nibble**. For a
  **gold** bar, hold through the first nibble and let go at the second.
- **Optional:** tap **Space as you cast**. The tool takes the nearest double (or group of bars) as the one you went for,
  leaves only that one's thread on screen, shows a pink release line inside its window, and grades the cast in the
  report: **INSIDE**, or **n ms EARLY / LATE**. **Backspace** = "that wasn't my cast". You don't need this; it only helps
  you focus on the release that's left.
  **Since v32.51** the histogram then simplifies: every other bar dims (the ones still ahead most), the bites of your
  cast are numbered **1, 2, 3 …** in the release lane (outlined boxes in each bite's colour = hold through them; the
  filled box = the bite to let go on), and where the bars were a countdown says **LET GO IN n s**, which bite is the Nut,
  which bites to hold through and when the next one comes. The lamp says **HOLD THROUGH BITES 1–3 · LET GO IN n s**
  and *next: bite 2 of 4 in 6.5 s*. Two bites close together can't be miscounted any more. With the release lane
  hidden (⚙ Options) the numbered boxes sit along the foot of the bars.

<img src="media/app_marked_bites.png" width="742" alt="A cast marked on a triple of bite 4: the bites numbered and the countdown">

<img src="media/app_marked_release.png" width="742" alt="The same cast at the release: window 4 and LET GO NOW">

<sub><b>Rainy → No horse, L1 (v32.51).</b> Space marked the cast on a red triple (bite 4). Top: bite 1 has passed, bite 2
comes in 6.5 s, the Nut in 18.3 s. Bottom: bites 3 and 4 come 1.2 s apart; window 4 is open: LET GO NOW.</sub>
- A freestyle attempt with no cast stops by itself at the end of the data (120 s after READY), without logging
  anything.

![A Freestyle cast on a double and the catch, TV and app side by side](media/app_freestyle.gif)

<sub><b>The same attempt, continued.</b> NEXT DOUBLE · GREEN counts down; press B on the ×2 bar (here with a Space tap as you cast, which marks it); hold B while the cast's thread swings up; when it stands upright the lamp says let go: the first nibble is the <b>Power Nut</b>, on the TV too. Then H. In the emulator, casts on the two frames of this double both give the Nut; the frames either side give a small fish.</sub>

For a sense of scale (lab calculation): the best group of bars on a dog line is worth about **29 %** with a press
spread of ±150 ms and about **47 %** at ±60 ms. With the dog known and tuned, the bars are yes or no, so the only thing
left between you and the Nut is how close to the bar your press lands. In other words, steadier hands are worth more than anything else.

---

## 8. Ending an attempt, results and reports
- **H** = caught the Power Nut · **M** = caught a fish / missed · **E** = empty line · **Esc** = stop without logging.
- **Bite taps** (Space at a bite while holding B) are what the tool learns from: your reaction, your clock, which dog
  lines you really land on. They are stored even when you press Esc.
- Setup & review → **Your attempts**: every attempt has a **Report** (the cast moment close up: target, where your press
  landed, the dog line, the locked frame) and **Copy report** for sharing. **Remove** takes a bad attempt out of
  everything the tool learned (**Undo** puts it back). **Export** / **Clear** for the whole log.

<img src="media/app_report.png" width="640" alt="The attempt list and the report of the freestyle attempt">

<sub><b>L4 after the attempt above.</b> One Power Nut in one try; the report shows the target (a double, 67 ms wide), where your Space tap landed (INSIDE, on bar 2 of 2) and what to let go at. <b>Remove</b> takes an attempt out of everything the tool learned.</sub>

**Around the target (v32.20).** A freestyle report also shows what a cast on each frame **around** the target would
have caught **at the target's bite** — the moment you let go: a full bar = the Power Nut (in its bite's colour,
with its number), a shorter grey bar = a fish (**S** / **M** / **L** and which bite), **no bar** = that frame has no
bite at that moment (a cast there holds straight through it). So when you pull up a fish, find its size next to the
target: only on the frames before it = you were early, only after = late. The text lists the 6 frames on each side and
the target cast's **own** bites in order (e.g. 1st small fish, 2nd medium fish, 3rd small fish, 4th NUT): a fish that
matches none of the neighbours but one of those means you let go at an earlier bite. Reports stored before v32.20 get
the same view when you open them, if their target can be found again without doubt on the page's tables.

<img src="media/app_report_around.png" width="640" alt="A freestyle report with the frames around the target at its bite">

---

## 9. Practice drills
Since v32.52 the drills run in the Lucky Timer's [Practice](#practice-try-it-without-a-console) (Practice → *Cast + bite* /
*Bite*), on the same TV as the whole attempt, with the same timings and the same records as before; their records and
options stay on the [Settings](#settings-your-keys-timing-and-practice-in-one-place) page (from v32.16 to v32.51 the drills
ran there).
- **Cast + bite practice:** the whole motion as on the N64. The histogram counts down to CAST, you press Space (or a
  controller button on a USB pad) on the cue and **keep holding**, Jack casts, a bite comes 1.4–5.2 s later, and you
  **let go** the instant the rod dips. The lamp gives both results, e.g. **CAST +42 MS · CAUGHT 231 MS**. These feed your
  press habit and your release reaction.
- **Bite practice:** only the bite. Hold, let go when the rod dips. A bite can be caught for 20 video frames (334 ms):
  CAUGHT / LATE / TOO EARLY.
- **Esc** stops a drill.

![Cast + bite practice](media/app_drill.gif)

<sub><b>Cast + bite practice</b> (the Lucky Timer's picture as it was until v32.16; since v32.52 the same drill runs in Practice). Hold Space from the CAST cue, let go when the rod dips. The lamp gives both results: here the press was 43 ms late and the catch took 204 ms.</sub>

---

## 10. Every setting, explained

### Front page
| Control | What it does |
|---|---|
| **Start / Stop**, **Practice** (P) | Start / stop by mouse (Space starts, Esc stops). Practice: the real tool on a TV that plays a real dog from the lab, with drills (v32.52, [Practice](#practice-try-it-without-a-console)); Preview is gone. |
| **Power Nut (H) · A fish (M) · Nothing (E)** | Log the result (the same as the keys). |
| **Sparrows at the door** (S) | Use the table for mornings with two sparrows at the house door (section 3.2). |
| **Pier only** (X) | Only shown with the fade-in start: a one-attempt override that makes the next (or last) Space the end-of-pier tap. Hidden (and X does nothing) with the default one-tap start, which already is that tap. |
| **Freestyle** box | Freestyle mode on / off (on by default; the box is the setting for every attempt, Ctrl in an attempt switches that attempt only, v32.51). Its key (default Ctrl) and its target (Power Nut / large / medium / small fish) are in ⚙ Options. |
| **Dog pictures** with the 8-way switch | The dog's keys, while you look for it: click a dog, or push the switch the way yours faces. The same as the arrow keys and the number pad. |
| **Dog-watch** panel: [ earlier · later ] · zero · Clear my pick · Undo × | Tune the dog cards by a frame, back to zero, drop your chosen dog, undo removed cards. |
| **Dog-watch options** → Dogs on screen 3 / 5 / 7 | How many cards (default 5). |
| → most likely dog on the left / in the middle / on the right | Where the top card (and the chosen, large dog) sits (default right). |
| → **Mouseover forecast** (off) | Hover a card to list that dog's next moves with countdowns. |
| → **No missed turns once I start** + late arrows allowed up to … ms | Strict arrow logging: once you start keying, every turn must be keyed (late entries allowed up to the limit). Lines that don't show your sequence drop out. |
| **Lucky plan** panel (with Freestyle off) | See section 5 (presets, Cast at … − + best, Auto ✓ / Back to best, the last attempt in a few lines). |
| **Cast + bite practice**, **Bite practice** | In Practice since v32.52 (section 9); their records on the Settings page. |

<table>
<tr>
<td valign="top" width="50%"><img src="media/app_dwopts.png" width="400" alt=""><br><sub><b>Dog-watch options</b>: how many cards (3 / 5 / 7), and where the most likely dog sits. In a 1280-pixel-wide window the 7th card runs past the panel's edge.</sub></td>
<td valign="top" width="50%"><img src="media/app_peek.png" width="400" alt=""><br><sub><b>Mouseover forecast</b> (off by default): hover a card for that dog's next moves, with countdowns at the card's own timing.</sub></td>
</tr>
</table>

### Setup & review (the fold at the bottom)
**The app's own cast** (used with Freestyle off; until 28 December 2026 "L1 · Plan details")
| Setting | What it does |
|---|---|
| **After the cast:** Auto / Smart zones / 1st bite / 2nd bite / 2nd bite + tap | The release rule the plan uses. Auto picks the best. Smart zones: let go of the 1st bite only inside a release window, otherwise hold and tap it. 1st bite / 2nd bite: fixed rules. 2nd bite + tap: always hold through bite 1 and tap it, so the tool can forecast bite 2 or call DUD. |
| **Aim for:** best odds per attempt / fastest Nut | Best chance per attempt, or the best chance per minute (an earlier cast with slightly lower odds). "An attempt costs … s besides the wait" = your reset time, used for the per-minute maths. Ignored while dog-watch is on (the cast stays on best odds). |
| **Personalized cast suggestion (experimental)** | Aims with your own measured timing (B presses, clock taps, how well your offset is known) instead of a plain bell curve. A loose or lopsided timing then prefers wide plateaus over narrow peaks. |
| **P(Nut) overview** | The chance for a cast at each moment with your timing spread. Click it to choose another cast time. |
| **How to do this attempt** | The route and the start in words. |

![The After the cast and Aim for settings and what they do to the plan](media/app_policy.gif)

<sub><b>The app's own cast, cause and effect.</b> Auto (= Smart zones here): <b>20.07 s · 11.0 %</b>. 1st bite: the plan changes completely (cast at <b>0.48 s</b>, <b>6.5 %</b>, only green bars). 2nd bite (and 2nd bite + tap): <b>36.92 s · 8.4 %</b>. Aim for fastest Nut: nothing moves while dog-watch is on, as the panel says (the cast stays on best odds).</sub>

**The start tap** (was "L2 · Start & taps")
| Setting | What it does |
|---|---|
| **Start the stopwatch** | **"when Jack stops at the dock end (READY)"** (default): one Space tap, nothing on the way in. The other option, "when the beach starts to fade in", is a multi-tap start for experienced runners with slightly higher odds (11.6 % vs 11.0 %); choosing it brings back the tap strategies and **Pier only**. |
| **Start key** | Space by default; set on the Settings page. |

![The two start options](media/app_start.png)

<sub><b>The two starts.</b> Left, the default: one tap at READY, nothing on the way in. Right, the fade-in start: the <b>Pier only</b> box comes back in the lamp row, and this part gains the tap strategy, the beach cue and the clock-tap settings.</sub>

**Your attempts** (was "L4 · Attempts"): section 8.

**What your attempts teach** (was "L5"; until v32.16 "Your timing": the timing picture, *Set by hand* and the practice folds are on the [Settings](#settings-your-keys-timing-and-practice-in-one-place) page now; it starts with one line of the timing in use and a link there)
| Fold | What it does |
|---|---|
| **Is the app working?** | Your bite taps vs the tables (do they fit a dog line, or are they "off the tables"?), Nuts expected vs caught, where your casts land. |
| **What the app learns, and its limits** | What is learned, from what, and how far it may move. |
| **Your data: clear stats** | Clear any one store (attempt log, bite taps, dog-watch records, clock taps, cast practice, bite practice) or **Clear all stats**. Settings and keys are kept. |
| **Your dog lines** | Which lines your attempts were on, vs how common the lab found them. "Also count what the dog-watch saw" is experimental. |
| ~~Bite practice, Cast practice~~ (Settings page since v32.16) | Statistics and options of the drills ("tap instead of hold-and-let-go", "use it as my bite-tap delay", "moving cast line", "full wait", "hold on to the bite and let go", "Copy to my hand-set values", "Forget …"). |

<img src="media/app_L5.png" width="640" alt="L5 Your timing after one attempt">

<sub><b>L5 after one attempt</b> (v31; the timing picture and the table are on the Settings page since v32.16). The timing picture (each dot is something measured about you), the table of what has been learned so far, and the open folds below it.</sub>

### ⚙ Options
The Lucky Timer's own **⚙ Options** button (called **⚙ Settings** until v32.16, when the [Settings](#settings-your-keys-timing-and-practice-in-one-place) page took that name for your keys, timing and practice).
| Setting | What it does |
|---|---|
| **Route (save / dog spot)** | Which lab table to use: **Beach-lineup2** for the file in section 2. The others are older saves and routes. |
| **Watch the dog at the dock end** | Turns the dog-watch panel (cards) on. |
| **Facing keys** arrow keys / W A S D | Keys for the dog's facing: on the Settings page since v32.16. |
| **Hands on B (stop logging) before the cast (s)** | Dog-watch logging closes this long before the cast (default 2 s). |
| **Dog-watch keys** (Settings page since v32.16) | Reassign the animation keys (defaults in section 4) and the earlier / later card keys. Keys the tool itself uses are refused. **Reset these keys** returns to the defaults. |
| **Release line** | Show the pink release line (normal mode: best blind release; Freestyle: the middle of your marked cast's window). |
| **Release window** (v32.6) | Show the release window under the histogram: in Freestyle the "let go here" lane and the threads to it; otherwise the lane of bites after the cast with its release band. Off: the cast bars take the whole histogram; the lamp's let-go countdown stays. On by default. |
| **Cast tap** + precision | Optional: also tap Space when you press B, so the tool knows your real cast time. On the Settings page since v32.16. |
| **Glow around the screen edge** | The lamp's colour around the whole screen edge, for the corner of your eye. In Freestyle it also covers the LAST DOUBLE pulse. |
| **Facing when casting** SE / E | Only changes the picture of Jack. |
| **Sound too** / … release-window sounds | Beeps with the visual cues (off by default). *Sound too* is on the Settings page since v32.16. |
| **Load your own angler frames** / Stick figure | Change the picture of Jack. |

<img src="media/app_settings_lucky.png" width="520" alt="Settings, Lucky Timer tab">

<sub><b>⚙ Options → Lucky Timer</b> (the picture is from before v32.16, when it was ⚙ Settings: the key table, the cast tap and sound are on the Settings page now). The route, dog-watch, the key table (every animation with its share of the wait and its key), the release line, cast tap, glow, sound and the picture of Jack.</sub>

### ⚙ Options → Console & shared timing / Calibration & data tabs
Mostly settings of the older "Dog Oracle" page, which this build no longer shows; the two tabs open from the link
*Settings of the old Dog Oracle* at the bottom of ⚙ Options. The two that matter are on the Settings page since v32.16:
- **Console game update (ms; NTSC N64 = 33.430)**: **leave it at 33.430.** If it is changed, the front page shows a red
  warning with a one-click fix.
- **Your tap delay, mean (ms)**: the tool's first guess for your bite-tap delay, until it has learned yours.

<img src="media/app_settings_console.png" width="420" alt="Settings, Console and shared timing tab">

<sub><b>⚙ Options → Console & shared timing</b> (before v32.16). The game update stays at 33.430 ms.</sub>

![The warning when the console update is changed](media/app_warn.png)

<sub>If it is changed (here to 33.333 ms), the lamp row says so in red; one click puts it back.</sub>

### Casting tables page (the Dog reference)
A manual method for when the live tool is not wanted: what the dog is doing as Jack stops at the end of the pier →
which line you are likely on → how long to wait before casting (best-odds and quick casts per behaviour), the
"harbinger" behaviours that give a line away, and a simple Space stopwatch (Space when Jack stops, Esc to stop; click
a cast time in the tables to count down to it). Every tab has a one-line ⓘ on what its numbers are; Optimal Blind Casting has
a fold, *How these odds are worked out*. Tabs: **Optimal Blind Casting** (the list above, first) · **First 10
seconds, by line** · **As you stop** · **Harbingers**. Casts reach 75 s after Jack stops (the Power Nut ends there); a
cast after 40 s says so and needs the push ↘ at about 33 s (a cast after 73 s a second one at about 67 s); the
stopwatch shows PUSH THE STICK ↘ NOW at those moments.
**On the rainy pages (v32.19)** casts reach 120 s (a cast after 106 s needs a third push at about 100 s), the release
rules go to the **6th bite** ("hold the first 4 bites, let go at the 5th"; each cast says when that bite comes, and
min/Nut and the quick cast count the wait to it), a **Wide windows** tab lists each line's runs of 3+ frames with the Nut
on one bite, and a harbinger may name a **family** of sister lines (the same dog from a few seconds after READY), with 26
signs on Optimal Blind Casting instead of 14. Bites are known to 170 s after READY; a later bite past that counts as no Nut.
Its own settings: **Table** (Beach-lineup2 for the file in section 2), **Sparrows at the door** (S), **Aim for** best odds or a quick cast of **at least** n %.
Since v32.16 the **timing spread** every aimed cast's odds are worked out with and **how much the stopwatch starts before
your key press** are yours, from the [Settings](#settings-your-keys-timing-and-practice-in-one-place) page: your timing
spread (auto from your B presses, or set by hand; ±150 ms until then) and your start-tap delay (plus the clock shift the
Lucky Timer has learned from your bite taps). The line above the tables says which values are in use. **Print the
tables** gives a paper copy.

<img src="media/app_dogref.png" width="700" alt="The Casting tables page">

<sub><b>The Casting tables page</b> (the Dog reference, the manual method) on its first tab, Optimal Blind Casting. The picture is from v31, where it was a tab of the one page.</sub>

---

## 11. Keys and feedback

### Keys
| Key | When | Does |
|---|---|---|
| **Space** | at the end of the pier | starts the attempt (the stopwatch) |
| **Space** | after the cast, holding B | marks a bite (the tool forecasts the next one) |
| **Space** | Freestyle, as you cast (optional) | marks your cast |
| **B** (controller) | — | cast, hold, let go. The tool never sees it |
| **Ctrl** | any time | Freestyle on / off (changeable): between attempts the setting; in an attempt that attempt only (v32.51) |
| **S** / **X** | before the pier | sparrows at the door / pier-only override (X: fade-in start only) |
| **Arrows** (or WASD), **Numpad 0–9**, **R F G O B** | dog-watch | dog facing / long animations (section 4) |
| **[ ]**, **Shift + [ ]** | dog chosen | move the dog 1 / 10 game frames |
| **Enter** | dog-watch, no dog chosen yet | choose the most likely dog (the top card), as a click on it |
| **Enter** | a dog chosen, before the cast | its timing is set (close the three tuning frames) |
| **Enter** | after the cast | lock the frame of the card you are tuning |
| **Backspace** | — | undo: the chosen dog, a removed card, the last arrow, a Freestyle cast mark |
| **Delete** | dog-watch | remove the top card |
| **H / M / E / Esc** | — | Nut / fish / empty / stop without logging (in Practice nothing is logged) |
| **P** | not in an attempt | Practice on / off (v32.52; was Preview) |
| **Space / Enter** | Practice | a new dog; then Space at READY, Space held = B (Jack casts), let go = B up |

**Keys that do not register (v32.53).** A key only reaches the tool when the page has the keyboard. Until v32.52 a number
field you had clicked (*late arrows allowed up to … ms* in the dog-watch options, *an attempt costs … s* in Setup &
review) kept it: Space did not start the attempt and the arrows changed that setting. Since v32.53 the start key always
goes to the tool from a number field, and in an attempt, Practice or a drill every key of the tool does; a button, box,
fold or menu you click lets go of the keyboard after its action; the tool keeps its own number and letter keys from the
browser even when they do nothing (Firefox's *search for text when you start typing* opened its find bar on them, and the
bar keeps every key until you click the page); and a dog key in the first half second after Space at the pier end counts
(it was dropped). When the keyboard is somewhere else (another window, the browser's find bar or address bar) during an
attempt, the lamp says **CLICK THE PAGE**.

### On a phone or a tablet (2026-12-28)
The Lucky Timer and the Farm Timer have a **touch view**: a screen of its own that shows one step at a time (find the dog, line it
up, cast or swing, what came up) with big buttons. Which way your dog faces is set with an **8-way switch**: put a finger on it
and push it that way. The dog on that side lights up and the lever stays there. It counts with the moment your finger got there; passing
over a neighbour counts nothing. Leave the finger on it and follow the dog, or flick it once for each turn; tapping one of the eight
dogs around it does the same. It is the same page with the same tables and the same code: a touch button
makes the very key press the keyboard would make, stamped with the moment the finger lands, so odds, bars and cues are the
same numbers. It opens by itself on a device whose main pointer is a finger, and in a window under 560 pixels. To switch by
hand: **Phone view** at the bottom right of the computer page, **Computer view** in the phone's ☰ menu, or `?view=phone` /
`?view=computer` in the address. The choice stays in that browser. On recent browsers the screen stays on during an attempt, and
Android phones can buzz on the cues (iPhones have no vibration in the browser). The Casting tables, the guides and the other
pages fit a phone too. Your timing is learned per device: practise on the phone before you trust its odds.

Checked on 2026-12-28: the same attempts played by keyboard and by touch gave the same dog, odds, bars, cast and result (ocean:
14 dog lines on 2 game files; farm: 12 mornings of 4 tries on 4 game files), and again in Chrome, Firefox and WebKit, the engine
of Safari (ocean, 3 game files). Not measured yet: a real phone beside a real console.

### Feedback that helps
Your browser and system; what you did; what you expected; what happened. **Copy report** from the attempt list
(Setup & review → Your attempts) gives a text block worth pasting, and "Is the app working?" there tells whether your runs fit the
tables at all.
