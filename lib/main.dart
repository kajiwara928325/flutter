import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '持ち物紛失防止',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('持ち物紛失防止')),
      body: Center(
        child: FilledButton(
          child: const Text('回収待ち 1件'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const WaitingPage()),
            );
          },
        ),
      ),
    );
  }
}

class WaitingPage extends StatelessWidget {
  const WaitingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('回収待ち')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('充電器'),
            subtitle: const Text('置いた · 教室の窓側'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DetailPage()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: '登録',
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ItemFormPage()),
          );
        },
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('回収待ちの詳細')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(title: Text('物の名前'), subtitle: Text('充電器')),
          const ListTile(title: Text('種類'), subtitle: Text('置いた')),
          const ListTile(title: Text('場所'), subtitle: Text('教室の窓側')),
          OutlinedButton(
            child: const Text('編集'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ItemFormPage(isEditing: true),
                ),
              );
            },
          ),
          FilledButton(
            child: const Text('回収した'),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class ItemFormPage extends StatefulWidget {
  const ItemFormPage({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  bool _isPlaced = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? '回収待ちの編集' : '回収待ちの登録')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('置いた'),
                selected: _isPlaced,
                onSelected: (_) {
                  setState(() {
                    _isPlaced = true;
                  });
                },
              ),
              ChoiceChip(
                label: const Text('渡した'),
                selected: !_isPlaced,
                onSelected: (_) {
                  setState(() {
                    _isPlaced = false;
                  });
                },
              ),
            ],
          ),
          TextFormField(
            initialValue: widget.isEditing ? '充電器' : '',
            decoration: const InputDecoration(labelText: '物の名前'),
          ),
          TextFormField(
            initialValue: widget.isEditing ? '教室の窓側' : '',
            decoration: InputDecoration(
              labelText: _isPlaced ? '場所（任意）' : '相手（任意）',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            child: const Text('保存'),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
