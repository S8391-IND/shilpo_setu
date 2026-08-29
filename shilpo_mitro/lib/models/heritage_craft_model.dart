class HeritageCraftModel {
  final String id;
  final String craftName;
  final String craftType;
  final String originState;
  final String originRegion;
  final String history;
  final String techniqueDescription;
  final String culturalSignificance;
  final bool giTag;
  final List<String> images;
  final List<String> videoUrls;
  final List<Map<String, dynamic>> timeline; // list of {year, event}
  final List<String> relatedCrafts;

  HeritageCraftModel({
    required this.id,
    required this.craftName,
    required this.craftType,
    required this.originState,
    required this.originRegion,
    required this.history,
    required this.techniqueDescription,
    required this.culturalSignificance,
    this.giTag = false,
    this.images = const [],
    this.videoUrls = const [],
    this.timeline = const [],
    this.relatedCrafts = const [],
  });

  factory HeritageCraftModel.fromJson(Map<String, dynamic> json) {
    return HeritageCraftModel(
      id: json['id'],
      craftName: json['craftName'],
      craftType: json['craftType'],
      originState: json['originState'],
      originRegion: json['originRegion'],
      history: json['history'],
      techniqueDescription: json['techniqueDescription'],
      culturalSignificance: json['culturalSignificance'],
      giTag: json['giTag'] ?? false,
      images: List<String>.from(json['images'] ?? []),
      videoUrls: List<String>.from(json['videoUrls'] ?? []),
      timeline: List<Map<String, dynamic>>.from(json['timeline'] ?? []),
      relatedCrafts: List<String>.from(json['relatedCrafts'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'craftName': craftName,
      'craftType': craftType,
      'originState': originState,
      'originRegion': originRegion,
      'history': history,
      'techniqueDescription': techniqueDescription,
      'culturalSignificance': culturalSignificance,
      'giTag': giTag,
      'images': images,
      'videoUrls': videoUrls,
      'timeline': timeline,
      'relatedCrafts': relatedCrafts,
    };
  }
}
