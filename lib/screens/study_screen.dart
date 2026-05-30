import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/flashcard.dart';
import '../services/db_service.dart';
import '../widgets/flashcard_widget.dart';

class StudyScreen extends StatefulWidget {
  final Deck deck;

  const StudyScreen({super.key, required this.deck});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  List<Flashcard> _flashcards = [];
  int _currentIndex = 0;
  int _known = 0;
  int _unknown = 0;
  bool _isLoading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadFlashcards();
  }

  Future<void> _loadFlashcards() async {
    final cards = await DBService.instance.getFlashcards(widget.deck.id);
    setState(() {
      _flashcards = cards..shuffle();
      _isLoading = false;
    });
  }

  Future<void> _onKnown() async {
    final card = _flashcards[_currentIndex];
    card.conocida = true;
    await DBService.instance.updateFlashcard(card);
    setState(() => _known++);
    _next();
  }

  Future<void> _onUnknown() async {
    final card = _flashcards[_currentIndex];
    card.conocida = false;
    await DBService.instance.updateFlashcard(card);
    setState(() => _unknown++);
    _next();
  }

  void _next() {
    if (_currentIndex < _flashcards.length - 1) {
      setState(() => _currentIndex++);
    } else {
      DBService.instance.updateDeckStats(widget.deck.id);
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.deck.title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          : _finished
          ? _buildFinished()
          : _buildStudy(),
    );
  }

  Widget _buildStudy() {
    final progress = (_currentIndex + 1) / _flashcards.length;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Progreso
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_currentIndex + 1} / ${_flashcards.length}',
                style: GoogleFonts.poppins(color: Colors.white54),
              ),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$_known',
                    style: GoogleFonts.poppins(color: Colors.green),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.cancel, color: Colors.red, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$_unknown',
                    style: GoogleFonts.poppins(color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF6C63FF),
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 40),
          FlashcardWidget(
            flashcard: _flashcards[_currentIndex],
            onKnown: _onKnown,
            onUnknown: _onUnknown,
          ),
          const SizedBox(height: 32),
          Text(
            'Toca la tarjeta para voltearla',
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildFinished() {
    final percentage = _flashcards.isEmpty
        ? 0
        : ((_known / _flashcards.length) * 100).round();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              percentage >= 70 ? '🎉' : '💪',
              style: const TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 24),
            Text(
              percentage >= 70 ? '¡Excelente!' : '¡Sigue practicando!',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '$percentage% de respuestas correctas',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStat('✅ Correctas', '$_known', Colors.green),
                const SizedBox(width: 24),
                _buildStat('❌ Incorrectas', '$_unknown', Colors.red),
              ],
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _currentIndex = 0;
                    _known = 0;
                    _unknown = 0;
                    _finished = false;
                    _flashcards.shuffle();
                  });
                },
                icon: const Icon(Icons.replay, color: Colors.white),
                label: Text(
                  'Estudiar de nuevo',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Volver al inicio',
                style: GoogleFonts.poppins(color: Colors.white54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            color: color,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: GoogleFonts.poppins(color: Colors.white54)),
      ],
    );
  }
}
