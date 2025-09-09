class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String urlToImage;
  String note;

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.urlToImage,
    this.note = '',
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      urlToImage: json['urlToImage'] ?? '',
      note: json['note'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'url': url,
      'urlToImage': urlToImage,
      'note': note,
    };
  }
}
