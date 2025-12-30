import 'package:flutter/material.dart';

class IntegratedNotificationWidget extends StatefulWidget {
  const IntegratedNotificationWidget({super.key});

  @override
  State<IntegratedNotificationWidget> createState() =>
      _IntegratedNotificationWidgetState();
}

class _IntegratedNotificationWidgetState
    extends State<IntegratedNotificationWidget>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;

  // Sample data
  final List<Map<String, dynamic>> notifications = [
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

  bool get isOpen => _overlayEntry != null;
  int get unreadCount => notifications.where((n) => n['isRead'] == false).length;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hideOverlay(immediate: true);
    _controller.dispose();
    super.dispose();
  }

  void _toggle() => isOpen ? _hideOverlay() : _showOverlay();

  void _showOverlay() {
    if (isOpen) return;
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    const double panelWidth = 320;
    const double buttonSize = 36;
    const double verticalOffset = 46; // matches your old top:46

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Full-screen barrier to capture taps behind
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _hideOverlay,
                child: const SizedBox.expand(),
              ),
            ),

            // Anchored panel
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(-(panelWidth - buttonSize), verticalOffset),
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  alignment: Alignment.topRight,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.5,
                        minHeight: 200,
                        maxWidth: panelWidth,
                        minWidth: panelWidth,
                      ),
                      child: _buildPanel(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_overlayEntry!);
    _controller.forward();
  }

  void _hideOverlay({bool immediate = false}) {
    if (!isOpen) return;
    if (immediate) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      return;
    }
    _controller.reverse().whenComplete(() {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  void _markAsRead(int index) {
    setState(() => notifications[index]['isRead'] = true);
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in notifications) {
        n['isRead'] = true;
      }
    });
  }

  void _viewAllNotifications() {
    _hideOverlay();
    // Navigator.push(...);
  }

  @override
  Widget build(BuildContext context) {
    // Only the bell lives in the normal tree; the panel is in the Overlay
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggle,
        child: Container(
          height: 36,
          width: 36,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: isOpen ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: isOpen
                ? Border.all(color: Colors.white.withOpacity(0.4), width: 1)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                isOpen ? Icons.notifications : Icons.notifications_outlined,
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
    );
  }

  Widget _buildPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              if (unreadCount > 0)
                GestureDetector(
                  onTap: _markAllAsRead,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue[300]!, width: 1),
                    ),
                    child: Text(
                      'Mark all read',
                      style: TextStyle(fontSize: 11, color: Colors.blue[700], fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // List
        Expanded(
          child: notifications.isEmpty
              ? _emptyState()
              : ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              final isRead = n['isRead'] as bool;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _markAsRead(index),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isRead ? Colors.white : Colors.blue[50]?.withOpacity(0.7),
                    border: Border(bottom: BorderSide(color: Colors.grey[200]!, width: 0.5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isRead ? Colors.grey[200] : Colors.blue[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(n['icon'] as IconData,
                            size: 16, color: isRead ? Colors.grey[600] : Colors.blue[700]),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    n['title'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                      fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (!isRead)
                                  Container(
                                    height: 6,
                                    width: 6,
                                    margin: const EdgeInsets.only(left: 6),
                                    decoration: const BoxDecoration(
                                        color: Colors.blue, shape: BoxShape.circle),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n['subtitle'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.3),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n['time'] as String,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500),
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
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _viewAllNotifications,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(color: Colors.blue[200]!, width: 1),
              ),
              child: Center(
                child: Text(
                  'View All Notifications',
                  style: TextStyle(fontSize: 13, color: Colors.blue[700], fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text('No notifications',
              style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text("We'll notify you when something arrives!",
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ],
      ),
    );
  }
}
