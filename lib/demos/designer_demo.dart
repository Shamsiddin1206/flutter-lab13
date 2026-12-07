import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

// ── File names and Rive names (these match the files I sent you) ──
const kSuccessLottie = 'assets/lottie/success.json';
const kHeartLottie = 'assets/lottie/heart.json';
const kRiveAsset = 'assets/rive/interactive.riv';
const kStateMachine = 'State Machine 1'; // state machine inside the .riv
const kRiveInput = 'Trigger 1'; // the input we drive from Flutter

// Size of the like button. The heart is ~40% of the Lottie canvas,
// the rest is room for the burst of dots.
const double kHeartSize = 260;

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

// Two AnimationControllers (_lottie and _like) -> TickerProviderStateMixin
class _DesignerDemoState extends State<DesignerDemo>
    with TickerProviderStateMixin {
  // Sample: our own controller, so Lottie plays only when WE say so
  late final AnimationController _lottie = AnimationController(vsync: this);

  // T18: like button. forward() = like, reverse() = unlike
  late final AnimationController _like = AnimationController(vsync: this);
  bool _liked = false;

  // T19: Rive state machine
  StateMachineController? _riveController;
  SMIInput<bool>? _riveInput; // SMIBool and SMITrigger are both SMIInput<bool>
  String _riveInfo = 'Loading…';

  @override
  void dispose() {
    _lottie.dispose();
    _like.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  // T18
  void _toggleLike() {
    // Safety net: if onLoaded hasn't set the duration yet,
    // use the file's own length (116 frames / 60 fps = 1.933 s)
    _like.duration ??= const Duration(milliseconds: 1933);
    setState(() => _liked = !_liked);
    if (_liked) {
      _like.forward();
    } else {
      _like.reverse();
    }
  }

  // T19: called by RiveAnimation once the .riv file is loaded
  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, kStateMachine);
    if (controller == null) {
      setState(() => _riveInfo = 'No state machine called "$kStateMachine" in $kRiveAsset.');
      return;
    }
    artboard.addController(controller); // the machine now runs on this artboard
    _riveController = controller;
    final input = controller.findInput<bool>(kRiveInput);
    setState(() {
      _riveInput = input;
      _riveInfo = input == null
          ? 'Input "$kRiveInput" not found. Inputs in this machine: '
              '${controller.inputs.map((i) => i.name).join(', ')}'
          : 'Driving input "$kRiveInput" (${input is SMITrigger ? 'trigger' : 'boolean'})';
    });
  }

  // T19: the Flutter button pokes the Rive input
  void _pokeRive() {
    final input = _riveInput;
    if (input is SMITrigger) {
      input.fire(); // a trigger is a one-shot "go"
    } else if (input is SMIBool) {
      input.value = !input.value; // a boolean is flipped
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Sample: Lottie player ──
          const Text('Lottie: exported from After Effects as JSON'),
          Lottie.asset(
            kSuccessLottie,
            controller: _lottie,
            height: 200,
            onLoaded: (composition) {
              _lottie
                ..duration = composition.duration // only the file knows its length
                ..forward();
            },
            errorBuilder: (context, error, stack) => const _MissingAsset(kSuccessLottie),
          ),
          FilledButton(
            onPressed: () => _lottie.forward(from: 0),
            child: const Text('Play again'),
          ),
          const Divider(height: 40),

          // ── T18: Lottie like button ──
          const Text('T18 · Lottie like button (tap the heart)'),
          Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque, // the whole box catches taps
              onTap: _toggleLike,
              child: SizedBox(
                width: kHeartSize,
                height: kHeartSize,
                child: Lottie.asset(
                  kHeartLottie,
                  controller: _like,
                  fit: BoxFit.contain,
                  onLoaded: (composition) => _like.duration = composition.duration,
                  errorBuilder: (context, error, stack) => const _MissingAsset(kHeartLottie),
                ),
              ),
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Not liked')),
          const Divider(height: 40),

          // ── Sample: Rive from the network, plays by itself ──
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.network(
              'https://cdn.rive.app/animations/vehicles.riv',
              fit: BoxFit.contain,
            ),
          ),
          const Divider(height: 40),

          // ── T19: Rive asset driven from a Flutter button ──
          const Text('T19 · Rive state machine driven by Flutter'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              kRiveAsset,
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          Text(_riveInfo, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _riveInput == null ? null : _pokeRive,
            icon: const Icon(Icons.bolt),
            label: Text(_riveInput is SMITrigger ? 'Fire trigger' : 'Toggle input'),
          ),
        ],
      ),
    );
  }
}

/// Shown instead of a crash when an asset file is missing.
class _MissingAsset extends StatelessWidget {
  const _MissingAsset(this.path);
  final String path;

  @override
  Widget build(BuildContext context) => Container(
        height: 120,
        alignment: Alignment.center,
        color: const Color(0x14F44336), // light red
        child: Text('Missing asset:\n$path', textAlign: TextAlign.center),
      );
}