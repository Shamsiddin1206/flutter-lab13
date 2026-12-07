# Lab 13 · Motion Lab · Notes

Shamsiddin Tohirov

## Asset sources and licences

| File | Source | Author | Licence |
|---|---|---|---|
| assets/lottie/success.json | https://github.com/airbnb/lottie-android/blob/master/sample/src/main/assets/Lottie%20Logo%201.json | Airbnb (Lottie sample) | Apache License 2.0 |
| assets/lottie/heart.json | https://github.com/airbnb/lottie-android/blob/master/sample/src/main/res/raw/heart.json | Airbnb (Lottie sample, "TwitterHeart") | Apache License 2.0 |
| assets/rive/interactive.riv | https://github.com/rive-app/rive-flutter/blob/master/example/assets/little_machine.riv | Rive (rive-flutter example) | MIT License |

Note: LottieFiles requires saving every animation to a workspace project
before it can be downloaded, and my account could not create one, so I used
the official open-source sample files from the Lottie and Rive GitHub
repositories instead.

---

## Part 1 · Setup and the ten types

1. **First question of the decision tree** (docs.flutter.dev/ui/animations):
   "Is my animation more like a drawing?" If yes, use a drawing-based tool
   such as Lottie or Rive. If it is built from widget primitives (rows,
   colours, sizes), continue down the tree to implicit vs explicit.

2. **Rows of T2 that are really controllers, even if I never create one:**
   3 · Pre-canned (OpenContainer and the PageTransitionSwitcher transitions
   run on controllers inside the animations package), 8 · Shared element
   (Hero flies on the page route's own transition controller) and
   10 · Animated list (AnimatedList creates one controller per inserted or
   removed item). Implicit widgets (4) also keep a private controller inside.

3. **With timeDilation = 5.0, which built-in animation also became slow?**
   The page transition when a demo opens from the home list (and the back
   transition), plus the ink ripple on the ListTile. timeDilation slows every
   ticker in the app, including the framework's own animations.

---

## Part 2 · Implicit and tween

- **T4 · Curves.easeOutBack** (on AnimatedAlign): the icon moves slightly
  past its target and then settles back. It adds a small springy overshoot
  that makes the motion feel alive, without any physics code.
- **T5 · without ValueKey(count):** the number changes with no animation.
  AnimatedSwitcher decides that its child changed by comparing runtimeType
  and key; Text('0') and Text('1') without a key look like the same widget
  being updated, so no transition plays.

1. **Tapping the FAB twice while the box grows:** the box turns around
   smoothly from where it is; it does not jump or restart. An implicit
   animation always starts from the value currently on screen, not from the
   old target.

2. **begin: 0 -> begin: 0.5:** begin is used only on the first build: when
   the screen opens, the logo slides from 0.5 to 0. After that begin is
   ignored and every new end animates from the current value.

3. **Curve that goes past the end point:** elasticOut. It is still a tween
   between two values: the tween only maps t to a value, but the curve
   outputs t > 1 for a moment, so the tween gives a value beyond end.
   (bounceOut bounces under the end value and never passes it.)

---

## Part 3 · Explicit, staggered, physics

1. **Repeat, then go back without _controller.dispose():** the console shows
   "_ExplicitDemoState#xxxxx(ticker active) was disposed with an active
   Ticker." It is caused by the line that creates the controller,
   AnimationController(vsync: this, ...): it asked the
   SingleTickerProviderStateMixin for a ticker that was never stopped.

2. **damping 12 -> 30:** with 30 the card returns more slowly and does not
   wobble past the centre; with 12 it overshoots and oscillates.
   Critical damping = 2 * sqrt(stiffness * mass) = 2 * sqrt(180 * 1) ≈ 26.8.
   Any damping of about 26.8 or more gives no overshoot (30 is over-damped).

3. **Parts of the staggered animation that run at the same time:** width
   (0.25–0.6) and border radius (0.5–0.8) overlap between 0.5 and 0.6;
   radius and colour (0.75–1.0) overlap between 0.75 and 0.8.
   Strictly sequential intervals: opacity 0.0–0.25, width 0.25–0.5,
   radius 0.5–0.75, colour 0.75–1.0.

4. **AnimatedBuilder vs setState in addListener:** AnimatedBuilder rebuilds
   only its own builder subtree (Opacity + Container) on every frame.
   setState inside a listener reruns the whole build() method (Scaffold,
   AppBar, FAB) 60+ times per second.

---

## Part 4 · Hero, Material motion, lists

1. **Two Heroes with the same tag on one screen:** the app throws
   "There are multiple heroes that share the same tag within a subtree."
   It appears at the moment of navigation (push/pop), not when the screen is
   built, because that is when Flutter collects the Heroes of each route to
   pair them up.

2. **Why removeItem needs a builder:** the item is already gone from _items,
   but it must stay visible while it animates out. The list cannot build it
   from its index any more (that index now belongs to another item), so we
   hand it a builder that uses the captured removed value.

3. **FadeThrough or SharedAxis:** SharedAxisTransition tells the user that
   two screens are next to each other in space (a sequence: my onboarding
   steps, a stepper, wizard pages). FadeThroughTransition is for screens with
   no spatial relation, such as bottom-navigation tabs (Inbox <-> Starred in
   my pre-canned demo).

- **T14.5 · AnimatedGrid instead of AnimatedList:** only three things
  changed: the widget (AnimatedList -> AnimatedGrid), the key type
  (GlobalKey<AnimatedListState> -> GlobalKey<AnimatedGridState>) and the
  required gridDelegate (SliverGridDelegateWithFixedCrossAxisCount with
  2 columns). insertItem/removeItem and the item builders stayed exactly the
  same. A removed grid cell shrinks inside its fixed cell, and the
  neighbours re-flow only after the animation ends.

---

## Part 5 · Custom, Lottie, Rive

1. **Without super(repaint: progress):** the wave is painted once and then
   freezes. Changing shouldRepaint to true does not fix it, because
   shouldRepaint is only asked when the widget is rebuilt with a new painter
   object. Nothing rebuilds the CustomPaint here; only the repaint listenable
   can trigger paint() on every animation tick.

2. **fr, ip and op in the Lottie JSON:** in success.json fr = 30, ip = 0,
   op = 179, so length = (op - ip) / fr = (179 - 0) / 30 ≈ 5.97 s.
   (heart.json: fr = 60, ip = 0, op = 116 -> 1.93 s.)
   composition.duration gives the same value, because the lottie package
   computes the duration with exactly this formula.

3. **Something a Rive state machine can do that Lottie cannot:** react to
   inputs at runtime (booleans, triggers, numbers, taps) and switch or blend
   between states. My "Fire trigger" button drives Trigger 1 in the little
   machine. A Lottie file is one fixed timeline that can only be played,
   reversed or seeked.

4. **When CustomPainter is better than Lottie:** when the drawing depends on
   data (progress values, charts, live numbers), when it must follow theme
   colours or dark mode, and when you want zero asset bytes: my progress
   ring is a few lines of code instead of a JSON file. Lottie is better for
   rich illustrations made by a designer in After Effects.

---

## Checkpoint questions

### 1. Trace one frame of the explicit demo
1. The screen refreshes (vsync) and SchedulerBinding runs its frame
   callbacks.
2. **Ticker:** created by SingleTickerProviderStateMixin when the controller
   is built in lib/demos/explicit_demo.dart (`vsync: this`). It calls the
   controller with the elapsed time.
3. **AnimationController:** the `_controller` field in
   lib/demos/explicit_demo.dart. It computes value = elapsed / 2 s (linear,
   0..1) and notifies its listeners.
4. **CurvedAnimation:** the `_turns` field in lib/demos/explicit_demo.dart.
   It maps the linear value through Curves.easeInOut.
5. **RotationTransition:** created in build() of lib/demos/explicit_demo.dart.
   It listens to _turns, marks itself dirty and rebuilds with a new rotation
   matrix. Only this subtree rebuilds, not the whole screen.
6. **Render object:** a RenderTransform (created by Flutter's Transform
   widget in the framework, rendering/proxy_box.dart). It receives the new
   matrix and repaints the FlutterLogo rotated.

### 2. Implicit or explicit
- **Implicit:** ImplicitDemo (lib/demos/implicit_demo.dart). The box has only
  two states (small/big) that change when the user taps, so giving a new end
  value in setState is all that is needed.
- **Explicit:** ExplicitDemo (lib/demos/explicit_demo.dart). It needs
  forward, reverse, repeat, stop, scrubbing with a slider and the
  AnimationStatus, which only a controller gives.
- **When to switch:** move from implicit to explicit when the animation must
  repeat, pause, be scrubbed, react to its status, run several animations in
  sync (staggered) or follow physics (springs, gravity).

### 3. Tween vs Curve
The Tween decides which values the animation passes through
(Tween<double>(begin: 100, end: 200) -> 100..200). The Curve decides how
progress moves over time. At half the duration:
- **Curves.linear:** t = 0.5, so the value is **150**.
- **Curves.easeIn:** t = 0.5 gives about 0.315, so the value is about
  **131.5**: smaller, because easeIn starts slowly.

### 4. What Hero and AnimatedList need
- **Hero:** a Hero with the same tag on the old route and on the new route.
  If the tag is missing or different, there is no flight, only the normal
  page transition. If two Heroes share a tag on one route, Flutter throws an
  error when the navigation starts.
- **AnimatedList:** an insertItem/removeItem call with the same index for
  every change to the data list. If one is missing, the list's own count
  drifts from the data and it shows the wrong item or throws a RangeError.

### 5. Why dispose, why vsync
- **dispose():** every AnimationController owns a Ticker registered with the
  scheduler. If the State is disposed without disposing the controller, you
  get the "disposed with an active Ticker" error in debug, a leak in
  release, and callbacks or setState on a State that no longer exists.
- **vsync:** the TickerProvider ties the controller's ticks to the display
  refresh and mutes them while the widget is not visible (TickerMode).
  Without it, a hidden screen would keep animating and burn CPU and battery.
