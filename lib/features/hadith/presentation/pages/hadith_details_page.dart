
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../narrators/providers/narrator_provider.dart';
import '../../data/services/remote_science_importer.dart';
import '../../domain/models/hadith.dart';
import '../../domain/models/hadith_narrator.dart';
import '../../providers/hadith_content_provider.dart';
import '../widgets/narrator_name_button.dart';
import '../widgets/source_narrator_notice.dart';

class HadithDetailsPage extends ConsumerStatefulWidget {
  final Hadith hadith;

  const HadithDetailsPage({
    super.key,
    required this.hadith,
  });

  @override
  ConsumerState<HadithDetailsPage> createState() =>
      _HadithDetailsPageState();
}

class _HadithDetailsPageState
    extends ConsumerState<HadithDetailsPage> {
  String? selectedSection;
  bool _loadingRemoteScience = false;
  String? _remoteScienceMessage;

  static const Map<String, String> _sectionIds = {
    'شرح الحديث': '1',
    'فقه الحديث': '2',
    'فقه التراجم': '3',
    'علم الرجال': '4',
    'اللغة': '5',
    'النحو والإعراب': '6',
    'الشعر': '7',
  };

  static const List<String> sections = [
    'شرح الحديث',
    'اللغة',
    'النحو والإعراب',
    'علم الرجال',
    'الشعر',
    'فقه الحديث',
    'فقه التراجم',
  ];

  Future<void> _loadRemoteScience() async {
    if (_loadingRemoteScience) return;

    setState(() {
      _loadingRemoteScience = true;
      _remoteScienceMessage = null;
    });

    try {
      final sectionId =
          _sectionIds[selectedSection ?? 'شرح الحديث'] ?? '1';

      final repository = ref.read(
        hadithContentRepositoryProvider,
      );

      final localContents = await repository.getContentBySection(
        widget.hadith.id,
        sectionId,
      );

      if (localContents.isNotEmpty) {
        ref.invalidate(
          hadithSectionContentProvider((
            hadithId: widget.hadith.id,
            sectionId: sectionId,
          )),
        );
        return;
      }

      final imported = await RemoteScienceImporter()
          .importForHadith(widget.hadith);

      ref.invalidate(
        hadithSectionContentProvider((
          hadithId: widget.hadith.id,
          sectionId: sectionId,
        )),
      );

      if (!mounted) return;

      setState(() {
        _remoteScienceMessage = imported > 0
            ? 'تم جلب المحتوى العلمي وحفظه على الجهاز.'
            : 'لم يُعثر على مادة علمية مطابقة لهذا الحديث في المصدر.';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _remoteScienceMessage =
            'تعذر الاتصال بمصدر الشروح. تحقق من الإنترنت وحاول مجدداً.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingRemoteScience = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hadith = widget.hadith;

    return Scaffold(
      appBar: AppBar(
        title: Text('الحديث رقم ${hadith.hadithNumber}'),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'نص الحديث',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (hadith.sanadIntro.isNotEmpty) ...[
              Text(
                hadith.sanadIntro,
                style: const TextStyle(
                  fontSize: 17,
                  height: 2,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (hadith.narrators.isNotEmpty) ...[
              Wrap(
                spacing: 5,
                runSpacing: 10,
                children: [
                  for (final narrator in hadith.narrators)
                    NarratorInlineItem(narrator: narrator),
                ],
              ),
              const SizedBox(height: 18),
            ],
            const Divider(),
            const SizedBox(height: 12),
            Text(
              hadith.matn,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 19,
                height: 2,
                color: Color(0xFF263238),
              ),
            ),
            const SizedBox(height: 26),
            if (selectedSection == null) ...[
              Text(
                'علوم الحديث',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: sections.map((section) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        selectedSection = section;
                      });

                      if (section != 'علم الرجال') {
                        _loadRemoteScience();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(
                          alpha: 0.08,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(
                            alpha: 0.18,
                          ),
                        ),
                      ),
                      child: Text(
                        section,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedSection!,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedSection = null;
                      });
                    },
                    icon: Icon(
                      Icons.keyboard_arrow_up,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const Divider(),
              _buildSectionContent(),
            ],
            if (hadith.notes != null &&
                hadith.notes!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'ملاحظات',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hadith.notes!,
                style: const TextStyle(height: 1.8),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContent() {
    final section = selectedSection!;
    final sectionId = _sectionIds[section];

    if (section == 'علم الرجال') {
      return SourceNarratorNotice(
        hadithId: widget.hadith.id,
      );
    }

    if (sectionId == null) {
      return const SizedBox.shrink();
    }

    if (_loadingRemoteScience) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('جارٍ البحث عن المحتوى العلمي وجلبه...'),
          ],
        ),
      );
    }

    final contents = ref.watch(
      hadithSectionContentProvider((
        hadithId: widget.hadith.id,
        sectionId: sectionId,
      )),
    );

    return contents.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, __) => const Text(
        'تعذر تحميل محتوى هذا القسم.',
        style: TextStyle(height: 1.8),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.04,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _remoteScienceMessage ??
                      'لم تُضف مادة علمية لهذا القسم بعد.',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.8,
                    color: Color(0xFF59636E),
                  ),
                ),
              ),
              if (section != 'علم الرجال')
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _loadingRemoteScience
                        ? null
                        : _loadRemoteScience,
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة جلب المحتوى العلمي'),
                  ),
                ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_remoteScienceMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _remoteScienceMessage!,
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 13,
                  ),
                ),
              ),
            for (final item in items)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(
                      alpha: 0.12,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      item.content,
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.9,
                        color: Color(0xFF263238),
                      ),
                    ),
                    if (item.author != null ||
                        item.volume != null ||
                        item.page != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        [
                          if (item.author != null) item.author!,
                          if (item.volume != null)
                            'جـ ${item.volume}',
                          if (item.page != null)
                            'صـ ${item.page}',
                        ].join(' • '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class NarratorInlineItem extends ConsumerWidget {
  final HadithNarrator narrator;

  const NarratorInlineItem({
    super.key,
    required this.narrator,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final narratorAsync = ref.watch(
      narratorProvider(narrator.narratorId),
    );

    return narratorAsync.when(
      loading: () => Text(
        narrator.displayName,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      error: (_, __) => Text(
        narrator.displayName,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
      data: (person) {
        final details = <String, String>{};

        if (person != null) {
          if (person.lineage != null) {
            details['النسب'] = person.lineage!;
          }
          if (person.kunyah != null) {
            details['الكنية'] = person.kunyah!;
          }
          if (person.nickname != null) {
            details['اللقب'] = person.nickname!;
          }
          if (person.generation != null) {
            details['الطبقة'] = person.generation!;
          }
          if (person.country != null) {
            details['البلد'] = person.country!;
          }
          if (person.deathDate != null) {
            details['الوفاة'] = person.deathDate!;
          }
          if (person.biography != null) {
            details['الترجمة'] = person.biography!;
          }
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (narrator.connectorBefore != null)
              Text('${narrator.connectorBefore} '),
            NarratorNameButton(
              name: narrator.displayName,
              narratorId: narrator.narratorId,
              details: details,
            ),
          ],
        );
      },
    );
  }
}
