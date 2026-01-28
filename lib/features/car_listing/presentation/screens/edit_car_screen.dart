import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditCarScreen extends ConsumerWidget {
  final String carId;
  
  const EditCarScreen({
    super.key,
    required this.carId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Редактировать объявление'),
      ),
      body: Center(
        child: Text('Edit Car Screen - ID: $carId'),
      ),
    );
  }
}
