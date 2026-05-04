class Course {
  final int? id;
  final String code;
  final String title;
  final int credits;

  Course({this.id, required this.code, required this.title, required this.credits});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'code': code,
        'title': title,
        'credits': credits,
      };

  factory Course.fromMap(Map<String, dynamic> m) => Course(
        id: m['id'] as int?,
        code: m['code'] as String,
        title: m['title'] as String,
        credits: m['credits'] as int? ?? 0,
      );
}
