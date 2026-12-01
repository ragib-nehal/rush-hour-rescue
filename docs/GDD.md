# RUSH HOUR RESCUE
## Game Design Document

CISC 3667: Game Design and Development
Final Project: Original Digital Game Design and Development

**Ragib Nehal**
Professor Auguste
Brooklyn College
December 1, 2026

Playable game: https://ragib-nehal.itch.io/rush-hour-rescue

> **About this file.** This is the full reference draft of the GDD. Its headings, tables and figure numbers match the Google Doc template **Final Project - Rush Hour Rescue - GDD** (https://docs.google.com/document/d/1gjKyRm92sqIbEkM4-IQLhupcnTCZWMIY3mW10x76LiM/edit), so each section here can be used to fill the matching section there. Facts come from `PLAN.md`, `DEVLOG.md`, `PLAYTESTING.md`, `CREDITS.md`, `ITCH_PAGE.md` and the game's code. Lines marked **TODO(me)** are things only I can confirm. Images are in `docs/screenshots/` unless another path is given; figures that don't exist yet are listed at the end.

---

## Game Overview and Concept

Rush Hour Rescue is a one-button endless flyer set in New York City during an alien attack. A huge mothership hangs over the skyline at rush hour and is pulling New Yorkers, their pets and even taxis into the sky. The player is Rush, an original flying hero, and the only one who can grab them back. Holding the fly button (Space, W, Up, the mouse button or a finger on a touchscreen) thrusts Rush upward, and letting go makes him drop. The player weaves between laser zappers and dodges alien beams while touching as many trapped people and animals as possible. Every rescue scores points, and the run ends the moment Rush hits a laser, a beam or the street. Runs last a minute or two, and the game remembers the best score between sessions, so the player always has something to beat. It runs in a web browser on itch.io and was built in Godot 4.7.

### Genre, Platform, and Setting

- **Genre:** Arcade endless flyer (one-button action)
- **Medium:** Digital game
- **Platform:** Web browser (HTML5 on itch.io), playable with a keyboard, a mouse or a touchscreen
- **Players:** One
- **Engine:** Godot 4.7 (GDScript, Compatibility renderer)
- **Setting:** A New York City street at night, under an alien mothership

The game needs no explanation beyond "hold to fly." The title screen has a How to Play page, and the first few seconds of every run are slow and empty so the player can get used to the controls before anything dangerous appears.

### Main Objective

The player's goal is to rescue as many people, animals and vehicles as possible before crashing. Points come only from rescues: people, dogs and cats are worth +1, and the riskier targets (a person trapped in an alien pod, or a burning taxi on the street) are worth +2. Surviving longer gives more chances to rescue, but the game also gets faster and more dangerous the longer the run lasts. Each run ends in a crash, so the long-term objective is to beat your own best score, which is saved and shown on the title screen.

### Original Combination of Ideas

The controls come from one-button flyers like *Jetpack Joyride*: hold to rise, release to fall. What I added is a rescue layer with a risk/reward choice. In most one-button games the only goal is to survive. In Rush Hour Rescue, many of the people to save float right next to a laser, so the player keeps deciding whether a rescue is worth the risk. Playing safe keeps you alive but scores less, and going for every rescue scores more but ends runs sooner. The setting adds its own twist: the hazards are alien technology (laser zappers and a saucer that aims a beam at you), the targets are being abducted in tractor bubbles, and the rescues include pets, a burning taxi and a person in an alien pod, not only people.

The cover art and title screen are shown in Figures 1 and 2 in Appendix A.

---

## Target Audience

Rush Hour Rescue is for anyone who enjoys short, simple arcade games like *Flappy Bird*, *Jetpack Joyride* and *Crossy Road*: games that are easy to pick up, get harder the longer you last, and make you want "one more run." I designed it so that someone who doesn't usually play games can start in a few seconds, while experienced players still have something to master.

The design serves this audience in four ways:

- **One button.** Hold to fly and release to drop. The same action works on a keyboard, a mouse and a phone screen, so there is nothing to learn before playing.
- **Short runs and an instant restart.** A run lasts about one to three minutes in the browser, and pressing Space on the Game Over screen starts the next one straight away. This is what makes the "one more run" loop work.
- **Difficulty that builds slowly.** The first minute is gentle, so new players can learn the controls. After that the speed keeps rising, and new hazards appear, so the game stays exciting.
- **A score to beat.** The best score is saved between sessions, and the risky rescues near lasers give skilled players a way to score more than a careful player.

The first real audience is my CISC 3667 classmates, who will play it on the class jam page on itch.io without me there to explain it. Because of that, the game has to explain itself through its menus, its How to Play screen and the start hint.

---

## Core Gameplay and Game Systems

Rush Hour Rescue is built from a small number of systems that work together. A game manager tracks the run state, the score and a hidden timer. The hero responds to one button. A spawner builds the level ahead of the player. The hazards and rescue targets move and react on their own, and the interface and sound tell the player what is happening. The sections below explain each part.

### Main Gameplay Loop

Once a run starts, the city scrolls from right to left and the player holds and releases the button to steer Rush up and down. Rescue targets and hazards scroll toward him. Touching a target scores points, shows a "+1" or "+2" popup and plays a chime. Touching a laser, a beam or the street ends the run, and the Game Over screen offers an instant restart. The game gets harder the longer a run lasts, so the loop is: fly, dodge, rescue, crash, and try again to beat the best score.

The gameplay loop is shown in Figure 4 in Appendix A.

### Controls

The game uses one action for flying, so it plays the same way on every device.

| Action | Keyboard | Mouse | Touch |
|---|---|---|---|
| Fly (hold) / drop (release) | Hold Space, W or Up | Hold the left mouse button | Hold a finger on the screen |
| Start a run | First fly press on the Ready screen | Click | Tap |
| Pause / resume | Esc or P | Pause menu buttons | Pause menu buttons |
| Mute / unmute | M | SOUND: ON/OFF button (Title and Pause) | SOUND button |
| Restart after Game Over | Space (after a 0.5 s lock) | Restart button | Restart button |

### Hero Movement

Rush is the only thing the player controls, so his movement was the first thing I built and the thing I tuned the most. Holding fly applies an upward thrust of 1900 px/s², and gravity pulls him down at 950 px/s², so holding gives a net upward acceleration. His speed is capped at 250 px/s going up and 300 px/s going down. The fall cap is higher on purpose: letting go should feel decisive, while climbing should stay easy to control. When Rush is still falling and the player presses fly, a recovery boost multiplies the thrust by 2.4, so pulling out of a dive is quick without making normal climbing jumpy. He can't fly off the top of the screen, and touching the street (y = 250 in the 480×270 game resolution) ends the run.

Rush's sprite tilts up to 18° with his vertical speed, and an orange trail shows while he is thrusting. Only the sprite tilts; the hitbox stays level. His hitbox is a small capsule (radius 6 px, length 32 px) inside a sprite that is about 65 px wide, so near-misses that look like misses really are misses. These values went through three rounds of tuning, which are described in Playtesting and Iteration.

### Rescue Targets and Scoring

There are eight kinds of rescue targets. Four are New Yorkers (an office worker, a kid, a grandma and a street vendor) and two are pets (a dog and a cat). They float in green tractor-beam bubbles with a speech bubble above them: "HELP!", "WOOF!" or "MEW!". The two riskier kinds are a person trapped in an alien pod, which appears next to lasers, and a burning taxi parked on the street with people inside, which can only be reached by flying low over the road. Touching any part of a target's grab area rescues it.

| Rescue | Points | Where it appears |
|---|---|---|
| Office worker | +1 | Floating, next to a laser or in a group |
| Kid | +1 | Floating, next to a laser or in a group |
| Grandma | +1 | Floating, next to a laser or in a group |
| Street vendor | +1 | Floating, next to a laser or in a group |
| Dog | +1 | Floating, next to a laser or in a group |
| Cat | +1 | Floating, next to a laser or in a group |
| Person in an alien pod | +2 | Floating, always next to a laser |
| Burning taxi | +2 | Parked on the street |

The grab areas are deliberately generous: a 19–20 px radius for people and animals, 25 px for the pod, and a zone that reaches about 30 px above the taxi's roof. A target can only be rescued once, and nothing can be rescued after Rush dies.

The rescue kinds are shown in Figures 6 and 7 in Appendix A.

### Hazards

A run ends when Rush touches one of three things:

- Laser zappers. A pink beam stretches between two emitters, set horizontal, vertical or at 45°. The glow is up to 9 px wide, but only the 4 px core and the two emitters kill, so brushing the glow is only a close call.
- The street. If Rush flies too low and touches it, the run is over.
- Alien beams, from 25 seconds into a run. A small saucer slides in at the right edge with a red "!" sign. A dashed red warning line follows Rush's height for the first part of the warning, then locks in place and blinks faster before a green beam fires across the whole screen. Only the middle 8 px of the 12 px beam is deadly. The warning gives the player time to get out of the line, and the game never fires a beam while a laser is near Rush, so the player only faces one hazard at a time.

Figures 8 to 10 in Appendix A show the hazards.

### Level Generation

A spawner builds the level while the player flies, placing "patterns" of objects ahead of Rush. It spaces the patterns by distance travelled, so a gap is the same number of pixels at any speed and only the rising speed makes it harder. The first pattern appears about 3 seconds into a run. There are three patterns:

- Pattern A, the risky rescue: one laser zapper with a rescue target near it. The game's main decision comes from this pattern.
- Pattern B, the safe group: an arc of 2 to 4 people or animals with no hazard, as an easy reward.
- Pattern C, the taxi: a burning taxi parked on the street, used for 12% of patterns.

Three more rules make sure every layout can be survived:

- Every zapper leaves a gap of at least 56 px for Rush to fly through.
- Each zapper's gap has to be reachable from the previous gap in the time it takes to scroll past. The spawner assumes Rush moves up or down at 170 px/s, slower than he really can, so it never asks for a move he can only just make.
- Each risky rescue target is checked for a real path. The spawner sweeps across the pattern, tracks every height Rush could be at, removes the heights the laser blocks, and keeps the target only if Rush can grab it and still get past the laser. If no spot works after 20 tries, the zapper spawns alone.

Figure 11 in Appendix A shows a layout from the spawner.

### The 8 Development Concepts

The game covers all 8 development concepts from the brief. Each one is explained in more detail after the table.

| Concept | How it appears in the game | How it is implemented |
|---|---|---|
| Player Input or Meaningful Interaction | Hold to fly and release to drop; menu buttons, pause and mute; the choice of which rescues to risk | One `fly` input action mapped to Space, W, Up, the mouse and touch; the hero's script applies thrust and gravity every frame |
| Dynamic or Autonomous Behavior | Lasers scroll and pulse, targets bob and wave, the spawner builds the level, the alien beam aims at the player | A spawner places the patterns; lasers, targets and the alien beam each run their own movement and animation; a shared scrolling behavior moves everything left |
| Game Logic and State Management | Title, Ready, Playing, Paused and Game Over states; score, hidden timer, speed | A `GameManager` autoload (a global script) with a state enum and signals; the main scene handles moving between screens |
| Meaningful Interaction Between Game Elements | Rush vs lasers, beams and the street ends the run; Rush vs targets scores points | `Area2D` collisions with hitboxes smaller than the hazards' visuals and grab areas larger than the targets' sprites |
| Player Feedback | +1/+2 popups, sparkles, HUD pop, screen shake and flash, NEW BEST!, warning line, sounds and music | A popup scene for +1 and +2, screen shake and flash in the main scene, HUD animations in the UI, and one sound manager that plays every effect |
| Progression or Difficulty | Speed rises from 220 to 650 px/s, gaps shrink, lasers get longer, rescues get riskier, alien beams unlock at 25 s | The `GameManager` turns the hidden timer into the scroll speed and a 0-to-1 difficulty value, which the spawner reads |
| User Interface and Navigation | Title, How to Play, Ready hint, HUD, Pause and Game Over screens | One UI script builds every screen in code with one theme and the Public Pixel font |
| Persistence or Meaningful Data Management | Best score, runs played, last score, total rescued and the sound setting are kept between sessions | Godot's `ConfigFile`, saved in the user data folder (browser storage on the web build), loaded at startup and saved at the end of each run |

#### Player Input or Meaningful Interaction

The whole game uses one input action, `fly`, mapped to Space, W, the Up arrow, the left mouse button and touch (see Controls). Holding it applies thrust and letting go hands Rush back to gravity, so the player controls his height through timing alone. The input matters because of the choice behind it: every few seconds the player decides whether to fly close to a laser for a rescue or stay safe.

#### Dynamic or Autonomous Behavior

Several parts of the game act on their own. The spawner builds the level procedurally while the player flies (see Level Generation). Lasers scroll and pulse, rescue targets bob and wave out of sync with each other, and the four background layers scroll at different speeds. The alien beam does the most on its own: its warning line follows the player's height, then locks and fires (see Hazards).

#### Game Logic and State Management

A `GameManager` autoload keeps the run in one of four states: Menu, Playing, Paused or Game Over. It also tracks the score, a hidden survival timer that stops while the game is paused, and the scroll speed, and it sends signals when a run starts or ends and when the score changes. Guards keep the logic correct. Points can only be added while Playing, so nothing can be rescued after death, and a run can't end twice and be counted twice in the stats. Restart reloads the whole scene, which clears every hazard and target at once.

#### Meaningful Interaction Between Game Elements

Rush interacts with four kinds of objects, and each contact changes the game. Touching a laser's core or emitters, an alien beam or the street ends the run. Touching a rescue target adds points, removes the target and triggers feedback. The hitboxes are sized for fairness: the deadly part of each hazard is smaller than it looks, and the rescue areas are larger than the targets (see Design Decision 4).

#### Player Feedback

Every action gets a visual and a sound:

- A rescue shows a floating "+1" in green or a bigger "+2" in yellow, a burst of sparkles, and the HUD's SAVED counter popping and turning green, with a chime. The +2 rescues play a double chime, and pets add a bark or a meow.
- A crash shakes the screen and flashes it white. Rush shows a hurt frame and falls to the street, a hit sound plays and the music stops.
- While Rush flies, he tilts with his speed, leaves an orange trail and plays a thrust sound.
- Before an alien beam fires, the saucer shows its red "!" sign and the dashed warning line, and a charging sound plays.
- At the end of a run, the Game Over screen shows the score, with a blinking NEW BEST! and a fanfare when the record is broken.

#### Progression or Difficulty

A hidden timer moves the difficulty from 0 to 1 over 180 seconds. As it rises, the scroll speed goes from 220 to 650 px/s, the gaps shrink, the lasers get longer and risky rescues become more common, and at 25 seconds the alien beam unlocks (see the Progression table). The score comes only from rescues, so surviving and scoring are separate goals.

#### User Interface and Navigation

Every screen is built in code with one theme and the Public Pixel font, so Title, How to Play, Ready, the in-run HUD, Pause and Game Over all match (see Screens). All the menus work with the mouse, the keyboard and touch, and the player can always get back to the title from Pause or Game Over.

#### Persistence or Meaningful Data Management

The game saves the best score, the number of runs played, the last run's score, the total number of people rescued and the sound setting in a save file, using Godot's `ConfigFile`. On the web build the file lives in the browser's storage, so it survives a page reload. It is loaded when the game starts and saved at the end of each run. The title screen's stats bar and the Game Over screen show the saved values, which gives the player a record to beat. The RESET button on the title clears the stats after a second "SURE?" press but keeps the sound setting.

Figures 3 to 13 in Appendix A show gameplay screenshots for this section.

---

## Rules, Challenge, and Progression

### Rules

- Hold fly to rise and let go to fall. Rush can touch the top of the screen but can't fly above it.
- A person, a dog or a cat is worth +1. A person in an alien pod or a burning taxi is worth +2.
- Points come only from rescues. Surviving longer scores nothing by itself.
- The run ends when Rush touches a laser (its core or either emitter), an alien beam or the street.
- Each target counts once, and nothing can be rescued after Rush dies.
- When the run ends, the score is compared with the saved best score and the stats are saved.

### Challenge

The main challenge is choosing between risk and safety. Most patterns put a rescue target next to a laser, so the player keeps deciding whether to fly in close for the points or hang back and survive longer. The +2 targets sit where they are hardest to reach: the pod is always beside a laser, and the taxi is on the street, where the player has to fly low without touching the road. The rising speed adds pressure because the same decision has to be made faster. The alien beams bring a different kind of tension, since the player has to get away from a warning line that is following them.

I wanted every death to feel like the player's own fault, so the spawner follows strict fairness rules (see Level Generation and Design Decision 5).

### Progression

The difficulty rises over the first three minutes of a run and then stays at its maximum. A hidden timer, going from 0 to 1 over 180 seconds, controls everything in the table below. The speed follows an eased curve (`lerp(220, 650, d^1.3)`), so it climbs slowly at first.

| Time into run | Scroll speed | Gaps | Hazards |
|---|---|---|---|
| 0 s | 220 px/s | 280–380 px between patterns | Short lasers (60–95 px), half of patterns are risky rescues |
| 30 s | 261 px/s | Shrinking | Alien beams have started (they unlock at 25 s), one every 9–13 s with a 1.4 s warning |
| 60 s | 323 px/s | Shrinking | Lasers getting longer, risky rescues closer to the beams |
| 120 s | 473 px/s | Shrinking | Beams more frequent, shorter warnings |
| 180 s and after | 650 px/s | 170–250 px | Long lasers (90–135 px), 78% of patterns are risky rescues, a beam every 4.5–7 s with a 0.9 s warning |

The speeds at 30, 60 and 120 seconds were measured in a two-minute test run. In a seeded 150-second test, the number of lasers in each 30-second period went 7, 9, 11, 12 and then 21.

### Beginning and End

A session starts on the title screen, which shows the best score, runs played and last score. Play leads to the Ready screen, where Rush hovers until the first fly press starts the run. The first pattern arrives about 3 seconds later, which gives the player a moment to settle in. There is no way to win, and every run ends in a crash. The Game Over screen waits 0.8 seconds so the player sees what happened. From there, Space or Restart starts a new run from the Ready screen, and Main Menu goes back to the title. The stats are saved, so progress carries over to the next session.

Figures 14 to 16 in Appendix A show the early game, the late game and the Game Over screen.

---

## Important Design Decisions

**1. A 480×270 pixel resolution.** The game renders at a low internal resolution of 480×270 and scales the whole frame up by whole numbers: 3× in the desktop window and 2× on itch.io at 960×540. An art mockup showed that the city background pack and the hero sprites mix cleanly at this size, and whole-number scaling keeps every pixel square so the pixel art never blurs.

**2. One button for everything.** A single fly action works on every device. The audience I wanted can play it straight away, it works the same on a phone and a computer, and the player's attention goes to timing and risk instead of to learning controls.

**3. Difficulty driven by a hidden timer, with gaps measured in distance.** The speed and the difficulty ramp follow survival time, not score. The timer is hidden, so the player just feels the game getting faster. The spawner measures gaps in pixels. With a fixed time interval, the gaps would widen in pixels as the game sped up. Measured in distance, they stay the same size and the speed alone makes them harder.

**4. Hitboxes smaller than hazards look, and rescue areas larger.** Rush's hitbox is smaller than his sprite and stays level when he tilts. Only a laser's 4 px core is deadly inside its 9 px glow, and only the middle 8 px of the 12 px alien beam. Rescue areas go the other way and are larger than the targets. A near-miss that looks like a miss is a miss, and a rescue that looks like it touched counts. This makes the game feel fair and tempts the player to fly close to danger.

**5. The spawner proves every layout is possible.** At top speed a short gap scrolls past in about 0.3 seconds, so random placement could put a laser open only at the top right before one open only at the bottom. The rules in Level Generation prevent this. I had them built before any test failed, because unfair deaths would ruin the game.

**6. The alien beam tracks, then locks.** The warning line follows the player's height for the first part of the warning, then locks in place before the beam fires. Tracking makes the beam feel aimed at the player, and locking gives them time to escape. The game also never fires a beam while a laser is near Rush, so the player deals with one hazard at a time.

**7. The taxi moved to the street, and the riskier targets are worth more.** In the first version the burning taxi floated in a tractor bubble like the people, which made no sense for a car. I moved it onto the road and made the taxi and the alien pod worth +2, since they are harder to reach.

**8. Softer controls, accepting a slightly harder worst case.** My first outside playtest showed that the controls were too sensitive on a touchscreen. After comparing measurements for four sets of values, I lowered the thrust from 2300 to 1900 and raised the dive-recovery boost from 2.0 to 2.4. With the softer thrust, a full-speed dive at the highest difficulty is slightly harder to pull out of. I accepted that instead of making the late-game layouts emptier.

**9. Sound choices.** The lasers have no humming sound, because many are on screen at once and it would get annoying. Pet rescues play a bark or a meow on top of the rescue chime, so the eight kinds sound different as well as look different.

Figures 17 and 18 in Appendix A show related screenshots.

---

## UX, UI, and Accessibility

### Screens

- Title: the game's name; Play, How to Play, SOUND (on/off) and RESET buttons; Quit (desktop only); and a stats bar with BEST, RUNS and LAST on a dark outlined strip so it stays readable over the street.
- How to Play: eight short color-coded lines, white for controls, green for rescues, yellow for the +2 targets, red for hazards, and grey for pause and mute.
- Ready: Rush hovers in place while "HOLD SPACE OR CLICK TO FLY" blinks, so the player starts the run when they are ready.
- HUD: SAVED (the current score) and BEST, kept small so they don't cover the play area.
- Pause: Resume, Restart, Main Menu and SOUND, opened with Esc or P.
- Game Over: GAME OVER, PEOPLE SAVED, a blinking NEW BEST! when the record is broken, BEST, Restart and Main Menu buttons, and "SPACE TO RESTART."

### UX Details

- A run never starts by surprise, because the Ready screen waits for the first fly press. A 0.15 s delay stops the click on Play from also counting as that press.
- The Game Over screen ignores input for 0.5 seconds, so a player still holding Space doesn't skip past their score. After that, Space restarts straight into the Ready screen without going through the title.
- The Game Over screen appears 0.8 seconds after the crash, so the player sees how they died.
- Quit is hidden on the web build, where it would do nothing.
- RESET asks "SURE?" and needs a second press within 3 seconds, so nobody wipes their stats by accident.
- On the title screen the background keeps scrolling slowly so it doesn't look frozen. On a crash it stops completely so the death reads clearly.

### Accessibility and Usability

- The whole game is played with one input, which suits players with limited motor control or little gaming experience.
- Keyboard (three keys), mouse and touch all work for flying and for the menus.
- The M key and the SOUND button turn all audio on and off, and the setting is saved.
- Esc or P pauses the game at any time and freezes everything, including a beam warning.
- The alien beam is announced by a sign, a warning line, a faster blink when it locks and a charging sound, so the warning comes by sight and by sound.
- The first minute is slow and has no beams, which gives new players time to learn.
- Known limits: I haven't checked the colors for colorblind players. The lasers are pink and the beam warning is red on a purple night sky, and the hazards are told apart more by color than by shape. There are no settings for game speed or text size.

### How Feedback and Progression Communicate Performance

During a run, each rescue's value appears where it happened and the SAVED counter pops, so the player knows their score without looking away from Rush. BEST sits next to it and shows how close they are to their record. Progression shows in the speed itself, as the city scrolls faster and beams come more often. At the end, the Game Over screen compares the score with the best and celebrates a new record. Across sessions, the BEST, RUNS and LAST values on the title screen show whether the player is improving.

Figures 19 and 20 in Appendix A show the screens.

---

## Visual or Level Design

### Visual and Aesthetic Direction

The game uses pixel art at 480×270, scaled up without smoothing so every pixel stays sharp. The palette is New York at night: a deep purple sky, a skyline with lit windows, and a street of brownstones and asphalt along the bottom. The hazards and targets use bright colors that stand out against the dark background. The lasers are hot pink with a white core and a magenta glow, the alien beam is green with a red warning line, the tractor bubbles are green and the speech bubbles are white. A grey-purple mothership with chasing rim lights hangs over the skyline to set the scene. The UI uses the Public Pixel font in yellow, white, green and red.

### Assets

- The background is four layers from the City Parallax pixel art pack by Gustavo Saraiva (CC0), drawn at 2× and scrolled at different speeds for depth.
- The hero, rescue targets, street, laser emitters, icon and cover were generated with ChatGPT from prompts I wrote for this project. AI "pixel art" isn't on a true pixel grid, so the hero and props were cleaned up with a Python script written for this project that finds the real grid, samples each cell and hardens the transparency. A Godot tool script sliced and downscaled the rescue sprites, keeping the outlines crisp and lining up each character's frames on its feet.
- The mothership, laser beams, tractor bubbles, speech bubbles and the alien saucer and beam are drawn in code. The free sprites I found for these were smooth, high-resolution art that clashed with the pixel style, and drawing them in code kept them on the pixel grid.
- The font is Public Pixel by GGBotNet (CC0).

### Audio Direction

The audio is 8-bit chiptune to match the pixel art. The music is two tracks by Juhani Junkala (CC0): a title track for the menus and a faster one for runs. The sound effects come from Junkala's 512-sound retro collection. There is a coin chime for +1 rescues and a double chime for +2, a looping engine sound while Rush flies, a hit when he crashes, a charging sound and a laser shot for the alien beam, a fanfare for NEW BEST!, and a click on every button. The cat meow and dog bark come from OpenGameArt (CC0). I trimmed them and gave them a light 8-bit crunch so they fit with the rest. The music sits quietly under the effects, and a small random pitch change keeps repeated sounds from sounding identical.

### Level Design

The level is built from the three patterns in Level Generation: a laser with a risky rescue, a safe arc of 2 to 4 targets, and a taxi on the street. Mixing them gives each run a rhythm of tense moments and easy rewards. Early on the screen feels open, with wide gaps, short lasers and no beams. By the third minute it is crowded and fast, with long lasers, targets tucked close to them and a beam every few seconds (the full values are in the Progression table). The fairness rules keep every layout possible as the level gets harder.

Figures 21 and 22 in Appendix A show the art and level design.

---

## Playtesting and Iteration

### Revisions Before the Playtest

Before anyone else played, I tested the game myself after each step of the plan (eight sessions, all recorded in my playtesting log) and changed it based on what I found:

- The hero was hard to keep in the air. I raised the thrust from 1500 to 2300 px/s² and the maximum rise speed from 230 to 260 px/s. A full-speed fall then stopped in 233 ms instead of about 545 ms.
- The hero changed size between flying and falling, because the AI-generated frames had come out at different scales. I shrank the flying and hurt frames to match the falling one and made the hitbox smaller to fit.
- Some rescue targets near lasers couldn't be reached alive. They passed the distance check, but there was no safe path to them. I added the path check to the spawner, so it keeps a target only if Rush can grab it and still get past the laser.
- The speed rose too fast, twice. First I eased the speed curve (320 to 720 px/s over 150 s). That was still too fast, so I lowered the start to 220 px/s and the top to 650 px/s, and stretched the ramp to 180 seconds.
- The burning taxi floated in a bubble. I moved it onto the street and made it and the alien pod worth +2.
- The taxi was still impossible to grab, because Rush hit the street first. I extended its grab zone about 30 px above the roof.
- Climbing back up after a dive was slow. I added a recovery boost that doubles the thrust, but only while Rush is still falling.
- Some rescues didn't count even when Rush was close. I made the grab areas larger: people and animals went from 14 or 15 px to 19 or 20 px, and the pod from 19 to 25 px.
- The cat said "MEOW!" I changed it to "MEW!" and kept "WOOF!" for the dog.
- The title stats were hard to read over the street. I put them on a dark bar, showed my last score instead of the lifetime total, and added a RESET button.

### A. Playtest Observations

The first outside playtest was on November 30, 2026. A classmate played the web build on a phone (touch) and on a computer. It was the first time anyone besides me had played the game, and the first time it was played on a touchscreen. **TODO(me):** add how the classmate got the build, whether they figured out the controls without my help, and any scores.

The classmate said:

- The game was "sensitive to touch."
- "The acceleration was too quick," especially at the start.
- The dog sound didn't seem to work. The cat's meow was very noticeable, but the dog was silent.

### B. Feedback Analysis

"The acceleration was too quick" could have meant the scroll speed. But the speed had already been slowed twice and starts at only 220 px/s, and next to "sensitive to touch," the comment pointed to the hero's lift. On a touchscreen a short tap is the normal input. I measured that a 0.1-second tap from a hover lifted Rush 26 px, and that he went from a full fall to a full climb in about 0.25 seconds. That felt responsive on a keyboard, but on a phone every tap made him jump.

For the dog, I listened again and couldn't hear the bark either, so I measured the sound files. The bark and the rescue chime started at the same moment, because a value in the code that looked like a delay was actually a small pitch change. The bark is only 0.28 seconds long and is loudest in its first 60 milliseconds, exactly where the chime is loudest, so the chime covered it. The meow has a second loud part after the chime ends, which is why the cat was easy to hear.

### C. Revisions

**Softer thrust.** My first fix lowered the thrust to 1700 and the recovery boost to 1.4. Taps became much softer, but a test with the real spawner showed that pulling out of a dive was now too slow for the fastest layouts. At 180 seconds, a hero already falling at 200 px/s couldn't reach 272 of 361 gaps, compared with 3 before. Raising the boost to 1.8 still left 128 unreachable. I then compared four sets of values:

| Version | Thrust | Recovery boost | Max rise | Result |
|---|---|---|---|---|
| Original | 2300 px/s² | 2.0 | 260 px/s | 0.1 s tap: 26 px; unreachable at 180 s: 3/361 (falling 200 px/s), 5/361 (falling 300 px/s) |
| First attempt | 1700 px/s² | 1.8 | 240 px/s | 0.1 s tap: 11 px; unreachable: 128/361 and 327/361 |
| Rejected candidate | 2000 px/s² | 2.3 | 250 px/s | 0.1 s tap: 21 px; unreachable: 4/361 and 17/361 |
| **Chosen** | **1900 px/s²** | **2.4** | **250 px/s** | **0.1 s tap: 19 px; unreachable: 4/361 and 33/361** |

I chose 1900 / 2.4 / 250. Taps are about 25% smaller, and the climb from a hover takes 0.26 s instead of 0.19 s, so the start feels calmer. Pulling out of a dive stays almost as fast, because the boost only applies while falling. Every candidate except 1700 left no gaps unreachable at 120 and 150 seconds. The trade-off is that at maximum difficulty a full-speed dive is a little harder to recover from (33 of 361 cases instead of 5). The other option was to have the spawner place lasers further apart, which would have made the late game emptier.

**Audible dog bark.** The bark now plays 0.15 seconds after the chime, on a timer that pauses with the game, and its volume went up from -1 dB to +2 dB. The cat is unchanged.

Both changes were tested and uploaded to itch.io the same day. **TODO(me):** add my own check of the new thrust on a phone and a PC, and of the bark on speakers and a phone.

Figures 23 to 25 in Appendix A show these revisions before and after. Figures 18 and 7 show two earlier revisions, the hero size fix and the taxi on the street.

---

## Development Reflection

### Development Process

I planned the project in three phases: a playable version, then playtesting and iteration, then shipping. The playable version was split into nine steps in order of importance: project setup, hero movement, the scrolling background, lasers, rescue targets and scoring, the spawner, the difficulty ramp, menus and saving, and the web build. Each step ended with a "Check," a specific test it had to pass before I moved on, and got its own commit. Hero movement came second because the whole game depends on how flying feels.

Each new feature was tested three ways: a scripted test run in Godot, a separate testing agent that only reports problems, and my own play in the editor. I kept a development log of decisions, problems and tuning changes as I went, and a playtesting log of every playtest. Most of this document comes from those two logs.

The timeline was short. I planned and set up the project on November 26, gathered the art and audio on November 27 and 28, and built Steps 1 to 6 on November 28. Steps 7 to 9 and the sound came on November 29, along with four rounds of my own playtesting. On November 30 I ran the first outside playtest, made the fixes, uploaded the game to itch.io and tested it in a fresh browser. I was one to two days behind the original plan, so playtesting overlapped with building.

### What Went Well

Building the game in small steps, each with a clear check, worked well. The game stayed playable after every step, so problems showed up early and were easy to trace to the last change. Testing each feature with scripts, a test agent and my own play caught many problems before a player could see them. Because I kept the development log as I went, I always knew why a value was set the way it was. Making the spawner prove every layout is possible meant that no playtest found an impossible laser gap. The finished game is what I set out to make: a quick one-button game with a real choice in it.

### Challenges and Solutions

- A gap in the street. Godot's built-in parallax node didn't draw enough copies of my street tile, so a gap of up to 110 px opened at the right edge. I found it by sampling the road pixels over 40 frames, then replaced the node with my own small scrolling layer that draws as many copies as the screen needs. The same test then showed 0 gaps.
- Impossible layouts at high speed. At top speed a gap between lasers passes in about 0.3 seconds, so two lasers with openings at opposite ends of the screen couldn't be survived. I caught this while designing the spawner and added the reachability rule. A separate checker simulated six full two-minute runs with the hero's real physics and found 0 failures.
- My test scripts deleted my real save file. They removed the save file to clean up after each run, which also wiped my own 12-run save. Now every test backs up the save first and restores it afterwards.
- OneDrive broke the web export. I deleted and recreated the build folder inside my OneDrive folder, OneDrive treated it as a sync conflict and renamed it, and the next export failed. I now export into the existing folder without deleting it.

### Working with AI

I used two AI tools. ChatGPT generated the sprites for the hero, the rescue targets, the street, the laser emitters, the icon and the cover from prompts written for this project. Its output wasn't true pixel art, so every image had to be cleaned up and resized before use.

Claude Code wrote the GDScript to my specifications. I designed the game and made all the design and tuning decisions, including the concept, the rescue variety, the controls, the difficulty values and the trade-offs. I gave Claude Code the plan for each step, reviewed and tested what it wrote, and told it what to change after each playtest. I also used it to find CC0 assets, run measurements and comparisons such as the four thrust candidates, and keep the documentation up to date. Two Claude Code agents helped check the work: one tested each feature and only reported problems, and the other checked the documentation against the assignment rubric. The AI wasn't always right the first time. My own playtest found rescue targets that couldn't be reached even though the first automated check had passed, and the first thrust fix broke the late game, so I checked every change myself before keeping it.

### What I Would Do Next

- Check the game for colorblind players, and give the lasers and the beam different shapes as well as different colors.
- Add the power-up I planned but didn't build: an energy meter and a shield.
- Add more hazards, such as alien drones, and more rescue kinds.
- Add a short tutorial run for first-time players and a game speed setting.
- Run more outside playtests, especially on phones, and tune the late game from what they show.

---

## Sources and Assistance

All the third-party art, audio and fonts in the game are CC0 (public domain), and I checked the license on each source page before using it.

### Art Assets

| Asset | Author | Source | License |
|---|---|---|---|
| City Parallax pixel art (4 background layers) | Gustavo Saraiva | https://opengameart.org/content/city-parallax-pixel-art | CC0 |
| Hero "Rush" sprites, street strip, laser emitters, icon, itch.io cover | Generated with ChatGPT (OpenAI) from my prompts, cleaned up for this project | Generated for this project | AI-generated (see AI Assistance) |
| Rescue-target sprites (office worker, kid, grandma, vendor, dog, cat, alien pod, burning taxi) | Generated with ChatGPT (OpenAI) from my prompts and design, sliced and downscaled for this project | Generated for this project | AI-generated (see AI Assistance) |
| Mothership, laser beams, tractor and speech bubbles, alien saucer and beam | Drawn in code for this project | Original | Original |

### Audio

| Asset | Author | Source | License |
|---|---|---|---|
| Title and run music (*5 Chiptunes (Action)*) | Juhani Junkala (SubspaceAudio) | https://opengameart.org/content/5-chiptunes-action | CC0 |
| Rescue chimes, button click, hit, thrust loop, beam charge and fire, NEW BEST! fanfare (*The Essential Retro Video Game Sound Effects Collection*) | Juhani Junkala (SubspaceAudio) | https://opengameart.org/content/512-sound-effects-8-bit-style | CC0 |
| Cat meow ("Meow"), trimmed and processed | IgnasD | https://opengameart.org/content/meow | CC0 |
| Dog bark ("Dog barking mono"), trimmed and processed | Brandon Morris | https://opengameart.org/content/dog-barking-mono | CC0 (dual-licensed with OGA-BY 3.0; used under CC0) |

### Fonts

| Asset | Author | Source | License |
|---|---|---|---|
| Public Pixel | GGBotNet | https://opengameart.org/content/public-pixel-font | CC0 |

### AI Assistance

- ChatGPT image generation (OpenAI) generated the hero, the rescue-target sprites, the street strip, the laser emitters, the icon and the itch.io cover from prompts written for this project. I cleaned up and resized every image before using it.
- ChatGPT (OpenAI), used for text, wrote a prompt for finding sound effects, which I passed to Claude Code. I didn't use its suggested file paths.
- Claude Code (Anthropic): I designed the game and made all the design and tuning decisions. Claude Code wrote the GDScript to my specifications, and I directed, reviewed, tuned and tested it. It also helped with planning, finding CC0 assets, processing the AI art into pixel sprites, choosing and trimming the sound files, running tests and measurements, generating the itch.io page background from the game's own art, and keeping the documentation up to date.

### Tools

- Godot Engine 4.7 (MIT license), the game engine, also used for the web export.
- Git and GitHub for version control.
- Two scripts written for this project, one in Python and one in Godot, to turn the AI images into clean pixel sprites.
- Playwright with Chromium, for testing the web build and the live itch.io page in a fresh browser.
- A local Godot MCP bridge, carried over from the Collect the Coins lab, for project automation.
- itch.io, which hosts the game for the class jam.

---

## Works Cited

Saraiva, Gustavo. "City Parallax Pixel Art." *OpenGameArt.org*, opengameart.org/content/city-parallax-pixel-art.

Junkala, Juhani. "5 Chiptunes (Action)." *OpenGameArt.org*, opengameart.org/content/5-chiptunes-action.

Junkala, Juhani. "The Essential Retro Video Game Sound Effects Collection [512 Sounds]." *OpenGameArt.org*, opengameart.org/content/512-sound-effects-8-bit-style.

IgnasD. "Meow." *OpenGameArt.org*, opengameart.org/content/meow.

Morris, Brandon. "Dog Barking Mono." *OpenGameArt.org*, opengameart.org/content/dog-barking-mono.

GGBotNet. "Public Pixel Font." *OpenGameArt.org*, opengameart.org/content/public-pixel-font.

*Godot Engine*. Version 4.7, Godot Foundation, godotengine.org.

OpenAI. *ChatGPT*. OpenAI, chatgpt.com.

Anthropic. *Claude Code*. Anthropic, claude.com/claude-code.

---

## Appendix A: Screenshots

![Figure 1](art/itch_cover.png)
*Figure 1: The cover art, with Rush flying over the city under the game's title.*

![Figure 2](screenshots/2026-11-30_itch_title.png)
*Figure 2: The title screen, with Play, How to Play, SOUND and RESET, and the BEST / RUNS / LAST stats bar.*

![Figure 3](screenshots/2026-11-30_itch_gameplay_pets.png)
*Figure 3: Core gameplay. Rush flies toward pets in tractor bubbles, with a laser zapper nearby.*

![Figure 4](screenshots/2026-11-30_gameplay_loop.png)
*Figure 4: The gameplay loop: Title, Ready, Playing (with rescues and pausing), Crash and Game Over, then back to Ready or the Title.*

![Figure 5](screenshots/2026-11-28_hero_movement.png)
*Figure 5: Hero movement. Rush rises with his sprite tilted and the thrust trail showing.*

![Figure 6](screenshots/2026-11-29_rescue_kinds.png)
*Figure 6: All eight rescue kinds, in an early version with the taxi still floating in a bubble.*

![Figure 7](screenshots/2026-11-29_taxi_on_street.png)
*Figure 7: The burning taxi parked on the street, worth +2.*

![Figure 8](screenshots/2026-11-28_lasers.png)
*Figure 8: Laser zappers at all four angles: horizontal, vertical and both diagonals.*

![Figure 9](screenshots/2026-11-29_alien_beam_warning.png)
*Figure 9: The alien saucer's red warning line, tracking Rush's height before it locks.*

![Figure 10](screenshots/2026-11-29_alien_beam_fire.png)
*Figure 10: The alien beam firing across the screen.*

![Figure 11](screenshots/2026-11-28_spawner.png)
*Figure 11: A layout from the spawner, with two diagonal zappers and a risky rescue target near each.*

![Figure 12](screenshots/2026-11-29_step8_hud_popup.png)
*Figure 12: The HUD (SAVED and BEST) and a "+1" rescue popup.*

![Figure 13](screenshots/2026-11-29_web_reload_saved.png)
*Figure 13: The title screen after a browser reload, with the best score and stats still saved.*

![Figure 14](screenshots/2026-11-30_itch_gameplay_zapper.png)
*Figure 14: The early game, with slow speed, wide gaps and one laser at a time.*

![Figure 15](screenshots/2026-11-30_late_game.png)
*Figure 15: The late game, 127 seconds into a run. The city scrolls at about 500 px/s, the lasers are longer, and a rescue target sits right in Rush's path. (Captured from a scripted test run with the score display hidden.)*

![Figure 16](screenshots/2026-11-30_itch_gameover.png)
*Figure 16: The Game Over screen with PEOPLE SAVED, NEW BEST! and BEST.*

![Figure 17](screenshots/2026-11-28_art_mockup.png)
*Figure 17: The 480×270 art mockup I used to choose the game's resolution.*

![Figure 18](screenshots/2026-11-28_hero_size_fix.png)
*Figure 18: The hero size fix. The top row is before, with flying on the left and falling on the right at different sizes. The bottom row is after, at the same size.*

![Figure 19](screenshots/2026-11-29_step8_howto.png)
*Figure 19: The How to Play screen.*

![Figure 20](screenshots/2026-11-30_pause.png)
*Figure 20: The Pause screen, with Resume, Restart, Main Menu and SOUND.*

![Figure 21](screenshots/2026-11-28_scrolling_city.png)
*Figure 21: The scrolling city, with four parallax layers, the street and the mothership.*

![Figure 22](screenshots/2026-11-28_civilians.png)
*Figure 22: An early version of the rescue targets, with HELP! bubbles and tractor bubbles, next to a vertical laser.*

![Figure 23](screenshots/2026-11-29_step8_title.png)
*Figure 23: The title screen before my web playtest. Figure 2 shows the later version, with the SOUND and RESET buttons and the readable stats bar.*

![Figure 24](screenshots/2026-11-30_thrust_before_after.png)
*Figure 24: Thrust before and after the outside playtest. Left: a 0.1 s tap now lifts Rush 19 px instead of 26 px. Right: holding fly from a full-speed fall still stops the fall just as fast (about 0.08 s), and only the climb after that is gentler. Computed with the game's movement code at 60 frames per second.*

![Figure 25](screenshots/2026-11-30_bark_timing.png)
*Figure 25: Dog bark timing before and after, measured from the game's sound files at their in-game volumes. Before, the loudest part of the bark was hidden under the rescue chime. After, the bark starts 0.15 s later and 3 dB louder, once the chime has faded.*

![Figure 26](screenshots/2026-11-30_itch_page.png)
*Figure 26: The game's page on itch.io.*

---

## Appendix B: Rescue Kinds and Difficulty Tables

### Rescue Kinds

| Rescue kind | Points | Spawn rule | Sound |
|---|---|---|---|
| Office worker | +1 | Next to a laser (people are 65% of these) or in a safe arc (75% people) | Chime |
| Kid | +1 | Same as the office worker | Chime |
| Grandma | +1 | Same as the office worker | Chime |
| Street vendor | +1 | Same as the office worker | Chime |
| Dog | +1 | Next to a laser (20% animals) or in a safe arc (25% animals) | Chime, then a bark 0.15 s later |
| Cat | +1 | Same as the dog | Chime and a meow |
| Person in an alien pod | +2 | Next to a laser only (15% of risky targets) | Double chime |
| Burning taxi | +2 | Parked on the street, 12% of patterns, only if reachable | Double chime |

The grab areas are a 19 to 20 px radius for people and animals, 25 px for the pod, and a 62×70 px zone for the taxi that reaches about 30 px above its roof. In a seeded two-minute test run, the spawner placed 35 vendors, 28 kids, 21 office workers, 21 grandmas, 17 dogs, 14 cats, 9 pods and 8 taxis.

### Difficulty Ramp

| Time into run | Scroll speed | Gaps | Zapper length | Risky-pattern chance | Beams |
|---|---|---|---|---|---|
| 0 s | 220 px/s | 280–380 px | 60–95 px | 50% | None until 25 s |
| 30 s | 261 px/s | Shrinking | Growing | Rising | Every 9–13 s, 1.4 s warning, 0.5 s fire |
| 60 s | 323 px/s | Shrinking | Growing | Rising | More frequent |
| 120 s | 473 px/s | Shrinking | Growing | Rising | More frequent, shorter warning |
| 180 s and after | 650 px/s | 170–250 px | 90–135 px | 78% | Every 4.5–7 s, 0.9 s warning, 0.65 s fire |

Risky targets also move closer to the lasers as the run goes on, from 70 to 130 px away at the start to 55 to 95 px at 180 seconds.

---

## Images still to make

All 26 figures now exist. Figures 4, 24 and 25 were drawn from the game's own data (the screen flow, the movement code and the sound files). Figures 15 and 20 were captured from the game on 2026-11-30.

Optional extras: my own shot of a +2 taxi or pod rescue popup, and a speed-curve chart (data in the Progression table).
