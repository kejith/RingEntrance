![Ring Entrance](https://raw.githubusercontent.com/kejith/RingEntrance/main/docs/store/banner.jpg)

**Level up, and a random wrestler makes an entrance.** The lights go down, a ring appears over the game world, a tune plays, and a fighter of your own race finishes off somebody from the other faction. After about 12 seconds the screen is yours again. Made for WoW: Forever.

![A wrestler lifts his opponent over his head](https://raw.githubusercontent.com/kejith/RingEntrance/main/docs/store/1-finisher.jpg)

## The show

- Twenty invented wrestlers, each with a name, an entrance tune, a ring color and a finisher
- Eleven moves with two 3D figures: chokeslam, piledriver, suplex, spear, press slam, a flip off the top rope and more
- A full-screen ring with ropes, a moving camera, shadows and an impact you can see
- The winner always has the race of your character, the opponent always comes from the other faction

![The entrance of Dizzy Delgado](https://raw.githubusercontent.com/kejith/RingEntrance/main/docs/store/2-entrance.jpg)

![The moment of a chokeslam](https://raw.githubusercontent.com/kejith/RingEntrance/main/docs/store/3-impact.jpg)

![A dive off the top rope](https://raw.githubusercontent.com/kejith/RingEntrance/main/docs/store/4-dive.jpg)

## Never in the way of a fight

If you level up in combat, the show waits until the fight is over. If a new fight starts, it ends at once. It does not catch your mouse clicks.

![A gnome cheers next to a defeated tauren](https://raw.githubusercontent.com/kejith/RingEntrance/main/docs/store/5-rivals.jpg)

## Commands

- `/ring` starts a random show, `/ring 1` to `/ring 20` a certain one, `/ring stop` ends it
- `/ring test` opens a small panel with all wrestlers, sound and size
- `/ring sound` switches the tunes on or off, `/ring scale 1.2` makes the figures larger
- `/ring list` names all wrestlers

## Your own music

Put a file named `custom01.mp3` to `custom20.mp3` into `Interface\AddOns\RingEntrance\sounds` and restart the game. It replaces the tune of the wrestler with that number. Keep a copy: an update by an addon manager can remove it.

## Good to know

- This is an early version. If a figure falls the wrong way or something looks off, `/ring test` has a button that flips the tilt, and a report on [GitHub](https://github.com/kejith/RingEntrance/issues) helps
- English and German
- All wrestlers, names and tunes are made up for this addon. It has no connection to any wrestling company or real wrestler

*The pictures are rendered from the addon's own choreography with the models of the game, not taken in the game.*
