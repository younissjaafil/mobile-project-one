import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../services/medicine_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_widgets.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _timeController = TextEditingController();

  MedicineType _selectedType = MedicineType.tablet;
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = _formatTime(_selectedTime);
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _saveReminder() async {
    if (_formKey.currentState!.validate()) {
      if (_timeController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a time'),
            backgroundColor: AppColors.accent,
          ),
        );
        return;
      }

      setState(() => _isSaving = true);

      try {
        final medicineService = await MedicineService.getInstance();
        final notificationService = NotificationService();

        final medicine = Medicine(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameController.text.trim(),
          dosage: _dosageController.text.trim(),
          time: _timeController.text,
          type: _selectedType,
        );

        await medicineService.addMedicine(medicine);
        await notificationService.scheduleMedicineReminder(medicine);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${_selectedType.emoji} Reminder added successfully!',
              ),
              backgroundColor: AppColors.secondary,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.accent,
            ),
          );
        }
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Medicine Reminder',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.secondary.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.medication, size: 40, color: AppColors.primary),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Fill in the details to create your medicine reminder',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Medicine Name
            AppInputField(
              label: 'Medicine Name',
              hint: 'e.g., Paracetamol, Vitamin D',
              controller: _nameController,
              prefixIcon: Icons.medical_services,
            ),
            const SizedBox(height: 20),

            // Dosage
            AppInputField(
              label: 'Dosage',
              hint: 'e.g., 1 tablet, 5ml, 2 drops',
              controller: _dosageController,
              prefixIcon: Icons.water_drop,
            ),
            const SizedBox(height: 20),

            // Time Picker
            AppInputField(
              label: 'Reminder Time',
              hint: 'Select time',
              controller: _timeController,
              prefixIcon: Icons.access_time,
              readOnly: true,
              onTap: _selectTime,
            ),
            const SizedBox(height: 20),

            // Medicine Type Selector
            MedicineTypeSelector(
              selectedType: _selectedType,
              onTypeSelected: (type) {
                setState(() => _selectedType = type);
              },
            ),
            const SizedBox(height: 32),

            // Preview Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedType.color.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Preview', style: AppTextStyles.heading3),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _selectedType.color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            _selectedType.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _nameController.text.isEmpty
                                  ? 'Medicine Name'
                                  : _nameController.text,
                              style: AppTextStyles.heading3,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _dosageController.text.isEmpty
                                  ? 'Dosage'
                                  : 'Dosage: ${_dosageController.text}',
                              style: AppTextStyles.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _timeController.text.isEmpty
                                      ? 'Time'
                                      : _timeController.text,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: _selectedType.color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            AppButton(
              text: 'Save Reminder',
              onPressed: _saveReminder,
              icon: Icons.check_circle,
              color: AppColors.secondary,
              isLoading: _isSaving,
            ),
            const SizedBox(height: 16),

            // Cancel Button
            AppButton(
              text: 'Cancel',
              onPressed: () => Navigator.pop(context),
              color: Colors.grey[300],
              textColor: AppColors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
