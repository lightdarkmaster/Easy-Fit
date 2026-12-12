import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/db/exercise_db.dart';
import '../../models/exercise.dart';

class AddExerciseScreen extends StatefulWidget {
  final String category;
  const AddExerciseScreen({super.key, required this.category});

  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _restController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _restController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    setState(() => _saving = true);
    try {
      final exercise = Exercise(
        category: widget.category,
        name: _nameController.text.trim(),
        sets: int.parse(_setsController.text.trim()),
        reps: int.parse(_repsController.text.trim()),
        restSeconds: int.parse(_restController.text.trim()),
      );
      await ExerciseDb.instance.insert(exercise);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save exercise: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add ${widget.category} Exercise')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _field(
                controller: _nameController,
                label: 'Exercise Name',
                icon: Icons.fitness_center,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return 'Exercise name is required';
                  if (v.length < 2) return 'Enter a longer name';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _field(
                controller: _setsController,
                label: 'Sets',
                icon: Icons.repeat,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _positiveIntValidator('Sets'),
              ),
              const SizedBox(height: 14),
              _field(
                controller: _repsController,
                label: 'Reps',
                icon: Icons.format_list_numbered,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _positiveIntValidator('Reps'),
              ),
              const SizedBox(height: 14),
              _field(
                controller: _restController,
                label: 'Rest Time (seconds)',
                icon: Icons.timer_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _positiveIntValidator('Rest time', allowZero: true),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_saving ? 'Saving...' : 'Save Exercise'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  FormFieldValidator<String> _positiveIntValidator(String label, {bool allowZero = false}) {
    return (value) {
      final v = (value ?? '').trim();
      if (v.isEmpty) return '$label is required';
      final n = int.tryParse(v);
      if (n == null) return 'Enter a valid number';
      if (allowZero ? n < 0 : n <= 0) {
        return allowZero ? '$label cannot be negative' : '$label must be greater than 0';
      }
      return null;
    };
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
