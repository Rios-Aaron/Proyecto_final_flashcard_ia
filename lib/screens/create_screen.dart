import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ai_service.dart';
import '../services/db_service.dart';
import '../models/flashcard.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _topicController = TextEditingController();
  final _titleController = TextEditingController();

  int _cantidad = 10;
  bool _isLoading = false;
  String _loadingMessage = '';

  final List<String> _mensajes = [
    'Consultando a la IA...',
    'Generando preguntas...',
    'Creando respuestas...',
    'Casi listo...',
  ];

  int _mensajeIndex = 0;

  @override
  void dispose() {
    _topicController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _generateFlashcards() async {
    print("BOTÓN PRESIONADO");

    if (_topicController.text.trim().isEmpty ||
        _titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingMessage = _mensajes[0];
      _mensajeIndex = 0;
    });

    final timer = Stream.periodic(const Duration(seconds: 2), (i) => i).listen((
      i,
    ) {
      if (mounted && _isLoading) {
        setState(() {
          _mensajeIndex = (i + 1) % _mensajes.length;
          _loadingMessage = _mensajes[_mensajeIndex];
        });
      }
    });

    try {
      print("LLAMANDO A GEMINI...");

      final aiService = AIService();

      final cards = await aiService.generateFlashcards(
        _topicController.text.trim(),
        _cantidad,
      );

      print("RESPUESTA GEMINI:");
      print(cards);

      final deckId = DateTime.now().millisecondsSinceEpoch.toString();

      final deck = Deck(
        id: deckId,
        title: _titleController.text.trim(),
        topic: _topicController.text.trim(),
        createdAt: DateTime.now(),
        totalCards: cards.length,
      );

      await DBService.instance.insertDeck(deck);

      for (final card in cards) {
        await DBService.instance.insertFlashcard(
          Flashcard(
            deckId: deckId,
            question: card['question'] ?? '',
            answer: card['answer'] ?? '',
          ),
        );
      }

      timer.cancel();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡${cards.length} flashcards creadas exitosamente!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      timer.cancel();

      print("ERROR REAL EN CREATE_SCREEN:");
      print(e);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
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
          'Nuevo Mazo',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading ? _buildLoading() : _buildForm(),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF6C63FF)),
          const SizedBox(height: 32),
          Text(
            _loadingMessage,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 16),
          Text(
            'Generando $_cantidad flashcards con IA',
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¿Qué quieres estudiar?',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'La IA generará flashcards automáticamente',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 32),

          _buildLabel('Título del mazo'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _titleController,
            hint: 'Ej: Biología Celular',
            icon: Icons.folder_outlined,
          ),

          const SizedBox(height: 24),

          _buildLabel('Tema a estudiar'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _topicController,
            hint: 'Ej: La mitosis y sus fases',
            icon: Icons.psychology_outlined,
            maxLines: 3,
          ),

          const SizedBox(height: 24),

          _buildLabel('Cantidad de flashcards: $_cantidad'),
          Slider(
            value: _cantidad.toDouble(),
            min: 5,
            max: 20,
            divisions: 3,
            activeColor: const Color(0xFF6C63FF),
            inactiveColor: Colors.white24,
            label: '$_cantidad',
            onChanged: (value) {
              setState(() {
                _cantidad = value.toInt();
              });
            },
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('5', style: GoogleFonts.poppins(color: Colors.white38)),
              Text('10', style: GoogleFonts.poppins(color: Colors.white38)),
              Text('15', style: GoogleFonts.poppins(color: Colors.white38)),
              Text('20', style: GoogleFonts.poppins(color: Colors.white38)),
            ],
          ),

          const SizedBox(height: 40),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _generateFlashcards,
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: Text(
                'Generar con IA',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                disabledBackgroundColor: Colors.grey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: Colors.white70,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
        filled: true,
        fillColor: const Color(0xFF1E1E3A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
        ),
      ),
    );
  }
}
