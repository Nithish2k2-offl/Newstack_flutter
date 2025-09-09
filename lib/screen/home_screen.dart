import 'package:flutter/material.dart';
import 'package:newspaper_project/screen/saved_screen.dart';
import '../model/article.dart';
import '../service/api_service.dart';
import '../util/constants.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

List<NewsArticle> savedArticles = [];
List<NewsArticle> articles = [];
List<NewsArticle> previousArticles = [];

class _HomeScreenState extends State<HomeScreen> {
  String? selectedCountry = '';
  String? selectedCategory = '';
  List<NewsArticle> articles = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (selectedCountry!.isNotEmpty && selectedCategory!.isNotEmpty) {
      fetchNews();
    }
  }
  // Future<void> fetchNews() async {

  //   setState(() => loading = true);
  //   articles = await ApiService.fetchNews(
  //     countryCodes[selectedCountry]!,
  //     selectedCategory,
  //   );
  //   setState(() => loading = false);
  // }
  Future<void> fetchNews() async {
    setState(() => loading = true);
    final result = await ApiService.fetchNews(
      countryCodes[selectedCountry]!,
      selectedCategory!,
    );
    if (selectedCountry == null ||
        selectedCountry!.isEmpty ||
        selectedCategory == null ||
        selectedCategory!.isEmpty) {
      return;
    }

    if (result.isNotEmpty) {
      articles = result;
      previousArticles = result;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No latest news found. Showing old news...')),
      );
      articles = previousArticles;
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 243, 252, 255),
        title: Center(
          child: Text(
            "INSTANT NEWS",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
              color: const Color.fromARGB(255, 81, 0, 232),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark),
            tooltip: "Saved News Articles..",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SavedScreen(savedArticles: savedArticles),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCountry,
                    decoration: InputDecoration(
                      labelText: "Country",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text("Select Country"),
                      ),
                      ...countryCodes.keys.map(
                        (e) => DropdownMenuItem(value: e, child: Text(e)),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => selectedCountry = val!);
                      if (val!.isNotEmpty && selectedCategory!.isNotEmpty)
                        fetchNews();
                    },
                  ),
                ),
                SizedBox(width: 100),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: "Category",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text("Select Category"),
                      ),
                      ...[
                        'General',
                        'Technology',
                        'Business',
                        'Entertainment',
                        'Health',
                        'Sports',
                      ].map((e) => DropdownMenuItem(value: e, child: Text(e))),
                    ],
                    onChanged: (val) {
                      setState(() => selectedCategory = val!);
                      if (val!.isNotEmpty && selectedCountry!.isNotEmpty)
                        fetchNews();
                    },
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child:
                loading
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                      itemCount: articles.length,
                      itemBuilder: (_, i) {
                        final a = articles[i];
                        return ListTile(
                          leading: Image.network(
                            a.urlToImage,
                            width: 100,
                            errorBuilder: (_, __, ___) => Icon(Icons.image),
                          ),
                          title: Text(a.title),
                          subtitle: Text(a.description, maxLines: 2),
                          trailing: IconButton(
                            icon: Icon(Icons.save),
                            onPressed: () async {
                              final exists = savedArticles.any(
                                (saved) => saved.title == a.title,
                              );
                              if (exists) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Already saved')),
                                );
                                return;
                              }
                              final ok = await ApiService.postArticle(a);
                              if (ok) {
                                savedArticles.add(a);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok ? 'Saved!' : 'Failed to Save...!',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
