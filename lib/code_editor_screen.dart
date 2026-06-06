import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pyvision_ai/analysis_dashboard_screen.dart';
import 'package:pyvision_ai/analysis_provider.dart';
import 'package:pyvision_ai/glass_card.dart';

class CodeEditorScreen extends StatefulWidget {
  const CodeEditorScreen({Key? key}) : super(key: key);

  @override
  State<CodeEditorScreen> createState() => _CodeEditorScreenState();
}

class _CodeEditorScreenState extends State<CodeEditorScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _codeController;
  late AnimationController _buttonController;
  late Animation<double> _buttonAnimation;
  late Animation<Color?> _buttonColorAnimation;

  final String _exampleCode = '''def calculate_sum(a, b):
    """Calculate sum of two numbers"""
    return a + b

result = calculate_sum(5, 10)
print(result)''';

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: _exampleCode);

    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _buttonAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
    );

    _buttonColorAnimation = ColorTween(
      begin: const Color(0xFF00FF88),
      end: const Color(0xFF00FF88).withOpacity(0.8),
    ).animate(
        CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut));

    _buttonController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00FF88).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '◆',
                style: TextStyle(
                  color: Color(0xFF00FF88),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'PyVision AI',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                _buildHeaderSection(),
                const SizedBox(height: 30),

                // Code Editor Section
                _buildCodeEditorSection(),
                const SizedBox(height: 30),

                // Analyze Button
                _buildAnalyzeButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Code Analysis',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Paste your Python code and let AI analyze it',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white60,
                letterSpacing: 0.3,
              ),
        ),
      ],
    );
  }

  Widget _buildCodeEditorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Python Code',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(16),
          blur: 20,
          opacity: 0.08,
          borderRadius: BorderRadius.circular(16),
          child: TextField(
            controller: _codeController,
            maxLines: 12,
            minLines: 12,
            style: GoogleFonts.robotoMono(
              fontSize: 13,
              color: Colors.white,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: 'Paste your Python code here...',
              hintStyle: GoogleFonts.robotoMono(
                fontSize: 13,
                color: Colors.white30,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            cursorColor: const Color(0xFF00FF88),
            selectionControls: null,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_codeController.text.split('\n').length} lines',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            GestureDetector(
              onTap: () {
                _codeController.clear();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  'Clear',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.red.shade400,
                      ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton() {
    return Center(
      child: Consumer<AnalysisProvider>(
        builder: (context, provider, child) {
          return AnimatedBuilder(
            animation: _buttonAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: provider!.isLoading ? 1.0 : _buttonAnimation.value,
                child: GestureDetector(
                  onTap: provider!.isLoading
                      ? null
                      : () async {
                          if (_codeController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please paste some Python code'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          await provider.analyzeCode(_codeController.text);

                          if (provider.error == null && mounted) {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        const AnalysisDashboardScreen(),
                                transitionsBuilder: (context, animation,
                                    secondaryAnimation, child) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                              ),
                            );
                          } else if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    provider.error ?? 'Error analyzing code'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: Container(
                    height: 56,
                    width: 200,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF00FF88),
                          const Color(0xFF00FF88).withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00FF88).withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 0,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: provider.isLoading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.black.withOpacity(0.7),
                                ),
                              ),
                            )
                          : Text(
                              'Analyze Code',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
