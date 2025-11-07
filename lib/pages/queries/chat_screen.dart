import 'package:flutter/material.dart';
import 'package:gobuddy/utils/my_colors.dart';

class ChatScreen extends StatefulWidget {
  final String contactName;
  final String phoneNumber;

  const ChatScreen({
    Key? key,
    required this.contactName,
    required this.phoneNumber,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final List<ChatMessage> _messages = [];

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      setState(() {
        _messages.add(
          ChatMessage(
            text: _messageController.text.trim(),
            timestamp: DateTime.now(),
            isSentByMe: true,
          ),
        );
        _messageController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Custom App Bar
          _buildAppBar(size, padding),

          // Messages Area
          Expanded(
            child: _messages.isEmpty
                ? const SizedBox.shrink()
                : ListView.builder(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.04,
                vertical: size.height * 0.01,
              ),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: _messages[index]);
              },
            ),
          ),

          // Message Input Area
          _buildMessageInput(size, padding),
        ],
      ),
    );
  }

  Widget _buildAppBar(Size size, EdgeInsets padding) {
    return Container(
      width: size.width,
      padding: EdgeInsets.only(
        top: padding.top,
        left: size.width * 0.02,
        right: size.width * 0.04,
        bottom: size.height * 0.015,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE0E0E0),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back Button
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),

          SizedBox(width: size.width * 0.03),

          // Contact Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.contactName,
                  style: TextStyle(
                    fontSize: size.width * 0.05,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: size.height * 0.002),
                Text(
                  widget.phoneNumber,
                  style: TextStyle(
                    fontSize: size.width * 0.038,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Call Button
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: MyColors.lightGreen2,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.call,
              color: MyColors.appThemeLight,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(Size size, EdgeInsets padding) {
    return Container(
      width: size.width,
      padding: EdgeInsets.only(
        left: size.width * 0.04,
        right: size.width * 0.04,
        top: size.height * 0.015,
        bottom: padding.bottom + size.height * 0.015,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        children: [
          // Message Input Field
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.001,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: const Color(0xFFE0E0E0),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _messageFocusNode,
                decoration: InputDecoration(
                  hintText: 'Type here',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: size.width * 0.04,
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: size.height * 0.015,
                  ),
                ),
                style: TextStyle(
                  fontSize: size.width * 0.04,
                  color: Colors.black87,
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),

          SizedBox(width: size.width * 0.03),

          // Send Button
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: size.width * 0.14,
              height: size.width * 0.14,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.send,
                color: Colors.grey[600],
                size: size.width * 0.06,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Chat Message Model
class ChatMessage {
  final String text;
  final DateTime timestamp;
  final bool isSentByMe;

  ChatMessage({
    required this.text,
    required this.timestamp,
    required this.isSentByMe,
  });
}

// Chat Bubble Widget
class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({
    Key? key,
    required this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Align(
      alignment:
      message.isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: size.height * 0.005),
        padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.04,
          vertical: size.height * 0.012,
        ),
        constraints: BoxConstraints(
          maxWidth: size.width * 0.7,
        ),
        decoration: BoxDecoration(
          color: message.isSentByMe
              ? const Color(0xFF4CAF50)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: message.isSentByMe ? Colors.white : Colors.black87,
            fontSize: size.width * 0.04,
          ),
        ),
      ),
    );
  }
}