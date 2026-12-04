import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/notification.dart';
import 'profile_screen.dart';

class _NotificationEntry {
  const _NotificationEntry({
    required this.name,
    required this.post,
    required this.description,
    required this.date,
    this.avatarImage,
    this.coverImage,
    this.bio = '',
  });

  final String name;
  final String post;
  final String description;
  final String date;
  final String? avatarImage;
  final String? coverImage;
  final String bio;
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<_NotificationEntry> _notifications = const [
    _NotificationEntry(
      name: 'Estaico, Shane Rose S.',
      post: 'Test',
      description: 'Liked your post',
      date: 'Test',
      avatarImage: 'assets/images/profile.jpg',
      coverImage: 'assets/images/background.jpg',
      bio: 'Mobile & Web Developer • Manila, Philippines',
    ),
    _NotificationEntry(
      name: 'Cyrus Robles',
      post: 'Kamusta',
      description: 'Liked your post',
      date: 'October 11',
      avatarImage: 'https://picsum.photos/seed/cyrus/200',
      coverImage: 'assets/images/background.jpg',
      bio: 'CCIT student & dog lover.',
    ),
    _NotificationEntry(
      name: 'Roben Juanatas',
      post: 'ICpEP-NCR!',
      description: 'Commented on your update',
      date: 'December 2',
      avatarImage: null,
      coverImage: 'assets/images/background.jpg',
      bio: 'Event organizer & tech enthusiast.',
    ),
    _NotificationEntry(
      name: 'Alyssa Reyes',
      post: 'Finals Week',
      description: 'Shared a photo',
      date: 'December 3',
      avatarImage: 'https://picsum.photos/seed/alyssa/200',
      coverImage: 'assets/images/background.jpg',
      bio: 'Mobile & web developer.',
    ),
  ];

  void _openProfile(_NotificationEntry item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          userName: item.name,
          avatarImage: item.avatarImage,
          coverImage: item.coverImage,
          postAuthor: item.name,
          postSubtitle: item.date,
          postText: item.post,
          aboutBio: item.bio,
        ),
      ),
    );
  }

  ImageProvider? _resolveAvatar(String? source) {
    final trimmed = source?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return NetworkImage(trimmed);
    }
    return AssetImage(trimmed);
  }

  Widget _buildAvatarCircle(_NotificationEntry item) {
    final avatarProvider = _resolveAvatar(item.avatarImage);

    return CircleAvatar(
      radius: ScreenUtil().setSp(22),
      backgroundColor: Colors.grey[200],
      backgroundImage: avatarProvider,
      onBackgroundImageError: avatarProvider != null ? (_, __) {} : null,
      child: avatarProvider == null
          ? Icon(
              Icons.person,
              size: ScreenUtil().setSp(22),
              color: Colors.black54,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SizedBox(
        width: ScreenUtil().screenWidth,
        child: ListView.separated(
          itemCount: _notifications.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final item = _notifications[index];

            return InkWell(
              onTap: () => _openProfile(item),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtil().setWidth(12),
                  vertical: ScreenUtil().setHeight(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _openProfile(item),
                      child: _buildAvatarCircle(item),
                    ),
                    SizedBox(width: ScreenUtil().setWidth(10)),
                    Expanded(
                      child: NotificationWidget(
                        description: '${item.description} • ${item.date}',
                        post: item.post,
                        name: item.name,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}