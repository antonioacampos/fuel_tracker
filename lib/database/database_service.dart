import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart';
import '../models/fuel_record.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static List<FuelRecord> _records = [];
  static int _nextId = 1;
  static bool _initialized = false;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<void> _initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        await _initDesktop();
      }
    } catch (e) {
      await _initMemory();
    }
  }

  Future<void> _initDesktop() async {
    final appDir = Directory.systemTemp.path;
    final dbFile = File(join(appDir, 'fuel_tracker_data.json'));

    if (await dbFile.exists()) {
      try {
        final content = await dbFile.readAsString();
        final json = jsonDecode(content) as Map<String, dynamic>;
        final recordsList = (json['records'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
        _records = recordsList.map((m) => FuelRecord.fromMap(m)).toList();
        _nextId = (json['nextId'] as int?) ?? (_records.isEmpty ? 1 : _records.map((r) => r.id!).reduce((a, b) => a > b ? a : b) + 1);
      } catch (e) {
        _records = [];
        _nextId = 1;
      }
    }
  }

  Future<void> _initMemory() async {
    _records = [];
    _nextId = 1;
  }

  Future<void> _saveToFile() async {
    try {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        final appDir = Directory.systemTemp.path;
        final dbFile = File(join(appDir, 'fuel_tracker_data.json'));
        final data = {
          'records': _records.map((r) => r.toMap()).toList(),
          'nextId': _nextId,
        };
        await dbFile.writeAsString(jsonEncode(data));
      }
    } catch (e) {
      //
    }
  }

  Future<int> insertFuelRecord(FuelRecord record) async {
    await _initialize();
    final newRecord = FuelRecord(
      id: _nextId,
      date: record.date,
      kmInitial: record.kmInitial,
      kmFinal: record.kmFinal,
      liters: record.liters,
      price: record.price,
    );
    _records.add(newRecord);
    _nextId++;
    await _saveToFile();
    return newRecord.id!;
  }

  Future<List<FuelRecord>> getAllFuelRecords() async {
    await _initialize();
    final sorted = [..._records];
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  Future<int> updateFuelRecord(FuelRecord record) async {
    await _initialize();
    final index = _records.indexWhere((r) => r.id == record.id);
    if (index >= 0) {
      _records[index] = record;
      await _saveToFile();
      return 1;
    }
    return 0;
  }

  Future<int> deleteFuelRecord(int id) async {
    await _initialize();
    final index = _records.indexWhere((r) => r.id == id);
    if (index >= 0) {
      _records.removeAt(index);
      await _saveToFile();
      return 1;
    }
    return 0;
  }
}
