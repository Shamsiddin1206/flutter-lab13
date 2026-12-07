import 'package:material_ui/material_ui.dart';

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];

  // T12: the SAME radius on both screens
  static final radius = BorderRadius.circular(24);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(index: i, color: color, label: labels[i]),
              )),
              child: Column(
                children: [
                  Expanded(
                    child: Hero(
                      tag: 'box-$i',
                      child: ClipRRect( // T12: rounded corners
                        borderRadius: radius,
                        child: Container(color: color),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  HeroLabel(index: i, text: labels[i]), // T12: second Hero
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// T12: the label Hero, used on both screens
class HeroLabel extends StatelessWidget {
  const HeroLabel({super.key, required this.index, required this.text});
  final int index;
  final String text;

  @override
  Widget build(BuildContext context) => Hero(
        tag: 'title-$index',
        child: Material(
          color: Colors.transparent,
          child: Text(text, style: Theme.of(context).textTheme.titleLarge),
        ),
      );
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.index,
    required this.color,
    required this.label,
  });

  final int index;
  final Color color;
  final String label;

  String get tag => 'box-$index';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: tag,
              child: ClipRRect(
                borderRadius: HeroDemo.radius, // same radius as the grid
                child: Container(height: 300, color: color),
              ),
            ),
          ),
          HeroLabel(index: index, text: label),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}