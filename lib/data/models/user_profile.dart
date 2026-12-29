import 'package:mmusic/data/models/json_read.dart';

class UserProfile {
  const UserProfile({required this.email, this.name = '', this.image = ''});

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    email: readString(json, 'email'),
    name: readString(json, 'name'),
    image: readString(json, 'image'),
  );

  final String email;
  final String name;
  final String image;
}
