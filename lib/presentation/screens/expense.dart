import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spendly/presentation/riverpod/expense_form_controller.dart';
import 'package:spendly/presentation/screens/expense_details.dart';
import 'package:spendly/presentation/utils/extract_date.dart';
import 'package:spendly/presentation/utils/extract_total.dart';
import 'package:spendly/presentation/widgets/dotted_border.dart';
import 'package:spendly/presentation/widgets/shared/button_acction.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key});

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  DateTime selectedDate = DateTime.now();
  String? selectedCategory;
  final TextEditingController _descriptionController =
      TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();

  Future<void> openCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image == null) {
        return;
      }

      final expense = ref.read(expenseFormControllerProvider.notifier);
      expense.setImage(File(image.path));

      setState(() {
        _image = File(image.path);
      });

      final inputImage = InputImage.fromFilePath(image.path);
      final textRecognizer = TextRecognizer();
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      if (recognizedText.text.isNotEmpty) {
        // expense.setDescription(recognizedText.text);
        _descriptionController.text = recognizedText.text;
        final total = extractTotal(recognizedText.text);
        if (total != null) {
          _amountController.text = total.toStringAsFixed(2);
          expense.setAmount(total);
          print('Total extraído: $total');
        }

        final date = extractDate(recognizedText.text);
        if (date != null) {
          // selectedDate = date;
          expense.setDate(date);
          print('Fecha extraída: $date');
        }
      }

      textRecognizer.close();
    } catch (e) {
      print(e);
    }
  }

  void clearImage() {
    setState(() {
      _image = null;
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final expenseController = ref.read(
        expenseFormControllerProvider.notifier,
      );
      expenseController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final expense = ref.watch(expenseProvider);
    final expenseController = ref.read(expenseFormControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Add Expense',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              const Text(
                "Ticket",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              if (_image == null) DottedBorderWidget(onTap: openCamera),
              SizedBox(height: width * 0.04),
              if (_image != null) ...[
                Image.file(
                  File(_image!.path),
                  width: double.infinity,
                  height: width * 0.8,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: width * 0.04),
                SizedBox(
                  width: double.infinity,
                  child: ActionButtonWidget(
                    title: 'Remove Image',
                    onPressed: clearImage,
                    color: Colors.grey.shade100,
                  ),
                ),
                SizedBox(height: width * 0.04),
              ],

              const Text(
                "Title",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.text,
                controller: _titleController,                
                onChanged: (value) {
                  expenseController.setTitle(value);
                },
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.title, color: Color(0xFF6b6b6b)),
                  hintText: 'Enter title',
                  filled: true,
                  fillColor: const Color(0xFFfbfbfb),
                  labelText: 'Title',
                  labelStyle: const TextStyle(color: Colors.black54),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFfebd00),
                      width: 0.8,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 0.6,
                    ),
                  ),
                ),
              ),
              SizedBox(height: width * 0.04),

              const Text(
                "Amount",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.number,
                controller: _amountController,
                onChanged: (value) {
                  final amount = double.tryParse(value) ?? 0.0;
                  expenseController.setAmount(amount);
                },
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.monetization_on,
                    color: Color(0xFF6b6b6b),
                  ),
                  hintText: 'Enter amount',
                  filled: true,
                  fillColor: const Color(0xFFfbfbfb),
                  labelText: 'Total Amount',
                  labelStyle: const TextStyle(color: Colors.black54),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFfebd00),
                      width: 0.8,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 0.6,
                    ),
                  ),
                ),
              ),
              SizedBox(height: width * 0.04),
              const Text(
                "Category",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ListTile(
                onTap: () => _showImagePickerModal(context),
                title: Text(
                  expense.category.isEmpty ? 'Abrir Modal' : expense.category,
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey.shade300, width: 0.8),
                ),
                tileColor: const Color(0xFFffffff),
              ),
              SizedBox(height: width * 0.04),
              const Text(
                "Transaction Date",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ListTile(
                onTap: () => _selectDate(context),
                title: Text(
                  "${expense.date.day}/${expense.date.month}/${expense.date.year}",
                ),
                trailing: const Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey.shade300, width: 0.8),
                ),
                tileColor: const Color(0xFFffffff),
              ),
              const SizedBox(height: 12),
              const Text(
                "Description",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                maxLines: 4,
                controller: _descriptionController,
                onChanged: (value) {
                  expenseController.setDescription(value);
                },
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  hintText: 'Enter description',
                  filled: true,
                  fillColor: const Color(0xFFfbfbfb),
                  labelText: 'Description',
                  labelStyle: const TextStyle(color: Colors.black54),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFfebd00),
                      width: 0.8,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                      width: 0.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(width * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(50),
              spreadRadius: 1,
              blurRadius: 1,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ActionButtonWidget(
                title: 'Cancel',
                onPressed: () {
                  Navigator.pop(context);
                },
                color: Colors.white,
              ),
            ),
            SizedBox(width: width * 0.04),
            Expanded(
              child: ActionButtonWidget(
                title: 'Save Expense',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ExpenseDetailsScreen(),
                    ),
                    (route) => false,
                  );
                },
                color: const Color(0xFFfebd00),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePickerModal(BuildContext context) {
    final expense = ref.read(expenseFormControllerProvider.notifier);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (BuildContext context) {
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Expense Category",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                "Select a category for your expense",
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.35,
                child: ListView.builder(
                  itemCount: 5, // Replace with your actual item count
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text('Category ${index + 1}'),
                      trailing: const Icon(
                        Icons.check_box_outline_blank_outlined,
                      ),
                      onTap: () {
                        expense.setCategory('Category ${index + 1}');
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final expenseState = ref.read(expenseFormControllerProvider);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: expenseState.date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFfebd00),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.black),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final expense = ref.read(expenseFormControllerProvider.notifier);
      expense.setDate(picked);
      print('Fecha seleccionada: $picked');
    }
  }
}
