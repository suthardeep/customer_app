class AutocompleteSuggestion {
  final String type;
  final String keyword;
  final String productImage;
  final String productId;

  AutocompleteSuggestion({
    required this.type,
    required this.keyword,
    required this.productImage,
    required this.productId,
  });

  factory AutocompleteSuggestion.fromJson(Map<String, dynamic> json) {
    return AutocompleteSuggestion(
      type: json['type'] as String? ?? '',
      keyword: json['keyword'] as String? ?? '',
      productImage: json['productImage'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'keyword': keyword,
      'productImage': productImage,
      'productId': productId,
    };
  }
}

class AutocompleteResponse {
  final List<AutocompleteSuggestion> suggestions;

  AutocompleteResponse({required this.suggestions});

  factory AutocompleteResponse.fromJson(Map<String, dynamic> json) {
    return AutocompleteResponse(
      suggestions:
          (json['suggestions'] as List<dynamic>?)
              ?.map(
                (s) =>
                    AutocompleteSuggestion.fromJson(s as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'suggestions': suggestions.map((s) => s.toJson()).toList()};
  }
}
