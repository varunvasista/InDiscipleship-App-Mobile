import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/repositories/family_chat_repository.dart';
import '../../providers/family_chat_providers.dart';
import 'special_session_request_screen.dart';
import '../../../profile/providers/profile_providers.dart';
import '../../../../common/widgets/app_bottom_navigation.dart';

class FamilyChatScreen extends ConsumerStatefulWidget {
  final String familyId;
  final String? familyName;
  final bool showBottomNavigation;
  final bool showAppBar;

  const FamilyChatScreen({
    super.key,
    required this.familyId,
    this.familyName,
    this.showBottomNavigation = false,
    this.showAppBar = true,
  });

  @override
  ConsumerState<FamilyChatScreen> createState() => _FamilyChatScreenState();
}

class _FamilyChatScreenState extends ConsumerState<FamilyChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final user = ref.read(userProfileStreamProvider).value;
    if (user == null) return;

    setState(() {
      _isSending = true;
    });

    try {
      final repo = ref.read(familyChatRepositoryProvider);
      await repo.sendMessage(
        familyId: widget.familyId,
        currentUser: user,
        text: text,
        type: MessageType.text,
      );
      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _showClearChatConfirmationDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Chat?'),
        content: const Text(
          'This will remove the chat history from your device. Other participants will still be able to see the conversation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear Chat'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final user = ref.read(userProfileStreamProvider).value;
      if (user == null) return;
      try {
        final repo = ref.read(familyChatRepositoryProvider);
        await repo.clearChat(chatId: widget.familyId, uid: user.uid);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to clear chat: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messagesAsync = ref.watch(familyMessagesProvider(widget.familyId));
    final currentUser = ref.watch(userProfileStreamProvider).value;

    return Scaffold(
      bottomNavigationBar: widget.showBottomNavigation
          ? const AppBottomNavigation(currentIndex: 3)
          : null,
      appBar: widget.showAppBar
          ? AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.familyName ?? 'Family Chat',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (currentUser?.role == 'mentor')
                    Text(
                      'Elijah Family Chat',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              backgroundColor: theme.colorScheme.surface,
              elevation: 1,
              actions: [
                if (currentUser?.role != 'mentor' &&
                    currentUser?.elijahFamilyId == widget.familyId)
                  IconButton(
                    tooltip: 'Request a special session',
                    icon: const Icon(Icons.event_available_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SpecialSessionRequestScreen(
                          familyId: widget.familyId,
                          familyName: widget.familyName ?? 'Family',
                        ),
                      ),
                    ),
                  ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'clear_chat') {
                      _showClearChatConfirmationDialog();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'clear_chat',
                      child: Text('Clear Chat'),
                    ),
                  ],
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messagesAsync.when(
                data: (messages) {
                  if (messages.isEmpty) {
                    return const Center(
                        child: Text('Say hi to start the conversation!'));
                  }

                  // Auto scroll to bottom when new messages arrive (basic implementation)
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController
                          .jumpTo(_scrollController.position.maxScrollExtent);
                    }
                  });

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];

                      final showDateHeader = index == 0 ||
                          !_isSameDay(
                            messages[index - 1].createdAt,
                            message.createdAt,
                          );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showDateHeader)
                            _buildDateHeader(context, message.createdAt),
                          _buildMessageBubble(
                            context,
                            message,
                            currentUser?.uid,
                          ),
                        ],
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ),
            _buildMessageInput(context),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  Widget _buildDateHeader(BuildContext context, DateTime date) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    String dateLabel;

    if (_isSameDay(date, now)) {
      dateLabel = 'Today';
    } else if (_isSameDay(
      date,
      now.subtract(const Duration(days: 1)),
    )) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('MMMM d, yyyy').format(date);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            dateLabel,
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
      BuildContext context, ChatMessageModel message, String? currentUserId) {
    if (message.messageType == MessageType.system || message.isAnnouncement) {
      return _buildSystemMessage(context, message);
    }

    final isMe = message.senderId == currentUserId;
    final isMentor = message.senderRole == 'mentor';

    // Determine if the current app user is a mentor to allow pinning
    final currentUserData = ref.read(userProfileStreamProvider).value;
    final isCurrentUserMentor = currentUserData?.role == 'mentor';
    final theme = Theme.of(context);

    Color bubbleColor;
    Color textColor;

    if (isMe) {
      bubbleColor = isMentor
          ? const Color(0xFFFACC15)
          : theme.colorScheme.primary; // Yellow if mentor, Primary if disciple
      textColor = isMentor ? Colors.black : theme.colorScheme.onPrimary;
    } else {
      bubbleColor = isMentor
          ? const Color(0xFFFEF08A)
          : theme.colorScheme
              .surfaceContainerHighest; // Light yellow for other mentor, grey for other disciple
      textColor = isMentor ? Colors.black87 : theme.colorScheme.onSurface;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!isMe)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 4),
              child: Text(
                isMentor
                    ? '${message.senderName} (Mentor)'
                    : message.senderName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isMentor ? FontWeight.bold : FontWeight.normal,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          GestureDetector(
            onLongPress: message.deleted
                ? null
                : () => _showMessageOptions(
                      context,
                      message,
                      currentUserId,
                      isCurrentUserMentor,
                    ),
            child: Container(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                border: message.pinned
                    ? Border.all(color: theme.colorScheme.primary, width: 2)
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.pinned)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.push_pin,
                              size: 12,
                              color: textColor.withValues(alpha: 0.7)),
                          const SizedBox(width: 4),
                          Text(
                            'Pinned',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: textColor.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    message.deleted
                        ? 'This message was deleted.'
                        : message.message,
                    style: TextStyle(
                      color: message.deleted
                          ? textColor.withValues(alpha: 0.6)
                          : textColor,
                      fontStyle:
                          message.deleted ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.jm().format(message.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: textColor.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessageOptions(
    BuildContext context,
    ChatMessageModel message,
    String? currentUserId,
    bool isCurrentUserMentor,
  ) {
    bool canDelete = false;
    if (message.senderId == currentUserId) {
      canDelete = true;
    } else if (isCurrentUserMentor) {
      if (message.messageType == MessageType.system ||
          message.messageType == MessageType.announcement) {
        canDelete = true;
      }
    }

    if (!canDelete && !isCurrentUserMentor) return;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCurrentUserMentor &&
                  !message.isAnnouncement &&
                  message.messageType != MessageType.system)
                ListTile(
                  leading: Icon(message.pinned
                      ? Icons.push_pin_outlined
                      : Icons.push_pin),
                  title: Text(message.pinned ? 'Unpin Message' : 'Pin Message'),
                  onTap: () {
                    Navigator.pop(context);
                    _togglePinMessage(message);
                  },
                ),
              if (canDelete)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Delete Message',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteMessage(message);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteMessage(ChatMessageModel message) async {
    final user = ref.read(userProfileStreamProvider).value;
    if (user == null) return;
    try {
      final repo = ref.read(familyChatRepositoryProvider);
      await repo.softDeleteMessage(widget.familyId, message.messageId, user);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete message: $e')),
        );
      }
    }
  }

  Future<void> _togglePinMessage(ChatMessageModel message) async {
    final user = ref.read(userProfileStreamProvider).value;
    if (user == null) return;
    try {
      final repo = ref.read(familyChatRepositoryProvider);
      await repo.togglePinMessage(
          widget.familyId, message.messageId, user, !message.pinned);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pin/unpin message: $e')),
        );
      }
    }
  }

  Widget _buildSystemMessage(BuildContext context, ChatMessageModel message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            message.message,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              minLines: 1,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
