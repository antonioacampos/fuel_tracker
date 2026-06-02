import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/fuel_record.dart';
import '../database/database_service.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DatabaseService _dbService;
  late List<FuelRecord> _records;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _dbService = DatabaseService();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      _records = await _dbService.getAllFuelRecords().timeout(
        const Duration(seconds: 5),
        onTimeout: () => [],
      );
    } catch (e) {
      _records = [];
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  void _openFormScreen({FuelRecord? record}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => FormScreen(record: record),
      ),
    );
    if (result ?? false) {
      _loadRecords();
    }
  }

  void _showDeleteConfirmation(FuelRecord record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar Registro'),
        content: Text(
          'Tem certeza que deseja deletar o registro de ${DateFormat('dd/MM/yyyy').format(record.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await _dbService.deleteFuelRecord(record.id!);
              if (mounted) {
                Navigator.pop(context);
                _loadRecords();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Registro deletado com sucesso')),
                );
              }
            },
            child: const Text('Deletar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rastreamento de Gasolina'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_gas_station,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhum registro encontrado',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: () => _openFormScreen(),
                        icon: const Icon(Icons.add),
                        label: const Text('Adicionar Registro'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _records.length,
                  itemBuilder: (context, index) {
                    final record = _records[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      child: ListTile(
                        leading: Icon(
                          Icons.local_gas_station,
                          color: Colors.blue[600],
                        ),
                        title: Text(
                          DateFormat('dd/MM/yyyy').format(record.date),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${record.liters.toStringAsFixed(2)}L | ${record.kmTraveled.toStringAsFixed(0)}km | R\$ ${record.totalCost.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              child: const Text('Editar'),
                              onTap: () => _openFormScreen(record: record),
                            ),
                            PopupMenuItem(
                              child: const Text('Deletar', style: TextStyle(color: Colors.red)),
                              onTap: () => _showDeleteConfirmation(record),
                            ),
                          ],
                        ),
                        onTap: () => _showDetailDialog(record),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFormScreen(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDetailDialog(FuelRecord record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detalhes - ${DateFormat('dd/MM/yyyy').format(record.date)}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Data:', DateFormat('dd/MM/yyyy HH:mm').format(record.date)),
              _detailRow('KM Inicial:', record.kmInitial.toStringAsFixed(2)),
              _detailRow('KM Final:', record.kmFinal.toStringAsFixed(2)),
              _detailRow('KM Percorrido:', record.kmTraveled.toStringAsFixed(2)),
              _detailRow('Litros:', record.liters.toStringAsFixed(2)),
              _detailRow('Preço/Litro:', 'R\$ ${record.price.toStringAsFixed(2)}'),
              _detailRow('Custo Total:', 'R\$ ${record.totalCost.toStringAsFixed(2)}'),
              _detailRow('KM/Litro:', record.kmPerLiter.toStringAsFixed(2)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _openFormScreen(record: record);
            },
            child: const Text('Editar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showDeleteConfirmation(record);
            },
            child: const Text('Deletar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
