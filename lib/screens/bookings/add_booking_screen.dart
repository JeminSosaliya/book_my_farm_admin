import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/farm.dart';
import '../../services/mock_data_service.dart';

class AddBookingScreen extends StatefulWidget {
  final Farm farm;

  const AddBookingScreen({Key? key, required this.farm}) : super(key: key);

  @override
  State<AddBookingScreen> createState() => _AddBookingScreenState();
}

class _AddBookingScreenState extends State<AddBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _guestsController = TextEditingController();
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _guestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          isCheckIn ? DateTime.now() : (_checkInDate ?? DateTime.now()),
      firstDate: isCheckIn ? DateTime.now() : (_checkInDate ?? DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
          // Reset check-out date if it's before check-in
          if (_checkOutDate != null && _checkOutDate!.isBefore(_checkInDate!)) {
            _checkOutDate = null;
          }
        } else {
          _checkOutDate = picked;
        }
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_checkInDate == null || _checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select check-in and check-out dates'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final booking = await MockDataService.createBooking(
        farmId: widget.farm.id,
        checkInDate: _checkInDate!,
        checkOutDate: _checkOutDate!,
        guestName: _nameController.text,
        guestEmail: _emailController.text,
        guestPhone: _phoneController.text,
        numberOfGuests: int.parse(_guestsController.text),
      );

      if (mounted) {
        Navigator.pop(context, booking);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating booking: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Farm'), forceMaterialTransparency: true,),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildFarmInfo(),
            const SizedBox(height: 24),
            _buildDateSelection(),
            const SizedBox(height: 24),
            _buildGuestDetails(),
            const SizedBox(height: 24),
            _buildPriceSummary(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.farm.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.farm.address.city}, ${widget.farm.address.state}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Dates', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDateButton(
                'Check-in',
                _checkInDate,
                () => _selectDate(context, true),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDateButton(
                'Check-out',
                _checkOutDate,
                () => _selectDate(context, false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateButton(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(
          date != null
              ? DateFormat('MMM dd, yyyy').format(date)
              : 'Select date',
          style:
              date != null
                  ? Theme.of(context).textTheme.bodyLarge
                  : Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildGuestDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Guest Details', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _phoneController,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your phone number';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _guestsController,
          decoration: const InputDecoration(
            labelText: 'Number of Guests',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter number of guests';
            }
            final guests = int.tryParse(value);
            if (guests == null || guests <= 0) {
              return 'Please enter a valid number';
            }
            if (guests > widget.farm.gatheringCapacity) {
              return 'Maximum ${widget.farm.gatheringCapacity} guests allowed';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPriceSummary() {
    if (_checkInDate == null || _checkOutDate == null) {
      return const SizedBox.shrink();
    }

    final numberOfDays = _checkOutDate!.difference(_checkInDate!).inDays;
    final isHoliday = _isHoliday(_checkInDate!) || _isHoliday(_checkOutDate!);
    final pricePerDay =
        isHoliday ? widget.farm.holidayOriginalPrice : widget.farm.normalOriginalPrice;
    final deposit =
        isHoliday ? widget.farm.holidayDeposit : widget.farm.normalDeposit;
    final totalPrice = pricePerDay * numberOfDays;
    // final totalAmount = totalPrice + deposit + (widget.farm.securityDeposit ?? 0);
    final totalAmount = totalPrice + deposit;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Price Summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildPriceRow('Price per day', pricePerDay),
            _buildPriceRow('Number of days', numberOfDays),
            _buildPriceRow('Subtotal', totalPrice),
            const Divider(),
            _buildPriceRow('Deposit', deposit),
            // _buildPriceRow('Security Deposit', widget.farm.securityDeposit),
            const Divider(),
            _buildPriceRow(
              'Total Amount',
              totalAmount,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, num amount, {TextStyle? style}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style ?? Theme.of(context).textTheme.bodyLarge),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: style ?? Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitBooking,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child:
              _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Confirm Booking'),
        ),
      ),
    );
  }

  bool _isHoliday(DateTime date) {
    // TODO: Implement holiday check logic
    return false;
  }
}
