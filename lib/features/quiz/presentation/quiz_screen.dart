import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../features/quiz/domain/quiz_repository.dart';
import '../../../shared/domain/quiz_question.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<int?> answers = [];
  QuizResult? result;
  bool isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final questionsAsync = ref.watch(quizQuestionsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackLocation: '/learning'),
        title: const Text('Quiz'),
      ),
      body: AsyncValueView(
        value: questionsAsync,
        data: (questions) {
          if (questions.isEmpty) {
            return const AppScroll(
              children: [
                EmptyState(
                  icon: Icons.quiz,
                  title: 'Quiz não cadastrado',
                  message:
                      'Cadastre o documento quizzes/financial-basics no Firestore.',
                ),
              ],
            );
          }
          if (answers.length != questions.length) {
            answers = List<int?>.filled(questions.length, null);
          }
          return AppScroll(
            children: [
              if (result != null)
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.emoji_events,
                      color: yellowAccent,
                    ),
                    title: Text('${result!.score}/${questions.length} acertos'),
                    subtitle: Text('+${result!.xp} XP ganhos'),
                  ),
                ),
              for (var index = 0; index < questions.length; index++)
                QuizQuestionCard(
                  number: index + 1,
                  question: questions[index],
                  selected: answers[index],
                  onSelect: (value) => setState(() => answers[index] = value),
                ),
              FilledButton.icon(
                onPressed: isSubmitting ? null : () => _submit(questions),
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle),
                label: const Text('Finalizar quiz'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submit(List<QuizQuestion> questions) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      showAppSnack(context, 'Faça login novamente para finalizar o quiz.');
      return;
    }
    if (answers.any((answer) => answer == null)) {
      showAppSnack(context, 'Responda todas as perguntas.');
      return;
    }
    setState(() => isSubmitting = true);
    try {
      final quizResult = await ref
          .read(quizRepositoryProvider)
          .submitQuiz(userId: uid, questions: questions, answers: answers);
      if (mounted) setState(() => result = quizResult);
    } on Object catch (error) {
      if (mounted) showAppSnack(context, 'Erro ao finalizar quiz: ${appErrorMessage(error)}');
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }
}

class QuizQuestionCard extends StatelessWidget {
  const QuizQuestionCard({
    required this.number,
    required this.question,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final int number;
  final QuizQuestion question;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pergunta $number',
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
            Text(
              question.question,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < question.options.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton.icon(
                  onPressed: () => onSelect(index),
                  icon: Icon(
                    selected == index
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  label: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(question.options[index]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
