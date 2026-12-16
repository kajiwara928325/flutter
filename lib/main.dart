import 'dart:convert';

import 'package:flutter/material.dart';

import 'record_storage.dart'
    if (dart.library.js_interop) 'record_storage_web.dart';

const navy = Color(0xff152b3c);
const green = Color(0xff126557);
const mint = Color(0xffe5f1ed);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '持ち物紛失防止',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class Item {
  const Item({
    required this.id,
    required this.name,
    required this.place,
    this.kind,
    this.createdAt,
    this.recoveredAt,
  });

  final String id;
  final String name;
  final String place;
  final String? kind;
  final String? createdAt;
  final String? recoveredAt;

  Item.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      place = json['place'] as String,
      kind = json['kind'] as String?,
      createdAt = json['createdAt'] as String?,
      recoveredAt = json['recoveredAt'] as String?;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'place': place,
    'kind': kind,
    'createdAt': createdAt,
    'recoveredAt': recoveredAt,
  };
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Item> _items = [];
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    try {
      final saved = readRecords();
      if (saved != null) {
        _items = (jsonDecode(saved) as List)
            .cast<Map<String, dynamic>>()
            .map(Item.fromJson)
            .toList();
      }
    } catch (_) {
      _loadFailed = true;
    }
  }

  bool _save(Item item) {
    final updated = [
      item,
      ..._items.where((previous) => previous.id != item.id),
    ];
    try {
      writeRecords(jsonEncode(updated));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('保存できませんでした。ブラウザの保存設定を確認してください。')),
      );
      return false;
    }

    setState(() {
      _items = updated;
    });
    return true;
  }

  Widget _section(String title, String subtitle, IconData icon, bool storage) {
    return Card(
      color: mint,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        leading: Icon(icon, color: green),
        title: Text(
          title,
          style: const TextStyle(color: green, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ItemListPage(
                storage: storage,
                items: () => _items,
                save: _save,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _items
        .where((item) => item.kind != null && item.recoveredAt == null)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('持ち物紛失防止')),
      body: _loadFailed
          ? const Center(child: Text('記録を読み込めませんでした。'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(24),
                  children: [
                    _section(
                      '回収待ち $waiting件',
                      '置いた物・渡した物を確認する',
                      Icons.pending_actions,
                      false,
                    ),
                    const SizedBox(height: 12),
                    _section(
                      '保管',
                      '物を登録・検索して場所を確認する',
                      Icons.inventory_2_outlined,
                      true,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class ItemListPage extends StatefulWidget {
  const ItemListPage({
    super.key,
    required this.storage,
    required this.items,
    required this.save,
  });

  final bool storage;
  final List<Item> Function() items;
  final bool Function(Item) save;

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  String _query = '';

  bool _save(Item item) {
    if (!widget.save(item)) return false;
    setState(() {});
    return true;
  }

  void _openForm([Item? item]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ItemFormPage(storage: widget.storage, item: item, save: _save),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items().where((item) {
      if (widget.storage) {
        return item.kind == null &&
            (item.name.toLowerCase().contains(_query) ||
                item.place.toLowerCase().contains(_query));
      }
      return item.kind != null && item.recoveredAt == null;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.storage ? '保管' : '回収待ち')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              if (widget.storage)
                TextField(
                  decoration: const InputDecoration(
                    labelText: '物の名前・保管場所で検索',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _query = value.trim().toLowerCase();
                    });
                  },
                ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _query.isNotEmpty
                        ? '一致する物がありません'
                        : widget.storage
                        ? '保管の記録がありません'
                        : '回収待ちの物はありません',
                  ),
                ),
              for (final item in items)
                Card(
                  child: ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      widget.storage
                          ? item.place
                          : item.place.isEmpty
                          ? item.kind!
                          : '${item.kind} · ${item.place}',
                    ),
                    trailing: Icon(
                      widget.storage
                          ? Icons.edit_outlined
                          : Icons.chevron_right,
                    ),
                    onTap: () {
                      if (widget.storage) {
                        _openForm(item);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailPage(item: item, save: _save),
                          ),
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('登録'),
      ),
    );
  }
}

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item, required this.save});

  final Item item;
  final bool Function(Item) save;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Item _item = widget.item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('回収待ちの詳細')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(title: const Text('物の名前'), subtitle: Text(_item.name)),
              ListTile(title: const Text('種類'), subtitle: Text(_item.kind!)),
              ListTile(
                title: Text(_item.kind == '置いた' ? '場所' : '相手'),
                subtitle: Text(_item.place.isEmpty ? '未入力' : _item.place),
              ),
              OutlinedButton(
                child: const Text('編集'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ItemFormPage(
                        storage: false,
                        item: _item,
                        save: (item) {
                          if (!widget.save(item)) return false;
                          setState(() => _item = item);
                          return true;
                        },
                      ),
                    ),
                  );
                },
              ),
              FilledButton(
                child: const Text('回収した'),
                onPressed: () {
                  final recovered = Item(
                    id: _item.id,
                    name: _item.name,
                    place: _item.place,
                    kind: _item.kind,
                    createdAt: _item.createdAt,
                    recoveredAt: DateTime.now().toIso8601String(),
                  );
                  if (widget.save(recovered)) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ItemFormPage extends StatefulWidget {
  const ItemFormPage({
    super.key,
    required this.storage,
    required this.save,
    this.item,
  });

  final bool storage;
  final bool Function(Item) save;
  final Item? item;

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _formKey = GlobalKey<FormState>();
  late String _kind = widget.item?.kind ?? '置いた';
  String _name = '';
  String _place = '';

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();

    final now = DateTime.now();
    final item = Item(
      id: widget.item?.id ?? now.microsecondsSinceEpoch.toString(),
      name: _name,
      place: _place,
      kind: widget.storage ? null : _kind,
      createdAt: widget.storage
          ? null
          : widget.item?.createdAt ?? now.toIso8601String(),
    );
    if (widget.save(item)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.storage ? '保管' : '回収待ち';
    final action = widget.item == null ? '登録' : '編集';
    final placeLabel = widget.storage
        ? '保管場所'
        : _kind == '置いた'
        ? '場所（任意）'
        : '相手（任意）';

    return Scaffold(
      appBar: AppBar(title: Text('$sectionの$action')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!widget.storage) ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final kind in ['置いた', '渡した'])
                        ChoiceChip(
                          label: Text(kind),
                          selected: _kind == kind,
                          onSelected: (_) {
                            setState(() => _kind = kind);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  initialValue: widget.item?.name,
                  decoration: const InputDecoration(labelText: '物の名前'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '物の名前を入力してください';
                    }
                    return null;
                  },
                  onSaved: (value) => _name = value!.trim(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: widget.item?.place,
                  decoration: InputDecoration(labelText: placeLabel),
                  validator: (value) {
                    if (widget.storage &&
                        (value == null || value.trim().isEmpty)) {
                      return '保管場所を入力してください';
                    }
                    return null;
                  },
                  onSaved: (value) => _place = value!.trim(),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _submit, child: const Text('保存')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
