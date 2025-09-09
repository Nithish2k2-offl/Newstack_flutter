import 'package:flutter/material.dart';
import '../model/article.dart';
import '../service/api_service.dart';

class SavedScreen extends StatefulWidget {
  final List<NewsArticle> savedArticles;
  const SavedScreen({super.key, required this.savedArticles});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  void _editNote(NewsArticle article) async {
    final controller = TextEditingController(text: article.note);
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit Note'),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text('Save')),
        ],
      ),
    );

    if (updated != null) {
      article.note = updated;
      final ok = await ApiService.updateArticle(article);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Updated!' : 'Failed')));
      setState(() {}); // refresh
    }
  }

  void _delete(NewsArticle article) async {
    final ok = await ApiService.deleteArticle();
    if (ok) {
      setState(() {
        widget.savedArticles.remove(article);
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Saved Articles')),
      body: widget.savedArticles.isEmpty
          ? Center(child: Text('No saved articles'))
          : ListView.builder(
              itemCount: widget.savedArticles.length,
              itemBuilder: (_, i) {
                final a = widget.savedArticles[i];
                return ListTile(
                  title: Text(a.title),
                  subtitle: Text(a.note.isNotEmpty ? a.note : 'No note'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: Icon(Icons.edit), onPressed: () => _editNote(a)),
                      IconButton(icon: Icon(Icons.delete), onPressed: () => _delete(a)),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
