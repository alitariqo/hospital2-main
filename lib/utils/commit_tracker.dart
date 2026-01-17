// commit_tracker.dart
// Commit Tracking System for Documentation
// Commit: feat(utils): add commit tracking system for code changes documentation

import 'package:cloud_firestore/cloud_firestore.dart';

class CommitTracker {
  static final CommitTracker _instance = CommitTracker._internal();
  factory CommitTracker() => _instance;
  CommitTracker._internal();

  final List<CommitRecord> _commits = [];

  // Record a new commit
  void recordCommit({
    required String fileName,
    required String description,
    required String commitType,
    int? lineNumber,
    String? errorFixed,
    String? solution,
  }) {
    final record = CommitRecord(
      timestamp: DateTime.now(),
      fileName: fileName,
      description: description,
      commitType: commitType,
      lineNumber: lineNumber,
      errorFixed: errorFixed,
      solution: solution,
    );
    _commits.add(record);
    _saveToFirestore(record);
    print('Commit recorded: $description');
  }

  // Save commit to Firestore for persistence
  Future<void> _saveToFirestore(CommitRecord record) async {
    try {
      await FirebaseFirestore.instance.collection('code_commits').add({
        'timestamp': record.timestamp,
        'fileName': record.fileName,
        'description': record.description,
        'commitType': record.commitType,
        'lineNumber': record.lineNumber,
        'errorFixed': record.errorFixed,
        'solution': record.solution,
      });
    } catch (e) {
      print('Failed to save commit to Firestore: $e');
    }
  }

  // Get all commits
  List<CommitRecord> getCommits() {
    return List.unmodifiable(_commits);
  }

  // Generate documentation report
  String generateReport() {
    final buffer = StringBuffer();
    buffer.writeln('=' * 80);
    buffer.writeln('CODE CHANGE DOCUMENTATION REPORT');
    buffer.writeln('Generated: ${DateTime.now().toString()}');
    buffer.writeln('=' * 80);
    buffer.writeln('');

    for (var commit in _commits) {
      buffer.writeln('-' * 40);
      buffer.writeln('File: ${commit.fileName}');
      buffer.writeln('Type: ${commit.commitType}');
      buffer.writeln('Description: ${commit.description}');
      if (commit.lineNumber != null) {
        buffer.writeln('Line: ${commit.lineNumber}');
      }
      if (commit.errorFixed != null) {
        buffer.writeln('Error Fixed: ${commit.errorFixed}');
      }
      if (commit.solution != null) {
        buffer.writeln('Solution: ${commit.solution}');
      }
      buffer.writeln('Timestamp: ${commit.timestamp}');
      buffer.writeln('');
    }

    return buffer.toString();
  }
}

class CommitRecord {
  final DateTime timestamp;
  final String fileName;
  final String description;
  final String commitType;
  final int? lineNumber;
  final String? errorFixed;
  final String? solution;

  CommitRecord({
    required this.timestamp,
    required this.fileName,
    required this.description,
    required this.commitType,
    this.lineNumber,
    this.errorFixed,
    this.solution,
  });
}

// Commit types for categorization
class CommitType {
  static const String feat = 'feat';      // New feature
  static const String fix = 'fix';         // Bug fix
  static const String refactor = 'refactor'; // Code refactoring
  static const String docs = 'docs';       // Documentation
  static const String style = 'style';     // Formatting changes
  static const String test = 'test';       // Testing changes
}
