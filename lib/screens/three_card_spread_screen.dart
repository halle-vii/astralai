import 'dart:math';
import 'package:flutter/material.dart';
import '../data/tarot_cards.dart';
import '../models/tarot_card.dart';
import 'package:shimmer/shimmer.dart';
import 'package:twinkling_stars/twinkling_stars.dart';
//Firebase
import 'package:firebase_ai/firebase_ai.dart';

//Markdown
import 'package:markdown_widget/markdown_widget.dart';

//Google Fonts
import 'package:google_fonts/google_fonts.dart';

final model = FirebaseAI.vertexAI().generativeModel(
  model: 'gemini-2.5-flash', 

  
);


class ThreeCardSpreadScreen extends StatefulWidget {
  const ThreeCardSpreadScreen({super.key});

  @override
  State<ThreeCardSpreadScreen> createState() => _ThreeCardSpreadScreenState();
}


class _ThreeCardSpreadScreenState extends State<ThreeCardSpreadScreen> {
  final List<TarotCard> chosenCards = [];
  bool spreadRevealed = false;
  String userQuestion = "";
  bool questionAsked = false;

  // AI state
  String? aiReading;
  bool isReadingLoading = false;
  String? readingError;

  //Animation
    late List<bool> _visibleCards;
    bool _isPressed = false;
    final controller = TextEditingController();

  @override
  void initState() {
  super.initState();

  _visibleCards = List.filled(tarotCards.length, false);

  // Animate cards one by one
  for (int i = 0; i < tarotCards.length; i++) {
    Future.delayed(Duration(milliseconds: 200 * i), () {
      if (mounted) {
        setState(() {
          _visibleCards[i] = true;
        });
      }
    });
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1C2F),
      appBar: AppBar(
          backgroundColor: Colors.black,
          ),
      
      
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: questionAsked ? _buildSpreadArea() : _buildQuestionInput(),
        ),
      ),
    );
  }
  
Widget _buildQuestionInput() {
  return TwinklingStarsBackground(
    starCount: 115,           // number of stars
    includeBigStars: true,    // adds larger twinkling stars
    starColors: [
      Colors.white,
      const Color.fromARGB(255, 255, 228, 73),
      const Color.fromARGB(255, 170, 255, 252),
      const Color.fromARGB(255, 255, 190, 219),
    ],
    starShapes: [
      StarShape.star6,
      StarShape.diamond,
      StarShape.sparkle4,
    ],
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Shimmer.fromColors(
          baseColor: const Color(0xFFEBC21E),
          highlightColor: Color.fromARGB(255, 255, 249, 167),
          period: const Duration(seconds: 5),
          child: const Text(
            "AstralAI",
            style: TextStyle(
              fontFamily: 'Starlight',
              fontSize: 100,
            ),
          ),
        ),
        const Text(
          "Ask your question to the cards!",
          style: TextStyle(
            color: Color(0xFFEAEAB1),
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFEAEAB1)),
          decoration: InputDecoration(
            hintText: "e.g. What should I focus on this week?",
            filled: true,
            fillColor: Colors.black,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: const BorderSide(color: Colors.white, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.black, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEAEAB1), width: 1),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: () {
              final question = controller.text.trim();
              if (question.isNotEmpty) {
                setState(() {
                  userQuestion = question;
                  questionAsked = true;
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter a question first.")),
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              transform: Matrix4.identity()..scale(_isPressed ? 0.97 : 1.0),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
              decoration: BoxDecoration(
                color: Color(0xFFEBE5CF).withOpacity(_isPressed ? 0.6 : 1.0),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isPressed ? Color(0xFFFFB6) : Colors.white,
                  width: 2,
                ),
                boxShadow: _isPressed
                    ? []
                    : [
                        BoxShadow(
                            color: Colors.red.withOpacity(0.9),
                            blurRadius: 18,
                            spreadRadius: 2,
                            offset: const Offset(-5, 5)),
                        BoxShadow(
                            color: Colors.orange.withOpacity(0.7),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(-5, -5)),
                        BoxShadow(
                            color: Colors.yellow.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 5)),
                        BoxShadow(
                            color: Colors.green.withOpacity(0.7),
                            blurRadius: 14,
                            spreadRadius: 2,
                            offset: const Offset(5, -5)),
                        BoxShadow(
                            color: Colors.blue.withOpacity(0.7),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(5, 5)),
                        BoxShadow(
                            color: Colors.indigo.withOpacity(0.4),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(2, 5)),
                        BoxShadow(
                            color: Colors.purple.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(-2, 5)),
                      ],
              ),
              child: const Text(
                "Reveal the Cards",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
        
      ],
    ),
    
  );
}


 
  Widget _buildSpreadArea() {
    return spreadRevealed ? _buildSpreadResult() : _buildCardFan();
  }

  Widget _buildCardFan() {
  final int totalCards = tarotCards.length;
  final double centerX = 160;
  final double centerY = 250;
  final double radius = 130;

  return TwinklingStarsBackground(
    starCount: 90,
    includeBigStars: true,
    starColors: [
      Colors.white,
      const Color.fromARGB(255, 255, 228, 73),
      const Color.fromARGB(255, 170, 255, 252),
    ],
    starShapes: [
      StarShape.diamond,
      StarShape.sparkle4,
    ],
    child: Stack(
      children: [
        // 🔸 Golden Aura in the middle
        Positioned(
          left: centerX - 70,
          top: centerY - 50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Color.fromARGB(255, 255, 125, 39).withOpacity(0.8),
                  Color.fromARGB(255, 242, 197, 93).withOpacity(0.8),
                  Color.fromARGB(255, 255, 119, 0).withOpacity(0.8),
                ],
                stops: [0.0, 0.7, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color.fromARGB(255, 255, 191, 63).withOpacity(0.7),
                  blurRadius: 200,
                  spreadRadius: 180,
                ),
              ],
            ),
          ),
        ),

        // 🔹 The cards
        ...List.generate(totalCards, (i) {
          final double startAngle = -pi / 2;
          final double targetAngle = startAngle + (2 * pi / totalCards) * i;
          final double targetX = centerX + radius * cos(targetAngle);
          final double targetY = centerY + radius * sin(targetAngle);

          return TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(
              begin: Offset(centerX, centerY - radius),
              end: Offset(targetX, targetY),
            ),
            duration: Duration(milliseconds: 100 + i * 100),
            curve: Curves.slowMiddle,
            builder: (context, offset, child) {
              return Positioned(
                left: offset.dx,
                top: offset.dy,
                child: Transform.rotate(
                  angle: targetAngle + pi / 2,
                  child: GestureDetector(
                    onTap: chosenCards.contains(tarotCards[i])
                        ? null
                        : () => _chooseCard(tarotCards[i]),
                    child: AnimatedOpacity(
                      opacity: _visibleCards[i] ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: Opacity(
                        opacity:
                            chosenCards.contains(tarotCards[i]) ? 0.4 : 1.0,
                        child: Image.asset("assets/images/back.webp",
                            height: 100),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }),

        // 🔹 Shimmering bottom text
        Positioned(
          bottom: 180, // distance from the bottom
          left: 0,
          right: 0,
          child: Center(
            child: Shimmer.fromColors(
              baseColor: Color(0xFFEBE5CF),
              highlightColor: Color.fromARGB(255, 255, 249, 167),
              period: const Duration(seconds: 2),
              child: Text(
                "Pick a card, any card",
                style: TextStyle(
                  fontFamily: 'Starlight', // same font as "Reveal the Cards"
                  fontSize: 28
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

void _chooseCard(TarotCard card) {
  if (chosenCards.length >= 3) return;

  setState(() {
    // 1 in 3 chance to be reversed
    card.isReversed = Random().nextInt(3) == 0;
    chosenCards.add(card);
  });

  if (chosenCards.length == 3) {
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        spreadRevealed = true;
      });
      _generateAIReading();
    });
  }
}


  Future<void> _generateAIReading() async {
  if (isReadingLoading || chosenCards.length != 3) return;

  setState(() {
    isReadingLoading = true;
    readingError = null;
  });

  try {
    // Initialize the Gemini model via Firebase AI
    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
    );

    final cardSummaries = chosenCards.map((c) {
      return "${c.name} (${c.isReversed ? 'reversed' : 'upright'})";
    }).join(", ");

    final prompt = """
        You are a kind and mystical tarot reader.
        The querent asked: "$userQuestion".
        They drew: $cardSummaries.

        Provide a detailed tarot reading divided into Past, Present, and Future.
        Each part should have 2–5 warm, reflective sentences. Use appropriate header syntax.
        Don't use overly complex language.

        """;

    final response = await model.generateContent([Content.text(prompt)]);
    //final response = "";
    setState(() {
      aiReading = response.text?.trim();
      //aiReading = null;
    });
  } catch (e) {
    setState(() {
      readingError = "AI reading failed: $e";
    });
  } finally {
    setState(() {
      isReadingLoading = false;
    });
  }
}

  Widget _buildSpreadResult() {
  final sampleMarkdown = """
  # Tarot Reading Example

  ## Past
  - You have recently faced challenges that required patience.
  - Trust in yourself has grown stronger.
  - Lessons learned will guide future decisions.

  ## Present
  - Opportunities are appearing, pay attention to details.
  - A supportive person may enter your life.
  - Take time for self-reflection.

  ## Future
  - Exciting changes are on the horizon.
  - Your intuition will be key to success.
  - Embrace new experiences with confidence.

  **Remember:** Tarot is a guide, not a prediction set in stone.
  """;

  const labels = ["Past", "Present", "Future"];
  return SingleChildScrollView(
    child: Column(
      children: [
        const SizedBox(height: 16),
        Text(
          '"$userQuestion"',
          style: const TextStyle(
            fontStyle: FontStyle.italic,
            color: Color.fromARGB(255, 255, 225, 0),
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (i) {
            final card = chosenCards[i];
            return Column(
              children: [
                Text(labels[i],
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 150, 197, 201),)),
                const SizedBox(height: 8),
                Transform.rotate(
                  angle: card.isReversed ? pi : 0,
                  child: Image.asset(card.imagePath, height: 150),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 100,
                  child: Text(
                    card.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Color.fromARGB(255, 255, 234, 195),fontWeight: FontWeight.bold,),
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: 100,
                  child: Text(
                    card.isReversed ? card.reversedMeaning : card.meaning,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Color.fromARGB(255, 198, 201, 122),fontStyle: FontStyle.italic,),
                  ),
                ),
              ],
            );
          }),
        ),
        const SizedBox(height: 20),

        if (isReadingLoading) ...[
          const CircularProgressIndicator(),
          const SizedBox(height: 8),
          const Text("Consulting the stars..."),
        ] else if (readingError != null) ...[
          Text(readingError!, style: const TextStyle(color: Colors.red)),
        //] else if (aiReading != null) ...[
        ] else ...[
          // Markdown container with proper sizing
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
              BoxShadow(color: Colors.red.withOpacity(0.9), blurRadius: 18, spreadRadius: 15),
              BoxShadow(color: Colors.orange.withOpacity(0.7), blurRadius: 10, spreadRadius: 12),
              //BoxShadow(color: Colors.yellow.withOpacity(0.3), blurRadius: 5, spreadRadius: 1, offset: const Offset(-15, -20)),
              BoxShadow(color: Colors.green.withOpacity(0.7), blurRadius: 7, spreadRadius: 7),
              BoxShadow(color: Colors.blue.withOpacity(0.7), blurRadius: 8, spreadRadius: 2),
              //BoxShadow(color: Colors.indigo.withOpacity(0.4), blurRadius: 10, spreadRadius: 2, offset: const Offset(2, 5)),
              BoxShadow(color: const Color.fromARGB(255, 71, 1, 96).withOpacity(0.5), blurRadius: 10, spreadRadius: 1),
            ],

            ),
            
            child: MarkdownBlock(
              data: aiReading ?? sampleMarkdown, // your markdown text
            ),
          ),
          
        ],

        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 13, 0, 156),
            foregroundColor: Colors.white,
          ),
          onPressed: _resetSpread,
          child: const Text("Shuffle & Draw Again"),
        ),
      ],
    ),
  );
}


  void _resetSpread() {
    setState(() {
      chosenCards.clear();
      spreadRevealed = false;
      aiReading = null;
      readingError = null;
      isReadingLoading = false;
      questionAsked = false;
      userQuestion = "";
      controller.clear();
    });
  }

}
