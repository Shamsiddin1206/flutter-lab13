import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  // T13: a dialog that opens with the Material "fade" pattern
  void _openDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade scale'),
        content: const Text('The dialog fades in and scales up from 80 %.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          // T13: opens the onboarding (shared axis)
          IconButton(
            tooltip: 'Onboarding (shared axis)',
            icon: const Icon(Icons.swipe_right),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OnboardingScreen()),
            ),
          ),
          // T13: opens the dialog (fade scale)
          IconButton(
            tooltip: 'Dialog (fade scale)',
            icon: const Icon(Icons.open_in_new),
            onPressed: _openDialog,
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0
            ? const Inbox(key: ValueKey('inbox'))
            : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

/// T13: three-step onboarding with SharedAxisTransition (horizontal)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = [
    (Icons.waving_hand, 'Welcome', 'Motion Lab shows ten kinds of animation.'),
    (Icons.touch_app, 'Tap around', 'Every demo reacts to taps or drags.'),
    (Icons.slow_motion_video, 'Slow it down', 'Set timeDilation = 5.0 to study each frame.'),
  ];

  int _step = 0;
  bool _reverse = false; // true while going Back

  void _go(int delta) => setState(() {
        _reverse = delta < 0;
        _step += delta;
      });

  @override
  Widget build(BuildContext context) {
    final (icon, title, body) = _steps[_step];
    final isLast = _step == _steps.length - 1;

    return Scaffold(
      appBar: AppBar(title: Text('Step ${_step + 1} of ${_steps.length}')),
      body: PageTransitionSwitcher(
        reverse: _reverse,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: Padding(
          key: ValueKey(_step), // new key per step -> new transition
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(body, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              TextButton(
                onPressed: _step == 0 ? null : () => _go(-1),
                child: const Text('Back'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: isLast ? () => Navigator.of(context).pop() : () => _go(1),
                child: Text(isLast ? 'Done' : 'Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}