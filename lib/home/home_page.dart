import 'package:flutter/material.dart';
import 'package:todo_list11flu/add/add_page.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<String> _tasks = [];
  final List<bool> _completedTasks = [];

  Future<void> _onAddTap() async {
    final task = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const AddPage()));
    if (!mounted || task == null) return;
    setState(() {
      _tasks.insert(0, task);
      _completedTasks.insert(0, false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Мои задачи',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.settings_outlined, size: 25),
                ),
              ],
            ),
            const SizedBox(height: 22),
            // Сводка остаётся статичной, как на макете.
            _TaskCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Сегодня', style: TextStyle(fontSize: 14)),
                          SizedBox(height: 2),
                          Text(
                            '1 из 4 выполнено',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF858497),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: 0.55,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        backgroundColor: const Color(0xFF86909A),
                        color: const Color(0xFF007AFF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Список задач',
              style: TextStyle(fontSize: 14, color: Color(0xFF858497)),
            ),
            const SizedBox(height: 12),
            if (_tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'Задач пока нет. Нажмите +, чтобы добавить задачу.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF858497)),
                ),
              ),
            for (int index = 0; index < _tasks.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TaskCard(
                  child: CheckboxListTile(
                    value: _completedTasks[index],
                    onChanged: (value) =>
                        setState(() => _completedTasks[index] = value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    minTileHeight: 62,
                    dense: true,
                    visualDensity: VisualDensity.standard,
                    activeColor: const Color(0xFF007AFF),
                    fillColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? const Color(0xFF007AFF)
                          : const Color(0xFFD9D9D9),
                    ),
                    checkboxShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                    title: Text(
                      _tasks[index],
                      style: TextStyle(
                        fontSize: 16,
                        color: _completedTasks[index]
                            ? const Color(0xFF858497)
                            : const Color(0xFF252525),
                        decoration: _completedTasks[index]
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddTap,
        tooltip: 'Новая задача',
        elevation: 0,
        backgroundColor: const Color(0xFF007AFF),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
