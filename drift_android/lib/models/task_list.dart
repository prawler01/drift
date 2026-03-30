class TaskList {
  final int? id;
  final String name;
  final String color;
  final String icon;
  final int order;

  TaskList({
    this.id,
    required this.name,
    this.color = '#E5A64E',
    this.icon = '📋',
    this.order = 0,
  });

  TaskList copyWith({int? id, String? name, String? color, String? icon, int? order}) {
    return TaskList(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'color': color, 'icon': icon, 'listOrder': order,
  };

  factory TaskList.fromMap(Map<String, dynamic> map) => TaskList(
    id: map['id'] as int?,
    name: map['name'] as String? ?? '',
    color: map['color'] as String? ?? '#E5A64E',
    icon: map['icon'] as String? ?? '📋',
    order: map['listOrder'] ?? map['order'] ?? 0,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id, 'name': name, 'color': color, 'icon': icon, 'order': order,
  };

  factory TaskList.fromFirestore(Map<String, dynamic> map, {int? docId}) => TaskList(
    id: docId ?? map['id'] as int?,
    name: map['name'] as String? ?? '',
    color: map['color'] as String? ?? '#E5A64E',
    icon: map['icon'] as String? ?? '📋',
    order: map['order'] ?? 0,
  );
}
