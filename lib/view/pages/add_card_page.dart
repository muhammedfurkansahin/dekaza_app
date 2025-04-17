import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:dekaza_app/controller/cubit/card/card_cubit.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:dekaza_app/controller/database/database_provider.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  String ibanNumber = '';
  double initialBalance = 0.0;
  bool isCvvFocused = false;
  Color selectedCardColor = Colors.red;

  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController cardHolderNameController = TextEditingController();
  final TextEditingController cvvCodeController = TextEditingController();
  final TextEditingController ibanController = TextEditingController();
  final TextEditingController balanceController = TextEditingController();

  final List<Color> availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.teal,
    Colors.indigo,
    Colors.deepPurple,
  ];

  @override
  void dispose() {
    cardNumberController.dispose();
    expiryDateController.dispose();
    cardHolderNameController.dispose();
    cvvCodeController.dispose();
    ibanController.dispose();
    balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CardCubit(database: DatabaseProvider().database),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Yeni Kart Ekle'),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CreditCardWidget(
                    cardNumber: cardNumber,
                    expiryDate: expiryDate,
                    cardHolderName: cardHolderName,
                    cvvCode: cvvCode,
                    bankName: initialBalance > 0 ? '${initialBalance.toStringAsFixed(2)} ₺' : '',
                    showBackView: isCvvFocused,
                    obscureCardNumber: true,
                    obscureCardCvv: true,
                    isHolderNameVisible: true,
                    cardBgColor: selectedCardColor,
                    isSwipeGestureEnabled: true,
                    onCreditCardWidgetChange: (CreditCardBrand) {},
                    labelCardHolder: 'KART SAHİBİ',
                    labelExpiredDate: 'SKT',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Kart bilgileri form alanları
                          TextFormField(
                            controller: cardHolderNameController,
                            decoration: const InputDecoration(
                              labelText: 'Kart Sahibi',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                cardHolderName = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Lütfen kart sahibi adını girin';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: cardNumberController,
                            decoration: const InputDecoration(
                              labelText: 'Kart Numarası',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(16),
                              CardNumberInputFormatter(),
                            ],
                            onChanged: (value) {
                              setState(() {
                                cardNumber = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Lütfen kart numarasını girin';
                              }
                              if (value.replaceAll(' ', '').length != 16) {
                                return '16 haneli kart numarası girin';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  controller: expiryDateController,
                                  decoration: const InputDecoration(
                                    labelText: 'SKT (AA/YY)',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4),
                                    CardMonthInputFormatter(),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      expiryDate = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Lütfen SKT girin';
                                    }
                                    if (value.length != 5) {
                                      return 'Geçerli format: AA/YY';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  controller: cvvCodeController,
                                  decoration: const InputDecoration(
                                    labelText: 'CVV',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      cvvCode = value;
                                      isCvvFocused = true;
                                    });
                                  },
                                  onTap: () {
                                    setState(() {
                                      isCvvFocused = true;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Lütfen CVV girin';
                                    }
                                    if (value.length != 3) {
                                      return '3 haneli CVV girin';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: ibanController,
                            decoration: const InputDecoration(
                              labelText: 'IBAN (Opsiyonel)',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                ibanNumber = value;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: balanceController,
                            decoration: const InputDecoration(
                              labelText: 'Başlangıç Bakiyesi (₺)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                initialBalance = double.tryParse(value) ?? 0.0;
                              });
                            },
                          ),

                          const SizedBox(height: 20),

                          // Renk seçici bölüm
                          const Text(
                            'Kart Rengi',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 50,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: availableColors.map((color) {
                                final isSelected = selectedCardColor == color;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedCardColor = color;
                                    });
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 10),
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                      border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.3),
                                                blurRadius: 5,
                                                spreadRadius: 1,
                                              )
                                            ]
                                          : null,
                                    ),
                                    child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 24),
                          // Kaydet butonu
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedCardColor,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                if (formKey.currentState!.validate()) {
                                  await BlocProvider.of<CardCubit>(context).addCard(
                                    cardName: cardHolderName,
                                    cardNumber: cardNumber.replaceAll(' ', ''),
                                    expiryDate: expiryDate,
                                    cvv: cvvCode,
                                    iban: ibanNumber.isEmpty ? null : ibanNumber,
                                    initialBalance: initialBalance,
                                    cardColor: selectedCardColor,
                                  );

                                  Navigator.pop(context, true);
                                }
                              },
                              child: const Text('Kartı Kaydet'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String input = newValue.text.replaceAll(' ', '');
    StringBuffer formatted = StringBuffer();

    for (int i = 0; i < input.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted.write(' ');
      }
      formatted.write(input[i]);
    }

    return TextEditingValue(
      text: formatted.toString(),
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class CardMonthInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String input = newValue.text.replaceAll('/', '');
    StringBuffer formatted = StringBuffer();

    for (int i = 0; i < input.length; i++) {
      if (i == 2) {
        formatted.write('/');
      }
      formatted.write(input[i]);
    }

    return TextEditingValue(
      text: formatted.toString(),
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
