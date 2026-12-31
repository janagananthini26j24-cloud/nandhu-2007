import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/gov_service.dart';
import '../models/service_plan.dart';

class DatabaseService {
  DatabaseService({
    DatabaseFactory? databaseFactoryOverride,
    String? databasePathOverride,
  })  : _factoryOverride = databaseFactoryOverride,
        _pathOverride = databasePathOverride;

  final DatabaseFactory? _factoryOverride;
  final String? _pathOverride;
  Database? _db;

  static const _dbName = 'civora_local.db';
  static const _dbVersion = 1;
  static const _plansTable = 'service_plans';
  static const _stepsTable = 'plan_steps';

  Future<Database?> _getDatabase() async {
    if (kIsWeb && _factoryOverride == null) return null;
    if (_db != null && _db!.isOpen) return _db;

    final factory = _factoryOverride ?? databaseFactory;
    final dbPath = _pathOverride ?? p.join(await factory.getDatabasesPath(), _dbName);

    _db = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_plansTable (
              id TEXT PRIMARY KEY,
              service_id TEXT,
              title TEXT NOT NULL,
              agency TEXT NOT NULL,
              category TEXT NOT NULL,
              target_date TEXT,
              appointment_note TEXT NOT NULL,
              required_doc_ids TEXT NOT NULL,
              created_at TEXT NOT NULL,
              is_archived INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE $_stepsTable (
              id TEXT PRIMARY KEY,
              plan_id TEXT NOT NULL,
              position INTEGER NOT NULL,
              title TEXT NOT NULL,
              is_completed INTEGER NOT NULL DEFAULT 0,
              FOREIGN KEY (plan_id) REFERENCES $_plansTable (id) ON DELETE CASCADE
            )
          ''');
        },
      ),
    );
    return _db;
  }

  Future<List<ServicePlan>> loadPlans() async {
    final db = await _getDatabase();
    if (db == null) return [];

    final planRows = await db.query(
      _plansTable,
      orderBy: 'created_at DESC',
    );
    if (planRows.isEmpty) return [];

    final stepRows = await db.query(
      _stepsTable,
      orderBy: 'position ASC',
    );

    final stepsByPlan = <String, List<PlanStep>>{};
    for (final row in stepRows) {
      final planId = row['plan_id'] as String;
      stepsByPlan.putIfAbsent(planId, () => []).add(
            PlanStep(
              id: row['id'] as String,
              title: row['title'] as String,
              isCompleted: (row['is_completed'] as int? ?? 0) == 1,
            ),
          );
    }

    return planRows.map((row) {
      final categoryName = row['category'] as String? ?? 'identity';
      final category = ServiceCategory.values.firstWhere(
        (e) => e.name == categoryName,
        orElse: () => ServiceCategory.identity,
      );
      final rawTarget = row['target_date'] as String?;
      final rawCreated = row['created_at'] as String?;
      final rawDocs = row['required_doc_ids'] as String? ?? '[]';
      final docIds = (jsonDecode(rawDocs) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
      final id = row['id'] as String;

      return ServicePlan(
        id: id,
        serviceId: row['service_id'] as String?,
        title: row['title'] as String,
        agency: row['agency'] as String? ?? 'Public Agency',
        category: category,
        targetDate: rawTarget != null ? DateTime.tryParse(rawTarget) : null,
        appointmentNote: row['appointment_note'] as String? ?? '',
        requiredDocIds: docIds,
        createdAt: rawCreated != null
            ? (DateTime.tryParse(rawCreated) ?? DateTime.now())
            : DateTime.now(),
        isArchived: (row['is_archived'] as int? ?? 0) == 1,
        steps: stepsByPlan[id] ?? const [],
      );
    }).toList();
  }

  Future<void> saveAllPlans(List<ServicePlan> plans) async {
    final db = await _getDatabase();
    if (db == null) return;

    await db.transaction((txn) async {
      await txn.delete(_stepsTable);
      await txn.delete(_plansTable);

      for (final plan in plans) {
        await txn.insert(
          _plansTable,
          {
            'id': plan.id,
            'service_id': plan.serviceId,
            'title': plan.title,
            'agency': plan.agency,
            'category': plan.category.name,
            'target_date': plan.targetDate?.toIso8601String(),
            'appointment_note': plan.appointmentNote,
            'required_doc_ids': jsonEncode(plan.requiredDocIds),
            'created_at': plan.createdAt.toIso8601String(),
            'is_archived': plan.isArchived ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        for (var i = 0; i < plan.steps.length; i++) {
          final step = plan.steps[i];
          await txn.insert(
            _stepsTable,
            {
              'id': step.id,
              'plan_id': plan.id,
              'position': i,
              'title': step.title,
              'is_completed': step.isCompleted ? 1 : 0,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
      _db = null;
    }
  }
}
