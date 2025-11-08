import 'package:flutter/material.dart';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const BMICalculatorScreen(),
    );
  }
}

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({Key? key}) : super(key: key);

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  // Controllers
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _feetController = TextEditingController();
  final TextEditingController _inchesController = TextEditingController();

  // Selected units
  String _weightUnit = 'kg';
  String _heightUnit = 'cm';

  // Result
  double? _bmiResult;
  String? _bmiCategory;
  Color? _categoryColor;

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  void _calculateBMI() {
    try {
      // Parse weight
      double? weight = double.tryParse(_weightController.text.trim());
      if (weight == null || weight <= 0) {
        _showError('অনুগ্রহ করে সঠিক ওজন লিখুন');
        return;
      }

      // Convert weight to kg if in lb
      if (_weightUnit == 'lb') {
        weight = weight * 0.453592; // lb to kg
      }

      // Parse and convert height to meters
      double? heightInMeters;

      if (_heightUnit == 'cm') {
        double? heightCm = double.tryParse(_heightController.text.trim());
        if (heightCm == null || heightCm <= 0) {
          _showError('অনুগ্রহ করে সঠিক উচ্চতা লিখুন');
          return;
        }
        heightInMeters = heightCm / 100; // cm to m
      } else if (_heightUnit == 'm') {
        heightInMeters = double.tryParse(_heightController.text.trim());
        if (heightInMeters == null || heightInMeters <= 0) {
          _showError('অনুগ্রহ করে সঠিক উচ্চতা লিখুন');
          return;
        }
      } else if (_heightUnit == 'ft') {
        double? feet = double.tryParse(_feetController.text.trim());
        double? inches = double.tryParse(_inchesController.text.trim());

        if (feet == null || feet < 0) {
          _showError('অনুগ্রহ করে সঠিক ফিট লিখুন');
          return;
        }
        if (inches == null || inches < 0) {
          _showError('অনুগ্রহ করে সঠিক ইঞ্চি লিখুন');
          return;
        }

        // Auto-carry inches to feet if >= 12
        if (inches >= 12) {
          int extraFeet = inches ~/ 12;
          inches = inches % 12;
          feet += extraFeet;

          // Update controllers to show corrected values
          _feetController.text = feet.toStringAsFixed(0);
          _inchesController.text = inches.toStringAsFixed(1);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'উচ্চতা স্বয়ংক্রিয়ভাবে ${feet.toInt()} ft ${inches.toStringAsFixed(1)} in এ পরিবর্তিত হয়েছে',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }

        // Convert to meters: (feet * 12 + inches) * 2.54 / 100
        heightInMeters = ((feet * 12) + inches) * 0.0254;
      }

      if (heightInMeters == null || heightInMeters <= 0) {
        _showError('অনুগ্রহ করে সঠিক উচ্চতা লিখুন');
        return;
      }

      // Calculate BMI
      double bmi = weight / (heightInMeters * heightInMeters);

      // Determine category and color
      String category;
      Color color;

      if (bmi < 18.5) {
        category = 'Underweight';
        color = Colors.blue;
      } else if (bmi < 25.0) {
        category = 'Normal';
        color = Colors.green;
      } else if (bmi < 30.0) {
        category = 'Overweight';
        color = Colors.orange;
      } else {
        category = 'Obese';
        color = Colors.red;
      }

      setState(() {
        _bmiResult = bmi;
        _bmiCategory = category;
        _categoryColor = color;
      });
    } catch (e) {
      _showError('গণনায় সমস্যা হয়েছে। অনুগ্রহ করে সঠিক তথ্য দিন।');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _reset() {
    setState(() {
      _weightController.clear();
      _heightController.clear();
      _feetController.clear();
      _inchesController.clear();
      _bmiResult = null;
      _bmiCategory = null;
      _categoryColor = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Weight Input Section
            _buildSectionTitle('ওজন (Weight)'),
            const SizedBox(height: 10),
            _buildUnitToggle(
              currentUnit: _weightUnit,
              units: ['kg', 'lb'],
              onChanged: (unit) {
                setState(() {
                  _weightUnit = unit;
                });
              },
            ),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _weightController,
              label: 'ওজন লিখুন',
              suffix: _weightUnit,
            ),
            const SizedBox(height: 30),

            // Height Input Section
            _buildSectionTitle('উচ্চতা (Height)'),
            const SizedBox(height: 10),
            _buildUnitToggle(
              currentUnit: _heightUnit,
              units: ['cm', 'm', 'ft'],
              onChanged: (unit) {
                setState(() {
                  _heightUnit = unit;
                });
              },
            ),
            const SizedBox(height: 10),
            if (_heightUnit == 'ft')
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _feetController,
                      label: 'ফিট',
                      suffix: 'ft',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildTextField(
                      controller: _inchesController,
                      label: 'ইঞ্চি',
                      suffix: 'in',
                    ),
                  ),
                ],
              )
            else
              _buildTextField(
                controller: _heightController,
                label: 'উচ্চতা লিখুন',
                suffix: _heightUnit,
              ),
            const SizedBox(height: 30),

            // Calculate Button
            ElevatedButton(
              onPressed: _calculateBMI,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'হিসাব করুন',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            // Reset Button
            OutlinedButton(
              onPressed: _reset,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'রিসেট করুন',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 30),

            // Result Card
            if (_bmiResult != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildUnitToggle({
    required String currentUnit,
    required List<String> units,
    required Function(String) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: units.map((unit) {
          final isSelected = currentUnit == unit;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(unit),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    unit,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'আপনার BMI',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _bmiResult!.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: _categoryColor,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: _categoryColor!.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _categoryColor!, width: 2),
              ),
              child: Text(
                _bmiCategory!,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _categoryColor,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildBMIRange(),
          ],
        ),
      ),
    );
  }

  Widget _buildBMIRange() {
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 10),
        _buildRangeItem('Underweight', '< 18.5', Colors.blue),
        _buildRangeItem('Normal', '18.5 - 24.9', Colors.green),
        _buildRangeItem('Overweight', '25.0 - 29.9', Colors.orange),
        _buildRangeItem('Obese', '≥ 30.0', Colors.red),
      ],
    );
  }

  Widget _buildRangeItem(String category, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                category,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          Text(
            range,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}