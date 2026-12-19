
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class NarratorInfoSheet extends StatelessWidget {
  final String name;
  final Map<String, String> details;

  const NarratorInfoSheet({
    super.key,
    required this.name,
    required this.details,
  });

  static void show(
    BuildContext context, {
    required String name,
    required Map<String, String> details,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => NarratorInfoSheet(
        name: name,
        details: details,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              if (details.isEmpty)
                const Text(
                  'لا توجد ترجمة مضافة لهذا الراوي حالياً',
                  textAlign: TextAlign.center,
                )
              else
                ...details.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          entry.value,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(height: 1.8),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
