<!-- Exported from the Google Doc "Ragib Nehal - Final Project - Rush Hour Rescue - GDD" (the main source). -->

# RUSH HOUR RESCUE

## Game Design Document

CISC 3667: Game Design and Development

Final Project: Original Digital Game Design and Development

Ragib Nehal

Professor Auguste

Brooklyn College

December 1, 2026

Playable game: [itch.io Class Game Jam link]

## Game Overview and Concept

Rush Hour Rescue is a one-button endless flyer set in New York City during an alien invasion. A huge mothership appears over the skyline at rush hour and is abducting New Yorkers, their pets, and even taxi drivers. Our hero is Rush, an original hero who can fly and is the only one capable of saving the city. Holding the fly button (Space, W,  Up Arrow, or mouse on desktop and a finger on a touchscreen) thrusts Rush upward, and letting go makes him drop. The player weaves between the laser zappers and dodges alien beams while grabbing as many people and animals as possible. Every rescue scores points, and the run ends the moment Rush hits a zapper or a beam, or falls on the street. Runs last for as long as players can continue. The game saves the best score and updates it each run. Players can challenge themselves and their friends to try and beat their high scores. The game runs on the web on itch.io, and it was built on Godot 4.7.

### Genre, Platform, and Setting

- **Genre:** Action and Arcade-inspired endless flyer
- **Medium:** Digital game
- **Platform:** Web browser, can be played with keyboard, mouse, or a touchscreen
- **Players:** One
- **Engine:** Godot 4.7 with GDScript and Compatibility renderer
- **Setting:** A New York City street at night, under an alien invasion

### Main Objective

The main objective is to rescue as many people as possible before crashing, which includes animals as well. Points in the game can only come from rescues: people, dogs and cats in the air are worth +1, and the riskier targets, like people in the alien pod and a burning taxi, are worth +2. The longer you survive, the more people you can rescue, but you will also be flying at higher speeds, so the runs progressively get more difficult. Each run ends in a crash, so the long-term objective is to beat your best score. 

### Original Combination of Ideas

The controls come from one of my favorite games: *Jetpack Joyride.* The controls are simply hold to rise and release to fall. Since the whole theme of the game is based around the idea of saving people, the hero gains points by saving people. In Rush Hour Rescue, the player has to decide whether a rescue is worth it. People or animals may appear close to lasers, and a tricky maneuver may result in the player getting zapped. You may choose to not perform the tricky saves and try to go for the safer options, but you have fewer chances of getting the highest possible score. The setting of the game shows New York City at night, with an alien mother ship hovering in the background. The lasers, zappers, alien pods, and bubbles are all alien-technology-themed. 

The cover art and title screen are shown in Figures 1 and 2 in Appendix A.

## Target Audience

Rush Hour Rescue is for anyone that enjoys short, simple arcade games like *Flappy Bird, Jetpack Joyride* and *Crossy Road*. These are games that are easy to pick up but get harder the longer you last. It builds on the addictive nature of these games, and players always want to try “one more run”. A casual gamer can play this game, or even a competitive gamer can enjoy this on the go. 

The design serves this audience in four ways:

- One button. Hold to fly and release to drop. The same action works on a keyboard, a mouse and a phone screen, so there is nothing to learn before playing.
- Short runs and an instant restart. A run lasts about one to three minutes in the browser, and pressing Space on the Game Over screen starts the next one straight away. This is what makes the "one more run" loop work.
- Difficulty that builds slowly. The first minute is gentle, so new players can learn the controls. After that the speed keeps rising, and new hazards appear, so the game stays exciting.
- A score to beat. The best score is saved between sessions, and the risky rescues near lasers give skilled players a way to score more than a careful player.

With the instructions page readily available, anyone can start playing right away.

## Core Gameplay and Game Systems

Rush Hour Rescue is built on a small number of systems that work together to bring the game to life. A game manager tracks the run state, the score, and the hidden game timer. The hero responds to one button or touch. A spawner builds the level ahead of the player. The hazards and rescue targets move and react on their own, and the interface and sound effects give the player feedback (i.e., points, falls, animal sounds). 

### Main Gameplay Loop

When a run begins, the urban background continuously moves laterally across the screen while the player uses single-button controls to maneuver Rush vertically. Obstacles and civilian targets advance toward the character from the right. Intersecting with a rescue item adds to the score, triggers a numerical indicator (+1 or +2), and produces an auditory cue. Collision with hazard lasers, alien weaponry, or the ground surface immediately terminates the attempt, bringing up a Game Over display with a prompt for a quick restart. Environmental speed increases over time, creating a core loop centered around flight management, hazard evasion, target retrieval, run termination, and attempting to surpass previous records.

The gameplay loop diagram is illustrated in Figure 4 in Appendix A.

### Controls

The game uses one action for flying, so it plays the same on every device.

| Action | Keyboard | Mouse | Touch |
|---|---|---|---|
| Fly (hold) / drop (release) | Hold Space, W or Up | Hold the left mouse button | Hold a finger on the screen |
| Start a run | First fly press on the Ready screen | Click | Tap |
| Pause / resume | Esc or P | Pause menu buttons | Pause menu buttons |
| Mute / unmute | M | SOUND: ON/OFF button (Title and Pause) | SOUND button |
| Restart after Game Over | Space | Restart button | Restart button |

### Hero Movement

Direct player control is centered entirely on Rush, making his vertical flight mechanics the initial focus of development and iterative tuning. Pressing the input action delivers an upward thrust that overcomes a constant gravity, so holding it makes Rush climb. Rise and fall speeds are capped, with the fall faster than the climb, so descending feels sharp and deliberate while ascent stays precise. To prevent sluggishness when changing direction mid-descent, pressing fly while falling applies a recovery boost, giving quick stabilization without making normal climbs jerky. Rush cannot fly above the top of the screen, and touching the street ends the run.

Visual feedback includes a sprite that tilts with his speed and an orange thruster trail while the button is held. While the sprite tilts, the hitbox stays level, and it is smaller than the sprite, so close calls pass safely without unfair collisions. These flight parameters were refined across multiple testing passes, as detailed in the Playtesting and Iteration section.

### Rescue Targets and Scoring

There are eight kinds of rescue targets. Four are New Yorkers, which include an office worker, a kid, a grandma and a street vendor. The two animals are a dog and a cat. All targets float in green tractor-beam bubbles with a speech bubble above them yelling “HELP”, “WOOF!” or “MEW!”. The two riskier targets are the people trapped in an alien pod and the burning taxi parked on the street. Both targets appear next to lasers which make them more difficult to save. The rescue collision boundary is generous enough to register the hero when he’s close to the target. 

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

### Hazards

A run ends when Rush touches one of three things:

- Laser zappers. A pink beam stretches between two emitters, set horizontally, vertically or diagonally. Only the bright core and the emitters are deadly, so brushing the outer glow is just a close call.
- The street. If Rush flies too low and touches it, the run is over.
- Alien beams, from 25 seconds into a run. A small saucer appears at the right edge with a red "!" sign. A dashed red warning line follows Rush's height, then locks in place and blinks faster before a green beam fires across the screen. The game never fires a beam while a laser is near Rush, so the player only faces one hazard at a time.

Figures 7 to 9 in Appendix A show the hazards.

### Level Generation

A spawner builds the level while the player flies, placing "patterns" of objects ahead of Rush. It spaces them by distance travelled, so the rising speed alone makes the gaps harder. There are three patterns:

- Pattern A, the risky rescue: a laser zapper with a rescue target near it. This is where the game's main decision comes from.
- Pattern B, the safe group: an arc of people or animals with no hazard, as an easy reward.
- Pattern C, the taxi: a burning taxi parked on the street, which appears less often.

Three rules make sure every layout can be survived:

- Every zapper leaves a gap wide enough for Rush to fly through.
- Each gap has to be reachable from the previous one in the time it takes to scroll past, using a speed slower than Rush's real speed so no move is too tight.
- Each risky rescue target must have a real path: Rush has to be able to grab it and still get past the laser. If no safe spot is found, the zapper spawns alone.

Figure 10 in Appendix A shows a layout from the spawner.

### The 8 Development Concepts

The game covers all 8 development concepts from the brief. Each one is explained in more detail after the table.

| Concept | How it appears in the game | How it is implemented |
|---|---|---|
| Player Input or Meaningful Interaction | Hold to fly and release to drop; menu buttons, pause and mute; the choice of which rescues to risk | One fly input action mapped to Space, W, Up, the mouse and touch; the hero's script applies thrust and gravity every frame |
| Dynamic or Autonomous Behavior | Lasers scroll and pulse, targets bob and wave, the spawner builds the level, the alien beam aims at the player | A spawner places the patterns; lasers, targets and the alien beam each run their own movement and animation; a shared scrolling behavior moves everything left |
| Game Logic and State Management | Title, Ready, Playing, Paused and Game Over states; score, hidden timer, speed | A GameManager autoload (a global script) with a state enum and signals; the main scene handles moving between screens |
| Meaningful Interaction Between Game Elements | Rush vs lasers, beams and the street ends the run; Rush vs targets scores points | Area2D collisions with hitboxes smaller than the hazards' visuals and grab areas larger than the targets' sprites |
| Player Feedback | +1/+2 popups, sparkles, HUD pop, screen shake and flash, NEW BEST!, warning line, sounds and music | A popup scene for +1 and +2, screen shake and flash in the main scene, HUD animations in the UI, and one sound manager that plays every effect |
| Progression or Difficulty | Speed rises over the first three minutes, gaps shrink, lasers get longer, rescues get riskier, and alien beams join early in the run | The GameManager turns the hidden timer into the scroll speed and a 0-to-1 difficulty value, which the spawner reads |
| User Interface and Navigation | Title, How to Play, Ready hint, HUD, Pause and Game Over screens | One UI script builds every screen in code with one theme and the Public Pixel font |
| Persistence or Meaningful Data Management | Best score, runs played, last score, total rescued and the sound setting are kept between sessions | Godot's ConfigFile, saved in the user data folder (browser storage on the web build), loaded at startup and saved at the end of each run |

#### Player Input or Meaningful Interaction

The whole game uses one input action, fly, mapped to Space, W, the Up arrow, the left mouse button and touch (see Controls). Holding it applies thrust, and letting go causes Rush to fall back to gravity, so the player controls his height through timing alone. The input matters because of the choice behind it: every few seconds the player decides whether to fly close to a laser for a rescue or stay safe.

#### Dynamic or Autonomous Behavior

Several parts of the game act on their own. The spawner builds the level procedurally while the player flies (see Level Generation). Lasers scroll and pulse, rescue targets bob and wave out of sync with each other, and the four background layers scroll at different speeds. The alien beam does the most on its own: its warning line follows the player's height, then locks and fires (see Hazards).

#### Game Logic and State Management

The game tracks state on two levels. A GameManager autoload (a global script) keeps the run in one of four states: Menu, Playing, Paused or Game Over. On top of that, the main scene moves the player through the screens: Title, then Ready, where Rush hovers until the first fly press, then Playing, and finally the crash and Game Over. The GameManager also tracks the score, a hidden survival timer that stops while the game is paused, and the scroll speed, and it sends signals when a run starts or ends and when the score changes. Points can only be added while Playing, so nothing can be rescued after death, and a guard stops a run from ending twice and being counted twice in the stats. Restart reloads the whole scene, which clears every hazard and target at once.

#### Meaningful Interaction Between Game Elements

Rush interacts with four kinds of objects, and each contact changes the game. Touching a laser's core or emitters, an alien beam or the street ends the run. Touching a rescue target adds points, removes the target and triggers feedback. The hitboxes are sized for fairness: the deadly part of each hazard is smaller than it looks, and the rescue areas are larger than the targets (see Design Decision 4).

#### Player Feedback

Every action gets a visual and a sound:

- A rescue shows a floating "+1" or "+2", sparkles and a pop on the SAVED counter, with a chime (pets also bark or meow).
- A crash shakes and flashes the screen, Rush falls to the street, and a hit sound plays.
- While flying, Rush tilts, leaves an orange trail and plays a thrust sound.
- Before an alien beam fires, a warning sign, a dashed line and a charging sound warn the player.
- A broken record shows a blinking NEW BEST! with a fanfare.

#### Progression or Difficulty

A hidden timer raises the difficulty over the first three minutes of a run. As it rises, the city scrolls faster, the gaps shrink, the lasers get longer, risky rescues become more common, and alien beams join in (see the Progression table). The score comes only from rescues, so surviving and scoring are separate goals.

#### User Interface and Navigation

Every screen is built in code with one theme and the Public Pixel font, so Title, How to Play, Ready, the in-run HUD, Pause and Game Over all match (see Screens). All the menus work with the mouse, the keyboard and touch, and the player can always get back to the title from Pause or Game Over.

#### Persistence or Meaningful Data Management

The game saves the best score, runs played, last score, total people rescued and the sound setting with Godot's ConfigFile. On the web build the save lives in the browser's storage, so it survives a page reload. The title screen and the Game Over screen show the saved values, which gives the player a record to beat. RESET on the title clears the stats after a second "SURE?" press but keeps the sound setting.

Figures 3 to 11 in Appendix A show gameplay screenshots for this section.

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

The difficulty rises over the first three minutes of a run and then stays at its maximum. A hidden timer controls everything in the table below, and the speed climbs slowly at first.

| Time into run | Scroll speed | Gaps | Hazards |
|---|---|---|---|
| Start | 220 px/s | Wide | Short lasers, half of the patterns are risky rescues, no alien beams |
| About 1 minute | Faster | Narrower | Longer lasers, risky rescues closer to them, an alien beam every several seconds |
| 3 minutes and after | 650 px/s | Tight | Long lasers, most patterns are risky rescues, frequent beams with short warnings |

### Beginning and End

A session starts on the title screen, which shows the best score, runs played and last score. Play leads to the Ready screen, where Rush hovers until the first fly press starts the run. There is no way to win, and every run ends in a crash. After a short pause so the player sees what happened, the Game Over screen appears. From there, Space or Restart starts a new run, and Main Menu goes back to the title. The stats are saved, so progress carries over to the next session.

Figures 12 to 14 in Appendix A show the early game, the late game and the Game Over screen.

## Important Design Decisions

**1. A 480×270 pixel resolution.** The game renders at 480×270 and scales up by whole numbers, so every pixel stays square and the pixel art never blurs. An early mockup showed that the city background and the hero sprites fit well together at this size.

**2. One button for everything.** A single fly action works on every device, so anyone can play straight away and the player's attention goes to timing and risk.

**3. Difficulty driven by a hidden timer, with gaps measured in distance.** Difficulty follows survival time, not score, and the player simply feels the game speed up. Because gaps are measured in distance, they keep the same size and the speed alone makes them harder.

**4. Hitboxes smaller than hazards look, and rescue areas larger.** Only the bright core of a laser or beam is deadly, Rush's hitbox is smaller than his sprite, and the rescue areas are larger than the targets. Near-misses stay misses and close rescues count, which makes the game feel fair and tempts the player to fly near danger.

**5. The spawner proves every layout is possible.** At high speed, random placement could create gaps no one could reach. The fairness rules in Level Generation prevent this, because an unfair death would ruin the game.

**6. The alien beam tracks, then locks.** Tracking makes the beam feel aimed at the player, and locking gives them time to escape. A beam never fires while a laser is near Rush.

**7. The taxi moved to the street, and the riskier targets are worth more.** A burning car floating in a bubble made no sense, so the taxi now sits on the road, and the taxi and the alien pod are worth +2 because they are harder to reach.

**8. Softer controls, accepting a slightly harder worst case.** After the outside playtest I lowered the thrust and raised the dive-recovery boost (see C. Revisions). A full-speed dive at top difficulty is now slightly harder to escape, which I accepted instead of making the late game emptier.

**9. Sound choices.** The lasers have no humming sound, since many are on screen at once. Pet rescues add a bark or a meow, so the rescues sound different as well as look different.

Figures 5 and 6 in Appendix A show the rescue kinds and the taxi on the street.

## UX, UI, and Accessibility

### Screens

- Title: the game's name; Play, How to Play, SOUND (on/off) and RESET buttons; Quit (desktop only); and a stats bar with BEST, RUNS and LAST on a dark outlined strip so it stays readable over the street.
- How to Play: eight short color-coded lines, white for controls, green for rescues, yellow for the +2 targets, red for hazards, and grey for pause and mute.
- Ready: Rush hovers in place while "HOLD SPACE OR CLICK TO FLY" blinks, so the player starts the run when they are ready.
- HUD: SAVED (the current score) and BEST, kept small so they don't cover the play area.
- Pause: Resume, Restart, Main Menu and SOUND, opened with Esc or P.
- Game Over: GAME OVER, PEOPLE SAVED, a blinking NEW BEST! when the record is broken, BEST, Restart and Main Menu buttons, and "SPACE TO RESTART."

### UX Details

- The Ready screen waits for the first fly press, so a run never starts by surprise.
- The Game Over screen appears shortly after the crash, so the player sees how they died, and briefly ignores input so a held key doesn't skip the score. Then Space restarts straight into a new run.
- RESET asks "SURE?" and needs a second press, so nobody wipes their stats by accident. Quit is hidden on the web build, where it would do nothing.
- The background keeps scrolling on the title screen so it doesn't look frozen, and stops completely on a crash so the death reads clearly.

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

Figures 16 and 17 in Appendix A show the screens.

## Visual or Level Design

### Visual and Aesthetic Direction

The game uses pixel art at 480×270, scaled up without smoothing so every pixel stays sharp. The palette is New York at night: a deep purple sky, a skyline with lit windows, and a street of brownstones and asphalt along the bottom. The hazards and targets use bright colors that stand out against the dark background. The lasers are hot pink with a white core and a magenta glow, the alien beam is green with a red warning line, the tractor bubbles are green, and the speech bubbles are white. A grey-purple mothership with chasing rim lights hangs over the skyline to set the scene. The UI uses the Public Pixel font in yellow, white, green and red.

### Assets

- The background is four layers from the City Parallax pixel art pack by Gustavo Saraiva (CC0), scrolled at different speeds for depth.
- The hero, rescue targets, street, laser emitters, icon and cover were generated with ChatGPT from my prompts, then cleaned up into true pixel art with two small scripts written for this project.
- The mothership, lasers, bubbles and the alien saucer and beam are drawn in code, because the free sprites I found clashed with the pixel style.
- The font is Public Pixel by GGBotNet (CC0).

### Audio Direction

The audio is 8-bit chiptune to match the pixel art. The music is two tracks by Juhani Junkala (CC0), one for the menus and a faster one for runs. The sound effects come from his 512-sound retro collection, with different sounds for rescues, flying, crashes, the alien beam, a new best and button clicks. The cat meow and dog bark come from OpenGameArt (CC0), trimmed to fit the 8-bit style.

### Level Design

The level is built from the three patterns in Level Generation. Mixing them gives each run a rhythm of tense moments and easy rewards. Early on the screen feels open, with wide gaps, short lasers and no beams. By the third minute it is crowded and fast, with long lasers, targets tucked close to them and frequent beams. The fairness rules keep every layout possible as the level gets harder.

Figures 12 and 13 in Appendix A show the early and late game.

## Playtesting and Iteration

### Revisions Before the Playtest

Before anyone else played, I tested the game myself after each step of the plan and changed it based on what I found:

- The hero was hard to keep in the air, so I raised his thrust and top climbing speed.
- The hero changed size between flying and falling, because the AI-generated frames came out at different scales. I resized them to match and shrank the hitbox to fit.
- Some rescue targets near lasers couldn't be reached alive, so I added the path check to the spawner.
- The speed rose too fast, so I eased it twice: a slower start, a lower top speed and a longer ramp.
- The burning taxi floated in a bubble, and on the road it was hard to grab. I moved it onto the street, extended its grab area above the roof, and made it and the alien pod worth +2.
- Rescues sometimes didn't count when Rush was close, and climbing out of a dive was slow. I made the grab areas larger and added a recovery boost while falling.
- The title stats were hard to read over the street, so I put them on a dark bar and added a RESET button.

### A. Playtest Observations

The first outside playtest was on November 30, 2026. A classmate played the web build on a phone (touch) and on a computer. It was the first time anyone besides me had played the game, and the first time it was played on a touchscreen.

He was able to fire up the game from itch and start playing right away. He read the instructions and said the controls were straightforward. One thing that stood out was the thrust sensitivity on mobile. The acceleration was too quick, he claimed, especially at the start of the game. My classmate also pointed out that while the cat’s meow was noticeable, the dog’s bark was silent.

### B. Feedback Analysis

"The acceleration was too quick" could have meant the scroll speed, but the speed had already been slowed twice, and next to "sensitive to touch" the comment pointed to the hero's lift. On a touchscreen a short tap is the normal input, and each tap lifted Rush noticeably. That felt responsive on a keyboard, but on a phone every tap made him jump.

For the dog, I listened again and couldn't hear the bark either. The bark and the rescue chime started at the same moment, and the bark is so short that its loudest part was hidden under the chime. The meow is longer and continues after the chime ends, which is why the cat was easy to hear.

### C. Revisions

**Softer thrust was key.** My first fix lowered the thrust and the recovery boost. Taps became much softer, but at high speed Rush could no longer pull out of a dive in time to reach many gaps. I then compared other values:

| Version | Thrust (px/s²) | Recovery boost | Max rise (px/s) | Result |
|---|---|---|---|---|
| Original | 2300 | 2.0 | 260 | Too jumpy on touch |
| First attempt | 1700 | 1.8 | 240 | Too slow to recover from dives |
| Chosen | 1900 | 2.4 | 250 | Calmer taps, dive recovery almost unchanged |

I chose 1900 / 2.4 / 250. Taps are gentler and the start feels calmer, while pulling out of a dive stays almost as fast because the boost only applies while falling. The trade-off is that a full-speed dive at top difficulty is slightly harder to recover from, which I preferred over spacing the lasers further apart.

**Audible dog bark.** The bark now plays just after the chime and slightly louder, so it is no longer covered. The cat is unchanged.

Both changes were tested and uploaded to itch.io the same day. [Write: add my own check of the new thrust on a phone and a PC, and of the bark on speakers and a phone]

Figures 15 and 6 in Appendix A show two earlier revisions, the hero size fix and the taxi on the street.

## Development Reflection

### Development Process

### What Went Well

Building the game in small steps, each with a clear check, worked well. The game stayed playable after every step, so problems showed up early and were easy to trace to the last change. Testing each feature with scripts, a test agent and my own play caught many problems before a player could see them. Because I kept the development log as I went, I always knew why a value was set the way it was. Making the spawner prove every layout is possible meant that no playtest found an impossible laser gap. The finished game is what I set out to make: a quick one-button game with a real choice in it.

### Challenges and Solutions

- A gap in the street. Godot's built-in parallax node didn't draw enough copies of the street tile, so a gap opened at the right edge. I replaced it with my own small scrolling layer that draws as many copies as the screen needs.
- Impossible layouts at high speed. At top speed a gap between lasers passes very quickly, so two lasers with openings at opposite ends of the screen couldn't be survived. I added the reachability rule to the spawner and checked it with simulated runs.
- My test scripts deleted my real save file. They removed the save to clean up after each run, which wiped my own stats. Now every test backs up the save first and restores it afterwards.
- OneDrive broke the web export. I deleted and recreated the build folder inside my OneDrive folder, OneDrive treated it as a sync conflict and renamed it, and the next export failed. I now export into the existing folder without deleting it.

### Working with AI

I used two AI tools. ChatGPT generated the sprites for the hero, the rescue targets, the street, the laser emitters, the icon and the cover from my prompts, and every image had to be cleaned up into true pixel art before use.

Claude Code wrote the GDScript to my specifications. I designed the game and made all the design and tuning decisions, gave Claude Code the plan for each step, and reviewed and tested what it wrote. I also used it to find CC0 assets, run comparisons such as the thrust values, and keep the documentation up to date. The AI wasn't always right the first time: the first thrust fix broke the late game, and my own playtest found unreachable targets that an automated check had missed, so I checked every change myself before keeping it.

### What I Would Do Next

- Check the game for colorblind players, and give the lasers and the beam different shapes as well as different colors.
- Add the power-up I planned but didn't build: an energy meter and a shield.
- Add more hazards, such as alien drones, and more rescue kinds.
- Add a short tutorial run for first-time players and a game speed setting.
- Run more outside playtests, especially on phones, and tune the late game from what they show.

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
| Title and run music (5 Chiptunes (Action)) | Juhani Junkala (SubspaceAudio) | https://opengameart.org/content/5-chiptunes-action | CC0 |
| Rescue chimes, button click, hit, thrust loop, beam charge and fire, NEW BEST! fanfare (The Essential Retro Video Game Sound Effects Collection) | Juhani Junkala (SubspaceAudio) | https://opengameart.org/content/512-sound-effects-8-bit-style | CC0 |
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
- itch.io, which hosts the game for the class jam.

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

## Appendix A: Screenshots

[image]

*Figure 1: The cover art, with Rush flying over the city under the game's title.*

[image]

*Figure 2: The title screen, with Play, How to Play, SOUND and RESET, and the BEST / RUNS / LAST stats bar.*

[image]

*Figure 3: Core gameplay. Rush flies toward pets in tractor bubbles, with a laser zapper nearby.*

[image]

*Figure 4: The gameplay loop: Title, Ready, Playing (with rescues and pausing), Crash and Game Over, then back to Ready or the Title.*

[image]

*Figure 5: All eight rescue kinds, in an early version with the taxi still floating in a bubble.*

[image]

*Figure 6: The burning taxi parked on the street, worth +2.*

[image]

*Figure 7: Laser zappers at all four angles: horizontal, vertical and both diagonals.*

[image]

*Figure 8: The alien saucer's red warning line, tracking Rush's height before it locks.*

[image]

*Figure 9: The alien beam firing across the screen.*

[image]

*Figure 10: A layout from the spawner, with two diagonal zappers and a risky rescue target near each.*

[image]

*Figure 11: The HUD (SAVED and BEST) and a "+1" rescue popup.*

[image]

*Figure 12: The early game, with slow speed, wide gaps and one laser at a time.*

[image]

*Figure 13: The late game, with faster scrolling, longer lasers and a rescue target in Rush's path.*

[image]

*Figure 14: The Game Over screen with PEOPLE SAVED, NEW BEST! and BEST.*

[image]

*Figure 15: The hero size fix. Before (top), the flying and falling frames were different sizes. After (bottom), they match.*

[image]

*Figure 16: The How to Play screen.*

[image]

*Figure 17: The Pause screen, with Resume, Restart, Main Menu and SOUND.*

[image]

*Figure 18: The game's page on itch.io.*
