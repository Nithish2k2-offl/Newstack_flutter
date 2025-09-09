import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/article.dart';

class ApiService {
  static const _apiKey = 'b7b5b5e7264d4844862a3feb80d2db1b';

  static Future<List<NewsArticle>> fetchNews(
    String country,
    String category,
  ) async {
    final url = Uri.parse(
      'https://newsapi.org/v2/top-headlines?country=$country&category=$category&apiKey=$_apiKey',
    );
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final jsonList = json.decode(res.body)['articles'] as List;
      return jsonList.map((e) => NewsArticle.fromJson(e)).toList();
    } else {
      return [];
    }
  }

  static Future<bool> postArticle(NewsArticle article) async {
    final res = await http.post(
      Uri.parse('https://jsonplaceholder.typicode.com/posts'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(article.toJson()),
    );
    return res.statusCode == 201;
  }
  
  static Future<bool> updateArticle(NewsArticle article) async{
    final res = await http.put(
      Uri.parse('https://jsonplaceholder.typicode.com/posts/1'),
      headers:  {'Content-Type':'application/json'},
      body: json.encode(article.toJson()),
    );
    return res.statusCode == 200;
  }
  static Future<bool> deleteArticle() async{
    final res = await http.delete(
      Uri.parse('https://jsonplaceholder.typicode.com/posts/1'),
    );
    return res.statusCode == 200;
  }
}
