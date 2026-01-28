import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers/search_providers.dart';

class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  static const _brands = [
    'Toyota',
    'Mercedes',
    'BMW',
    'Audi',
    'Volkswagen',
    'Hyundai',
    'Kia',
    'Nissan',
    'Lexus',
    'Mazda',
  ];

  static const _cities = [
    'Алматы',
    'Астана',
    'Шымкент',
    'Караганда',
    'Актобе',
    'Павлодар',
    'Тараз',
    'Атырау',
  ];

  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;
  late TextEditingController _minYearController;
  late TextEditingController _maxYearController;
  String? _selectedBrand;
  String? _selectedCity;

  @override
  void initState() {
    super.initState();
    final filters = ref.read(searchFiltersProvider);
    _selectedBrand = filters.brand;
    _selectedCity = filters.city;
    _minPriceController =
        TextEditingController(text: filters.minPrice?.toStringAsFixed(0));
    _maxPriceController =
        TextEditingController(text: filters.maxPrice?.toStringAsFixed(0));
    _minYearController =
        TextEditingController(text: filters.minYear?.toString());
    _maxYearController =
        TextEditingController(text: filters.maxYear?.toString());
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minYearController.dispose();
    _maxYearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Фильтры'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(searchFiltersProvider.notifier).reset();
              Navigator.of(context).pop();
            },
            child: const Text('Сбросить'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Марка',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedBrand,
              isExpanded: true,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Любая'),
                ),
                ..._brands.map(
                  (brand) => DropdownMenuItem(
                    value: brand,
                    child: Text(brand),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _selectedBrand = value),
            ),
            const SizedBox(height: 24),
            const Text(
              'Город',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedCity,
              isExpanded: true,
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Любой'),
                ),
                ..._cities.map(
                  (city) => DropdownMenuItem(
                    value: city,
                    child: Text(city),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _selectedCity = value),
            ),
            const SizedBox(height: 24),
            const Text(
              'Цена',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'От',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'До',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Год выпуска',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minYearController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'От',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxYearController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'До',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () {
                ref.read(searchFiltersProvider.notifier).updateFilters(
                      brand: _selectedBrand,
                      city: _selectedCity,
                      minPrice: _parseDouble(_minPriceController.text),
                      maxPrice: _parseDouble(_maxPriceController.text),
                      minYear: _parseInt(_minYearController.text),
                      maxYear: _parseInt(_maxYearController.text),
                    );
                Navigator.of(context).pop();
              },
              child: const Text('Применить'),
            ),
          ],
        ),
      ),
    );
  }

  double? _parseDouble(String value) {
    final cleaned = value.replaceAll(' ', '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  int? _parseInt(String value) {
    final cleaned = value.replaceAll(' ', '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }
}
