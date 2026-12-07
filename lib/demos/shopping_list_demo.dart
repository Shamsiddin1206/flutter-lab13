import 'package:material_ui/material_ui.dart';

class ShopItem {
  const ShopItem(this.id, this.name, [this.note]);
  final int id; // unique, so two "Milk" rows are still different items
  final String name;
  final String? note; // e.g. "2 litres" (optional)
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 300);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _text = TextEditingController();

  final _items = <ShopItem>[
    const ShopItem(1, 'Milk', '2 litres'),
    const ShopItem(2, 'Bread', 'whole wheat'),
    const ShopItem(3, 'Rice', '1 kg'),
  ];
  int _nextId = 4;
  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _text.dispose(); // controllers of any kind get disposed
    super.dispose();
  }

  void _insert(int index) {
    if (_grid) {
      _gridKey.currentState?.insertItem(index, duration: _duration);
    } else {
      _listKey.currentState?.insertItem(index, duration: _duration);
    }
  }

  void _removeAt(int index) {
    final removed = _items.removeAt(index); // data first
    Widget builder(BuildContext context, Animation<double> animation) =>
        _buildItem(removed, animation, removing: true);
    if (_grid) {
      _gridKey.currentState?.removeItem(index, builder, duration: _duration);
    } else {
      _listKey.currentState?.removeItem(index, builder, duration: _duration);
    }
    setState(() {}); // refresh the counter below the list
  }

  void _add() {
    final raw = _text.text.trim();
    if (raw.isEmpty) return;
    final parts = raw.split(',');
    final name = parts.first.trim();
    final note = parts.length > 1 ? parts.sublist(1).join(',').trim() : null;

    setState(() {
      _items.add(ShopItem(_nextId++, name, (note?.isEmpty ?? true) ? null : note));
    });
    _insert(_items.length - 1); // appended at the end
    _text.clear();
  }

  Future<void> _clearAll() async {
    setState(() => _clearing = true);
    while (_items.isNotEmpty) {
      _removeAt(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return; // user left the screen mid-way
    }
    setState(() => _clearing = false);
  }

  Widget _buildItem(ShopItem item, Animation<double> animation, {bool removing = false}) {
    final card = Card(
      child: ListTile(
        title: Text(item.name),
        subtitle: item.note == null ? null : Text(item.note!),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Remove ${item.name}',
                onPressed: () {
                  // Look the index up at tap time: earlier removals shift it
                  final index = _items.indexWhere((e) => e.id == item.id);
                  if (index != -1) _removeAt(index);
                },
              ),
      ),
    );

    if (removing) {
      return FadeTransition(
        opacity: animation,
        child: SizeTransition(sizeFactor: animation, child: card),
      );
    }
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          // T14.5: switch between AnimatedList and AnimatedGrid
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: _clearing ? null : () => setState(() => _grid = !_grid),
          ),
          TextButton(
            onPressed: count == 0 || _clearing ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    decoration: const InputDecoration(
                      hintText: 'Add an item… (e.g. Milk, 2 litres)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(), // Enter on the keyboard also adds
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                _grid ? _buildGrid() : _buildList(),
                IgnorePointer(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: count == 0
                        ? const Center(
                            key: ValueKey('empty'),
                            child: Text('Your list is empty. Add something above.'),
                          )
                        : const SizedBox.shrink(key: ValueKey('not-empty')),
                  ),
                ),
              ],
            ),
          ),
          // Requirement 4: number of items below the list
          if (count > 0)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(count == 1 ? '1 item' : '$count items'),
            ),
        ],
      ),
    );
  }

  Widget _buildList() => AnimatedList(
        key: _listKey,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) => _buildItem(_items[index], animation),
      );

  Widget _buildGrid() => AnimatedGrid(
        key: _gridKey,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.2,
        ),
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) => _buildItem(_items[index], animation),
      );
}