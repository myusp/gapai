/// One reusable pointer shortcut. A single point is an instant click.
/// Two or more points are a path from the first to the last, then a click.
final class SavedMotion {
  const SavedMotion({
    required this.id,
    required this.name,
    required this.points,
    this.large = false,
    this.clickAtEnd = true,
  });

  final String id;
  final String name;
  final List<MotionPoint> points;
  final bool large;
  final bool clickAtEnd;

  bool get isPath => points.length > 1;

  SavedMotion copyWith({
    String? name,
    bool? large,
    bool? clickAtEnd,
  }) {
    return SavedMotion(
      id: id,
      name: name ?? this.name,
      points: points,
      large: large ?? this.large,
      clickAtEnd: clickAtEnd ?? this.clickAtEnd,
    );
  }

  Map<String, Object> toJson() {
    return {
      'id': id,
      'name': name,
      'large': large,
      'clickAtEnd': clickAtEnd,
      'points': points.map((point) => point.toJson()).toList(),
    };
  }

  factory SavedMotion.fromJson(Map<String, Object?> json) {
    final rawPoints = json['points'];
    final points = <MotionPoint>[];
    if (rawPoints is List) {
      for (final item in rawPoints) {
        if (item is Map) {
          points.add(MotionPoint.fromJson(Map<String, Object?>.from(item)));
        }
      }
    }
    final name = json['name'];
    return SavedMotion(
      id: '${json['id'] ?? ''}',
      name: name is String && name.trim().isNotEmpty ? name.trim() : 'Gerak',
      points: points,
      large: json['large'] == true,
      clickAtEnd: json['clickAtEnd'] != false,
    );
  }
}

final class MotionPoint {
  const MotionPoint(this.x, this.y);

  final double x;
  final double y;

  Map<String, Object> toJson() => {'x': x, 'y': y};

  factory MotionPoint.fromJson(Map<String, Object?> json) {
    return MotionPoint(_unit(json['x']), _unit(json['y']));
  }

  static double _unit(Object? value) {
    final number = value is num ? value.toDouble() : 0;
    return number.clamp(0, 1).toDouble();
  }
}
