class User {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String token;
  final String avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.token,
    required this.avatarUrl
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['n'],
    email: json['e'],
    mobile: json['m'],
    token: json['token'],
    avatarUrl: json['avatarUrl']
  );
}
