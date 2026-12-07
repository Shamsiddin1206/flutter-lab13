import 'package:material_ui/material_ui.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0; // T5: the counter

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // T4: AnimatedPadding around the box
              AnimatedPadding(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(_big ? 24 : 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  width: _big ? 220 : 100,
                  height: _big ? 220 : 100,
                  decoration: BoxDecoration(
                    color: _big ? Colors.teal : Colors.orange,
                    borderRadius: BorderRadius.circular(_big ? 48 : 8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),
              const SizedBox(height: 16),

              // T4: AnimatedAlign with easeOutBack
              SizedBox(
                width: 260,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack,
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: const Icon(Icons.directions_run, size: 40),
                ),
              ),
              const SizedBox(height: 8),

              // T4: AnimatedDefaultTextStyle
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 500),
                style: TextStyle(
                  fontSize: _big ? 28 : 16,
                  color: _big ? Colors.teal : Colors.black54,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                ),
                child: const Text('Animated text style'),
              ),
              const SizedBox(height: 24),

              // T5: AnimatedSwitcher counter with fade + scale
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Text(
                  '$_count',
                  key: ValueKey(_count), // try removing this line
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _count++),
                icon: const Icon(Icons.add),
                label: const Text('Count'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}