# Manual testing checklist

Run the project (F5 in the editor), play through each item, and tick it off.
Phase 1 = core feel in one test room. Automated checks are not part of the repo;
everything below is hands-on.

## Controls
- Move: WASD or arrow keys
- Aim: mouse
- Shoot: left mouse button
- Reload: R
- Dash: Shift
- Debug overlay: F1 (debug builds only)
- Debug cheats: F2 god, F3 refill ammo, F4 kill all, F5 spawn chaser

## Project / presentation
- [ ] Window is 1920x1080 showing a 480x270 image at exactly 4x, no blur (nearest filter).
- [ ] Room graphics stay pixel-aligned while moving (no shimmering at rest).

## Movement & aim
- [ ] 8-directional movement with snappy start and quick stop; no diagonal speed boost.
- [ ] Player is stopped by all four walls and both cover blocks.
- [ ] The small gun rectangle always points at the cursor.

## Shooting & reload
- [ ] LMB fires one projectile; ammo counter decrements.
- [ ] Holding LMB does not auto-fire (semi-auto).
- [ ] Fire rate caps at ~4 shots/second; early clicks are buffered, not dropped.
- [ ] Projectiles stop on walls and on both cover blocks.
- [ ] R with a partial magazine starts a reload; RELOADING shows; ~1.2 s later the mag is full.
- [ ] Firing on an empty magazine auto-starts a reload.
- [ ] Dashing during a reload does not cancel it; the reload still completes.

## Dash
- [ ] Shift dashes in the movement direction, or toward the cursor when standing still.
- [ ] Dash lasts ~0.18 s and cannot be re-used for ~0.8 s.
- [ ] Pressing dash slightly before the cooldown ends still dashes when ready (input buffer).
- [ ] During a dash the player cannot be hurt by the chaser (i-frames).

## Chaser
- [ ] On load, a spawn warning ring appears (~0.5 s) before the chaser is visible.
- [ ] The chaser walks toward the player and stops at close range.
- [ ] Before every hit a telegraph ring plays (~0.45 s), then damage lands.
- [ ] Taking a hit flashes the player white, the HUD drops by 1, and the player blinks (~0.5 s of i-frames).
- [ ] A second hit during i-frames does nothing.
- [ ] Three pistol hits kill the chaser; the kill produces a brief hit-stop and the enemy disappears.

## Death & restart
- [ ] Six hits kill the player and restart the room with full HP and a full magazine.
- [ ] The debug overlay shows a new seed after the restart.

## HUD
- [ ] HP starts at 6/6 and tracks damage.
- [ ] Ammo shows current/max and tracks firing and reloading.
- [ ] RELOADING is only visible during a reload.

## Debug tools (F1)
- [ ] F1 toggles the overlay; FPS, seed, floor, zone, enemy count, pistol stats and player stats are shown.
- [ ] F2 god mode blocks all damage; the overlay shows `God ON`.
- [ ] F3 refills the magazine.
- [ ] F4 kills every enemy on screen.
- [ ] F5 spawns another chaser away from the player.
- [ ] The time-scale slider slows and speeds the game; setting it back to 1.0 restores normal speed.
- [ ] The stubbed cheats (`skip_current_zone`, `jump_to_next_floor`, `give_part`, `switch_weapon`) only print a warning and do not crash.

## Performance
- [ ] Stable 60 FPS with the chaser plus a few spawned enemies and projectiles on screen.

## Known limitations (expected in Phase 1)
- No audio, no pause menu, no run-summary screen, no extra weapons or parts.
- Camera does not follow the player (single screen-sized room).
- Enemies do not collide with each other or with the player.
