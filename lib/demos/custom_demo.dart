import 'package:material_ui/material_ui.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo> with SingleTickerProviderStateMixin {
  // One repeating controller drives BOTH the wave and the dots
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  int _ringRun = 0; // tap the ring to replay it

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: Column(
          children: [
            // Sample: the wave fills the top part
            Expanded(
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // T16: ring animated 0 -> 0.75 with easeOutCubic
                  GestureDetector(
                    onTap: () => setState(() => _ringRun++),
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(_ringRun), // new key = start again
                      tween: Tween(begin: 0, end: 0.75),
                      duration: const Duration(milliseconds: 1500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => CustomPaint(
                        size: const Size.square(140),
                        painter: RingPainter(value),
                        child: SizedBox.square(
                          dimension: 140,
                          child: Center(
                            child: Text(
                              '${(value * 100).round()} %',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // T17: loading dots on the same repeating controller
                  CustomPaint(
                    size: const Size(90, 40),
                    painter: DotsPainter(_controller),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}