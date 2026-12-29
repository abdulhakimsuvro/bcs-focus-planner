import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/strings.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// Opens a bottom sheet right after finishing a study session so the user
/// can check off completed syllabus topics for that subject and submit.
void showSyllabusSubmitSheet(
  BuildContext context, {
  required String subjectId,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SyllabusSubmitSheet(subjectId: subjectId),
  );
}

class _SyllabusSubmitSheet extends ConsumerStatefulWidget {
  final String subjectId;
  const _SyllabusSubmitSheet({required this.subjectId});

  @override
  ConsumerState<_SyllabusSubmitSheet> createState() =>
      _SyllabusSubmitSheetState();
}

class _SyllabusSubmitSheetState extends ConsumerState<_SyllabusSubmitSheet> {
  late Set<String> _selectedIds;
  final TextEditingController _newTopicCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final items = ref.read(appProvider).syllabusItems;
    _selectedIds = items.where((e) => e.completed).map((e) => e.id).toSet();
  }

  @override
  void dispose() {
    _newTopicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final s = AppStrings(state.settings.language);
    final p = FlipPalette.of(state.settings.themePreset);
    final subject = state.subjects.firstWhere(
      (subj) => subj.id == widget.subjectId,
      orElse: () => state.selectedSubject,
    );
    final items = state.syllabusItems
        .where((i) => i.subjectId == subject.id)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.subtleText.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                s.submitChecklistTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.digit,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: subject.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    subject.displayName(state.settings.language),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: p.subtleText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (items.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      final checked = _selectedIds.contains(item.id);
                      return CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: subject.color,
                        value: checked,
                        title: Text(
                          item.title(state.settings.language),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.digit,
                            decoration:
                                checked ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selectedIds.add(item.id);
                            } else {
                              _selectedIds.remove(item.id);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 8),
              // Quick add new topic inline
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newTopicCtrl,
                      decoration: InputDecoration(
                        hintText: s.addSyllabusTopic,
                        filled: true,
                        fillColor: p.pillItemBg,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: p.pillItemBg,
                      foregroundColor: p.digit,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () async {
                      final text = _newTopicCtrl.text.trim();
                      if (text.isEmpty) return;
                      await notifier.addSyllabusItem(
                        subjectId: subject.id,
                        title: text,
                      );
                      final latest = ref.read(appProvider).syllabusItems.first;
                      setState(() {
                        _selectedIds.add(latest.id);
                        _newTopicCtrl.clear();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.digit,
                        side: BorderSide(
                          color: p.subtleText.withValues(alpha: 0.3),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        notifier.clearPendingChecklist();
                        Navigator.pop(context);
                      },
                      child: Text(s.cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.pillActiveBg,
                        foregroundColor: p.pillActiveIcon,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        await notifier.submitSyllabusSelections(_selectedIds);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.checklistSaved)),
                          );
                        }
                      },
                      icon: const Icon(Icons.task_alt_rounded, size: 18),
                      label: Text(s.submitChecklistBtn),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
