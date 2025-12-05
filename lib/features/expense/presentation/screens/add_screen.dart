import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/SSConstants.dart';
import '../../../../core/constants/SSstrings.dart';
import '../../data/models/SSExpense_model.dart';
import '../providers/SSExpense_provider.dart';

class AddingScreen extends ConsumerStatefulWidget {
  final ExpenseTransaction? transaction;

  const AddingScreen({super.key, this.transaction});

  @override
  ConsumerState<AddingScreen> createState() => _AddingScreenState();
}

class _AddingScreenState extends ConsumerState<AddingScreen> {
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _modeController = TextEditingController();
  final List<String> _types = ['Income', 'Expense', 'Transfer'];
  final List<Color> _colors = [
    AppColors.incomeBlue,
    AppColors.primaryRed,
    AppColors.black,
  ];
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _isEditing = true;
      final transaction = widget.transaction!;
      _amountController.text = transaction.transAmt.replaceAll('₹', '');
      _categoryController.text = transaction.transCategory;
      _modeController.text = transaction.transMode;

      // Initialize provider state after frame is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          // Validate transType
          String capitalizedType = 'Expense'; // Default
          if (transaction.transType.isNotEmpty) {
            final type = transaction.transType.toLowerCase();
            capitalizedType =
            '${type[0].toUpperCase()}${type.substring(1).toLowerCase()}';
          }
          final index = _types.indexOf(capitalizedType);
          ref.read(transactionProvider.notifier).setSelectedType(
            index != -1 ? index : 1, // Fallback to Expense
            _types[index != -1 ? index : 1],
          );

          // Validate transDate
          final date = transaction.transDate.isValidDateTime()
              ? transaction.transDate
              : DateTime.now();
          ref.read(transactionProvider.notifier).setSelectedDate(date);
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error initializing transaction: $e',
                style: GoogleFonts.roboto(color: AppColors.white),
              ),
              backgroundColor: AppColors.primaryRed,
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _modeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, WidgetRef ref) async {
    final provider = ref.read(transactionProvider.notifier);
    final currentState = ref.read(transactionProvider);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentState.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: ColorScheme.light(
            primary: _colors[currentState.selectedTypeIndex],
            onPrimary: AppColors.white,
          ),
          textTheme: GoogleFonts.robotoTextTheme(),
        ),
        child: child!,
      ),
    );
    if (picked != null) provider.setSelectedDate(picked);
  }

  Future<void> _saveTransaction(BuildContext context, WidgetRef ref) async {
    final provider = ref.read(transactionProvider.notifier);
    final currentState = ref.read(transactionProvider);
    double? amount = double.tryParse(_amountController.text);
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.enterValidAmount,
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }
    if (_categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.enterCategory,
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }
    if (_modeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.enterMode,
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }

    try {
      if (_isEditing && widget.transaction != null) {
        await provider.updateTransaction(
          id: widget.transaction!.id,
          amount: '₹${amount.toStringAsFixed(2)}',
          category: _categoryController.text,
          date: currentState.selectedDate.toUtc(),
          mode: _modeController.text,
          type: _types[currentState.selectedTypeIndex],
        );
      } else {
        await provider.addTransaction(
          amount: '₹${amount.toStringAsFixed(2)}',
          category: _categoryController.text,
          date: currentState.selectedDate.toUtc(),
          mode: _modeController.text,
          type: _types[currentState.selectedTypeIndex],
        );
      }

      final newState = ref.read(transactionProvider);
      if (newState.error == null) {
        _amountController.clear();
        _categoryController.clear();
        _modeController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Transaction updated' : AppMessages.transactionAdded,
              style: GoogleFonts.roboto(color: AppColors.white),
            ),
            backgroundColor: _colors[currentState.selectedTypeIndex],
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newState.error!,
              style: GoogleFonts.roboto(color: AppColors.white),
            ),
            backgroundColor: AppColors.primaryRed,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error saving transaction: $e',
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
    }
  }

  Future<void> _continueTransaction(BuildContext context, WidgetRef ref) async {
    final provider = ref.read(transactionProvider.notifier);
    final currentState = ref.read(transactionProvider);
    double? amount = double.tryParse(_amountController.text);
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.enterValidAmount,
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }
    if (_categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.enterCategory,
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }
    if (_modeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.enterMode,
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }

    try {
      await provider.addTransaction(
        amount: '₹${amount.toStringAsFixed(2)}',
        category: _categoryController.text,
        date: currentState.selectedDate.toUtc(),
        mode: _modeController.text,
        type: _types[currentState.selectedTypeIndex],
      );

      final newState = ref.read(transactionProvider);
      if (newState.error == null) {
        _amountController.clear();
        _categoryController.clear();
        _modeController.clear();
        provider.setSelectedDate(DateTime.now());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppMessages.transactionAddedNext,
              style: GoogleFonts.roboto(color: AppColors.white),
            ),
            backgroundColor: _colors[currentState.selectedTypeIndex],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newState.error!,
              style: GoogleFonts.roboto(color: AppColors.white),
            ),
            backgroundColor: AppColors.primaryRed,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error adding transaction: $e',
            style: GoogleFonts.roboto(color: AppColors.white),
          ),
          backgroundColor: AppColors.primaryRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final state = ref.watch(transactionProvider);
        final currentColor = _colors[state.selectedTypeIndex];
        return Theme(
          data: ThemeData(
            primaryColor: currentColor,
            scaffoldBackgroundColor: AppColors.white,
            textTheme: GoogleFonts.robotoTextTheme()
                .apply(bodyColor: currentColor, displayColor: currentColor),
            iconTheme: IconThemeData(color: currentColor),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                splashFactory: NoSplash.splashFactory,
                backgroundColor: currentColor,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                _isEditing ? 'Edit ${state.appBarTitle}' : state.appBarTitle,
                style: GoogleFonts.roboto(color: AppColors.black),
              ),
              backgroundColor: AppColors.white,
              actions: [
                IconButton(icon: const Icon(Icons.star_half), onPressed: () {}),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        _types.length,
                            (index) => ElevatedButton(
                          onPressed: () => ref
                              .read(transactionProvider.notifier)
                              .setSelectedType(index, _types[index]),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            side: BorderSide(
                              color: state.selectedTypeIndex == index
                                  ? _colors[index]
                                  : AppColors.grey,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: Text(
                            _types[index],
                            style: TextStyle(
                              color: state.selectedTypeIndex == index
                                  ? _colors[index]
                                  : AppColors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Date: ${state.selectedDate.toLocal().toString().split(' ')[0]}',
                        style: GoogleFonts.roboto(color: currentColor),
                      ),
                      trailing: Icon(Icons.calendar_today, color: currentColor),
                      onTap: () => _selectDate(context, ref),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        labelStyle: GoogleFonts.roboto(color: AppColors.black38),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.grey),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: currentColor, width: 2),
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.roboto(color: currentColor),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _categoryController,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: GoogleFonts.roboto(color: AppColors.black54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.grey),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: currentColor, width: 2),
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                      style: GoogleFonts.roboto(color: currentColor),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _modeController,
                      decoration: InputDecoration(
                        labelText: 'Mode (e.g., UPI, Cash)',
                        labelStyle: GoogleFonts.roboto(color: AppColors.black54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.grey),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: currentColor, width: 2),
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                      style: GoogleFonts.roboto(color: currentColor),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () => _saveTransaction(context, ref),
                          child: Text(
                            'Save',
                            style: GoogleFonts.roboto(
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        if (!_isEditing) ...[
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: () => _continueTransaction(context, ref),
                            child: Text(
                              'Continue',
                              style: GoogleFonts.roboto(
                                fontWeight: FontWeight.bold,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Extension to validate DateTime
extension DateTimeValidation on DateTime {
  bool isValidDateTime() {
    return this != null && year > 1900 && year <= DateTime.now().year;
  }
}