import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../models/chat_model.dart';

import 'home_screen.dart';
import 'schedule_screen.dart';
import 'announcement_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  final int _selectedIndex = 3;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).loadRooms();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _checkIsGroup(dynamic type) {
    if (type == null) return false;
    final typeStr = type.toString().toUpperCase();
    return typeStr == 'GROUP_COURSE' || typeStr.contains('GROUP');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text(
                  'Chat',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withOpacity(0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                    decoration: const InputDecoration(
                      hintText: 'Search chats...',
                      hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Consumer<ChatProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
                    }

                    final filteredRooms = provider.rooms.where((room) {
                      return room.name.toLowerCase().contains(_searchQuery) ||
                          (room.lastMessage?.toLowerCase().contains(_searchQuery) ?? false);
                    }).toList();

                    if (filteredRooms.isEmpty) {
                      return const Center(
                        child: Text(
                          'No chats available',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        ),
                      );
                    }

                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: filteredRooms.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final room = filteredRooms[index];
                        return _buildChatItem(room);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildChatItem(ChatRoomModel room) {
    final isGroup = _checkIsGroup(room.type);
    final hasUnread = room.unreadCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 3),
            color: const Color(0xFF0F172A).withOpacity(0.03),
          )
        ],
      ),
      child: InkWell(
        onTap: () async {
          Provider.of<ChatProvider>(context, listen: false).clearMessages();

          await Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, __, ___) => ChatRoomScreen(room: room),
            ),
          );

          if (!mounted) return;
          Provider.of<ChatProvider>(context, listen: false).loadRooms();
        },
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isGroup ? const Color(0xFFEBF3FF) : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isGroup ? Icons.groups_rounded : Icons.person_rounded,
                  color: isGroup ? const Color(0xFF0052D4) : const Color(0xFF64748B),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      room.lastMessage ?? 'No messages yet',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                        color: hasUnread ? const Color(0xFF334155) : const Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (room.lastMessageAt != null)
                    Text(
                      _formatTime(room.lastMessageAt!),
                      style: TextStyle(
                        fontSize: 11,
                        color: hasUnread ? const Color(0xFF0052D4) : const Color(0xFF94A3B8),
                        fontWeight: hasUnread ? FontWeight.bold : FontWeight.w400,
                      ),
                    ),
                  const SizedBox(height: 6),
                  if (hasUnread)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0052D4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        room.unreadCount > 99 ? '99+' : '${room.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final icons = [
      Icons.home_rounded,
      Icons.calendar_month_rounded,
      Icons.qr_code_scanner_rounded,
      Icons.chat_bubble_outline_rounded,
      Icons.campaign_rounded
    ];

    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final selected = _selectedIndex == index;
          return InkWell(
            onTap: () {
              if (index == 0) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, __, ___) => const HomeScreen(),
                  ),
                );
              } else if (index == 1) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, __, ___) => const ScheduleScreen(),
                  ),
                );
              } else if (index == 4) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, __, ___) => const AnnouncementScreen(),
                  ),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: selected
                  ? BoxDecoration(
                color: const Color(0xFFEBF3FF),
                borderRadius: BorderRadius.circular(16),
              )
                  : null,
              child: index == 3
                  ? _buildChatNavIcon(icons[index], selected)
                  : Icon(
                icons[index],
                color: selected ? const Color(0xFF0052D4) : const Color(0xFF94A3B8),
                size: 24,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildChatNavIcon(IconData icon, bool selected) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, _) {
        final totalUnread = chatProvider.rooms.fold<int>(
          0,
              (sum, room) => sum + room.unreadCount,
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              color: selected ? const Color(0xFF0052D4) : const Color(0xFF94A3B8),
              size: 24,
            ),
            if (totalUnread > 0)
              Positioned(
                right: -6,
                top: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      totalUnread > 99 ? '99+' : '$totalUnread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String _formatTime(String dateTimeStr) {
    try {
      final dt = DateTime.parse(dateTimeStr).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final messageDate = DateTime(dt.year, dt.month, dt.day);

      if (messageDate == today) {
        return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      } else if (now.difference(dt).inDays < 7) {
        return DateFormat('EEEE', 'en_US').format(dt);
      } else {
        return DateFormat('d MMM', 'en_US').format(dt);
      }
    } catch (_) {
      return '';
    }
  }
}

class ChatRoomScreen extends StatefulWidget {
  final ChatRoomModel room;
  const ChatRoomScreen({Key? key, required this.room}) : super(key: key);

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _unreadBannerKey = GlobalKey();

  late final int _initialUnreadCount;
  int? _firstUnreadIndex;
  bool _hasPerformedInitialScroll = false;
  ChatMessageModel? _editingMessage;

  @override
  void initState() {
    super.initState();
    _initialUnreadCount = widget.room.unreadCount;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      final currentUserId = Provider.of<AuthProvider>(context, listen: false).user?.id;

      await chatProvider.loadMessages(widget.room.id);
      if (!mounted) return;

      setState(() {
        _firstUnreadIndex = _findFirstUnreadIndex(chatProvider.messages, currentUserId);
      });

      _performInitialScroll(chatProvider.messages.length);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int? _findFirstUnreadIndex(List messages, int? currentUserId) {
    if (_initialUnreadCount <= 0 || messages.isEmpty) return null;

    int remaining = _initialUnreadCount;
    for (int i = messages.length - 1; i >= 0; i--) {
      if (messages[i].senderId != currentUserId) {
        remaining--;
        if (remaining == 0) {
          return i;
        }
      }
    }
    return 0;
  }

  void _performInitialScroll(int totalMessages) {
    if (_hasPerformedInitialScroll || totalMessages == 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      if (_firstUnreadIndex != null) {
        final maxExtent = _scrollController.position.maxScrollExtent;
        final estimatedOffset = (_firstUnreadIndex! / totalMessages) * maxExtent;
        _scrollController.jumpTo(estimatedOffset.clamp(0.0, maxExtent));

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final targetContext = _unreadBannerKey.currentContext;
          if (targetContext != null) {
            Scrollable.ensureVisible(
              targetContext,
              alignment: 0.08,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
            );
          }
          _hasPerformedInitialScroll = true;
        });
      } else {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _scrollController.hasClients) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          }
          _hasPerformedInitialScroll = true;
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    final provider = Provider.of<ChatProvider>(context, listen: false);

    if (content.isEmpty || provider.isSending) return;

    if (_editingMessage != null) {
      final targetId = _editingMessage!.id;
      setState(() => _editingMessage = null);
      _messageController.clear();
      await provider.editMessage(targetId, content);
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.user?.id ?? 0;
    final currentUserName = authProvider.user?.fullName ?? 'Me';

    _messageController.clear();

    if (_firstUnreadIndex != null) {
      setState(() => _firstUnreadIndex = null);
    }

    final success = await provider.sendMessage(
      widget.room.id,
      content,
      currentUserId: currentUserId,
      currentUserName: currentUserName,
    );

    if (success) {
      _scrollToBottom();
    }
  }

  bool _checkIsGroup(dynamic type) {
    if (type == null) return false;
    final typeStr = type.toString().toUpperCase();
    return typeStr == 'GROUP_COURSE' || typeStr.contains('GROUP');
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.user?.id;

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
        title: Consumer<ChatProvider>(
          builder: (context, provider, _) {
            final activeRoom = provider.rooms.firstWhere(
                  (r) => r.id == widget.room.id,
              orElse: () => widget.room,
            );

            final isGroup = _checkIsGroup(activeRoom.type);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  activeRoom.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isGroup) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${activeRoom.memberCount} members',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF0052D4)));
                }

                if (provider.messages.isEmpty) {
                  return const Center(
                    child: Text('No messages yet', style: TextStyle(color: Color(0xFF64748B))),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.messages.length,
                  itemBuilder: (context, index) {
                    final msg = provider.messages[index];
                    final isMe = msg.senderId == currentUserId;
                    final isFirstUnread = _firstUnreadIndex == index;

                    bool showDateHeader = false;
                    String dateHeaderStr = '';

                    if (index == 0) {
                      showDateHeader = true;
                      dateHeaderStr = _formatDateHeader(msg.createdAt);
                    } else {
                      final prevMsg = provider.messages[index - 1];
                      final prevDate = DateTime.tryParse(prevMsg.createdAt)?.toLocal();
                      final currDate = DateTime.tryParse(msg.createdAt)?.toLocal();

                      if (prevDate != null && currDate != null) {
                        final pDateOnly = DateTime(prevDate.year, prevDate.month, prevDate.day);
                        final cDateOnly = DateTime(currDate.year, currDate.month, currDate.day);
                        if (pDateOnly != cDateOnly) {
                          showDateHeader = true;
                          dateHeaderStr = _formatDateHeader(msg.createdAt);
                        }
                      }
                    }

                    return Column(
                      key: isFirstUnread ? _unreadBannerKey : null,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showDateHeader && dateHeaderStr.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                dateHeaderStr,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (isFirstUnread) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF3FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '$_initialUnreadCount Unread Message${_initialUnreadCount > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0052D4),
                                ),
                              ),
                            ),
                          ),
                        ],
                        _buildMessageBubble(msg, isMe),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          if (_editingMessage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFFEBF3FF),
              child: Row(
                children: [
                  const Icon(Icons.edit_rounded, size: 16, color: Color(0xFF0052D4)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Editing: ${_editingMessage!.content}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF0052D4),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _editingMessage = null;
                      _messageController.clear();
                    }),
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                )
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Consumer<ChatProvider>(
                  builder: (context, provider, _) => GestureDetector(
                    onTap: provider.isSending ? null : _sendMessage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: provider.isSending ? const Color(0xFF94A3B8) : const Color(0xFF0052D4),
                        shape: BoxShape.circle,
                      ),
                      child: provider.isSending
                          ? const Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                      )
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMessageOptions(ChatMessageModel msg, bool isMe) {
    if (!isMe || msg.isDeleted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: Color(0xFF0052D4)),
              title: const Text('Edit Message', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _editingMessage = msg;
                  _messageController.text = msg.content;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF3B30)),
              title: const Text('Unsend', style: TextStyle(color: Color(0xFFFF3B30), fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.pop(ctx);
                await Provider.of<ChatProvider>(context, listen: false).unsendMessage(msg.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  msg.senderName,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                ),
              ),
            GestureDetector(
              onLongPress: () => _showMessageOptions(msg, isMe),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                decoration: BoxDecoration(
                  color: msg.isDeleted
                      ? (isMe ? const Color(0xFF0052D4).withOpacity(0.65) : const Color(0xFFE2E8F0))
                      : (isMe ? const Color(0xFF0052D4) : Colors.white),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                    bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (msg.isDeleted) ...[
                      Icon(
                        Icons.block_rounded,
                        size: 14,
                        color: isMe ? Colors.white70 : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        msg.isDeleted ? 'This message was deleted' : msg.content,
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: msg.isDeleted ? FontStyle.italic : FontStyle.normal,
                          color: msg.isDeleted
                              ? (isMe ? Colors.white70 : const Color(0xFF64748B))
                              : (isMe ? Colors.white : const Color(0xFF0F172A)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (msg.isEdited && !msg.isDeleted) ...[
                    const Text(
                      'Edited',
                      style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                    ),
                    const Text(
                      ' • ',
                      style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                  ],
                  Text(
                    _formatTime(msg.createdAt),
                    style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String dateTimeStr) {
    try {
      final dt = DateTime.parse(dateTimeStr).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  String _formatDateHeader(String dateTimeStr) {
    try {
      final dt = DateTime.parse(dateTimeStr).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final messageDate = DateTime(dt.year, dt.month, dt.day);

      if (messageDate == today) {
        return 'Today';
      } else if (messageDate == yesterday) {
        return 'Yesterday';
      } else if (messageDate.year == now.year) {
        return DateFormat('d MMM', 'en_US').format(dt);
      } else {
        return DateFormat('d MMM yyyy', 'en_US').format(dt);
      }
    } catch (_) {
      return '';
    }
  }
}