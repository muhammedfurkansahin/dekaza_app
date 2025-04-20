import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dekaza_app/controller/cubit/transaction/transaction_cubit.dart';
import 'package:dekaza_app/controller/database/database_provider.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:intl/intl.dart';

class AddTransactionPage extends StatefulWidget {
  final int cardId;

  const AddTransactionPage({super.key, required this.cardId});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController dateTimeController = TextEditingController();

  bool isIncome = false;
  DateTime selectedDate = DateTime.now();
  String selectedCategory = 'genel';

  // Kategori bilgileri
  final List<Map<String, dynamic>> categories = [
    {'id': 'genel', 'name': 'Genel', 'icon': Icons.category},
    {'id': 'gida', 'name': 'Gıda', 'icon': Icons.restaurant},
    {'id': 'saglik', 'name': 'Sağlık', 'icon': Icons.medical_services},
    {'id': 'ulasim', 'name': 'Ulaşım', 'icon': Icons.directions_bus},
    {'id': 'alisveris', 'name': 'Alışveriş', 'icon': Icons.shopping_cart},
    {'id': 'fatura', 'name': 'Fatura', 'icon': Icons.receipt},
    {'id': 'egitim', 'name': 'Eğitim', 'icon': Icons.school},
    {'id': 'eglence', 'name': 'Eğlence', 'icon': Icons.movie},
    {'id': 'diger', 'name': 'Diğer', 'icon': Icons.more_horiz},
  ];

  @override
  void initState() {
    super.initState();
    dateTimeController.text = DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(selectedDate);
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    dateTimeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Colors.red)), child: child!);
      },
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDate),
        builder: (context, child) {
          return Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Colors.red)), child: child!);
        },
      );

      if (pickedTime != null) {
        setState(() {
          selectedDate = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
          dateTimeController.text = DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(selectedDate);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TransactionCubit(database: DatabaseProvider().database),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(title: const Text('İşlem Ekle'), backgroundColor: Colors.red, foregroundColor: Colors.white),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // İşlem türü seçimi (Gelir/Gider)
                      const Text('İşlem Türü', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  isIncome = false;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(color: !isIncome ? Colors.red : Colors.grey.shade200, borderRadius: const BorderRadius.horizontal(left: Radius.circular(8))),
                                child: Center(child: Text('Gider', style: TextStyle(color: !isIncome ? Colors.white : Colors.black, fontWeight: FontWeight.bold))),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  isIncome = true;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(color: isIncome ? Colors.green : Colors.grey.shade200, borderRadius: const BorderRadius.horizontal(right: Radius.circular(8))),
                                child: Center(child: Text('Gelir', style: TextStyle(color: isIncome ? Colors.white : Colors.black, fontWeight: FontWeight.bold))),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Tutar
                      TextFormField(
                        controller: amountController,
                        decoration: InputDecoration(
                          labelText: 'Tutar (₺)',
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? Colors.green : Colors.red),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Lütfen tutarı girin';
                          }
                          final amount = double.tryParse(value);
                          if (amount == null || amount <= 0) {
                            return 'Geçerli bir tutar girin';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Açıklama
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(labelText: 'Açıklama', border: OutlineInputBorder(), prefixIcon: Icon(Icons.description)),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Lütfen bir açıklama girin';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Kategori seçimi
                      const Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            childAspectRatio: 1,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final isSelected = selectedCategory == category['id'];

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedCategory = category['id'];
                                });
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? (isIncome ? Colors.green : Colors.red) : Colors.grey.shade200,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      category['icon'],
                                      color: isSelected ? Colors.white : Colors.grey.shade700,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    category['name'],
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected ? (isIncome ? Colors.green : Colors.red) : Colors.black,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Tarih ve Saat
                      TextFormField(
                        controller: dateTimeController,
                        readOnly: true,
                        decoration: const InputDecoration(labelText: 'Tarih ve Saat', border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_today)),
                        onTap: () => _selectDate(context),
                      ),

                      const SizedBox(height: 32),

                      // Kaydet butonu
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: isIncome ? Colors.green : Colors.red, foregroundColor: Colors.white),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final amount = double.parse(amountController.text);
                              final description = descriptionController.text;

                              context
                                  .read<TransactionCubit>()
                                  .addTransaction(cardId: widget.cardId, amount: amount, description: description, isIncome: isIncome, category: selectedCategory, transactionDate: selectedDate);

                              Navigator.pop(context);
                            }
                          },
                          child: Text(isIncome ? 'Gelir Ekle' : 'Gider Ekle'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
