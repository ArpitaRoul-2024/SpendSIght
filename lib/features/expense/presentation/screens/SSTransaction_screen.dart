import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import '../../../../core/constants/SSConstants.dart';
import '../../../../core/constants/SSstrings.dart';
import '../../data/models/SSExpense_model.dart';
import '../../domain/entities/SSExpense.dart';
import '../providers/SSExpense_provider.dart';
import 'add_screen.dart';

class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({super.key});

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen>
    with SingleTickerProviderStateMixin {


  late TabController _tabController;
  final PageController _calendarPageController = PageController(initialPage: 500);
  int _currentCalendarPage = 500;
  CalendarController _calendarController = CalendarController();
  late DateTime _currentDate= DateTime.now();
  double incomeTotal = 0;
  double expenseTotal = 0;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _calendarPageController.addListener(_handleCalendarPageChange);

    Future.delayed(Duration.zero,(){
      fetchTransactions();
    });
  }

  Future<void> fetchTransactions() async {
    await ref.read(transactionProvider.notifier).fetchTransactions();
  }

  void navigateCalendar(WidgetRef ref, int offset) {
    // Get the current selected date from the provider
    final currentDate = ref.read(transactionProvider).selectedDate;

    // Calculate new date
    final newDate = DateTime(currentDate.year, currentDate.month + offset, 1);

    // Update the provider's state
    ref.read(transactionProvider.notifier).updateDate(newDate);

    // Update the calendar controller's display date
    _calendarController.displayDate = newDate;

    // Also update the page controller to match the new month
    int newPageIndex = _currentCalendarPage + offset;
    _calendarPageController.animateToPage(
      newPageIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    // Rebuild the local UI
    setState(() {
      _currentDate = newDate;
      _currentCalendarPage = newPageIndex;
    });
  }


// Update the _handleCalendarPageChange method to properly sync the date
  void _handleCalendarPageChange() {
    if (!_calendarPageController.position.isScrollingNotifier.value) {
      final newPage = _calendarPageController.page?.round() ?? _currentCalendarPage;
      if (newPage != _currentCalendarPage) {
        setState(() {
          _currentCalendarPage = newPage;
          // Calculate the new date based on the difference between pages
          final newMonth = DateTime.now().month + (newPage - 500);
          final newYear = DateTime.now().year + ((newMonth - 1) ~/ 12);
          final normalizedMonth = ((newMonth - 1) % 12) + 1;
          _currentDate = DateTime(newYear, normalizedMonth, 1);

          // Update the provider's selected date
          ref.read(transactionProvider.notifier).updateDate(_currentDate);
        });
      }
    }
  }

  List<Appointment> _convertToAppointments(List<ExpenseTransaction> transactions, DateTime month) {

    final monthTransactions = transactions.where((transaction) {
      return transaction.transDate.year == month.year &&
          transaction.transDate.month == month.month;
    }).toList();

    // Group by date
    final dailyTransactions = <DateTime, List<ExpenseTransaction>>{};

    for (final transaction in monthTransactions) {
      final dateKey = DateTime(
        transaction.transDate.year,
        transaction.transDate.month,
        transaction.transDate.day,
      );
      dailyTransactions.putIfAbsent(dateKey, () => []).add(transaction);
    }

    // Convert to appointments
    return dailyTransactions.entries.map((entry) {
      final date = entry.key;
      final dailyTxns = entry.value;
      double incomeTotal = 0.0;
      double expenseTotal = 0.0;
      final categories = <String>{};

      for (final txn in dailyTxns) {
        final amount = double.tryParse(txn.transAmt.replaceAll('₹', '')) ?? 0.0;
        categories.add(txn.transCategory);

        if (txn.transType == 'income') {
          incomeTotal += amount;
        } else {
          expenseTotal += amount;
        }
      }

      // Determine display text and color
      String subject;
      Color color;

      if (incomeTotal > 0 && expenseTotal > 0) {
        subject = '₹+${incomeTotal.toStringAsFixed(0)}/₹-${expenseTotal.toStringAsFixed(0)}';
        color = expenseTotal > incomeTotal ? Colors.red : Colors.green;
      } else if (incomeTotal > 0) {
        subject = '₹+${incomeTotal.toStringAsFixed(0)}';
        color = Colors.green;
      } else {
        subject = '₹-${expenseTotal.toStringAsFixed(0)}';
        color = Colors.red;
      }

      return Appointment(
        startTime: date,
        endTime: date.add(const Duration(hours: 1)),
        subject: subject,
        color: color,
        notes: categories.join(', '),
        isAllDay: true,
      );
    }).toList();
  }

  Widget _buildCalendarView(List<ExpenseTransaction> transactions) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _calendarPageController,
            onPageChanged: (index) {
              setState(() {
                _currentCalendarPage = index;
                // Calculate the new date based on page index
                final newMonth = DateTime.now().month + (index - 500);
                final newYear = DateTime.now().year + ((newMonth - 1) ~/ 12);
                final normalizedMonth = ((newMonth - 1) % 12) + 1;
                _currentDate = DateTime(newYear, normalizedMonth, 1);

                // Update the provider's selected date
                ref.read(transactionProvider.notifier).updateDate(_currentDate);
                // Update calendar controller's display date
                _calendarController.displayDate = _currentDate;
              });
            },
            itemBuilder: (context, index) {
              final newMonth = DateTime.now().month + (index - 500);
              final newYear = DateTime.now().year + ((newMonth - 1) ~/ 12);
              final normalizedMonth = ((newMonth - 1) % 12) + 1;
              final pageDate = DateTime(newYear, normalizedMonth, 1);

              // Generate appointments for this specific month
              final monthlyAppointments = _convertToAppointments(transactions, pageDate);

              return SfCalendar(
                controller: _calendarController,
                view: CalendarView.month,
                backgroundColor: Colors.white,
                initialDisplayDate: pageDate,
                todayHighlightColor: Colors.deepOrange,
                todayTextStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                cellBorderColor: Colors.grey.shade300,
                dataSource: _getCalendarDataSource(monthlyAppointments),
                selectionDecoration: BoxDecoration(
                  border: Border.all(color: Colors.orange, width: 2),
                  borderRadius: BorderRadius.circular(4),
                ),
                monthViewSettings: MonthViewSettings(
                  showAgenda: false,
                  dayFormat: 'EEE',
                  appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
                  appointmentDisplayCount: 1,
                  showTrailingAndLeadingDates: true,
                  numberOfWeeksInView: 6,
                ),
                appointmentBuilder: (context, details) {
                  if (details.appointments.isEmpty) return Container();
                  final Appointment appointment = details.appointments.first;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                    decoration: BoxDecoration(
                      color: appointment.color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Tooltip(
                      message: '${appointment.notes}\n${appointment.subject}',
                      child: Center(
                        child: Text(
                          appointment.subject,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
                onTap: (CalendarTapDetails details) {
                  if (details.targetElement == CalendarElement.calendarCell &&
                      details.date != null) {
                    _showDateDetails(context, details.date!, transactions);
                    ref.read(transactionProvider.notifier).setSelectedDate(details.date!);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showDateDetails(BuildContext context, DateTime date, List<ExpenseTransaction> transactions) {
    DateTime selectedDate = date;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      isDismissible: false, // Prevent closing when tapping outside
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                final state = ref.watch(transactionProvider);
                List<ExpenseTransaction> dailyTransactions = state.transactions
                    .where((tx) =>
                tx.transDate.year == selectedDate.year &&
                    tx.transDate.month == selectedDate.month &&
                    tx.transDate.day == selectedDate.day)
                    .toList();

                // Reset totals before calculating
                double incomeTotal = 0.0;
                double expenseTotal = 0.0;

                // Calculate totals for the selected date
                for (final txn in dailyTransactions) {
                  final amount = double.tryParse(txn.transAmt.replaceAll('₹', '')) ?? 0.0;
                  if (txn.transType == 'income') {
                    incomeTotal += amount;
                  } else if (txn.transType == 'expense') {
                    expenseTotal += amount;
                  }
                }

                Future<void> _selectDate() async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    builder: (context, child) => Theme(
                      data: ThemeData.light().copyWith(
                        colorScheme: ColorScheme.light(
                          primary: Colors.deepOrange,
                          onPrimary: AppColors.white,
                        ),
                        textTheme: GoogleFonts.robotoTextTheme(),
                      ),
                      child: child!,
                    ),
                  );
                  if (picked != null) {
                    setModalState(() {
                      selectedDate = picked;
                    });
                    ref.read(transactionProvider.notifier).setSelectedDate(picked);
                  }
                }

                void _changeDate(int offset) {
                  setModalState(() {
                    selectedDate = selectedDate.add(Duration(days: offset));
                  });
                  ref.read(transactionProvider.notifier).setSelectedDate(selectedDate);
                }

                final dateString = DateFormat('EEE, MMM d, yyyy').format(selectedDate);
                final isToday = selectedDate.day == DateTime.now().day &&
                    selectedDate.month == DateTime.now().month &&
                    selectedDate.year == DateTime.now().year;

                return GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity != null) {
                      if (details.primaryVelocity! < 0) {
                        _changeDate(1);
                      } else if (details.primaryVelocity! > 0) {
                        _changeDate(-1);
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    height: MediaQuery.of(context).size.height * 0.75,
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: _selectDate,
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_ios, size: 18,),
                                onPressed: () => _changeDate(-1),
                              ),
                              Text(
                                dateString,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isToday ? Colors.deepOrange : Colors.black,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, size: 18),
                                onPressed: () => _changeDate(1),
                              ),
                              SizedBox(width: 12,),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "₹${incomeTotal.toStringAsFixed(0)}",
                                    style: TextStyle(color: AppColors.incomeBlue, fontSize: 14),
                                  ),
                                  Text(
                                    "₹${expenseTotal.toStringAsFixed(0)}",
                                    style: const TextStyle(color: AppColors.primaryRed, fontSize: 14),
                                  ),
                                ],
                              ),


                              Spacer(),
                              IconButton(onPressed: (){
                                Navigator.pop(context);
                              }, icon: Icon(Icons.cancel_outlined, size: 27, color: Colors.red))
                            ],
                          ),
                        ),
                        // Rest of the content remains the same
                        const SizedBox(height: 16),
                        const Divider(),
                        Expanded(
                          child: dailyTransactions.isEmpty
                              ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.library_books, size: 50, color: Colors.grey),
                                Text(
                                  "No transactions for this date",
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          )
                              : ListView.builder(
                            itemCount: dailyTransactions.length,
                            itemBuilder: (context, index) {
                              final transaction = dailyTransactions[index];
                              final transAmt = double.tryParse(
                                  transaction.transAmt.replaceAll('₹', '')) ??
                                  0.0;
                              final isIncome = transaction.transType == 'income';

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                  title: Text(
                                    transaction.transCategory,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(transaction.transMode),
                                  trailing: Text(
                                    '₹${transAmt.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: isIncome ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddingScreen(transaction:transaction),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: FloatingActionButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddingScreen(),
                                ),
                              );
                              // Refresh after returning from AddingScreen
                              ref.read(transactionProvider.notifier).fetchTransactions();
                            },
                            backgroundColor: Colors.red,
                            shape: const CircleBorder(),
                            child: const Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _calendarPageController.dispose();
    _calendarController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DefaultTabController(
        length: 5,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 40,
            title: Consumer(
              builder: (context, ref, _) {
                final state = ref.watch(transactionProvider);
                return state.isSelectionMode
                    ? Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        ref.read(transactionProvider.notifier).clearSelection(); // Clear selection
                      },
                    ),
                    Text(
                      '${state.selectedTransactionIds.length} Selected',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                )
                    : Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      onPressed: () {
                        navigateCalendar(ref, -1); // 👈 Only call this
                      },
                    ),
                    Text(
                      state.currentDate,
                      style: const TextStyle(fontSize: 15),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios_rounded),
                      onPressed: () {
                        navigateCalendar(ref, 1); // 👈 Only call this
                      },
                    ),
                    const Spacer(),
                    const Icon(Icons.star_half),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () => ref.read(transactionProvider.notifier).fetchTransactions(),
                    ),
                    const SizedBox(width: 20),
                    const Icon(Icons.menu),
                  ],
                );
              },
            ),
            actions: state.isSelectionMode
                ? [
              IconButton(
                icon: const Icon(Icons.delete, color: AppColors.primaryRed),
                onPressed: () {
                  _showDeleteConfirmationDialog(context, ref); // Show confirmation dialog
                },
              ),
            ]
                : [],
            bottom: const TabBar(
              overlayColor: WidgetStateColor.transparent,
              splashFactory: NoSplash.splashFactory,
              indicatorWeight: 3.0,
              unselectedLabelColor: AppColors.grey,
              labelColor: AppColors.black,
              indicatorColor: AppColors.primaryRed,
              tabs: [
                Tab(text: 'Daily'),
                Tab(text: 'Calendar'),
                Tab(text: 'Monthly'),
                Tab(text: 'Total'),
                Tab(text: 'Note'),
              ],
            ),
          ),

          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddingScreen()),
              );
            },
            backgroundColor: AppColors.primaryRed,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: AppColors.white),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          body: Column(
            children: [
              if (state.isLoading)
                const SizedBox.shrink()
              else if (state.error != null)
                Center(child: Text(AppMessages.errorLoadingTotals))
              else
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text(AppMessages.incomeLabel, style: TextStyle(fontSize: 12)),
                          Text(
                            "₹${ref.read(transactionProvider.notifier).calculateTotals(state.selectedDate)['income']!.toStringAsFixed(2)}",
                            style: const TextStyle(color: AppColors.incomeBlue, fontSize: 14),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(AppMessages.expensesLabel, style: TextStyle(fontSize: 12)),
                          Text(
                            "₹${ref.read(transactionProvider.notifier).calculateTotals(state.selectedDate)['expenses']!.toStringAsFixed(2)}",
                            style: const TextStyle(color: AppColors.primaryRed, fontSize: 14),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(AppMessages.totalLabel, style: TextStyle(fontSize: 12)),
                          Text(
                            "₹${ref.read(transactionProvider.notifier).calculateTotals(state.selectedDate)['total']!.toStringAsFixed(2)}",
                            style: const TextStyle(color: AppColors.black, fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: TabBarView(
                  children: [
                    state.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : state.error != null
                        ? Center(child: Text('Error: ${state.error}'))
                        : state.transactions.isEmpty
                        ? const Center(child: Text(AppMessages.noTransactions))
                        : _buildDailyTab(ref, state, context),

                    // Calendar Tab
                    state.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : state.error != null
                        ? Center(child: Text('Error: ${state.error}'))
                        : state.transactions.isEmpty
                        ? const Center(child: Text(AppMessages.noTransactions))
                        : _buildCalendarView(state.transactions),

                    const Center(child: Text("Monthly View")),
                    const Center(child: Text("Total View")),
                    const Center(child: Text("Note View")),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Confirmation dialog for delete
  void _showDeleteConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transactions'),
        content: const Text('Are you sure you want to delete the selected transactions?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(transactionProvider.notifier).deleteSelectedTransactions();
              Navigator.of(context).pop();
            },
            child: const Text('OK', style: TextStyle(color: AppColors.primaryRed)),
          ),
        ],
      ),
    );
  }


  Widget _buildDailyTab(WidgetRef ref, TransactionState state, BuildContext context) {
    final dailyTransactions = state.transactions.where((transaction) {
      final transDate = transaction.transDate;
      return transDate.year == state.selectedDate.year && transDate.month == state.selectedDate.month;
    }).toList();

    if (dailyTransactions.isEmpty) {
      return const Center(child: Text(AppMessages.noTransactions));
    }

    Map<DateTime, List<ExpenseTransaction>> groupedTransactions = {};
    for (var transaction in dailyTransactions) {
      final dateOnly = DateTime(
        transaction.transDate.year,
        transaction.transDate.month,
        transaction.transDate.day,
      );
      groupedTransactions.putIfAbsent(dateOnly, () => []).add(transaction);
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: groupedTransactions.length,
      itemBuilder: (context, index) {
        final date = groupedTransactions.keys.elementAt(index);
        final transactionsForDate = groupedTransactions[date]!;
        final isToday = date.day == DateTime.now().day &&
            date.month == DateTime.now().month &&
            date.year == DateTime.now().year;
        final dateString = DateFormat('d EEE MM.yyyy').format(date);
        final totalForDate = transactionsForDate
            .map((t) => double.tryParse(t.transAmt.replaceAll('₹', '')) ?? 0.0)
            .reduce((a, b) => a + b);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateString,
                    style: TextStyle(
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      color: isToday ? AppColors.black : AppColors.grey,
                    ),
                  ),
                  Text(
                    "₹${totalForDate.toStringAsFixed(2)}",
                    style: const TextStyle(color: AppColors.primaryRed),
                  ),
                ],
              ),
            ),
            ...transactionsForDate.map((transaction) {
              final transAmt = double.tryParse(transaction.transAmt.replaceAll('₹', '')) ?? 0.0;
              final transCategory = transaction.transCategory;
              final transMode = transaction.transMode;
              Color amountColor = transaction.transType == 'expense' ? AppColors.primaryRed : AppColors.incomeBlue;
              final isSelected = state.selectedTransactionIds.contains(transaction.id);

              return ListTile(
                title: Text(
                  transCategory,
                  style: GoogleFonts.roboto(fontWeight: FontWeight.bold),
                ),
                mouseCursor: SystemMouseCursors.basic,
                subtitle: Text(transMode),
                trailing: Text(
                  '₹${transAmt.toStringAsFixed(2)}',
                  style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
                ),
                onTap: state.isSelectionMode
                    ? null // Disable tap in selection mode
                    : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddingScreen(transaction: transaction),
                    ),
                  );
                },
                onLongPress: () {
                  ref.read(transactionProvider.notifier).toggleSelection(transaction.id); // Handle long press
                },
              );
            }).toList(),
            if (index < groupedTransactions.length - 1) const Divider(),
          ],
        );
      },
    );
  }




}

class _CustomCalendarDataSource extends CalendarDataSource {
  _CustomCalendarDataSource(List<Appointment> source) {
    appointments = source;
  }
}

_CustomCalendarDataSource _getCalendarDataSource(List<Appointment> appointments) {
  return _CustomCalendarDataSource(appointments);
}