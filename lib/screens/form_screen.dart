import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/fuel_record.dart';
import '../database/database_service.dart';

class FormScreen extends StatefulWidget {
  final FuelRecord? record;

  const FormScreen({Key? key, this.record}) : super(key: key);

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  late TextEditingController _dateController;
  late TextEditingController _kmInitialController;
  late TextEditingController _kmFinalController;
  late TextEditingController _litersController;
  late TextEditingController _priceController;
  late DatabaseService _dbService;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dbService = DatabaseService();

    if (widget.record != null) {
      _selectedDate = widget.record!.date;
      _dateController = TextEditingController(
        text: DateFormat('dd/MM/yyyy HH:mm').format(widget.record!.date),
      );
      _kmInitialController = TextEditingController(
        text: widget.record!.kmInitial.toString(),
      );
      _kmFinalController = TextEditingController(
        text: widget.record!.kmFinal.toString(),
      );
      _litersController = TextEditingController(
        text: widget.record!.liters.toString(),
      );
      _priceController = TextEditingController(
        text: widget.record!.price.toString(),
      );
    } else {
      _selectedDate = DateTime.now();
      _dateController = TextEditingController(
        text: DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate),
      );
      _kmInitialController = TextEditingController();
      _kmFinalController = TextEditingController();
      _litersController = TextEditingController();
      _priceController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _kmInitialController.dispose();
    _kmFinalController.dispose();
    _litersController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );

    if (pickedDate != null) {
      if (mounted) {
        final pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_selectedDate),
        );

        if (pickedTime != null) {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          setState(() {
            _dateController.text = DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate);
          });
        }
      }
    }
  }

  void _saveFuelRecord() async {
    if (!_validateForm()) return;

    final record = FuelRecord(
      id: widget.record?.id,
      date: _selectedDate,
      kmInitial: _parseDouble(_kmInitialController.text)!,
      kmFinal: _parseDouble(_kmFinalController.text)!,
      liters: _parseDouble(_litersController.text)!,
      price: _parseDouble(_priceController.text)!,
    );

    try {
      if (widget.record == null) {
        await _dbService.insertFuelRecord(record);
      } else {
        await _dbService.updateFuelRecord(record);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.record == null
                  ? 'Registro adicionado com sucesso'
                  : 'Registro atualizado com sucesso',
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
      }
    }
  }

  double? _parseDouble(String text) {
    String normalized = text.replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  bool _validateForm() {
    if (_kmInitialController.text.isEmpty ||
        _kmFinalController.text.isEmpty ||
        _litersController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos')),
      );
      return false;
    }

    final kmInitial = _parseDouble(_kmInitialController.text);
    final kmFinal = _parseDouble(_kmFinalController.text);
    final liters = _parseDouble(_litersController.text);
    final price = _parseDouble(_priceController.text);

    if (kmInitial == null || kmFinal == null || liters == null || price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valores inválidos')),
      );
      return false;
    }

    if (kmFinal <= kmInitial) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('KM Final deve ser maior que KM Inicial')),
      );
      return false;
    }

    if (liters <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Litros e Preço devem ser maiores que zero')),
      );
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.record == null ? 'Novo Registro' : 'Editar Registro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _dateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Data e Hora',
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onTap: _selectDate,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _kmInitialController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'KM Inicial',
                prefixIcon: const Icon(Icons.speed),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _kmFinalController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'KM Final',
                prefixIcon: const Icon(Icons.speed),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _litersController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Litros',
                prefixIcon: const Icon(Icons.local_gas_station),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Preço por Litro (R\$)',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveFuelRecord,
                icon: const Icon(Icons.check),
                label: Text(widget.record == null ? 'Adicionar' : 'Atualizar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
