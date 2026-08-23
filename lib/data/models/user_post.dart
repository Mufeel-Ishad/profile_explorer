class UserPost {
  const UserPost({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.tags,
    required this.likes,
    required this.dislikes,
  });

  final int id;
  final String title;
  final String body;
  final int userId;
  final List<String> tags;
  final int likes;
  final int dislikes;

  factory UserPost.fromJson(Map<String, dynamic> json) {
    final reactions = json['reactions'];
    var likes = 0;
    var dislikes = 0;
    if (reactions is Map<String, dynamic>) {
      likes = reactions['likes'] as int? ?? 0;
      dislikes = reactions['dislikes'] as int? ?? 0;
    } else if (reactions is int) {
      likes = reactions;
    }

    final tagsRaw = json['tags'] as List<dynamic>? ?? const [];
    return UserPost(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      userId: json['userId'] as int? ?? 0,
      tags: tagsRaw.map((tag) => tag.toString()).toList(),
      likes: likes,
      dislikes: dislikes,
    );
  }
}
