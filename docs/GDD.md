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

The game starts on the title screen. Pressing Play moves to a Ready screen where Rush hovers in place and a blinking hint says "HOLD SPACE OR CLICK TO FLY." The run begins on the first fly press. During the run the city scrolls from right to left, and the player holds and releases the button to steer Rush up and down. Rescue targets and hazards scroll toward him. Touching a target scores points, shows a "+1" or "+2" popup and plays a chime. Touching a laser, a beam or the street ends the run: the screen shakes and flashes, Rush falls to the street, and the Game Over screen appears showing the number of people saved, the best score and "NEW BEST!" if the record was broken. From there the player can restart instantly or return to the main menu. Every run makes the game a little harder the longer it lasts, so the loop is: fly, dodge, rescue, crash, and try again to beat the best score.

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

The grab areas are deliberately generous (a 19–20 px radius for people and animals, 25 px for the pod, and a zone that reaches about 30 px above the taxi's roof), while the deadly core of a laser is only 4 px wide. This difference is on purpose: rescuing should feel easy, and only real contact with a laser should be punished. A target can only be rescued once, and nothing can be rescued after Rush dies.

The rescue kinds are shown in Figures 6 and 7 in Appendix A.

### Hazards

Three things end a run:

- **Laser zappers.** A pink laser beam stretched between two emitters, set horizontal, vertical or at 45°. The beam glows up to 9 px wide, but only its 4 px core and the two emitters are deadly, so brushing the glow is a close call, not a death.
- **The street.** Flying too low and touching the street ends the run.
- **Alien beams.** From 25 seconds into a run, a small saucer slides in at the right edge with a red "!" sign. A dashed red warning line follows Rush's height for the first part of the warning, then locks in place and blinks faster. Then a green beam fires across the whole screen. Only the middle 8 px of the 12 px beam is deadly. The warning gives the player time to move out of the line, and the game never fires a beam while a laser is near Rush, so there is only one hazard to deal with at a time.

The hazards are shown in Figures 8 to 10 in Appendix A.

### Level Generation

The level is generated as the player flies, by a spawner that places "patterns" of objects ahead of Rush. It measures the space between patterns by distance travelled, not by time, so a gap is the same number of pixels at any speed. This keeps the gaps fair, and the rising speed is what makes them harder. The first pattern appears about 3 seconds into a run. There are three patterns:

- **Pattern A (risky rescue):** one laser zapper with a rescue target placed near it. This pattern carries the game's main decision.
- **Pattern B (safe group):** an arc of 2 to 4 people or animals with no hazard, for an easy reward.
- **Pattern C (taxi):** a burning taxi parked on the street (12% of patterns).

The spawner also follows rules that keep every layout possible:

- Every zapper leaves a gap of at least 56 px for Rush to fly through.
- Each zapper's gap must be reachable from the previous zapper's gap in the time it takes to scroll past. The spawner assumes Rush can move 170 px/s up or down, which is less than his real speed, so it never asks for a move he can only just make.
- Each risky rescue target is checked for a real path. The spawner sweeps across the pattern, tracks every height Rush could be at, removes the heights the laser blocks, and keeps the target only if Rush can grab it and still get past the laser. If no spot works after 20 tries, the zapper spawns alone.

The spawner layout is shown in Figure 11 in Appendix A.

### The 8 Development Concepts

The table below shows how the game demonstrates each of the 8 development concepts in the brief. A short explanation of each one follows.

| Concept | How it appears in the game | How it is implemented |
|---|---|---|
| Player Input or Meaningful Interaction | Hold to fly and release to drop; menu buttons, pause and mute; the choice of which rescues to risk | One `fly` input action mapped to Space, W, Up, the mouse and touch (`project.godot`); thrust and gravity in `scripts/player.gd` |
| Dynamic or Autonomous Behavior | Lasers scroll and pulse, targets bob and wave, the spawner builds the level, the alien beam aims at the player | `scripts/spawner.gd`, `scripts/zapper.gd`, `scripts/civilian.gd`, `scripts/alien_beam.gd`, `scripts/scrolling_object.gd` |
| Game Logic and State Management | Title, Ready, Playing, Paused and Game Over states; score, hidden timer, speed | `GameManager` autoload (`scripts/game_manager.gd`) with a state enum and signals; screen flow in `scripts/main.gd` |
| Meaningful Interaction Between Game Elements | Rush vs lasers, beams and the street ends the run; Rush vs targets scores points | `Area2D` collisions with hitboxes smaller than the hazards' visuals and grab areas larger than the targets' sprites |
| Player Feedback | +1/+2 popups, sparkles, HUD pop, screen shake and flash, NEW BEST!, warning line, sounds and music | `scripts/rescue_popup.gd`, `scripts/main.gd`, `scripts/game_ui.gd`, `scripts/sound.gd` |
| Progression or Difficulty | Speed rises from 220 to 650 px/s, gaps shrink, lasers get longer, rescues get riskier, alien beams unlock at 25 s | `scroll_speed()` and `difficulty()` in `scripts/game_manager.gd`; the ramp in `scripts/spawner.gd` |
| User Interface and Navigation | Title, How to Play, Ready hint, HUD, Pause and Game Over screens | `scripts/game_ui.gd`, built in code with one theme and the Public Pixel font |
| Persistence or Meaningful Data Management | Best score, runs played, last score, total rescued and the sound setting are kept between sessions | `ConfigFile` at `user://save.cfg` (browser storage on the web build), loaded at startup and saved at the end of each run |

#### Player Input or Meaningful Interaction

The whole game is played with one input action, `fly`, which is mapped to Space, W, the Up arrow, the left mouse button and touch (through Godot's mouse emulation). Holding it applies thrust and releasing it lets gravity take over, so the player controls Rush's height through timing alone. The input is meaningful because of the choices it creates: every few seconds the player decides whether to fly close to a laser for a rescue or stay safe. The menus also respond to the mouse, keyboard and touch, Esc or P pauses, and M mutes the sound. Two small rules stop accidental input. The Play click can't also count as the first fly press (a 0.15 s delay), and the Game Over screen ignores input for 0.5 s so a held Space doesn't skip it.

#### Dynamic or Autonomous Behavior

Several parts of the game act on their own. The spawner builds the level procedurally while the player flies, choosing patterns, placing lasers and targets, and checking every layout is possible. Lasers scroll toward the player, their glow pulses, and they remove themselves once they leave the screen. Rescue targets bob gently and wave, each with a random starting point so they don't move in sync. The alien beam is the most autonomous element: the saucer slides in, its warning line follows the player's height, then locks and fires. It reacts to where the player is, but it locks before firing so the player always has time to get out of the way. The background scrolls in four parallax layers at different speeds, and the mothership's lights chase around its rim.

#### Game Logic and State Management

A `GameManager` autoload tracks the run state as one of four values: Menu, Playing, Paused and Game Over. It also tracks the score, a hidden survival timer (which stops while paused) and the current scroll speed, and it sends signals when a run starts, ends or the score changes. The logic has guards: points can only be added while Playing, so nothing can be rescued after death, and a run can't end twice, which would count it twice in the stats. A separate script runs the screen flow: Title, Ready, Playing, Paused, Game Over, then Restart or Main Menu. Restart reloads the whole scene, which clears every hazard and target in one step.

#### Meaningful Interaction Between Game Elements

Rush interacts with four kinds of objects, and each interaction changes the game. Touching a laser's core or emitters, an alien beam or the street ends the run. Touching a rescue target adds points, removes the target and triggers feedback. The hitboxes were designed for fairness: Rush's hitbox is smaller than his sprite and stays level when the sprite tilts, the deadly part of a laser (4 px) is narrower than its glow (9 px), and the deadly part of the alien beam (8 px) is narrower than what is drawn (12 px). The rescue areas work the other way and are larger than the targets, so near-misses on lasers survive and near-misses on rescues still count. The spawner also interacts with the other elements: it won't fire a beam while a laser is near Rush, and it won't place a target that Rush couldn't reach alive.

#### Player Feedback

The game shows the result of each action with visuals and sound:

- **Rescues:** a floating "+1" (green) or a bigger "+2" (yellow), a burst of sparkles, the HUD's SAVED counter pops and turns green, and a chime plays. The +2 rescues play a double chime, and pets add a bark or a meow.
- **Crashes:** the screen shakes and flashes white, Rush shows a hurt frame and falls to the street, and a hit sound plays and the music stops.
- **Movement:** Rush tilts with his speed, an orange trail and a thrust sound play while he is flying.
- **Warnings:** the alien saucer's red "!" sign, the dashed warning line and a charging sound before the beam fires.
- **End of a run:** the Game Over screen shows the score, and a blinking NEW BEST! with a fanfare when the record is broken.

#### Progression or Difficulty

A hidden timer drives the difficulty from 0 to 1 over 180 seconds. The scroll speed rises along an eased curve from 220 px/s to 650 px/s, so the first minute stays gentle and the second minute gets intense. The same timer shortens the gaps between patterns, makes lasers longer, makes risky rescues more common and places them closer to the beams. At 25 seconds new content appears: the alien beam. The beams come more often and give less warning as the run goes on. The timer is hidden, so the player feels the game speed up without watching a clock, and the score comes only from rescues, so surviving and scoring are separate goals.

#### User Interface and Navigation

Every screen is built in code with one theme and the Public Pixel font, so they all look the same. The Title screen has Play, How to Play, SOUND and RESET buttons, Quit (hidden on the web version, where it would do nothing), and a stats bar showing BEST, RUNS and LAST. The How to Play screen explains the controls and scoring in eight short lines. The Ready screen shows a blinking start hint, the HUD shows SAVED and BEST during a run, the Pause screen has Resume, Restart, Main Menu and SOUND, and the Game Over screen shows the score, NEW BEST!, the best score and Restart and Main Menu buttons. All menus work with the mouse, keyboard and touch.

#### Persistence or Meaningful Data Management

The game saves the best score, the number of runs played, the last run's score, the total number of people rescued and the sound setting in a `ConfigFile` at `user://save.cfg`. On the web build this file is kept in the browser's storage, so it survives a page reload. The file is loaded when the game starts and saved at the end of each run. The saved values are shown on the title screen's stats bar and the Game Over screen, which gives the player a record to beat. The RESET button on the title clears the stats after a second "SURE?" press, and keeps the sound setting.

Gameplay screenshots for this section are shown in Figures 3 to 13 in Appendix A.

---

## Rules, Challenge, and Progression

### Rules

- Hold fly to rise and release to fall. Rush can touch the top of the screen but can't fly above it.
- Touching a person, a dog or a cat scores +1. Touching a person in an alien pod or a burning taxi scores +2.
- Points come only from rescues. Survival time doesn't score anything by itself.
- The run ends when Rush touches a laser (its core or either emitter), an alien beam or the street.
- Nothing can be rescued after Rush dies, and each target counts only once.
- When the run ends, the score is compared with the saved best score, and the stats are saved.

### Challenge

The main challenge is the choice between risk and safety. Most patterns put a rescue target next to a laser, so the player keeps deciding whether to fly in close for the points or play safe and survive longer. The +2 targets are placed where they are hardest to reach: the pod is always beside a laser, and the taxi is on the street, where the player has to fly low without touching the road. The rising speed adds pressure, because the same decision has to be made faster. The alien beams add a second kind of tension: when the warning line appears, the player has to move away from a line that follows them.

I wanted every death to feel like the player's own fault, so the challenge has strict fairness rules. Every laser leaves a passage, every gap between lasers is reachable, every risky target can be grabbed and survived, beams never fire while a laser is close to Rush, and the deadly parts of hazards are smaller than they look.

### Progression

The difficulty rises over the first three minutes of a run, then stays at its maximum. A hidden timer (0 to 1 over 180 seconds) controls everything in the table below. The speed follows an eased curve (`lerp(220, 650, d^1.3)`), so it rises slowly at first.

| Time into run | Scroll speed | Gaps | Hazards |
|---|---|---|---|
| 0 s | 220 px/s | 280–380 px between patterns | Short lasers (60–95 px), half of patterns are risky rescues |
| 30 s | 261 px/s | Shrinking | Alien beams have started (they unlock at 25 s), one every 9–13 s with a 1.4 s warning |
| 60 s | 323 px/s | Shrinking | Lasers getting longer, risky rescues closer to the beams |
| 120 s | 473 px/s | Shrinking | Beams more frequent, shorter warnings |
| 180 s and after | 650 px/s | 170–250 px | Long lasers (90–135 px), 78% of patterns are risky rescues, a beam every 4.5–7 s with a 0.9 s warning |

The speed values at 30, 60 and 120 seconds were measured in a two-minute test run. In a seeded 150-second test, the number of lasers per 30-second period rose from 7 to 9, 11, 12 and then 21.

### Beginning and End

A session starts on the title screen, which shows the best score, the number of runs and the last score. Pressing Play leads to the Ready screen, where Rush hovers and the start hint blinks. The run starts on the first fly press, and the first pattern appears about 3 seconds later, so the player has a moment to get used to the controls. There is no way to win: the run always ends with a crash. The Game Over screen appears 0.8 seconds after the crash, so the player sees what happened, and shows the score, the best score and NEW BEST! if it was broken. Pressing Space or Restart starts a new run straight from the Ready screen, and Main Menu returns to the title. The stats are saved, so progress carries over to the next session.

Early-game, late-game, and Game Over screenshots are shown in Figures 14 to 16 in Appendix A.

---

## Important Design Decisions

**1. A 480×270 pixel resolution.** I chose a low internal resolution of 480×270 and scaled the whole frame up by whole numbers (3× in the desktop window, 2× on itch.io at 960×540). An art mockup showed that the city background pack and the hero sprites mix cleanly at this size. Scaling the whole frame keeps every pixel square and stops the pixel art from blurring.

**2. One button for everything.** The game uses a single fly action on every device. This makes it instantly playable for the audience I wanted, works the same on a phone and a computer, and keeps the focus on timing and risk instead of on learning controls.

**3. Difficulty driven by a hidden timer, with gaps measured in distance.** The speed and the difficulty ramp follow survival time, not score, and the timer is hidden so the game simply feels faster. The spawner measures gaps in pixels, not seconds. With a fixed time interval the gaps would get wider in pixels as the game sped up; with distance, the gaps stay the same size and the speed is what makes them harder.

**4. Hitboxes smaller than hazards look, and rescue areas larger.** Rush's hitbox is smaller than his sprite, a laser's deadly core is 4 px inside a 9 px glow, and the alien beam's deadly band is 8 px inside a 12 px beam. Rescue areas are the opposite, 19 to 25 px around targets. If a near-miss looks like a miss, it is a miss, and if a rescue looks like it touched, it counts. This makes the game feel fair and makes the player want to fly close to danger.

**5. The spawner proves every layout is possible.** Random placement can create impossible layouts at high speed. At top speed a short gap scrolls past in about 0.3 seconds, so a laser open only at the top followed by one open only at the bottom would be impossible. The spawner rejects any laser whose gap can't be reached from the previous one, and checks that each risky rescue can be grabbed and survived. I decided this before any test failed, because unfair deaths would ruin the game.

**6. The alien beam tracks, then locks.** The beam's warning line follows the player's height for the first part of the warning and then locks in place before firing. Tracking makes the beam feel aimed at the player, and locking gives them time to escape. The game also never fires a beam while a laser is near Rush, so the player only deals with one hazard at a time.

**7. The taxi was moved to the street, and the riskier targets are worth more.** The first version of the burning taxi floated in a tractor bubble like the people, which didn't make sense for a car. I moved it onto the road and made the taxi and the alien pod worth +2, because they are harder to reach.

**8. Softer controls, accepting a slightly harder worst case.** After my first outside playtest showed that the controls were too sensitive on a touchscreen, I lowered the thrust from 2300 to 1900 and raised the dive-recovery boost from 2.0 to 2.4. I compared four sets of values with measurements before choosing. The softer thrust makes a full-speed dive at the highest difficulty slightly harder to pull out of. I accepted that rather than making late-game layouts emptier.

**9. Sound choices.** I left out a humming sound for the lasers, because many are on screen at once and it would get annoying. Pet rescues add a bark or a meow on top of the rescue chime, so the eight kinds sound different as well as look different.

Related screenshots are shown in Figures 17 and 18 in Appendix A.

---

## UX, UI, and Accessibility

### Screens

- **Title:** the game's name, Play, How to Play, SOUND (on/off) and RESET buttons, Quit (desktop only), and a stats bar with BEST, RUNS and LAST on a dark outlined bar so it stays readable over the street.
- **How to Play:** eight short color-coded lines: white for controls, green for rescues, yellow for the +2 targets, red for hazards, and grey for pause and mute.
- **Ready:** Rush hovers in place and "HOLD SPACE OR CLICK TO FLY" blinks, so the player starts the run when they are ready.
- **HUD:** SAVED (the current score) and BEST, kept small so they don't cover the play area.
- **Pause:** Resume, Restart, Main Menu and SOUND, opened with Esc or P.
- **Game Over:** GAME OVER, PEOPLE SAVED, a blinking NEW BEST! when the record is broken, BEST, and Restart and Main Menu buttons, with "SPACE TO RESTART."

### UX Details

- The Ready screen means a run never starts by surprise. The first fly press starts it, and a 0.15 s delay stops the Play click from also counting as that press.
- The Game Over screen ignores input for 0.5 seconds, so a player still holding Space doesn't skip past their score. After that, Space restarts straight into the Ready screen, without the title.
- The Game Over screen appears 0.8 seconds after the crash, so the player sees how they died.
- Quit is hidden on the web build, where it would do nothing.
- RESET asks "SURE?" and needs a second press within 3 seconds, so stats can't be wiped by accident.
- The background keeps scrolling slowly on the title screen so it doesn't look frozen, and stops completely on a crash so the death reads clearly.

### Accessibility and Usability

- **One button:** the whole game is played with one input, which suits players with limited motor control or little gaming experience.
- **Several input devices:** keyboard (three keys), mouse and touch all work for flying and the menus.
- **Mute:** the M key and the SOUND button turn all audio on and off, and the setting is saved.
- **Pause at any time** with Esc or P, which freezes the game, including any beam warning.
- **Warnings before danger:** the alien beam is announced by a sign, a warning line, a faster blink when it locks, and a charging sound, so it is signalled by sight and by sound.
- **A gentle start:** the first minute is slow and has no beams, which gives new players time to learn.
- **Known limits:** I haven't checked the colors for colorblind players. The lasers are pink and the beam warning is red on a purple night sky, and the hazards are told apart by color more than by shape. There are no settings for game speed or text size.

### How Feedback and Progression Communicate Performance

During a run, each rescue shows its value on the spot (+1 in green, a bigger +2 in yellow) with sparkles and a chime, and the SAVED counter in the corner pops, so the player always knows their score without looking away from Rush. The BEST value next to it shows how close they are to their record. Progression is communicated through the speed itself: the street and the four background layers scroll faster, and the beams arrive more often. A crash is unmistakable: the screen shakes and flashes, the music stops and Rush falls. At the end of the run the Game Over screen compares the score with the best, and NEW BEST! with a fanfare rewards a new record. Over several sessions, the title screen's BEST, RUNS and LAST values show how the player is improving.

Screenshots of the screens are shown in Figures 19 and 20 in Appendix A.

---

## Visual or Level Design

### Visual and Aesthetic Direction

The game uses pixel art at 480×270, scaled up without smoothing so every pixel stays sharp. The palette is a New York night: a deep purple sky, a skyline with lit windows, and a street of brownstones and asphalt at the bottom. Against this dark background the hazards and targets use bright colors that stand out: the lasers are hot pink with a white core and a magenta glow, the alien beam is green with a red warning line, the tractor bubbles are green, and the speech bubbles are white. A grey-purple mothership with chasing rim lights hangs over the skyline to set the scene. The UI uses the Public Pixel font in yellow, white, green and red.

### Assets

- **Background:** four layers from the City Parallax pixel art pack by Gustavo Saraiva (CC0), drawn at 2× and scrolled at different speeds for depth.
- **Hero, rescue targets, street, laser emitters, icon and cover:** generated with ChatGPT from prompts I wrote for this project. AI "pixel art" isn't on a true pixel grid, so the hero and props were cleaned up with a script (`tools/art/depixel.py`) that finds the real grid, samples each cell and hardens the transparency. The rescue sprites were sliced and downscaled with a Godot tool script that keeps outlines crisp and aligns each character's frames on its feet.
- **Drawn in code:** the mothership, the laser beams, the tractor bubbles, the speech bubbles and the alien saucer and beam. The free sprites I found for these were smooth, high-resolution art that clashed with the pixel style, and drawing them in code kept them on the pixel grid.
- **Font:** Public Pixel by GGBotNet (CC0).

### Audio Direction

The audio is 8-bit chiptune to match the pixel art. The music is two tracks by Juhani Junkala (CC0): a title track for the menus and a faster track during runs. The sound effects come from Junkala's 512-sound retro collection: a coin chime for +1 rescues and a double chime for +2, a looping engine sound while Rush flies, a hit when he crashes, a charging sound and a laser shot for the alien beam, a fanfare for NEW BEST!, and a click for every button. The cat meow and dog bark come from OpenGameArt (CC0); I trimmed them and gave them a light 8-bit crunch so they fit with the rest. The music is mixed quietly under the effects, and a small random pitch change stops repeated sounds from sounding identical.

### Level Design

The level is made from three patterns (described in Level Generation): a laser with a risky rescue, a safe arc of 2 to 4 targets, and a taxi on the street. Mixing them gives the run a rhythm of tense moments and easy rewards. Early in a run, half of the patterns are risky, the gaps are wide, the lasers are short and there are no beams, so the screen feels open. As the run goes on, the gaps shrink from 280–380 px to 170–250 px, the lasers grow from 60–95 px to 90–135 px, risky patterns rise to 78% of the total, rescue targets sit closer to the lasers, and the alien beams come every few seconds. By the third minute the screen is crowded and fast. The spawner's fairness rules keep every layout possible, so the level gets harder without becoming unfair.

Art and level screenshots are shown in Figures 21 and 22 in Appendix A.

---

## Playtesting and Iteration

### Revisions Before the Playtest

Before anyone else played, I tested the game myself after each step of the plan (Sessions 1 to 8 in `PLAYTESTING.md`) and changed it based on what I found:

- **The hero was hard to keep in the air.** Thrust 1500 → 2300 px/s² and maximum rise speed 230 → 260 px/s. A full-speed fall now stopped in 233 ms instead of about 545 ms.
- **The hero changed size between flying and falling.** The AI-generated frames had come out at different scales. I shrank the flying and hurt frames to match the falling one and made the hitbox smaller to fit.
- **Some rescue targets near lasers couldn't be reached alive.** They passed the distance check but there was no safe path to them. I added the path check to the spawner, which only keeps a target if Rush can grab it and still get past the laser.
- **The speed rose too fast, twice.** First I eased the speed curve (320 → 720 px/s over 150 s). It was still too fast, so I lowered the start to 220 px/s, the top to 650 px/s and stretched the ramp to 180 seconds.
- **The burning taxi floated in a bubble.** I moved it onto the street and made it and the alien pod worth +2.
- **The taxi was still impossible to grab** because Rush hit the street first. I extended its grab zone about 30 px above the roof.
- **Getting back up after a dive was slow.** I added a recovery boost that doubles the thrust only while Rush is still falling.
- **Some rescues didn't count even when Rush was close.** I made the grab areas larger (people and animals 14–15 → 19–20 px, the pod 19 → 25 px).
- **The cat said "MEOW!"** I changed it to "MEW!" and kept "WOOF!" for the dog.
- **The title stats were hard to read** over the street. I put them on a dark bar, showed my last score instead of the lifetime total, and added a RESET button.

### A. Playtest Observations

The first outside playtest was on November 30, 2026, with a classmate who played the web build on a phone (touch) and on a computer. It was the first time anyone besides me had played, and the first time the game was played on a touchscreen. **TODO(me):** add how the classmate got the build, whether they figured out the controls without my help, and any scores.

The classmate's comments:

- The game was "sensitive to touch."
- "The acceleration was too quick," especially at the start.
- The dog sound didn't seem to work. The cat's meow was very noticeable, but the dog was silent.

### B. Feedback Analysis

"The acceleration was too quick" could have meant the scroll speed, but the speed had already been slowed twice and starts at only 220 px/s. Together with "sensitive to touch," it pointed to the hero's lift. On a touchscreen, a short tap is the normal input, and I measured that a 0.1-second tap from a hover lifted Rush 26 px, and he went from a full fall to a full climb in about 0.25 seconds. On a keyboard this felt responsive, but on a phone each tap made him jump.

For the dog, I listened again and couldn't hear the bark either, so I measured the sound files. The bark and the rescue chime were starting at the same moment: a value in the code that looked like a delay was actually a small pitch change. The bark is only 0.28 seconds long and is loudest in its first 60 milliseconds, exactly where the chime is loudest, so the chime covered it. The meow has a second loud part after the chime ends, which is why the cat was easy to hear.

### C. Revisions

**Softer thrust.** My first fix lowered the thrust to 1700 and the recovery boost to 1.4. Taps became much softer, but a test of the real spawner showed that pulling out of a dive was now too slow for the fastest layouts: at 180 seconds, 272 of 361 gaps couldn't be reached by a hero who was already falling at 200 px/s, compared with 3 before. Raising the boost to 1.8 still left 128 unreachable. I then compared four sets of values:

| Version | Thrust | Recovery boost | Max rise | Result |
|---|---|---|---|---|
| Original | 2300 px/s² | 2.0 | 260 px/s | 0.1 s tap: 26 px; unreachable at 180 s: 3/361 (falling 200 px/s), 5/361 (falling 300 px/s) |
| First attempt | 1700 px/s² | 1.8 | 240 px/s | 0.1 s tap: 11 px; unreachable: 128/361 and 327/361 |
| Rejected candidate | 2000 px/s² | 2.3 | 250 px/s | 0.1 s tap: 21 px; unreachable: 4/361 and 17/361 |
| **Chosen** | **1900 px/s²** | **2.4** | **250 px/s** | **0.1 s tap: 19 px; unreachable: 4/361 and 33/361** |

I chose 1900 / 2.4 / 250. Taps are about 25% smaller, the climb from a hover takes 0.26 s instead of 0.19 s so the start feels calmer, and pulling out of a dive stays almost as fast because the boost only applies while falling. All the candidates except 1700 had no unreachable gaps at 120 and 150 seconds. The trade-off I accepted is that at maximum difficulty, a full-speed dive is a little harder to recover from (33 of 361 cases instead of 5). The alternative was to make the spawner place lasers further apart, which would have made the late game emptier.

**Audible dog bark.** The bark now plays 0.15 seconds after the chime, on a timer that pauses with the game, and its volume was raised from -1 dB to +2 dB. The cat is unchanged.

Both changes were tested and uploaded to itch.io the same day. **TODO(me):** add my own check of the new thrust on a phone and a PC, and of the bark on speakers and a phone.

Before-and-after screenshots of these revisions are shown in Figures 23 to 25 in Appendix A. Figures 18 and 7 also show earlier revisions (the hero size fix and the taxi on the street).

---

## Development Reflection

### Development Process

I planned the project in three phases: a playable version, then playtesting and iteration, then shipping. I broke the playable version into nine steps, in order of importance: project setup, hero movement, the scrolling background, lasers, rescue targets and scoring, the spawner, the difficulty ramp, menus and saving, and the web build. Each step ended with a "Check," a specific test it had to pass before I moved on, and its own commit. Hero movement came second because the whole game depends on how flying feels.

After each step, the new feature was tested in three ways: a scripted test run in Godot, a separate testing agent that only reports problems, and my own hands-on play in the editor. I recorded decisions, problems and tuning changes in a development log as I went, and recorded every playtest in a playtesting log, which is where most of this document comes from.

The timeline was short. I planned and set up the project on November 26, gathered the art and audio on November 27 and 28, and built Steps 1 to 6 on November 28. Steps 7 to 9 and the sound came on November 29, along with four rounds of my own playtesting. On November 30 I ran the first outside playtest, made the fixes, uploaded the game to itch.io and tested it in a fresh browser. I was one to two days behind the original plan, so playtesting overlapped with building.

### What Went Well

Building the game in small steps, each with a clear check, worked well. Every step left the game playable, so problems showed up early and were easy to trace to the last change. Testing each feature with scripts, a test agent and my own play caught many problems before a player would have seen them. Keeping the development log as I went meant I always knew why a value was set the way it was. The decision to make the spawner prove every layout is possible paid off: no playtest found an impossible laser gap. The game came together as I imagined it: a quick one-button game with a real choice in it.

### Challenges and Solutions

- **A gap in the street.** Godot's built-in parallax node didn't draw enough copies of my street tile, so a gap of up to 110 px opened at the right edge. I found it by sampling the road pixels over 40 frames, replaced the node with my own small scrolling layer that draws as many copies as the screen needs, and the same test then showed 0 gaps.
- **Impossible layouts at high speed.** At top speed a gap between lasers passes in about 0.3 seconds, so two lasers with openings at opposite ends of the screen would be impossible. I caught this while designing the spawner and added the reachability rule. A separate checker that simulated six full two-minute runs with the hero's real physics found 0 failures.
- **Distance from a laser isn't the same as reachability.** My first checker only measured how far rescue targets were from the beams, and it passed, but in my playtest some targets still couldn't be grabbed alive. I changed the spawner to track every height the hero could reach through the pattern and only keep targets on a surviving path.
- **The softer controls broke the late game.** Lowering the thrust for touch players made many fast gaps unreachable after a dive. I measured four candidates and chose the one that softened taps while keeping dive recovery fast.
- **My test scripts deleted my real save file.** The scripts removed the save file to clean up after each run, which also wiped my own 12-run save. I changed the process so every test backs the save up first and restores it afterwards.
- **OneDrive broke the web export.** I deleted and recreated the build folder inside my OneDrive folder, OneDrive treated it as a sync conflict and renamed it, and the next export failed. I now export into the existing folder without deleting it.

### Working with AI

I used two AI tools. ChatGPT generated the sprites for the hero, the rescue targets, the street, the laser emitters, the icon and the cover from prompts written for this project. Its output wasn't true pixel art, so every image had to be cleaned up and resized before use.

Claude Code wrote the GDScript to my specifications. I designed the game and made all the design and tuning decisions: the concept, the rescue variety, the controls, the difficulty values and the trade-offs. I gave Claude Code the plan for each step, reviewed and tested what it wrote, and told it what to change after each playtest. I also used it to find CC0 assets, run measurements and comparisons (for example, the four thrust candidates), and keep the documentation up to date. Two Claude Code agents helped check the work: one tested each feature and only reported problems, and one checked the documentation against the assignment rubric. AI output wasn't always right the first time. For example, my own playtest showed that some rescue targets were unreachable even though the first automated check passed, and the first thrust fix broke the late game, so I checked every change myself before keeping it.

### What I Would Do Next

- Check the game for colorblind players and give the lasers and the beam a different shape as well as a different color.
- Add the power-up I planned but didn't build: an energy meter and a shield.
- Add more hazards, such as alien drones, and more rescue kinds.
- Add a short tutorial run for first-time players, and a setting for game speed.
- Run more outside playtests, especially on phones, and tune the late game from them.

---

## Sources and Assistance

All third-party art, audio and fonts in the game are CC0 (public domain). I checked the license on each source page before using it. The full list, including which files were modified and how, is in `docs/CREDITS.md` in the source files.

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

- **ChatGPT image generation (OpenAI):** generated the hero, the rescue-target sprites, the street strip, the laser emitters, the icon and the itch.io cover from prompts written for this project. I cleaned up and resized every image before using it.
- **ChatGPT (OpenAI), text:** wrote a prompt for finding sound effects, which I passed to Claude Code. Its suggested file paths were not used.
- **Claude Code (Anthropic):** I designed the game and made all the design and tuning decisions. Claude Code wrote the GDScript to my specifications, and I directed, reviewed, tuned and tested it. It also helped with planning, finding CC0 assets, processing the AI art into pixel sprites, choosing and trimming the sound files, running tests and measurements, generating the itch.io page background from the game's own art, and keeping the documentation up to date.

### Tools

- **Godot Engine 4.7** (MIT license): game engine and web export.
- **Git and GitHub:** version control.
- **`tools/art/depixel.py`** and **`tools/art/slice_civilians.gd`:** scripts written for this project to turn the AI images into clean pixel sprites.
- **Playwright with Chromium:** testing the web build and the live itch.io page in a fresh browser.
- **A local Godot MCP bridge** (carried over from the Collect the Coins lab): project automation.
- **itch.io:** hosting the game for the class jam.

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
*Figure 1: The cover art, with Rush flying over the city and the game's title.*

![Figure 2](screenshots/2026-11-30_itch_title.png)
*Figure 2: The title screen, with Play, How to Play, SOUND and RESET, and the BEST / RUNS / LAST stats bar.*

![Figure 3](screenshots/2026-11-30_itch_gameplay_pets.png)
*Figure 3: Core gameplay: Rush flying toward pets in tractor bubbles, with a laser zapper nearby.*

![Figure 4](screenshots/2026-11-30_gameplay_loop.png)
*Figure 4: The gameplay loop: Title, Ready, Playing (with rescues and pausing), Crash and Game Over, then back to Ready or the Title.*

![Figure 5](screenshots/2026-11-28_hero_movement.png)
*Figure 5: Hero movement: Rush rising, with his sprite tilted and the thrust trail showing.*

![Figure 6](screenshots/2026-11-29_rescue_kinds.png)
*Figure 6: All eight rescue kinds in the game (an early version, with the taxi still floating in a bubble).*

![Figure 7](screenshots/2026-11-29_taxi_on_street.png)
*Figure 7: The burning taxi parked on the street, worth +2.*

![Figure 8](screenshots/2026-11-28_lasers.png)
*Figure 8: Laser zappers at all four angles: horizontal, vertical and both diagonals.*

![Figure 9](screenshots/2026-11-29_alien_beam_warning.png)
*Figure 9: The alien saucer's red warning line, tracking Rush's height before it locks.*

![Figure 10](screenshots/2026-11-29_alien_beam_fire.png)
*Figure 10: The alien beam firing across the screen.*

![Figure 11](screenshots/2026-11-28_spawner.png)
*Figure 11: A layout from the spawner: two diagonal zappers, each with a risky rescue target nearby.*

![Figure 12](screenshots/2026-11-29_step8_hud_popup.png)
*Figure 12: The HUD (SAVED and BEST) and a "+1" rescue popup.*

![Figure 13](screenshots/2026-11-29_web_reload_saved.png)
*Figure 13: The title screen after a browser reload, showing that the best score and stats were saved.*

![Figure 14](screenshots/2026-11-30_itch_gameplay_zapper.png)
*Figure 14: The early game: slow speed, wide gaps and one laser at a time.*

![Figure 15](screenshots/2026-11-30_late_game.png)
*Figure 15: The late game, 127 seconds into a run: the city scrolls at about 500 px/s, with longer lasers and a rescue target right in Rush's path. (Captured from a scripted test run with the score display hidden.)*

![Figure 16](screenshots/2026-11-30_itch_gameover.png)
*Figure 16: The Game Over screen with PEOPLE SAVED, NEW BEST! and BEST.*

![Figure 17](screenshots/2026-11-28_art_mockup.png)
*Figure 17: The art mockup at 480×270 that I used to choose the game's resolution.*

![Figure 18](screenshots/2026-11-28_hero_size_fix.png)
*Figure 18: The hero size fix. Top row before (flying on the left, falling on the right, at different sizes); bottom row after (the same size).*

![Figure 19](screenshots/2026-11-29_step8_howto.png)
*Figure 19: The How to Play screen.*

![Figure 20](screenshots/2026-11-30_pause.png)
*Figure 20: The Pause screen, with Resume, Restart, Main Menu and SOUND.*

![Figure 21](screenshots/2026-11-28_scrolling_city.png)
*Figure 21: The scrolling city, with four parallax layers, the street and the mothership.*

![Figure 22](screenshots/2026-11-28_civilians.png)
*Figure 22: An early version of the rescue targets, with HELP! bubbles and tractor bubbles, next to a vertical laser.*

![Figure 23](screenshots/2026-11-29_step8_title.png)
*Figure 23: The title screen before my web playtest. Compare with Figure 2, which added the SOUND and RESET buttons and the readable stats bar.*

![Figure 24](screenshots/2026-11-30_thrust_before_after.png)
*Figure 24: Thrust before and after the outside playtest. Left: a 0.1 s tap now lifts Rush 19 px instead of 26 px. Right: when holding fly from a full-speed fall, the fall still stops just as fast (about 0.08 s), and only the climb after that is gentler. Computed with the game's movement code at 60 frames per second.*

![Figure 25](screenshots/2026-11-30_bark_timing.png)
*Figure 25: Dog bark timing before and after, measured from the game's sound files at their in-game volumes. Before, the bark's loudest part was hidden under the rescue chime. After, the bark starts 0.15 s later and 3 dB louder, once the chime has faded.*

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

Grab areas: 19–20 px radius for people and animals, 25 px for the pod, and a 62×70 px zone for the taxi that reaches about 30 px above its roof. In a seeded two-minute test run the spawner placed 35 vendors, 28 kids, 21 office workers, 21 grandmas, 17 dogs, 14 cats, 9 pods and 8 taxis.

### Difficulty Ramp

All values change smoothly from the start value to the end value over the first 180 seconds of a run.

| Time into run | Scroll speed | Gaps | Zapper length | Risky-pattern chance | Beams |
|---|---|---|---|---|---|
| 0 s | 220 px/s | 280–380 px | 60–95 px | 50% | None until 25 s |
| 30 s | 261 px/s | Shrinking | Growing | Rising | Every 9–13 s, 1.4 s warning, 0.5 s fire |
| 60 s | 323 px/s | Shrinking | Growing | Rising | More frequent |
| 120 s | 473 px/s | Shrinking | Growing | Rising | More frequent, shorter warning |
| 180 s and after | 650 px/s | 170–250 px | 90–135 px | 78% | Every 4.5–7 s, 0.9 s warning, 0.65 s fire |

Risky targets also move closer to the lasers, from 70–130 px at the start to 55–95 px at 180 seconds.

---

## Images still to make

All 26 figures now exist. Figures 4, 24 and 25 were drawn from the game's own data (the screen flow, the movement code and the sound files). Figures 15 and 20 were captured from the game on 2026-11-30.

Optional extras: my own shot of a +2 taxi or pod rescue popup, and a speed-curve chart (data in the Progression table).
