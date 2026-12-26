import 'package:flutter/material.dart';

enum ShawarmaSize { mini, standard, large }

class ShawarmaScreen extends StatefulWidget {
  const ShawarmaScreen({super.key});

  @override
  State<ShawarmaScreen> createState() => _ShawarmaScreenState();
}

class _ShawarmaScreenState extends State<ShawarmaScreen> {
  final TextEditingController _nameController = TextEditingController();
  ShawarmaSize _size = ShawarmaSize.standard;
  int _quantity = 1;
  bool _spicy = false;
  bool _cheese = false;
  bool _potato = false;
  bool _extraMeat = false;

  @override
  void initState() {
    super.initState();
    debugPrint('ShawarmaScreen: initState — экран создан');
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() => setState(() {});

  @override
  void dispose() {
    debugPrint('ShawarmaScreen: dispose — экран уничтожен, контроллер освобождён');
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  int get _basePrice => switch (_size) {
        ShawarmaSize.mini => 180,
        ShawarmaSize.standard => 250,
        ShawarmaSize.large => 320,
      };

  String get _sizeName => switch (_size) {
        ShawarmaSize.mini => 'Мини',
        ShawarmaSize.standard => 'Стандарт',
        ShawarmaSize.large => 'Большая',
      };

  int _calculateTotalPrice() {
    final addOns = (_cheese ? 40 : 0) +
        (_potato ? 30 : 0) +
        (_extraMeat ? 90 : 0);
    return (_basePrice + addOns) * _quantity;
  }

  void _reset() {
    _nameController.clear();
    setState(() {
      _size = ShawarmaSize.standard;
      _quantity = 1;
      _spicy = false;
      _cheese = false;
      _potato = false;
      _extraMeat = false;
    });
  }

  void _order() {
    final addOns = <String>[
      if (_cheese) 'сыр (+40 сом)',
      if (_potato) 'картошка внутри (+30 сом)',
      if (_extraMeat) 'двойное мясо (+90 сом)',
    ];
    final order = [
      'Заказ: ${_nameController.text.trim()}',
      'Размер: $_sizeName',
      'Острая: ${_spicy ? 'да' : 'нет'}',
      'Добавки: ${addOns.isEmpty ? 'без добавок' : addOns.join(', ')}',
      'Количество: $_quantity',
      'Итого: ${_calculateTotalPrice()} сом',
    ].join('\n');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(order), duration: const Duration(seconds: 6)));
  }

  Widget _sizeButton(String label, ShawarmaSize size) {
    final selected = _size == size;
    return selected
        ? FilledButton(onPressed: () => setState(() => _size = size), child: Text(label))
        : OutlinedButton(onPressed: () => setState(() => _size = size), child: Text(label));
  }

  Widget _addOn(String title, int price, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(title),
      subtitle: Text('+$price сом'),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canOrder = _nameController.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Собери шаурму')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Ваше имя',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 22),
              Text('Размер', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _sizeButton('Мини · 180 сом', ShawarmaSize.mini),
                _sizeButton('Стандарт · 250 сом', ShawarmaSize.standard),
                _sizeButton('Большая · 320 сом', ShawarmaSize.large),
              ]),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Острая'),
                    secondary: const Icon(Icons.local_fire_department_outlined),
                    value: _spicy,
                    onChanged: (value) => setState(() => _spicy = value),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Добавки', style: Theme.of(context).textTheme.titleMedium),
              _addOn('Сыр', 40, _cheese,
                  (value) => setState(() => _cheese = value ?? false)),
              _addOn('Картошка внутри', 30, _potato,
                  (value) => setState(() => _potato = value ?? false)),
              _addOn('Двойное мясо', 90, _extraMeat,
                  (value) => setState(() => _extraMeat = value ?? false)),
              const Divider(height: 28),
              Row(
                children: [
                  Text('Количество', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  IconButton.outlined(
                    tooltip: 'Уменьшить количество',
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('$_quantity', style: Theme.of(context).textTheme.titleLarge),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Увеличить количество',
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Итого')),
                      Text('${_calculateTotalPrice()} сом',
                          style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: canOrder ? _order : null,
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Заказать'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text('Сбросить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
