import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../shared/domain/lesson.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class LearningScreen extends ConsumerWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessonsAsync = ref.watch(lessonsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Aprender'),
        actions: [
          IconButton(
            onPressed: () => context.push('/quiz'),
            icon: const Icon(Icons.quiz),
            tooltip: 'Quiz',
          ),
        ],
      ),
      body: AsyncValueView(
        value: lessonsAsync,
        data: (lessons) {
          if (lessons.isEmpty) {
            return const AppScroll(
              children: [
                EmptyState(
                  icon: Icons.school,
                  title: 'Conteúdo não cadastrado',
                  message: 'Cadastre lições na coleção lessons do Firestore.',
                ),
              ],
            );
          }
          return AppScroll(
            children: [
              for (final lesson in lessons) LessonTile(lesson: lesson),
            ],
          );
        },
      ),
    );
  }
}

class LessonDetailScreen extends ConsumerWidget {
  const LessonDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessonsAsync = ref.watch(lessonsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackLocation: '/learning'),
        title: const Text('Lição'),
      ),
      body: AsyncValueView(
        value: lessonsAsync,
        data: (lessons) {
          Lesson? lesson;
          for (final item in lessons) {
            if (item.id == id) {
              lesson = item;
              break;
            }
          }

          if (lesson == null) {
            return const AppScroll(
              children: [
                EmptyState(
                  icon: Icons.search_off,
                  title: 'Lição não encontrada',
                  message: 'Volte para a lista de lições e tente novamente.',
                ),
              ],
            );
          }

          return AppScroll(
            children: [
              const Icon(Icons.menu_book, color: primaryGreen, size: 72),
              Text(
                lesson.title,
                style: const TextStyle(
                  color: darkBlue,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(lesson.description),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(lesson.content),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.tips_and_updates,
                    color: yellowAccent,
                  ),
                  title: const Text('Exemplo prático'),
                  subtitle: Text(lesson.example),
                ),
              ),
              FilledButton.icon(
                onPressed: () async {
                  final uid = ref.read(currentUidProvider);
                  if (uid == null) {
                    showAppSnack(context, 'Faça login novamente para concluir a lição.');
                    return;
                  }
                  try {
                    await ref
                        .read(learningRepositoryProvider)
                        .completeLesson(userId: uid, lesson: lesson!);
                    if (context.mounted) {
                      showAppSnack(context, 'Lição concluída. XP atualizado.');
                    }
                  } on Object catch (error) {
                    if (context.mounted) {
                      showAppSnack(context, 'Erro ao concluir lição: ${appErrorMessage(error)}');
                    }
                  }
                },
                icon: const Icon(Icons.check),
                label: Text('Concluir +${lesson.xpReward} XP'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class LessonTile extends StatelessWidget {
  const LessonTile({required this.lesson, super.key});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: () => context.push('/learning/${lesson.id}'),
        leading: const CircleAvatar(
          backgroundColor: darkBlue,
          foregroundColor: Colors.white,
          child: Icon(Icons.menu_book),
        ),
        title: Text(lesson.title),
        subtitle: Text('${lesson.description} • +${lesson.xpReward} XP'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
