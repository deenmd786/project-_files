import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

class GlossaryScreen extends StatefulWidget {
  final String filePath;
  final String title;

  const GlossaryScreen({Key? key, required this.filePath, required this.title}) : super(key: key);

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  List<dynamic> _terms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  void _loadTerms() async {
    try {
      final file = File(widget.filePath);
      final jsonString = await file.readAsString();
      setState(() {
        _terms = jsonDecode(jsonString);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Glossary: ${widget.title}"), backgroundColor: Colors.deepPurple),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _terms.length,
            itemBuilder: (context, index) {
              final item = _terms[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['term'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                      const Divider(),
                      const Text("Definition:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                      Text(item['definition'], style: const TextStyle(fontSize: 15)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)),
                        child: Text("💡 Example: ${item['example']}", style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}