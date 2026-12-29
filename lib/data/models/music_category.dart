import 'package:mmusic/data/models/json_read.dart';

class MusicCategory {
  const MusicCategory({
    required this.id,
    required this.name,
    this.title = '',
    this.image = '',
  });

  factory MusicCategory.fromJson(Map<String, dynamic> json) => MusicCategory(
    id: readId(json),
    name: readString(json, 'name'),
    title: readString(json, 'title'),
    image: readString(json, 'image'),
  );

  final String id;
  final String name;
  final String title;
  final String image;
}
