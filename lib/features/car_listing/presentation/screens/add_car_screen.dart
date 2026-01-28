import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/models/car_model.dart';
import '../../domain/providers/car_providers.dart';

class AddCarScreen extends ConsumerStatefulWidget {
  const AddCarScreen({super.key});

  @override
  ConsumerState<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends ConsumerState<AddCarScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  final List<File> _images = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String? _selectedBrand;

  final List<String> _brands = [
    'Toyota',
    'Volkswagen',
    'Mercedes-Benz',
    'BMW',
    'Audi',
    'Lexus',
    'Hyundai',
    'Kia',
    'Mazda',
    'Nissan',
    'Honda',
    'Mitsubishi',
    'Subaru',
    'Chevrolet',
    'Ford',
    'Porsche',
    'Land Rover',
    'Jeep',
    'Volvo',
    'Tesla',
  ];

  final Map<String, List<String>> _modelsByBrand = {
    'Toyota': ['Camry', 'Corolla', 'RAV4', 'Land Cruiser', 'Highlander', 'Prius', 'Другая'],
    'Volkswagen': ['Golf', 'Passat', 'Tiguan', 'Polo', 'Touareg', 'Jetta', 'Другая'],
    'Mercedes-Benz': ['C-Class', 'E-Class', 'S-Class', 'GLC', 'GLE', 'A-Class', 'Другая'],
    'BMW': ['3 Series', '5 Series', 'X3', 'X5', 'X7', '7 Series', 'Другая'],
    'Audi': ['A4', 'A6', 'Q5', 'Q7', 'A3', 'Q3', 'Другая'],
    'Lexus': ['RX', 'ES', 'NX', 'LX', 'IS', 'GX', 'Другая'],
    'Hyundai': ['Elantra', 'Tucson', 'Santa Fe', 'Sonata', 'Creta', 'Accent', 'Другая'],
    'Kia': ['Rio', 'Sportage', 'Sorento', 'Optima', 'Seltos', 'Cerato', 'Другая'],
    'Mazda': ['CX-5', 'Mazda3', 'CX-9', 'Mazda6', 'CX-3', 'Другая'],
    'Nissan': ['Qashqai', 'X-Trail', 'Juke', 'Patrol', 'Murano', 'Другая'],
    'Honda': ['Civic', 'Accord', 'CR-V', 'Odyssey', 'Fit', 'Другая'],
    'Mitsubishi': ['Outlander', 'Pajero', 'Lancer', 'ASX', 'L200', 'Другая'],
    'Subaru': ['Outback', 'Forester', 'XV', 'Impreza', 'Legacy', 'Другая'],
    'Chevrolet': ['Cruze', 'Malibu', 'Tahoe', 'Captiva', 'Camaro', 'Другая'],
    'Ford': ['Focus', 'Mustang', 'Explorer', 'F-150', 'Fusion', 'Другая'],
    'Porsche': ['Cayenne', '911', 'Panamera', 'Macan', 'Taycan', 'Другая'],
    'Land Rover': ['Range Rover', 'Discovery', 'Defender', 'Evoque', 'Другая'],
    'Jeep': ['Wrangler', 'Grand Cherokee', 'Cherokee', 'Compass', 'Другая'],
    'Volvo': ['XC90', 'XC60', 'S90', 'V90', 'XC40', 'Другая'],
    'Tesla': ['Model 3', 'Model Y', 'Model S', 'Model X', 'Cybertruck', 'Другая'],
  };

  final List<String> _cities = [
    'Алматы',
    'Астана',
    'Шымкент',
    'Караганда',
    'Актобе',
    'Тараз',
    'Павлодар',
    'Усть-Каменогорск',
    'Семей',
    'Атырау',
  ];

  Future<void> _pickImages() async {
    if (_images.length >= 20) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Максимум 20 фотографий')));
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Камера'),
              onTap: () async {
                Navigator.pop(context);
                final XFile? photo = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 85,
                );
                if (photo != null) {
                  setState(() {
                    _images.add(File(photo.path));
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Галерея'),
              onTap: () async {
                Navigator.pop(context);
                final List<XFile> photos = await _picker.pickMultiImage(
                  imageQuality: 85,
                );
                if (photos.isNotEmpty) {
                  setState(() {
                    for (final photo in photos) {
                      if (_images.length < 20) {
                        _images.add(File(photo.path));
                      }
                    }
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  void _moveImageToFirst(int index) {
    if (index != 0) {
      setState(() {
        final image = _images.removeAt(index);
        _images.insert(0, image);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      if (_images.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Добавьте хотя бы одну фотографию')),
        );
        return;
      }

      setState(() => _isLoading = true);

      List<String> uploadedImageUrls = [];

      try {
        final user = ref.read(currentUserProvider);
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Войдите в аккаунт, чтобы публиковать объявления'),
            ),
          );
          if (mounted) {
            setState(() => _isLoading = false);
            context.go(AppRoutes.login);
          }
          return;
        }

        final formData = _formKey.currentState!.value;
        final repository = ref.read(carRepositoryProvider);
        final uuid = const Uuid();
        final carId = uuid.v4();

        try {
          uploadedImageUrls = await repository.uploadCarImages(carId, _images);
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ошибка загрузки изображений: $e')),
          );
          setState(() => _isLoading = false);
          return;
        }

        final now = DateTime.now();
        final locationRaw = (formData['location'] as String? ?? '').trim();
        final location = locationRaw.isEmpty
            ? (formData['city'] as String)
            : locationRaw;

        final car = CarModel(
          id: carId,
          userId: user.id,
          brand: formData['brand'] as String,
          model: formData['model'] as String,
          year: int.parse(formData['year'] as String),
          price: double.parse(
            (formData['price'] as String).replaceAll(',', '.'),
          ),
          mileage: int.parse(formData['mileage'] as String),
          engineVolume: double.parse(
            (formData['engineVolume'] as String).replaceAll(',', '.'),
          ),
          transmission: formData['transmission'] as String,
          bodyType: formData['bodyType'] as String,
          fuelType: formData['fuelType'] as String,
          driveType: formData['driveType'] as String,
          color: formData['color'] as String,
          condition: formData['condition'] as String,
          description: formData['description'] as String,
          location: location,
          city: formData['city'] as String,
          phoneNumber: formData['phoneNumber'] as String,
          imageUrls: uploadedImageUrls,
          mainImageUrl: uploadedImageUrls.first,
          isActive: true,
          isFeatured: false,
          viewsCount: 0,
          createdAt: now,
          updatedAt: now,
          vin: null,
          plateNumber: null,
          owners: null,
          hasAccident: (formData['condition'] as String) == 'damaged',
          isExchangePossible: formData['isExchangePossible'] as bool? ?? false,
          isCreditPossible: formData['isCreditPossible'] as bool? ?? false,
          features: {
            'exchange': formData['isExchangePossible'] as bool? ?? false,
            'credit': formData['isCreditPossible'] as bool? ?? false,
          },
          technicalInspection: const {},
          favoritedBy: const [],
        );

        await repository.createCar(car);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Объявление успешно добавлено!')),
        );
        context.go('${AppRoutes.profile}/listings');
      } catch (e) {
        final repository = ref.read(carRepositoryProvider);
        for (final url in uploadedImageUrls) {
          await repository.deleteCarImage(url);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавить объявление'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FormBuilder(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Photo Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Фотографии (${_images.length}/20)',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              TextButton.icon(
                                onPressed: _pickImages,
                                icon: const Icon(Icons.add_photo_alternate),
                                label: const Text('Добавить'),
                              ),
                            ],
                          ),
                          if (_images.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 120,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _images.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Stack(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _moveImageToFirst(index),
                                          child: Container(
                                            width: 120,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: index == 0
                                                  ? Border.all(
                                                      color: Theme.of(
                                                        context,
                                                      ).primaryColor,
                                                      width: 2,
                                                    )
                                                  : null,
                                              image: DecorationImage(
                                                image: FileImage(
                                                  _images[index],
                                                ),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            child: index == 0
                                                ? Container(
                                                    alignment:
                                                        Alignment.bottomCenter,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          Colors.transparent,
                                                          Colors.black
                                                              .withValues(alpha: 0.7),
                                                        ],
                                                      ),
                                                    ),
                                                    child: const Padding(
                                                      padding: EdgeInsets.all(
                                                        4,
                                                      ),
                                                      child: Text(
                                                        'Главное',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: GestureDetector(
                                            onTap: () => _removeImage(index),
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const Text(
                              'Нажмите на фото, чтобы сделать его главным',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ] else
                            Container(
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Center(
                                child: Text(
                                  'Добавьте фотографии автомобиля',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Basic Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Основная информация',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),

                          // Brand
                          FormBuilderDropdown<String>(
                            name: 'brand',
                            decoration: const InputDecoration(
                              labelText: 'Марка *',
                              prefixIcon: Icon(Icons.directions_car),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите марку',
                            ),
                            items: _brands
                                .map(
                                  (brand) => DropdownMenuItem(
                                    value: brand,
                                    child: Text(brand),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedBrand = value;
                              });
                              _formKey.currentState?.fields['model']?.reset();
                            },
                          ),
                          const SizedBox(height: 16),

                          // Model
                          FormBuilderDropdown<String>(
                            name: 'model',
                            decoration: const InputDecoration(
                              labelText: 'Модель *',
                              prefixIcon: Icon(Icons.category),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите модель',
                            ),
                            items: _selectedBrand != null
                                ? (_modelsByBrand[_selectedBrand] ?? ['Другая'])
                                      .map(
                                        (model) => DropdownMenuItem(
                                          value: model,
                                          child: Text(model),
                                        ),
                                      )
                                      .toList()
                                : [],
                            enabled: _selectedBrand != null,
                            onChanged: (_) {},
                          ),
                          const SizedBox(height: 16),

                          // Year
                          FormBuilderTextField(
                            name: 'year',
                            decoration: const InputDecoration(
                              labelText: 'Год выпуска *',
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'Укажите год',
                              ),
                              FormBuilderValidators.numeric(
                                errorText: 'Только цифры',
                              ),
                              FormBuilderValidators.min(
                                1900,
                                errorText: 'Некорректный год',
                              ),
                              FormBuilderValidators.max(
                                DateTime.now().year + 1,
                                errorText: 'Некорректный год',
                              ),
                            ]),
                          ),
                          const SizedBox(height: 16),

                          // Price
                          FormBuilderTextField(
                            name: 'price',
                            decoration: const InputDecoration(
                              labelText: 'Цена (₸) *',
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'Укажите цену',
                              ),
                              FormBuilderValidators.numeric(
                                errorText: 'Только цифры',
                              ),
                              FormBuilderValidators.min(
                                1,
                                errorText: 'Укажите цену',
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Technical Details
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Технические характеристики',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),

                          // Mileage
                          FormBuilderTextField(
                            name: 'mileage',
                            decoration: const InputDecoration(
                              labelText: 'Пробег (км) *',
                              prefixIcon: Icon(Icons.speed),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'Укажите пробег',
                              ),
                              FormBuilderValidators.numeric(
                                errorText: 'Только цифры',
                              ),
                              FormBuilderValidators.min(
                                0,
                                errorText: 'Некорректный пробег',
                              ),
                            ]),
                          ),
                          const SizedBox(height: 16),

                          // Engine Volume
                          FormBuilderTextField(
                            name: 'engineVolume',
                            decoration: const InputDecoration(
                              labelText: 'Объем двигателя (л) *',
                              prefixIcon: Icon(Icons.local_gas_station),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'Укажите объем',
                              ),
                              FormBuilderValidators.numeric(
                                errorText: 'Только цифры',
                              ),
                              FormBuilderValidators.min(
                                0.1,
                                errorText: 'Некорректный объем',
                              ),
                              FormBuilderValidators.max(
                                10,
                                errorText: 'Некорректный объем',
                              ),
                            ]),
                          ),
                          const SizedBox(height: 16),

                          // Transmission
                          FormBuilderDropdown<String>(
                            name: 'transmission',
                            decoration: const InputDecoration(
                              labelText: 'Коробка передач *',
                              prefixIcon: Icon(Icons.settings),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите тип КПП',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'manual',
                                child: Text('Механика'),
                              ),
                              DropdownMenuItem(
                                value: 'automatic',
                                child: Text('Автомат'),
                              ),
                              DropdownMenuItem(
                                value: 'cvt',
                                child: Text('Вариатор'),
                              ),
                              DropdownMenuItem(
                                value: 'robot',
                                child: Text('Робот'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Body Type
                          FormBuilderDropdown<String>(
                            name: 'bodyType',
                            decoration: const InputDecoration(
                              labelText: 'Тип кузова *',
                              prefixIcon: Icon(Icons.airport_shuttle),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите тип кузова',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'sedan',
                                child: Text('Седан'),
                              ),
                              DropdownMenuItem(
                                value: 'suv',
                                child: Text('Внедорожник'),
                              ),
                              DropdownMenuItem(
                                value: 'hatchback',
                                child: Text('Хэтчбек'),
                              ),
                              DropdownMenuItem(
                                value: 'coupe',
                                child: Text('Купе'),
                              ),
                              DropdownMenuItem(
                                value: 'minivan',
                                child: Text('Минивэн'),
                              ),
                              DropdownMenuItem(
                                value: 'pickup',
                                child: Text('Пикап'),
                              ),
                              DropdownMenuItem(
                                value: 'universal',
                                child: Text('Универсал'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Fuel Type
                          FormBuilderDropdown<String>(
                            name: 'fuelType',
                            decoration: const InputDecoration(
                              labelText: 'Тип топлива *',
                              prefixIcon: Icon(Icons.local_gas_station),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите тип топлива',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'petrol',
                                child: Text('Бензин'),
                              ),
                              DropdownMenuItem(
                                value: 'diesel',
                                child: Text('Дизель'),
                              ),
                              DropdownMenuItem(
                                value: 'electric',
                                child: Text('Электро'),
                              ),
                              DropdownMenuItem(
                                value: 'hybrid',
                                child: Text('Гибрид'),
                              ),
                              DropdownMenuItem(
                                value: 'gas',
                                child: Text('Газ'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Drive Type
                          FormBuilderDropdown<String>(
                            name: 'driveType',
                            decoration: const InputDecoration(
                              labelText: 'Привод *',
                              prefixIcon: Icon(Icons.drive_eta),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите тип привода',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'fwd',
                                child: Text('Передний'),
                              ),
                              DropdownMenuItem(
                                value: 'rwd',
                                child: Text('Задний'),
                              ),
                              DropdownMenuItem(
                                value: 'awd',
                                child: Text('Полный'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Color
                          FormBuilderTextField(
                            name: 'color',
                            decoration: const InputDecoration(
                              labelText: 'Цвет *',
                              prefixIcon: Icon(Icons.color_lens),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Укажите цвет',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Condition
                          FormBuilderDropdown<String>(
                            name: 'condition',
                            decoration: const InputDecoration(
                              labelText: 'Состояние *',
                              prefixIcon: Icon(Icons.star),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите состояние',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'new',
                                child: Text('Новый'),
                              ),
                              DropdownMenuItem(
                                value: 'used',
                                child: Text('Б/У'),
                              ),
                              DropdownMenuItem(
                                value: 'damaged',
                                child: Text('Битый'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Contact Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Контактная информация',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),

                          // City
                          FormBuilderDropdown<String>(
                            name: 'city',
                            decoration: const InputDecoration(
                              labelText: 'Город *',
                              prefixIcon: Icon(Icons.location_city),
                            ),
                            validator: FormBuilderValidators.required(
                              errorText: 'Выберите город',
                            ),
                            items: _cities
                                .map(
                                  (city) => DropdownMenuItem(
                                    value: city,
                                    child: Text(city),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 16),

                          // Location
                          FormBuilderTextField(
                            name: 'location',
                            decoration: const InputDecoration(
                              labelText: 'Адрес',
                              prefixIcon: Icon(Icons.location_on),
                              hintText: 'Район или улица',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Phone
                          FormBuilderTextField(
                            name: 'phoneNumber',
                            decoration: const InputDecoration(
                              labelText: 'Телефон *',
                              prefixIcon: Icon(Icons.phone),
                              hintText: '+7 (700) 123-45-67',
                            ),
                            keyboardType: TextInputType.phone,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'Укажите телефон',
                              ),
                              FormBuilderValidators.match(
                                RegExp(r'^\+?7?[0-9]{10}$'),
                                errorText: 'Некорректный номер телефона',
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Описание',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          FormBuilderTextField(
                            name: 'description',
                            decoration: const InputDecoration(
                              labelText: 'Описание автомобиля *',
                              alignLabelWithHint: true,
                              hintText: 'Расскажите об автомобиле подробнее...',
                            ),
                            maxLines: 5,
                            maxLength: 2000,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(
                                errorText: 'Добавьте описание',
                              ),
                              FormBuilderValidators.minLength(
                                50,
                                errorText: 'Минимум 50 символов',
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Additional Options
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Дополнительно',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          FormBuilderCheckbox(
                            name: 'isExchangePossible',
                            title: const Text('Возможен обмен'),
                            initialValue: false,
                          ),
                          FormBuilderCheckbox(
                            name: 'isCreditPossible',
                            title: const Text('Возможен кредит'),
                            initialValue: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      child: const Text('Опубликовать объявление'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}
