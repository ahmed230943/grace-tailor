import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database_helper.dart';
import '../models/booking.dart' as models;

class VisualBookingScreen extends StatefulWidget {
  final String? customerName;
  final String? customerEmail;
  final String? customerPhone;

  const VisualBookingScreen({
    super.key,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
  });

  @override
  State<VisualBookingScreen> createState() => _VisualBookingScreenState();
}

class _VisualBookingScreenState extends State<VisualBookingScreen> {
  final AppDatabase _db = DatabaseHelper.instance.database;
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  String? _selectedSuitType;
  bool _isUrgent = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  bool _isLoading = false;
  List<models.Booking> _bookingsForSelectedDate = [];
  Map<String, bool> _slotAvailability = {};

  final List<String> _timeSlots = [
    '09:00-11:00',
    '11:00-13:00',
    '13:00-15:00',
    '15:00-17:00',
  ];

  final List<String> _suitTypes = [
    'Formal Suit',
    'Casual Blazer',
    'Wedding Suit',
    'Tuxedo',
    'Designer Suit',
    'Custom Tailored',
  ];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.customerName ?? '';
    _emailController.text = widget.customerEmail ?? '';
    _phoneController.text = widget.customerPhone ?? '';
    _loadBookingsForDate(_selectedDate);
  }

  Future<void> _loadBookingsForDate(DateTime date) async {
    setState(() => _isLoading = true);
    try {
      final bookings = await _db.getBookingsByDate(date);
      setState(() {
        _bookingsForSelectedDate = bookings;
        _updateSlotAvailability();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading bookings: $e');
      setState(() => _isLoading = false);
    }
  }

  void _updateSlotAvailability() {
    _slotAvailability = {};
    for (var slot in _timeSlots) {
      final isBooked = _bookingsForSelectedDate.any((b) =>
          b.timeSlot == slot &&
          (b.status == 'pending' || b.status == 'approved'));
      _slotAvailability[slot] = !isBooked;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      selectableDayPredicate: (DateTime date) {
        final bookings = _bookingsForSelectedDate
            .where((b) => b.status == 'pending' || b.status == 'approved')
            .length;
        return bookings < 4;
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null;
      });
      await _loadBookingsForDate(picked);
    }
  }

  Color _getSlotColor(String slot) {
    if (_selectedTimeSlot == slot) {
      return Colors.black; // Selected
    }
    if (_slotAvailability[slot] == false) {
      return Colors.red; // Booked
    }
    if (_isUrgent) {
      return Colors.orange; // Urgent available
    }
    return Colors.green; // Available
  }

  double _calculateCharges() {
    double basePrice = 299.99;
    if (_isUrgent) {
      basePrice += 150.00;
    }
    return basePrice;
  }

  Future<void> _submitBooking() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _selectedTimeSlot == null ||
        _selectedSuitType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields and select a time slot'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final bookingsCount = _bookingsForSelectedDate
        .where((b) => b.status == 'pending' || b.status == 'approved')
        .length;
    if (bookingsCount >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This date is fully booked. Maximum 4 suits per day.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_slotAvailability[_selectedTimeSlot]!) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This time slot is already booked. Please select another.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final booking = models.Booking(
        customerName: _nameController.text.trim(),
        customerEmail: _emailController.text.trim(),
        customerPhone: _phoneController.text.trim(),
        bookingDate: _selectedDate,
        timeSlot: _selectedTimeSlot!,
        suitType: _selectedSuitType!,
        isUrgent: _isUrgent,
        charges: _calculateCharges(),
        specialInstructions: _instructionsController.text.trim().isEmpty
            ? null
            : _instructionsController.text.trim(),
        status: 'pending',
      );

      await _db.insertBooking(booking);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking request submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting booking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingsCount = _bookingsForSelectedDate
        .where((b) => b.status == 'pending' || b.status == 'approved')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Your Suit Here...!!!'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Date Selection Section
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Bookings: $bookingsCount/4',
                        style: TextStyle(
                          fontSize: 14,
                          color: bookingsCount >= 4 ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _selectDate(context),
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Change Date'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Visual Time Slot Selection (Cinema-style)
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Select Your Time Slot',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Time slots displayed as "seats"
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: _timeSlots.length,
                    itemBuilder: (context, index) {
                      final slot = _timeSlots[index];
                      final isAvailable = _slotAvailability[slot] ?? true;
                      final isSelected = _selectedTimeSlot == slot;
                      final slotColor = _getSlotColor(slot);

                      return GestureDetector(
                        onTap: isAvailable
                            ? () {
                                setState(() => _selectedTimeSlot = slot);
                              }
                            : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color: slotColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey[300]!,
                              width: isSelected ? 3 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.check_circle
                                      : isAvailable
                                          ? Icons.access_time
                                          : Icons.block,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  slot,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                if (!isAvailable)
                                  const Text(
                                    'BOOKED',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Legend
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Legend:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            _buildLegendItem(Colors.green, 'Available'),
                            _buildLegendItem(Colors.orange, 'Urgent Available'),
                            _buildLegendItem(Colors.red, 'Booked'),
                            _buildLegendItem(Colors.black, 'Selected'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(),

            // Suit Type Selection
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Suit Type',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _suitTypes.map((type) {
                      final isSelected = _selectedSuitType == type;
                      return ChoiceChip(
                        label: Text(type),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() => _selectedSuitType = selected ? type : null);
                        },
                        selectedColor: Colors.blue[200],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const Divider(),

            // Customer Information
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),

            // Urgency Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: _isUrgent ? Colors.orange[50] : Colors.grey[50],
                child: SwitchListTile(
                  title: const Text('Urgent Booking'),
                  subtitle: Text(_isUrgent
                      ? 'Additional \$150 charge for urgent processing'
                      : 'Standard booking (3-5 days)'),
                  value: _isUrgent,
                  onChanged: (value) => setState(() => _isUrgent = value),
                  secondary: Icon(
                    _isUrgent ? Icons.flash_on : Icons.schedule,
                    color: _isUrgent ? Colors.orange : Colors.grey,
                  ),
                ),
              ),
            ),

            // Special Instructions
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _instructionsController,
                decoration: const InputDecoration(
                  labelText: 'Special Instructions (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
            ),

            // Charges Summary
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Booking Summary',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Base Price:'),
                          Text('\$${299.99.toStringAsFixed(2)}'),
                        ],
                      ),
                      if (_isUrgent) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Urgent Charge:'),
                            Text(
                              '\$${150.00.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.orange),
                            ),
                          ],
                        ),
                      ],
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Charges:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${_calculateCharges().toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Submit Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submitBooking,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(_isLoading ? 'Submitting...' : 'Confirm Booking'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[300]!),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }
}

