# Riders at 60 ticks a second

One step of the console's is `tick_rate` ticks. `src/rider/ride.h` has the flags of a rider and the sharing out (`StepToward`,
`StepLoss`, `StepTurnTo`, `FallLead`); every file of src/rider may include it.

## Who runs when

In every tick: `RidersRun` (each rider's and boss's routine, which moves him), then the course's things and shots, then
`RidersFinishFrame` (settling on the ground, body, shadow). So walls, ground, riders and things are tested after every move.
A routine of a state is called in every tick and does

1. when `TickWhole()`: what the console's did before it moved him: does the state end (and `return 1`), the first frame's
   work, a blow, tasks and sounds that are made, chance;
2. in every tick: speeds, turning, moving, the motion, `RiderFaceSet`, the marks that hold for one step (`NEAR_WALLS`,
   `ON_SLOPE`, `TUMBLES`, `hurt_flags`);
3. when `TickLast()`: what it did after it had moved him: `state_wait` counted, `rider_state_step++`, `RiderSetPart`.

So the new state's first call is always the first tick of a step, and each state lasts as many steps as on the console.
A routine returns 1 only when `TickWhole()`.

`RiderMoveOnce` and `RiderMoveRepeat` go half a step on in each tick and say that the move is over in the last tick only:
what follows on that needs no `TickLast()` of its own. `RiderMovePart` just sets the pose.

## What is per whole step in Player

`speed`, `step_speed`, `asked_push`, `top_speed*`, `gravity*`, `friction_across`, `state_wait` where it is a speed of turning. At the
start of each tick `speed = (place - last_place) * tick_rate; last_place = place`, so what pushes a rider's `place` changes his speed as on the
console, provided it pushes him in every tick by what they overlap then. Who carries him and wants no speed from it moves
`last_place` too. For one who has come down out of the air since the last step it is the way of both ticks (`RiderSpeedFind`), so that
the snow takes as much of his fall as in a step of the console's. `place += TickPart(speed)` (`RiderMove`, `RiderMoveBoosted`, `RiderMoveFreely`): bosses use them as before.
A push that is measured (the overlap in one tick) times `tick_rate` is the push of a step: `asked_push`, and what is compared with
a limit, are that.

Pulls: `speed.y -= TickPart(pull)`. A constant loss and a turn with a most: `StepToward`. `speed -= speed >> n`: `StepLoss`.
A throw up into the air: first speed less `FallLead(pull)`.

## Asked and told

- `hit_kind` (HitAsk...) may be asked for in any tick; it is taken up and cleared at the next whole step.
- `warnings`, `ON_WALL`: set in any tick, cleared at each whole step after the states have run.
- `WAS_AIRBORNE`, `TUMBLES`: made anew in every tick.
- `stick_across`, `stick_along`, `buttons_held`: read in every tick. `buttons_pressed`: as `pads_pressed`, in the first tick of a step only,
  0 in the other. `..._last`: at the end of the step before.
- Counted on whole steps: `unseen_time`, `face_time`, `turn_round_wait`, `state_wait`, `wall_room_steps`, `ground_1_steps`, `boss_time`,
  `replay_frame`, `weapon_wait`, `item_wait`, `helper_time`.
- `ItemUseUpdate` is called in every tick a rider may use his things in; it looks at whole steps by itself.
- The makers (`RiderPuffMake...`, `RiderRingMake...`, `BoardLightsMake`, `...ModelMake`, `SoundAt`, `RumbleStart`, `RandomNext`) are called on whole
  steps, or once at a step's last tick; they do not look themselves.
- A rider who is put elsewhere: `last_place = place` and `DrawCutRange(p, sizeof(Player))`; so owners of his matrices lie in his Player
  (`&p->parts[n]`, `p->shadow`).

## What is found again from itself

An angle that is found anew in each tick from where it was the tick before takes the error of its rounding along each time. On the
console a step's pull was larger than that error, a tick's is not. So the board's pitch on the snow (`BoardPitch`, ground_contact.c) goes to the nearest
angle at 60; by `DirectionOfLine`, which rounds one way, it tipped on slopes over 45 degrees till it stood upright.
