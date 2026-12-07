import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  // T6: the curves offered in the dropdown, each with a readable name
  static const _curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        // Outer builder: moves and rotates (same as the sample)
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _target),
          duration: const Duration(seconds: 1),
          curve: _curve,
          builder: (context, value, child) => Transform.translate(
            offset: Offset(value * 160 - 80, 0),
            child: Transform.rotate(angle: value * 2 * math.pi, child: child),
          ),
          // T6: the child is a second animation, a colour disc behind the logo
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(
              begin: Colors.grey,
              end: _target == 0 ? Colors.grey : Colors.teal,
            ),
            duration: const Duration(seconds: 1),
            curve: _curve,
            builder: (context, color, child) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: child,
            ),
            child: const FlutterLogo(size: 80),
          ),
        ),
      ),
      // T6: a dropdown replaces the two buttons; ▶ replays the chosen curve
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<Curve>(
            value: _curve,
            items: [
              for (final e in _curves.entries)
                DropdownMenuItem(value: e.value, child: Text(e.key)),
            ],
            onChanged: (curve) {
              if (curve != null) _run(curve);
            },
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: () => _run(_curve),
            child: const Icon(Icons.play_arrow),
          ),
        ],
      ),
    );
  }
}