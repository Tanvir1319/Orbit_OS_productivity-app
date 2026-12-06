import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';

part 'mosque_model.g.dart';

@HiveType(typeId: HiveBoxes.mosqueTypeId)
class MosqueModel extends HiveObject {
  MosqueModel({
    required this.id,
    required this.name,
    this.fajrAdhan = '04:30 AM',
    this.fajrJamaat = '05:00 AM',
    this.dhuhrAdhan = '12:30 PM',
    this.dhuhrJamaat = '01:15 PM',
    this.asrAdhan = '04:15 PM',
    this.asrJamaat = '04:45 PM',
    this.maghribAdhan = '06:15 PM',
    this.maghribJamaat = '06:20 PM',
    this.ishaAdhan = '07:45 PM',
    this.ishaJamaat = '08:15 PM',
    this.jummahJamaat = '01:30 PM',
    required this.updatedAt,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String fajrAdhan;

  @HiveField(3)
  final String fajrJamaat;

  @HiveField(4)
  final String dhuhrAdhan;

  @HiveField(5)
  final String dhuhrJamaat;

  @HiveField(6)
  final String asrAdhan;

  @HiveField(7)
  final String asrJamaat;

  @HiveField(8)
  final String maghribAdhan;

  @HiveField(9)
  final String maghribJamaat;

  @HiveField(10)
  final String ishaAdhan;

  @HiveField(11)
  final String ishaJamaat;

  @HiveField(12)
  final String jummahJamaat;

  @HiveField(13)
  final DateTime updatedAt;

  MosqueModel copyWith({
    String? name,
    String? fajrAdhan,
    String? fajrJamaat,
    String? dhuhrAdhan,
    String? dhuhrJamaat,
    String? asrAdhan,
    String? asrJamaat,
    String? maghribAdhan,
    String? maghribJamaat,
    String? ishaAdhan,
    String? ishaJamaat,
    String? jummahJamaat,
    DateTime? updatedAt,
  }) {
    return MosqueModel(
      id: id,
      name: name ?? this.name,
      fajrAdhan: fajrAdhan ?? this.fajrAdhan,
      fajrJamaat: fajrJamaat ?? this.fajrJamaat,
      dhuhrAdhan: dhuhrAdhan ?? this.dhuhrAdhan,
      dhuhrJamaat: dhuhrJamaat ?? this.dhuhrJamaat,
      asrAdhan: asrAdhan ?? this.asrAdhan,
      asrJamaat: asrJamaat ?? this.asrJamaat,
      maghribAdhan: maghribAdhan ?? this.maghribAdhan,
      maghribJamaat: maghribJamaat ?? this.maghribJamaat,
      ishaAdhan: ishaAdhan ?? this.ishaAdhan,
      ishaJamaat: ishaJamaat ?? this.ishaJamaat,
      jummahJamaat: jummahJamaat ?? this.jummahJamaat,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fajrAdhan': fajrAdhan,
        'fajrJamaat': fajrJamaat,
        'dhuhrAdhan': dhuhrAdhan,
        'dhuhrJamaat': dhuhrJamaat,
        'asrAdhan': asrAdhan,
        'asrJamaat': asrJamaat,
        'maghribAdhan': maghribAdhan,
        'maghribJamaat': maghribJamaat,
        'ishaAdhan': ishaAdhan,
        'ishaJamaat': ishaJamaat,
        'jummahJamaat': jummahJamaat,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MosqueModel.fromJson(Map<String, dynamic> json) => MosqueModel(
        id: json['id'] as String,
        name: json['name'] as String,
        fajrAdhan: json['fajrAdhan'] as String? ?? '04:30 AM',
        fajrJamaat: json['fajrJamaat'] as String? ?? '05:00 AM',
        dhuhrAdhan: json['dhuhrAdhan'] as String? ?? '12:30 PM',
        dhuhrJamaat: json['dhuhrJamaat'] as String? ?? '01:15 PM',
        asrAdhan: json['asrAdhan'] as String? ?? '04:15 PM',
        asrJamaat: json['asrJamaat'] as String? ?? '04:45 PM',
        maghribAdhan: json['maghribAdhan'] as String? ?? '06:15 PM',
        maghribJamaat: json['maghribJamaat'] as String? ?? '06:20 PM',
        ishaAdhan: json['ishaAdhan'] as String? ?? '07:45 PM',
        ishaJamaat: json['ishaJamaat'] as String? ?? '08:15 PM',
        jummahJamaat: json['jummahJamaat'] as String? ?? '01:30 PM',
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
