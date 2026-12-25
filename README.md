# Lucy’s Castle (CS50X Final Project)

**Lucy’s Castle** is my (kind of late) submission for **CS50X** (Game Development) and it was my first big capstone project. It’s a short boss-fight where you control a knight against a demon.

This project was a “learn by building” milestone: it’s a bit buggy, but it gave me solid fundamentals about **game loops**, **hitboxes/colliders**, and **game physics**. Those basics carried into my next major project, **Cosmic Struggle**.

## Demo

Video demo: https://youtu.be/A0WTPniCuSs

## What the game is

- A single boss fight (knight vs demon)
- Movement includes running, jumping, and dashing
- Combat uses hitboxes/collision classes (player, enemy, and attack)
- The map includes collision boundaries so you can’t just wander anywhere

## Tech highlights

Built with **LÖVE (Love2D)**.

Main systems implemented:

- **Physics + collisions** via **Windfield** (bounding rectangle colliders + collision classes)
- **Sprite animations** via **anim8**
- **Tile/static map loading** via **STI (sti)**
- **Camera** to keep the action framed during the fight

## Assets

Most assets (sprites/audio) are **free itch.io assets** from various creators.

## How to run

1. Install **LÖVE (Love2D)**
2. Open/run the project folder with LÖVE (so it loads `main.lua`)

## Why it mattered

Even with the bugs and unfinished ideas (especially around the demon’s attacking behavior), this project helped me understand the “why” behind:

- how hitboxes line up with sprite animations
- why collision logic needs careful timing/invulnerability windows
- how a game loop keeps input, physics, and rendering in sync

That foundation is a big reason I was able to build **Cosmic Struggle** with way more confidence.

