class ArtisanTeam {
  final String id;
  final String name;
  final String craftType;
  final String district;
  final String state;
  final String leaderName;
  final int memberCount;
  final int monthlyCapacity;
  final int activeProjectsCount;
  final double rating;
  final String description;
  final List<String> skills;
  final String avatarEmoji;

  const ArtisanTeam({
    required this.id,
    required this.name,
    required this.craftType,
    required this.district,
    required this.state,
    required this.leaderName,
    required this.memberCount,
    required this.monthlyCapacity,
    required this.activeProjectsCount,
    this.rating = 4.8,
    required this.description,
    required this.skills,
    this.avatarEmoji = '🏺',
  });
}

class GroupProject {
  final String id;
  final String title;
  final String clientName;
  final String craftCategory;
  final int totalUnits;
  final int claimedUnits;
  final int unitPrice;
  final int totalValue;
  final String deadline;
  final String description;
  final String teamName;
  final int requiredArtisans;
  final int joinedArtisans;
  final double rawMaterialSavingsPercent;
  final List<ProjectArtisanQuota> contributors;
  final String status; // 'open', 'in_progress', 'completed'

  const GroupProject({
    required this.id,
    required this.title,
    required this.clientName,
    required this.craftCategory,
    required this.totalUnits,
    required this.claimedUnits,
    required this.unitPrice,
    required this.totalValue,
    required this.deadline,
    required this.description,
    required this.teamName,
    required this.requiredArtisans,
    required this.joinedArtisans,
    this.rawMaterialSavingsPercent = 25.0,
    required this.contributors,
    this.status = 'open',
  });

  double get progress => totalUnits > 0 ? claimedUnits / totalUnits : 0.0;
  int get remainingUnits => totalUnits - claimedUnits;
}

class ProjectArtisanQuota {
  final String artisanName;
  final String location;
  final int unitsClaimed;
  final int payout;
  final String status; // 'Working', 'Completed', 'Ready for QC'

  const ProjectArtisanQuota({
    required this.artisanName,
    required this.location,
    required this.unitsClaimed,
    required this.payout,
    this.status = 'Working',
  });
}

class ArtisanProfileItem {
  final String id;
  final String name;
  final String craft;
  final String district;
  final String state;
  final int experienceYears;
  final double rating;
  final int completedOrders;
  final bool isAvailableForTeams;
  final String avatarEmoji;

  const ArtisanProfileItem({
    required this.id,
    required this.name,
    required this.craft,
    required this.district,
    required this.state,
    required this.experienceYears,
    this.rating = 4.9,
    required this.completedOrders,
    this.isAvailableForTeams = true,
    this.avatarEmoji = '👨‍🎨',
  });
}
