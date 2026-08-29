class PriceSuggestionModel {
  final double suggestedPrice;
  final double priceRangeMin;
  final double priceRangeMax;
  final Map<String, double> costBreakdown; // materialCost, laborCost, platformFee, packagingShipping, profitMargin
  final Map<String, dynamic> marketComparison; // low, average, high, demandTrend
  final double confidenceScore;

  PriceSuggestionModel({
    required this.suggestedPrice,
    required this.priceRangeMin,
    required this.priceRangeMax,
    required this.costBreakdown,
    required this.marketComparison,
    required this.confidenceScore,
  });

  factory PriceSuggestionModel.fromJson(Map<String, dynamic> json) {
    return PriceSuggestionModel(
      suggestedPrice: (json['suggestedPrice'] ?? 0).toDouble(),
      priceRangeMin: (json['priceRangeMin'] ?? 0).toDouble(),
      priceRangeMax: (json['priceRangeMax'] ?? 0).toDouble(),
      costBreakdown: Map<String, double>.from(json['costBreakdown'] ?? {}),
      marketComparison: Map<String, dynamic>.from(json['marketComparison'] ?? {}),
      confidenceScore: (json['confidenceScore'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'suggestedPrice': suggestedPrice,
      'priceRangeMin': priceRangeMin,
      'priceRangeMax': priceRangeMax,
      'costBreakdown': costBreakdown,
      'marketComparison': marketComparison,
      'confidenceScore': confidenceScore,
    };
  }
}
