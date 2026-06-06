import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:pyvision_ai/analysis_provider.dart';
import 'package:pyvision_ai/analysis_response.dart';
import 'package:pyvision_ai/glass_card.dart';

class OptimizedCodeScreen extends StatefulWidget {
  const OptimizedCodeScreen({Key? key}) : super(key: key);

  @override
  State<OptimizedCodeScreen> createState() => _OptimizedCodeScreenState();
}

class _OptimizedCodeScreenState extends State<OptimizedCodeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _originalCopied = false;
  bool _optimizedCopied = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _copy(String code, bool isOptimized) async {
    await Clipboard.setData(ClipboardData(text: code));
    setState(() {
      if (isOptimized) {
        _optimizedCopied = true;
      } else {
        _originalCopied = true;
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isOptimized
              ? 'Optimized code copied to clipboard'
              : 'Original code copied to clipboard'),
          backgroundColor: const Color(0xFF1A1A2E),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          if (isOptimized) {
            _optimizedCopied = false;
          } else {
            _originalCopied = false;
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalysisProvider>(
      builder: (context, provider, _) {
        if (provider.response == null) {
          return const Scaffold(
            backgroundColor: Color(0xFF000000),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00FF88)),
              ),
            ),
          );
        }

        final response = provider.response!;
        final originalCode = provider.currentCode;
        final optimizedCode = response.optimizedCode;

        return Scaffold(
          backgroundColor: const Color(0xFF000000),
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Code Optimization',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: const Color(0xFF000000),
            elevation: 0,
            centerTitle: true,
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF00FF88),
              indicatorWeight: 2,
              labelColor: const Color(0xFF00FF88),
              unselectedLabelColor: Colors.white54,
              labelStyle: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Tab(text: 'Original'),
                Tab(text: 'Optimized'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // ── Original Code Tab ──────────────────────────────────────
              _CodeTabView(
                code: originalCode,
                label: 'Original Code',
                labelColor: Colors.white70,
                isCopied: _originalCopied,
                onCopy: () => _copy(originalCode, false),
                footer: null,
              ),
              // ── Optimized Code Tab ─────────────────────────────────────
              _CodeTabView(
                code: optimizedCode,
                label: 'Optimized Code',
                labelColor: const Color(0xFF00FF88),
                isCopied: _optimizedCopied,
                onCopy: () => _copy(optimizedCode, true),
                footer: _ImprovementsCard(response: response),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Reusable code tab view ────────────────────────────────────────────────────

class _CodeTabView extends StatelessWidget {
  final String code;
  final String label;
  final Color labelColor;
  final bool isCopied;
  final VoidCallback onCopy;
  final Widget? footer;

  const _CodeTabView({
    required this.code,
    required this.label,
    required this.labelColor,
    required this.isCopied,
    required this.onCopy,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final lines = code.split('\n');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: label + copy button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${lines.length} lines',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onCopy,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isCopied
                        ? const Color(0xFF00FF88).withValues(alpha: 0.2)
                        : const Color(0xFF00FF88).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF00FF88).withValues(alpha: isCopied ? 0.6 : 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCopied ? Icons.check_rounded : Icons.copy_rounded,
                        size: 14,
                        color: const Color(0xFF00FF88),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isCopied ? 'Copied!' : 'Copy',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF00FF88),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Code block with line numbers
          GlassCard(
            padding: EdgeInsets.zero,
            blur: 8,
            opacity: 0.06,
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicWidth(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(lines.length, (i) {
                      return _CodeLine(lineNumber: i + 1, code: lines[i]);
                    }),
                  ),
                ),
              ),
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: 24),
            footer!,
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Single code line with line number ────────────────────────────────────────

class _CodeLine extends StatelessWidget {
  final int lineNumber;
  final String code;

  const _CodeLine({required this.lineNumber, required this.code});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Line number gutter
          Container(
            width: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$lineNumber',
              style: GoogleFonts.robotoMono(
                fontSize: 12,
                color: Colors.white24,
                height: 1.6,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          // Subtle divider
          Container(
            width: 1,
            height: 20,
            color: Colors.white.withValues(alpha: 0.07),
          ),
          const SizedBox(width: 12),
          // Code text
          Text(
            code.isEmpty ? ' ' : code,
            style: GoogleFonts.robotoMono(
              fontSize: 13,
              color: Colors.white.withOpacity(0.85),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Improvements summary card shown in the Optimized tab ─────────────────────

class _ImprovementsCard extends StatelessWidget {
  final AnalysisResponse response;

  const _ImprovementsCard({required this.response});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analysis Scores',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _ScoreChip(label: 'Performance', value: response.performance, icon: '⚡'),
            const SizedBox(width: 10),
            _ScoreChip(label: 'Security', value: response.security, icon: '🔒'),
            const SizedBox(width: 10),
            _ScoreChip(label: 'Complexity', value: response.complexity, icon: '⚙️'),
            const SizedBox(width: 10),
            _BugsChip(bugs: response.bugs),
          ],
        ),
      ],
    );
  }
}

class _ScoreChip extends StatelessWidget {
  final String label;
  final int value;
  final String icon;

  const _ScoreChip({required this.label, required this.value, required this.icon});

  Color get _color {
    if (value >= 75) return const Color(0xFF00FF88);
    if (value >= 50) return const Color(0xFFFFE66D);
    return const Color(0xFFFF6B6B);
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        blur: 8,
        opacity: 0.06,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                color: Colors.white54,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _BugsChip extends StatelessWidget {
  final int bugs;

  const _BugsChip({required this.bugs});

  @override
  Widget build(BuildContext context) {
    final color = bugs == 0 ? const Color(0xFF00FF88) : const Color(0xFFFF6B6B);
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        blur: 8,
        opacity: 0.06,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            const Text('🐛', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text(
              '$bugs',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              'Bugs',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                color: Colors.white54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
