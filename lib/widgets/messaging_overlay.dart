import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../services/user_api.dart';
import '../services/auth_utils.dart';
import '../services/messaging_service.dart';
import '../models/chat_message.dart';
// Removed unused import to resolve lint warning

class MessagingOverlay extends StatefulWidget {
  final Widget child;
  const MessagingOverlay({super.key, required this.child});

  @override
  State<MessagingOverlay> createState() => _MessagingOverlayState();
}

class _MessagingOverlayState extends State<MessagingOverlay> {
  bool _isPanelOpen = false;
  int? _selectedUserId;
  String? _selectedUserName;
  bool _selectedUserIsSafe = false;
  int _totalUnreadCount = 0; // Total unread messages across all chats
  bool _isLoggedIn = false;
  final Map<int, int> _unreadCounts = {}; // Unread count per user
  final Map<int, ChatMessage?> _lastMessages = {}; // Last message per user
  final Map<int, String> _userNames = {}; // Sender names for notifications
  final _userApi = UserApi();
  StreamSubscription<ChatMessage>? _globalMessageSubscription;
  ChatMessage? _notificationMessage;
  bool _notificationVisible = false;
  Timer? _notificationTimer;

  void updateUserLastMessage(int userId, ChatMessage message) {
    setState(() {
      _lastMessages[userId] = message;
    });
  }

  void _showNotification(ChatMessage message) {
    _notificationTimer?.cancel();
    _notificationTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _notificationVisible = false;
        });
      }
    });

    setState(() {
      _notificationMessage = message;
      _notificationVisible = true;
    });
  }

  void _hideNotification() {
    _notificationTimer?.cancel();
    setState(() {
      _notificationVisible = false;
    });
  }

  void incrementUnreadCount(int userId, [int delta = 1]) {
    setState(() {
      _unreadCounts[userId] = (_unreadCounts[userId] ?? 0) + delta;
      _updateTotalUnreadCount();
    });
  }

  void _resetAllUnreadCounts() {
    setState(() {
      _unreadCounts.clear();
      _totalUnreadCount = 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _loadUserNames() async {
    try {
      final users = await _userApi.getUsers();
      if (!mounted) return;
      setState(() {
        for (final user in users) {
          _userNames[user.id] = user.name;
        }
      });
    } catch (_) {
      // Ignore failures; names are optional for notifications.
    }
  }

  Future<void> _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (mounted) {
      final loggedIn = token != null && token.isNotEmpty;
      if (loggedIn && !_isLoggedIn) {
        // Just logged in, start messaging service
        MessagingService.instance.start();

        // Load sender names for notifications
        _loadUserNames();

        // Listen to all incoming messages for unread count updates
        _globalMessageSubscription = MessagingService.instance.messages.listen((
          message,
        ) {
          if (mounted && !message.isMe) {
            final senderId = message.senderId;
            final showNotification =
                !_isPanelOpen || _selectedUserId != senderId;

            setState(() {
              _unreadCounts[senderId] = (_unreadCounts[senderId] ?? 0) + 1;
              _lastMessages[senderId] = message;
              _updateTotalUnreadCount();
            });

            if (showNotification) {
              _showNotification(message);
            }
          }
        });
      } else if (!loggedIn && _isLoggedIn) {
        // Logged out, stop messaging service and clear subscriptions
        MessagingService.instance.stop();
        _globalMessageSubscription?.cancel();
        _globalMessageSubscription = null;
        _resetAllUnreadCounts();
        setState(() {
          _lastMessages.clear();
        });
      }

      setState(() {
        _isLoggedIn = loggedIn;
      });
    }
    // Periodically check auth status in case of login/logout
    Future.delayed(const Duration(seconds: 2), _checkAuthStatus);
  }

  void _updateTotalUnreadCount() {
    _totalUnreadCount = _unreadCounts.values.fold(
      0,
      (sum, count) => sum + count,
    );
  }

  void _markChatAsRead(int userId) {
    if (_unreadCounts.containsKey(userId)) {
      setState(() {
        _unreadCounts[userId] = 0;
        _updateTotalUnreadCount();
      });
    }
  }

  @override
  void dispose() {
    _globalMessageSubscription?.cancel();
    _notificationTimer?.cancel();
    super.dispose();
  }

  void _togglePanel() {
    setState(() {
      _isPanelOpen = !_isPanelOpen;
      if (_isPanelOpen) {
        // Clear all unread counts when opening the panel
        _resetAllUnreadCounts();
        _notificationVisible = false;
      }
      if (!_isPanelOpen) {
        _selectedUserId = null;
        _selectedUserName = null;
        _selectedUserIsSafe = false;
      }
    });
  }

  void _openChat(int userId, String userName, bool isSafe) {
    // Mark this user's messages as read
    _markChatAsRead(userId);

    setState(() {
      _selectedUserId = userId;
      _selectedUserName = userName;
      _selectedUserIsSafe = isSafe;
    });
  }

  void _backToList() {
    setState(() {
      _selectedUserId = null;
      _selectedUserName = null;
      _selectedUserIsSafe = false;
    });
  }

  Widget _buildFabIcon(bool isOpen) {
    if (isOpen) {
      return const Icon(Icons.close_rounded, color: Colors.white, size: 42);
    }
    return Image.asset(
      'assets/img/communication_logo.png',
      width: 70,
      height: 70,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.message_rounded, color: Colors.white, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) return widget.child;

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Material(
      child: Stack(
        children: [
          widget.child,
          // Floating Messaging Icon and Panel
          Positioned(
            right: 20,
            bottom: 20 + bottomInset, // Adjust for keyboard
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_notificationVisible && _notificationMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: _hideNotification,
                      child: Container(
                        width: 360,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E2F4B),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4AF277),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _userNames[_notificationMessage!
                                                .senderId] !=
                                            null
                                        ? '${_userNames[_notificationMessage!.senderId]} sent a message'
                                        : 'New message received',
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _notificationMessage!.content.isNotEmpty
                                        ? _notificationMessage!.content
                                        : 'You have a new message.',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.manrope(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.white54,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                // Expandable Panel
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: _isPanelOpen ? 380 : 0,
                  height: _isPanelOpen ? 520 : 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 30,
                        spreadRadius: 2,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: _isPanelOpen
                        ? (_selectedUserId == null
                              ? _UserListPanel(
                                  onClose: _togglePanel,
                                  onSelectUser: _openChat,
                                )
                              : _ChatRoomPanel(
                                  userId: _selectedUserId!,
                                  userName: _selectedUserName!,
                                  isSafe: _selectedUserIsSafe,
                                  onBack: _backToList,
                                ))
                        : const SizedBox.shrink(),
                  ),
                ),
                // Floating Button
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: FloatingActionButton(
                        onPressed: _togglePanel,
                        backgroundColor: _isPanelOpen
                            ? const Color.fromARGB(255, 3, 107, 90)
                            : Colors.transparent,
                        elevation: _isPanelOpen ? 12 : 0,
                        highlightElevation: _isPanelOpen ? 16 : 0,
                        hoverElevation: _isPanelOpen ? 14 : 0,
                        shape: const CircleBorder(),
                        child: _buildFabIcon(_isPanelOpen),
                      ),
                    ),
                    if (!_isPanelOpen && _totalUnreadCount > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 22,
                            minHeight: 22,
                          ),
                          child: Text(
                            '$_totalUnreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserListPanel extends StatefulWidget {
  final VoidCallback onClose;
  final Function(int, String, bool) onSelectUser;
  const _UserListPanel({required this.onClose, required this.onSelectUser});

  @override
  State<_UserListPanel> createState() => _UserListPanelState();
}

class _UserListPanelState extends State<_UserListPanel> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<User> _users = [];
  bool _isLoading = true;
  final _api = UserApi();
  String _currentUserName = '';
  bool _isCurrentUserSafe = false;

  @override
  void dispose() {
    _searchController.removeListener(_syncSearchQuery);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_syncSearchQuery);
    _fetchUsers();
    _fetchCurrentUserInfo();
  }

  void _syncSearchQuery() {
    final query = _searchController.text.trim().toLowerCase();
    if (query == _searchQuery) return;
    setState(() => _searchQuery = query);
  }

  Future<void> _fetchCurrentUserInfo() async {
    final name = await AuthUtils.getUserName();
    final isAdmin = await AuthUtils.isAdmin();
    if (mounted) {
      setState(() {
        _currentUserName = name;
        _isCurrentUserSafe = isAdmin;
      });
    }
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _api.getUsers();
      if (mounted) {
        setState(() {
          _users = _sortUsersByRecentActivity(users);
          _isLoading = false;
        });
      }
      await _loadPreviewMessages(users);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        // Error handling can be added here
      }
    }
  }

  Future<void> _loadPreviewMessages(List<User> users) async {
    final messagingState = context
        .findAncestorStateOfType<_MessagingOverlayState>();
    if (messagingState == null) return;

    final previewFutures = users.map((user) async {
      final history = await MessagingService.instance.getHistory(
        receiverId: user.id,
        limit: 1,
      );
      if (history.isNotEmpty) {
        final lastMessage = history.last;
        messagingState.updateUserLastMessage(user.id, lastMessage);
        if (!lastMessage.isMe && lastMessage.status != 'read') {
          messagingState.incrementUnreadCount(user.id);
        }
      }
    }).toList();

    await Future.wait(previewFutures);
    if (mounted) {
      setState(() {
        _users = _sortUsersByRecentActivity(_users);
      });
    }
  }

  List<User> _sortUsersByRecentActivity(List<User> users) {
    // Get the parent widget's last messages data
    final messagingState = context
        .findAncestorStateOfType<_MessagingOverlayState>();
    if (messagingState == null) return users;

    // Sort users: those with recent messages first, then by online status
    return users..sort((a, b) {
      final aHasRecentMessage = messagingState._lastMessages.containsKey(
        a.id.toInt(),
      );
      final bHasRecentMessage = messagingState._lastMessages.containsKey(
        b.id.toInt(),
      );

      if (aHasRecentMessage && !bHasRecentMessage) return -1;
      if (!aHasRecentMessage && bHasRecentMessage) return 1;

      // If both have messages, sort by message timestamp (most recent first)
      if (aHasRecentMessage && bHasRecentMessage) {
        final aMessage = messagingState._lastMessages[a.id.toInt()];
        final bMessage = messagingState._lastMessages[b.id.toInt()];
        if (aMessage != null && bMessage != null) {
          return bMessage.timestamp.compareTo(aMessage.timestamp);
        }
      }

      // If neither has recent messages, sort by online status
      if (a.isOnline && !b.isOnline) return -1;
      if (!a.isOnline && b.isOnline) return 1;

      // Finally, sort alphabetically by name
      return a.name.compareTo(b.name);
    });
  }

  List<User> _filteredUsers() {
    final messagingState = context
        .findAncestorStateOfType<_MessagingOverlayState>();
    final sortedUsers = List<User>.from(_users);

    if (messagingState != null) {
      sortedUsers.sort((a, b) {
        final aHasRecentMessage = messagingState._lastMessages.containsKey(
          a.id,
        );
        final bHasRecentMessage = messagingState._lastMessages.containsKey(
          b.id,
        );

        if (aHasRecentMessage && !bHasRecentMessage) return -1;
        if (!aHasRecentMessage && bHasRecentMessage) return 1;

        if (aHasRecentMessage && bHasRecentMessage) {
          final aMessage = messagingState._lastMessages[a.id];
          final bMessage = messagingState._lastMessages[b.id];
          if (aMessage != null && bMessage != null) {
            return bMessage.timestamp.compareTo(aMessage.timestamp);
          }
        }

        if (a.isOnline && !b.isOnline) return -1;
        if (!a.isOnline && b.isOnline) return 1;
        return a.name.compareTo(b.name);
      });
    }

    final query = _searchQuery;
    if (query.isNotEmpty) {
      sortedUsers.retainWhere((user) {
        final lastMessage = messagingState?._lastMessages[user.id]?.content;
        return user.name.toLowerCase().contains(query) ||
            user.username.toLowerCase().contains(query) ||
            user.id.toString().contains(query) ||
            user.roles.any((role) => role.toLowerCase().contains(query)) ||
            (lastMessage?.toLowerCase().contains(query) ?? false);
      });
    }

    if (_selectedFilter == 'Unread') {
      return sortedUsers.where((user) {
        return (messagingState?._unreadCounts[user.id] ?? 0) > 0;
      }).toList();
    }
    return sortedUsers;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            // Header with Gradient
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 0.6, 1.0],
                  colors: [
                    Color(0xFF00695C),
                    Color(0xFF004D40),
                    Color(0xFF00796B),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Abstract Shape Overlay (Simplified as Opacity Circle)
                  Positioned(
                    right: -30,
                    top: -20,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Staff Messaging',
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                if (_isCurrentUserSafe) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: Color(0xFF4AF277),
                                    size: 18,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _currentUserName.isNotEmpty
                                  ? 'Logged in as $_currentUserName ♡'
                                  : 'Connect. Collaborate. Care. ♡',
                              style: GoogleFonts.manrope(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search and Filter Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FBFC),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE1E8ED)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        textCapitalization: TextCapitalization.none,
                        autocorrect: false,
                        enableSuggestions: false,
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2D3142),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Name, username, ID or message',
                          hintStyle: GoogleFonts.manrope(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(left: 10, right: 10),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F6F4),
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: const Color(
                                    0xFF00897B,
                                  ).withValues(alpha: 0.12),
                                ),
                              ),
                              child: Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: const Color(0xFF00897B),
                              ),
                            ),
                          ),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: IconButton(
                                    onPressed: _searchController.clear,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      semanticLabel: 'Clear search',
                                    ),
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFF00897B),
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    isSelected: _selectedFilter == 'All',
                    onTap: () => setState(() => _selectedFilter = 'All'),
                  ),
                  _FilterChip(
                    label: 'Unread',
                    icon: Icons.description_outlined,
                    hasDot: true,
                    isSelected: _selectedFilter == 'Unread',
                    onTap: () => setState(() => _selectedFilter = 'Unread'),
                  ),
                  _FilterChip(
                    label: 'Favorites',
                    icon: Icons.star_border_rounded,
                    isSelected: _selectedFilter == 'Favorites',
                    onTap: () => setState(() => _selectedFilter = 'Favorites'),
                  ),
                  _FilterChip(
                    label: 'Groups',
                    icon: Icons.group_outlined,
                    isSelected: _selectedFilter == 'Groups',
                    onTap: () => setState(() => _selectedFilter = 'Groups'),
                  ),
                ],
              ),
            ),

            // User List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Builder(
                      builder: (context) {
                        final filteredUsers = _filteredUsers();
                        if (filteredUsers.isEmpty) {
                          return Center(
                            child: Text(
                              _searchQuery.isNotEmpty
                                  ? 'No matching staff or recent messages'
                                  : _users.isEmpty
                                  ? 'No users found'
                                  : 'No users match this filter',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.manrope(color: Colors.grey),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            final messagingState = context
                                .findAncestorStateOfType<
                                  _MessagingOverlayState
                                >();
                            final unreadCount =
                                messagingState?._unreadCounts[user.id] ?? 0;
                            final lastMessage =
                                messagingState?._lastMessages[user.id];
                            final isOnline = user.isOnline;
                            // Only show verified check for 'admin' role or specific verified status
                            final isSafe = user.roles.contains('admin');
                            final isPinned =
                                false; // Real pinned status should come from preferences
                            final isActive =
                                messagingState != null &&
                                messagingState._selectedUserId == user.id;

                            return _UserListItem(
                              index: index + 1,
                              userName: user.name,
                              isOnline: isOnline,
                              isSafe: isSafe,
                              unreadCount: unreadCount,
                              lastMessage: lastMessage,
                              isPinned: isPinned,
                              isActive: isActive,
                              onTap: () => widget.onSelectUser(
                                user.id.toInt(),
                                user.name,
                                isSafe,
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool hasDot;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    this.hasDot = false,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF008080);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? tealColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : Colors.teal.shade700,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
            ),
            if (hasDot) ...[
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF00ACC1),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UserListItem extends StatelessWidget {
  final int index;
  final String userName;
  final bool isOnline;
  final bool isSafe;
  final int unreadCount;
  final ChatMessage? lastMessage;
  final bool isPinned;
  final bool isActive;
  final VoidCallback onTap;

  const _UserListItem({
    required this.index,
    required this.userName,
    required this.isOnline,
    this.isSafe = false,
    required this.unreadCount,
    this.lastMessage,
    required this.isPinned,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColors = [
      const Color(0xFFE0F2F1),
      const Color(0xFFF3E5F5),
      const Color(0xFFFFF3E0),
      const Color(0xFFFFEBEE),
    ];
    final textColors = [
      const Color(0xFF00796B),
      const Color(0xFF7B1FA2),
      const Color(0xFFE65100),
      const Color(0xFFC62828),
    ];

    final avatarColor = avatarColors[index % 4];
    final textColor = textColors[index % 4];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFFE0F2F1).withValues(alpha: 0.5)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isActive
              ? Border.all(
                  color: const Color(0xFF00897B).withValues(alpha: 0.3),
                  width: 1,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (isActive)
              Positioned(
                left: 0,
                top: 15,
                bottom: 15,
                child: Container(
                  width: 4,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00897B),
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: avatarColor,
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                          style: GoogleFonts.manrope(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: isOnline
                                ? const Color(0xFF4CAF50)
                                : Colors.grey.shade400,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  userName,
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: const Color(0xFF2D3142),
                                  ),
                                ),
                                if (isSafe) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 14,
                                    color: Color(0xFF00897B),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              lastMessage != null
                                  ? _formatMessageTime(lastMessage!.timestamp)
                                  : 'Never',
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lastMessage != null
                                    ? lastMessage!.content
                                    : 'No messages yet',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: unreadCount > 0
                                      ? const Color(0xFF2D3142)
                                      : Colors.grey.shade600,
                                  fontWeight: unreadCount > 0
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (unreadCount > 0)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF00897B),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            if (isPinned)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.push_pin_outlined,
                                  size: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMessageTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today - show time
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week - show day name
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[timestamp.weekday - 1];
    } else {
      // Older - show date
      return '${timestamp.month}/${timestamp.day}';
    }
  }
}

class _ChatRoomPanel extends StatefulWidget {
  final int userId;
  final String userName;
  final bool isSafe;
  final VoidCallback onBack;
  const _ChatRoomPanel({
    required this.userId,
    required this.userName,
    this.isSafe = false,
    required this.onBack,
  });

  @override
  State<_ChatRoomPanel> createState() => _ChatRoomPanelState();
}

class _ChatRoomPanelState extends State<_ChatRoomPanel> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  final FocusNode _keyboardFocusNode = FocusNode();
  bool _isCurrentUserSafe = false;
  List<ChatMessage> _messages = [];
  int? _chatId;
  bool _isLoading = true;
  StreamSubscription<ChatMessage>? _messageSubscription;

  @override
  void initState() {
    super.initState();
    _checkCurrentUserSafe();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    setState(() => _isLoading = true);

    // 1. Get or create private chat
    _chatId = await MessagingService.instance.getOrCreatePrivateChat(
      widget.userId,
    );

    if (_chatId != null) {
      // 2. Fetch history
      final history = await MessagingService.instance.getHistory(
        chatId: _chatId,
      );
      if (!mounted) return;

      setState(() {
        _messages = history.reversed.toList();
        _isLoading = false;
      });

      // 3. Listen for new messages
      _messageSubscription = MessagingService.instance.messages.listen((
        message,
      ) {
        if (message.chatId == _chatId) {
          if (mounted) {
            setState(() {
              _messages.insert(0, message);
            });
          }
        }
      });
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkCurrentUserSafe() async {
    final isAdmin = await AuthUtils.isAdmin();
    if (mounted) {
      setState(() => _isCurrentUserSafe = isAdmin);
    }
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty || _chatId == null) return;

    MessagingService.instance.sendMessage(chatId: _chatId!, content: content);
    _messageController.clear();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _scrollController.dispose();
    _messageController.dispose();
    _messageFocusNode.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Send Attachment',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _attachmentOption(
                  context,
                  Icons.image,
                  'Gallery',
                  Colors.purple,
                  FileType.image,
                ),
                _attachmentOption(
                  context,
                  Icons.camera_alt,
                  'Camera',
                  Colors.red,
                  FileType.image,
                ),
                _attachmentOption(
                  context,
                  Icons.description,
                  'Document',
                  Colors.blue,
                  FileType.any,
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile(FileType type) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: type,
        allowMultiple: false,
      );

      if (result != null) {
        PlatformFile file = result.files.first;
        debugPrint('Selected file: ${file.name}');
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  Widget _attachmentOption(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    FileType type,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _pickFile(type);
      },
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0, 0.6, 1.0],
              colors: [Color(0xFF00695C), Color(0xFF004D40), Color(0xFF00796B)],
            ),
          ),
          child: Stack(
            children: [
              // Background abstract shape for consistency
              Positioned(
                right: -20,
                top: -10,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: widget.onBack,
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Text(
                      widget.userName[0],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.montserrat(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (widget.isSafe) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: Color(0xFF4AF277),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4AF277),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Active Now',
                              style: GoogleFonts.manrope(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        // Messages Area
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  reverse: true, // Auto-scrolled to bottom
                  padding: const EdgeInsets.all(12),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return _ChatBubble(
                      message: message.content,
                      isMe: message.isMe,
                      status: message.status,
                      isSafe: message.isMe ? _isCurrentUserSafe : widget.isSafe,
                    );
                  },
                ),
        ),
        // Input Area
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.only(bottom: 10, right: 8),
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: Color(0xFF00897B),
                  size: 26,
                ),
                onPressed: () => _showAttachmentOptions(context),
              ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: KeyboardListener(
                    focusNode: _keyboardFocusNode,
                    onKeyEvent: (KeyEvent event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.enter) {
                        final isShiftPressed =
                            HardwareKeyboard.instance.logicalKeysPressed
                                .contains(LogicalKeyboardKey.shiftLeft) ||
                            HardwareKeyboard.instance.logicalKeysPressed
                                .contains(LogicalKeyboardKey.shiftRight);
                        if (isShiftPressed) {
                          final text = _messageController.text;
                          final selection = _messageController.selection;
                          final newText = text.replaceRange(
                            selection.start,
                            selection.end,
                            '\n',
                          );
                          final cursorPos = selection.start + 1;
                          _messageController.value = TextEditingValue(
                            text: newText,
                            selection: TextSelection.collapsed(
                              offset: cursorPos,
                            ),
                          );
                        } else {
                          _sendMessage();
                        }
                      }
                    },
                    child: TextField(
                      focusNode: _messageFocusNode,
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      maxLines: null,
                      scrollController: _scrollController,
                      onChanged: (_) {
                        if (_scrollController.hasClients) {
                          _scrollController.jumpTo(
                            _scrollController.position.maxScrollExtent,
                          );
                        }
                      },
                      keyboardType: TextInputType.multiline,
                      style: GoogleFonts.inter(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: Color(0xFF00897B),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00897B),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00897B).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final bool isSafe;
  final String? status;
  const _ChatBubble({
    required this.message,
    required this.isMe,
    this.status,
    this.isSafe = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFF00897B) : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              boxShadow: [
                if (isMe)
                  BoxShadow(
                    color: const Color(0xFF00897B).withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isMe ? Colors.white : const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                if (isMe && status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          status == 'sent' ? Icons.check : Icons.done_all,
                          size: 14,
                          color: status == 'read'
                              ? const Color(0xFF4AF277)
                              : Colors.white70,
                        ),
                      ],
                    ),
                  ),
                if (isMe && isSafe)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Icon(
                      Icons.verified_rounded,
                      size: 10,
                      color: Color(0xFF4AF277),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
