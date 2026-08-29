class CommunityPostModel {
  final String id;
  final String authorId;
  final String groupId;
  final String content;
  final String? contentTranslated;
  final String originalLanguage;
  final List<String> images;
  final String postType; // general, successStory, tip, question, schemeAlert
  final int likesCount;
  final int commentsCount;
  final bool isPinned;

  CommunityPostModel({
    required this.id,
    required this.authorId,
    required this.groupId,
    required this.content,
    this.contentTranslated,
    this.originalLanguage = 'en',
    this.images = const [],
    required this.postType,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isPinned = false,
  });

  factory CommunityPostModel.fromJson(Map<String, dynamic> json) {
    return CommunityPostModel(
      id: json['id'],
      authorId: json['authorId'],
      groupId: json['groupId'],
      content: json['content'],
      contentTranslated: json['contentTranslated'],
      originalLanguage: json['originalLanguage'] ?? 'en',
      images: List<String>.from(json['images'] ?? []),
      postType: json['postType'],
      likesCount: json['likesCount'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      isPinned: json['isPinned'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'groupId': groupId,
      'content': content,
      'contentTranslated': contentTranslated,
      'originalLanguage': originalLanguage,
      'images': images,
      'postType': postType,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'isPinned': isPinned,
    };
  }
}
