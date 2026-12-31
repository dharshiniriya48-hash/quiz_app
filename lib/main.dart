import 'package:flutter/material.dart';

// ---------- Model ----------

class Question {
  final String text;
  final List<String> options;
  final int answerIndex;

  const Question({
    required this.text,
    required this.options,
    required this.answerIndex,
  });
}

// ---------- Data ----------

const questions = <Question>[
  Question(
    text: 'Which programming language does Flutter use?',
    options: ['Java', 'Dart', 'Swift', 'Kotlin'],
    answerIndex: 1,
  ),
  Question(
    text: 'What is the basic building block of a Flutter interface?',
    options: ['Widget', 'Activity', 'Fragment', 'View controller'],
    answerIndex: 0,
  ),
  Question(
    text: 'Which function is the entry point of a Dart program?',
    options: ['start()', 'run()', 'main()', 'init()'],
    answerIndex: 2,
  ),
  Question(
    text: 'Which widget arranges its children vertically?',
    options: ['Row', 'Stack', 'Wrap', 'Column'],
    answerIndex: 3,
  ),
  Question(
    text: 'Which method tells Flutter that a State object has changed?',
    options: ['refresh()', 'setState()', 'update()', 'rebuild()'],
    answerIndex: 1,
  ),
  Question(
    text: "Which file lists a Flutter project's dependencies?",
    options: ['pubspec.yaml', 'package.json', 'build.gradle', 'main.dart'],
    answerIndex: 0,
  ),
  Question(
    text: 'Which keyword declares a variable that can be assigned only once?',
    options: ['var', 'dynamic', 'final', 'static'],
    answerIndex: 2,
  ),
  Question(
    text: 'What does the type int? mean in Dart?',
    options: [
      'An optional function',
      'An integer that may be null',
      'An unsigned integer',
      'A random integer',
    ],
    answerIndex: 1,
  ),
  Question(
    text: 'Which widget builds the items of a long list only when needed?',
    options: ['Column', 'Stack', 'Center', 'ListView.builder'],
    answerIndex: 3,
  ),
  Question(
    text: 'What does hot reload do?',
    options: [
      'Applies code changes while keeping app state',
      'Restarts the device',
      "Deletes the app's saved data",
      'Publishes the app to a store',
    ],
    answerIndex: 0,
  ),
];

// ---------- App ----------

const ink = Color(0xFF14213D);
const accent = Color(0xFF3A56D4);
const paper = Color(0xFFF4F6FB);
const good = Color(0xFF1B7F4B);
const bad = Color(0xFFC0362C);

void main() => runApp(const QuizApp());

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Basics Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: accent),
        scaffoldBackgroundColor: paper,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
        ),
      ),
      home: const QuizPage(),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int index = 0;
  int score = 0;
  int? selected;

  bool get answered => selected != null;
  bool get finished => index >= questions.length;

  void choose(int i) {
    if (answered) return; // prevents double scoring
    setState(() {
      selected = i;
      if (i == questions[index].answerIndex) score++;
    });
  }

  void next() {
    if (!answered) return;
    setState(() {
      index++;
      selected = null;
    });
  }

  void restart() {
    setState(() {
      index = 0;
      score = 0;
      selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Basics Quiz'),
        backgroundColor: ink,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              key: ValueKey(index), // each question starts at the top
              padding: const EdgeInsets.all(20),
              child: finished
                  ? ResultsView(
                      score: score,
                      total: questions.length,
                      onRestart: restart,
                    )
                  : buildQuestion(),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildQuestion() {
    final q = questions[index];
    final isLast = index == questions.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Question ${index + 1} of ${questions.length}'),
            Text('Score: $score'),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (index + (answered ? 1 : 0)) / questions.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 28),
        Text(
          q.text,
          style: const TextStyle(
            fontSize: 22,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < q.options.length; i++)
          OptionTile(
            label: q.options[i],
            answered: answered,
            isCorrect: i == q.answerIndex,
            isChosen: i == selected,
            onTap: () => choose(i),
          ),
        if (answered) ...[
          const SizedBox(height: 4),
          Text(
            selected == q.answerIndex
                ? 'Correct!'
                : 'Wrong. The answer is ${q.options[q.answerIndex]}.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: selected == q.answerIndex ? good : bad,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: next,
            child: Text(isLast ? 'See results' : 'Next question'),
          ),
        ],
      ],
    );
  }
}

// ---------- Widgets ----------

class OptionTile extends StatelessWidget {
  final String label;
  final bool answered;
  final bool isCorrect;
  final bool isChosen;
  final VoidCallback onTap;

  const OptionTile({
    super.key,
    required this.label,
    required this.answered,
    required this.isCorrect,
    required this.isChosen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var fill = Colors.white;
    var border = const Color(0xFFD5DAE8);
    IconData? icon;

    if (answered && isCorrect) {
      fill = const Color(0xFFE3F5EA);
      border = good;
      icon = Icons.check_circle;
    } else if (answered && isChosen) {
      fill = const Color(0xFFFCE8E6);
      border = bad;
      icon = Icons.cancel;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: border, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: answered ? null : onTap, // disabled after answering
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 16, color: ink),
                  ),
                ),
                if (icon != null) Icon(icon, color: border),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ResultsView extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onRestart;

  const ResultsView({
    super.key,
    required this.score,
    required this.total,
    required this.onRestart,
  });

  String get message {
    if (score == total) return 'Perfect score. Excellent work!';
    if (score >= 7) return 'Great job. You know the basics well.';
    if (score >= 4) return 'Good start. Review a little and try again.';
    return 'Keep practising. You will improve.';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.emoji_events, size: 72, color: accent),
        const SizedBox(height: 16),
        const Text('Quiz complete', style: TextStyle(fontSize: 20)),
        const SizedBox(height: 8),
        Text(
          '$score / $total',
          style: const TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 32),
        FilledButton(onPressed: onRestart, child: const Text('Try again')),
      ],
    );
  }
}
