import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/evaluation_provider.dart';
import '../models/evaluation_model.dart';

class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({Key? key}) : super(key: key);

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  final Color _bgColor = const Color(0xFFF4F7FA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EvaluationProvider>(context, listen: false)
          .loadPendingEvaluations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0052D4),
                Color(0xFF4364F7),
                Color(0xFF6FB1FC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Evaluation',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Consumer<EvaluationProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
            }

            if (provider.pendingEvaluations.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.star_outline_rounded, size: 64, color: Color(0xFFCBD5E1)),
                    SizedBox(height: 16),
                    Text(
                      'No pending evaluations',
                      style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Evaluations will appear soon',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: provider.pendingEvaluations.length,
              itemBuilder: (context, index) {
                final eval = provider.pendingEvaluations[index];
                return _buildEvaluationCard(eval);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEvaluationCard(EvaluationCourseModel eval) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, __, ___) => EvaluationFormScreen(evaluation: eval),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              blurRadius: 16,
              color: const Color(0xFF0F172A).withOpacity(0.04),
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFF8A00).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star_rounded, color: Color(0xFFFF8A00), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eval.courseName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${eval.courseCode} • Class ${eval.classCode}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0052D4).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${eval.lecturers.length} lecturer(s) to evaluate',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0052D4)),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF94A3B8), size: 16),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
// EVALUATION FORM SCREEN
// ===================================================================

class EvaluationFormScreen extends StatefulWidget {
  final EvaluationCourseModel evaluation;
  const EvaluationFormScreen({Key? key, required this.evaluation}) : super(key: key);

  @override
  State<EvaluationFormScreen> createState() => _EvaluationFormScreenState();
}

class _EvaluationFormScreenState extends State<EvaluationFormScreen> {
  // ratings[lecturerId][questionId] = rating value
  final Map<int, Map<int, int>> _ratings = {};
  // comments[lecturerId][questionId] = comment text
  final Map<int, Map<int, String>> _comments = {};

  final List<String> _ratingLabels = ['Poor', 'Fair', 'Good', 'Excellent'];
  final List<Color> _ratingColors = [
    const Color(0xFFFF3B30),
    const Color(0xFFFF8A00),
    const Color(0xFF0052D4),
    const Color(0xFF00C853),
  ];

  @override
  void initState() {
    super.initState();
    for (final lecturer in widget.evaluation.lecturers) {
      _ratings[lecturer.lecturerId] = {};
      _comments[lecturer.lecturerId] = {};
    }
  }

  bool get _isComplete {
    for (final lecturer in widget.evaluation.lecturers) {
      for (final question in widget.evaluation.questions) {
        if (!question.isComment) {
          if (_ratings[lecturer.lecturerId]?[question.id] == null) return false;
        }
      }
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_isComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all rating questions'),
          backgroundColor: Color(0xFFFF8A00),
        ),
      );
      return;
    }

    final responses = <Map<String, dynamic>>[];

    for (final lecturer in widget.evaluation.lecturers) {
      for (final question in widget.evaluation.questions) {
        final response = <String, dynamic>{
          'lecturerId': lecturer.lecturerId,
          'questionId': question.id,
        };

        if (question.isComment) {
          response['comment'] = _comments[lecturer.lecturerId]?[question.id] ?? '';
        } else {
          response['rating'] = _ratings[lecturer.lecturerId]?[question.id];
        }

        responses.add(response);
      }
    }

    final provider = Provider.of<EvaluationProvider>(context, listen: false);
    final success = await provider.submitEvaluation(
      widget.evaluation.offeringId,
      responses,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Evaluation submitted successfully! ✓'),
          backgroundColor: Color(0xFF00C853),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Failed to submit evaluation'),
          backgroundColor: const Color(0xFFFF3B30),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0052D4),
                Color(0xFF4364F7),
                Color(0xFF6FB1FC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.evaluation.courseName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              '${widget.evaluation.courseCode} • Class ${widget.evaluation.classCode}',
              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85)),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ...widget.evaluation.lecturers.map((lecturer) => _buildLecturerSection(lecturer)),
            const SizedBox(height: 12),
            Consumer<EvaluationProvider>(
              builder: (context, provider, _) => SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: provider.isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0052D4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: provider.isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Submit Evaluation',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLecturerSection(EvaluationLecturerModel lecturer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            blurRadius: 16,
            color: const Color(0xFF0F172A).withOpacity(0.04),
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Dosen
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFEBF3FF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0052D4),
                  child: Text(
                    lecturer.lecturerName.isNotEmpty ? lecturer.lecturerName[0].toUpperCase() : 'L',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lecturer.lecturerName,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      if (lecturer.academicTitle != null && lecturer.academicTitle!.isNotEmpty)
                        Text(
                          lecturer.academicTitle!,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w400),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Pertanyaan
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: widget.evaluation.questions
                  .map((question) => _buildQuestionItem(lecturer, question))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionItem(EvaluationLecturerModel lecturer, EvaluationQuestionModel question) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${question.number}. ${question.text}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A), height: 1.4),
          ),
          const SizedBox(height: 12),
          if (question.isComment)
            TextField(
              maxLines: 3,
              style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
              onChanged: (value) {
                _comments[lecturer.lecturerId]?[question.id] = value;
              },
              decoration: InputDecoration(
                hintText: 'Write your comments here (optional)...',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(4, (i) {
                final rating = i + 1;
                final isSelected = _ratings[lecturer.lecturerId]?[question.id] == rating;
                final color = _ratingColors[i];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _ratings[lecturer.lecturerId]?[question.id] = rating;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeInOut,
                    width: (MediaQuery.of(context).size.width - 92) / 4,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? color : color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? color : color.withOpacity(0.3),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        )
                      ]
                          : [],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : color,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _ratingLabels[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : color,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}