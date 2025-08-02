import 'package:flutter/material.dart';

class IntegratedNotificationWidget extends StatefulWidget {
  @override
  _IntegratedNotificationWidgetState createState() =>
      _IntegratedNotificationWidgetState();
}

class _IntegratedNotificationWidgetState
    extends State<IntegratedNotificationWidget>
    with SingleTickerProviderStateMixin {
  bool isNotificationOpen = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Sample notification data
  List<Map<String, dynamic>> notifications = [
    {
      'title': 'New Message',
      'subtitle': 'You have received a new message from John',
      'time': '2 min ago',
      'isRead': false,
      'icon': Icons.message,
    },
    {
      'title': 'Update Available',
      'subtitle': 'A new version of the app is available',
      'time': '1 hour ago',
      'isRead': false,
      'icon': Icons.system_update,
    },
    {
      'title': 'Task Completed',
      'subtitle': 'Your task "Review documents" has been completed',
      'time': '3 hours ago',
      'isRead': true,
      'icon': Icons.check_circle,
    },
    {
      'title': 'Reminder',
      'subtitle': 'Don\'t forget about your meeting at 3 PM',
      'time': '5 hours ago',
      'isRead': true,
      'icon': Icons.schedule,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleNotifications() {
    setState(() {
      isNotificationOpen = !isNotificationOpen;
      if (isNotificationOpen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _markAsRead(int index) {
    print('Marking notification $index as read'); // Debug print
    setState(() {
      notifications[index]['isRead'] = true;
    });
  }

  void _markAllAsRead() {
    print('Mark all as read tapped'); // Debug print
    setState(() {
      for (int i = 0; i < notifications.length; i++) {
        notifications[i]['isRead'] = true;
      }
    });
  }

  void _viewAllNotifications() {
    print('View all notifications tapped'); // Debug print
    _toggleNotifications();
    // Add your navigation logic here
    // Navigator.push(context, MaterialPageRoute(builder: (context) => AllNotificationsPage()));
  }

  int get unreadCount => notifications.where((n) => !n['isRead']).length;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Notification icon button
        GestureDetector(
          onTap: _toggleNotifications,
          child: Container(
            height: 36,
            width: 36,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color:
                  isNotificationOpen
                      ? Colors.white.withOpacity(0.3)
                      : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border:
                  isNotificationOpen
                      ? Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 1,
                      )
                      : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  isNotificationOpen
                      ? Icons.notifications
                      : Icons.notifications_outlined,
                  color: Colors.white,
                  size: 18,
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      height: 8,
                      width: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Notification Panel
        if (isNotificationOpen)
          Positioned(
            top: 46,
            right: 10,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                // Prevent panel from closing when tapping inside
                print('Panel tapped - preventing close');
              },
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  alignment: Alignment.topRight,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                    child: Container(
                      width: 320,
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.5,
                        minHeight: 200,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Notifications',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                if (unreadCount > 0)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      print('Mark all read button tapped!');
                                      _markAllAsRead();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue[100],
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.blue[300]!,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        'Mark all read',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.blue[700],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Notifications List
                          Flexible(
                            child:
                                notifications.isEmpty
                                    ? Container(
                                      padding: const EdgeInsets.all(32),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.notifications_off_outlined,
                                            size: 48,
                                            color: Colors.grey[400],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'No notifications',
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'We\'ll notify you when something arrives!',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[500],
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    )
                                    : ListView.builder(
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      itemCount: notifications.length,
                                      itemBuilder: (context, index) {
                                        final notification =
                                            notifications[index];
                                        final isRead =
                                            notification['isRead'] as bool;

                                        return GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            print('Notification $index tapped');
                                            _markAsRead(index);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color:
                                                  isRead
                                                      ? Colors.white
                                                      : Colors.blue[50]
                                                          ?.withOpacity(0.7),
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: Colors.grey[200]!,
                                                  width: 0.5,
                                                ),
                                              ),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(
                                                    8,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isRead
                                                            ? Colors.grey[200]
                                                            : Colors.blue[100],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Icon(
                                                    notification['icon']
                                                        as IconData,
                                                    size: 16,
                                                    color:
                                                        isRead
                                                            ? Colors.grey[600]
                                                            : Colors.blue[700],
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              notification['title']
                                                                  as String,
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    isRead
                                                                        ? FontWeight
                                                                            .w500
                                                                        : FontWeight
                                                                            .w700,
                                                                color:
                                                                    Colors
                                                                        .black87,
                                                              ),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          if (!isRead)
                                                            Container(
                                                              height: 6,
                                                              width: 6,
                                                              margin:
                                                                  const EdgeInsets.only(
                                                                    left: 6,
                                                                  ),
                                                              decoration:
                                                                  const BoxDecoration(
                                                                    color:
                                                                        Colors
                                                                            .blue,
                                                                    shape:
                                                                        BoxShape
                                                                            .circle,
                                                                  ),
                                                            ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        notification['subtitle']
                                                            as String,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color:
                                                              Colors.grey[600],
                                                          height: 1.3,
                                                        ),
                                                        maxLines: 2,
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        notification['time']
                                                            as String,
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color:
                                                              Colors.grey[500],
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                          ),

                          // Footer
                          if (notifications.isNotEmpty)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                              ),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  print(
                                    'View all notifications button tapped!',
                                  );
                                  _viewAllNotifications();
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(16),
                                      bottomRight: Radius.circular(16),
                                    ),
                                    border: Border.all(
                                      color: Colors.blue[200]!,
                                      width: 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'View All Notifications',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.blue[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Background overlay to close panel when tapping outside
        if (isNotificationOpen)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                print('Background tapped - closing panel');
                _toggleNotifications();
              },
              child: Container(color: Colors.transparent),
            ),
          ),
      ],
    );
  }
}
