
import 'package:flutter/material.dart';

import '../../widgets/search_field.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث في الموسوعة'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SearchField(
              onChanged: (value) {
                setState(() {
                  query = value.trim();
                });
              },
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: Text(
                  query.isEmpty
                      ? 'اكتب كلمة للبحث'
                      : 'جارٍ البحث عن: $query',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
