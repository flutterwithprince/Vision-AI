import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pyvision_ai/analysis_provider.dart';
import 'package:pyvision_ai/animated_Counter.dart';
import 'package:pyvision_ai/circular_progress_card.dart';
import 'package:pyvision_ai/glass_card.dart';
import 'optimized_code_screen.dart';

class AnalysisDashboardScreen extends StatefulWidget {
  const AnalysisDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AnalysisDashboardScreen> createState() =>
      _AnalysisDashboardScreenState();
}

class _AnalysisDashboardScreenState extends State<AnalysisDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Analysis Results',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer<AnalysisProvider>(
        builder: (context, provider, child) {
          if (provider.response == null) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(0xFF00FF88),
                ),
              ),
            );
          }

          final response = provider.response!;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(),
                  const SizedBox(height: 32),

                  // Metrics Grid
                  _buildMetricsGrid(response),
                  const SizedBox(height: 32),

                  // Suggestions Section
                  _buildSuggestionsSection(response),
                  const SizedBox(height: 32),

                  // View Optimized Code Button
                  _buildOptimizedCodeButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AI Analysis',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Detailed insights about your code quality',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white60,
              ),
        ),
      ],
    );
  }

  Widget _buildMetricsGrid(dynamic response) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                value: response.complexity,
                label: 'Complexity',
                color: const Color(0xFFFF6B6B),
                icon: '⚙️',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMetricCard(
                value: response.performance,
                label: 'Performance',
                color: const Color(0xFF4ECDC4),
                icon: '⚡',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                value: response.security,
                label: 'Security',
                color: const Color(0xFFFFE66D),
                icon: '🔒',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildBugsCard(
                bugs: response.bugs,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required int value,
    required String label,
    required Color color,
    required String icon,
  }) {
    return AnimatedGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(height: 12),
          CircularProgressCard(
            value: value,
            label: label,
            progressColor: color,
            size: 100,
          ),
        ],
      ),
    );
  }

  Widget _buildBugsCard({required int bugs}) {
    return AnimatedGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            '🐛',
            style: TextStyle(fontSize: 28),
          ),
          const SizedBox(height: 12),
          AnimatedCounter(
            endValue: bugs,
            textStyle: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color:
                  bugs > 0 ? const Color(0xFFFF6B6B) : const Color(0xFF00FF88),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Issues Found',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white60,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsSection(dynamic response) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Optimization Suggestions',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          response.suggestions.length,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildSuggestionItem(
              response.suggestions[index],
              index,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionItem(String suggestion, int index) {
    return AnimatedGlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF88).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: Color(0xFF00FF88),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              suggestion,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptimizedCodeButton() {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const OptimizedCodeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF00FF88).withOpacity(0.9),
              const Color(0xFF00FF88).withOpacity(0.7),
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
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'View Optimized Code',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward,
                color: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
