class ShowModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime showDate;
  final DateTime createdAt;
  final int numberOfSeats;

  ShowModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.showDate,
    required this.createdAt,
    this.numberOfSeats = 47,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'showDate': showDate,
      'createdAt': createdAt,
      'numberOfSeats': numberOfSeats,
    };
  }

  factory ShowModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return ShowModel(
      id: id,
      title: map['title'],
      description: map['description'],
      imageUrl: map['imageUrl'],
      showDate: (map['showDate'] as dynamic).toDate(),
      createdAt: (map['createdAt'] as dynamic).toDate(),
      numberOfSeats: map['numberOfSeats'] ?? 47,
    );
  }
}