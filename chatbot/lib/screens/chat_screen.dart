import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart'; // Fixed import path

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<chatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  bool isTyping = false; // New: To show a typing indicator

  void addMessage(String text, bool isUser) {
    setState(() {
      messages.add(chatMessage(
        text: text,
        isUserMessage: isUser,
        timestamp: DateTime.now(),
      ));
    });
    // With reverse: true, we scroll to 0.0 to go to the "bottom"
    scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> handleSend(String text) async {
    if (text.trim().isEmpty) return;

    addMessage(text, true); // User message

    setState(() {
      isTyping = true;
    });

    try {
      final aiResponse = await GeminiService.sendMessage(text);
      addMessage(aiResponse, false); // Real response
    } catch (e) {
      addMessage('❌ Error: Could not connect to Gemini.', false);
    } finally {
      setState(() {
        isTyping = false;
      });
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Column(
          children: [
            const Text('Gemini AI', style: TextStyle(fontWeight: FontWeight.bold)),
            if (isTyping)
              Text('Typing...',
                  style: TextStyle(fontSize: 12, color: colorScheme.primary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => messages.clear()),
          ),
        ],
        backgroundColor: colorScheme.surface.withOpacity(0.9),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          // Subtle background gradient
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              colorScheme.primaryContainer.withOpacity(0.1),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? _buildEmptyState(colorScheme)
                  : ListView.builder(
                controller: scrollController,
                reverse: true, // Newest messages at the bottom
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  // Reverse index because the list is reversed
                  final message = messages[messages.length - 1 - index];
                  return MessageBubble(message: message);
                },
              ),
            ),

            // The Input Area
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: InputBar(onSendMessage: handleSend),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 80, color: colorScheme.primary.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text(
            'How can I help you today?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}