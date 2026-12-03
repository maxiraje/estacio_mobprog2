import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:estacio_mobprog1/constant.dart';
import 'package:estacio_mobprog1/widgets/custom_button.dart';
import 'package:estacio_mobprog1/widgets/custom_text.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Profile picture pointing to assets/images/profile.jpg
  String avatarImageSource = 'assets/images/profile.jpg';

  String coverImageSource =
      'assets/images/background.jpg';

  final List<String> photoImageSources = [
    'assets/images/profile.jpg',
    'assets/images/background.jpg',
  ];

  Uint8List? _tryDecodeDataUri(String source) {
    final commaIndex = source.indexOf(',');
    if (!source.startsWith('data:image/') || commaIndex == -1) {
      return null;
    }
    final header = source.substring(0, commaIndex);
    final payload = source.substring(commaIndex + 1).trim();
    if (!header.contains(';base64')) return null;

    try {
      return base64Decode(payload);
    } catch (_) {
      return null;
    }
  }

  bool _isNetworkOrBlobUrl(String source) {
    final uri = Uri.tryParse(source);
    if (uri == null || (uri.host.isEmpty && uri.scheme != 'blob')) {
      return false;
    }
    return uri.scheme == 'http' ||
        uri.scheme == 'https' ||
        uri.scheme == 'blob';
  }

  ImageProvider? _resolveImageProvider(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('data:image/')) {
      final bytes = _tryDecodeDataUri(trimmed);
      return bytes != null ? MemoryImage(bytes) : null;
    }

    if (_isNetworkOrBlobUrl(trimmed)) {
      return NetworkImage(trimmed);
    }

    return AssetImage(trimmed);
  }

  Future<void> _editAvatarSourceDialog() async {
    final controller = TextEditingController(text: avatarImageSource);
    final updatedSource = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Profile Picture'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Asset path, https:// URL, or data:image/... URI',
              hintText: 'assets/images/profile.jpg',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (updatedSource != null && updatedSource.trim().isNotEmpty && mounted) {
      setState(() {
        avatarImageSource = updatedSource.trim();
      });
    }
  }

  Widget _buildSmartImage(
    String source, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    final trimmed = source.trim();
    final provider = _resolveImageProvider(trimmed);

    if (provider == null) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey[300],
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, color: Colors.black54),
      );
    }

    return Image(
      image: provider,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: Colors.grey[300],
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, color: Colors.black54),
      ),
    );
  }

  Widget _photoTile(String source) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: _buildSmartImage(source, fit: BoxFit.cover),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coverProvider = _resolveImageProvider(coverImageSource);
    final avatarProvider = _resolveImageProvider(avatarImageSource);

    return DefaultTabController(
      length: 3,
      child: Container(
        color: const Color(0xFFF6F5FA),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top header bar
              Container(
                width: double.infinity,
                color: const Color(0xFFEDE7F6),
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtil().setWidth(16),
                  vertical: ScreenUtil().setHeight(12),
                ),
                child: CustomText(
                  text: 'ShinSocial',
                  fontSize: ScreenUtil().setSp(16),
                  color: const Color(0xFF1A73E8),
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Cover photo + overlapping profile avatar with camera badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: ScreenUtil().setHeight(170),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      image: coverProvider != null
                          ? DecorationImage(
                              image: coverProvider,
                              fit: BoxFit.cover,
                              onError: (_, __) {},
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: -ScreenUtil().setHeight(36),
                    left: ScreenUtil().setWidth(16),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: ScreenUtil().setWidth(36),
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: ScreenUtil().setWidth(34),
                            backgroundColor: Colors.grey[200],
                            backgroundImage: avatarProvider,
                            onBackgroundImageError: (_, __) {},
                            child: avatarProvider == null
                                ? Icon(
                                    Icons.person,
                                    size: ScreenUtil().setSp(24),
                                    color: Colors.black54,
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _editAvatarSourceDialog,
                            child: CircleAvatar(
                              radius: ScreenUtil().setWidth(12),
                              backgroundColor: const Color(0xFFEDE7F6),
                              child: Icon(
                                Icons.camera_alt,
                                size: ScreenUtil().setSp(12),
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: ScreenUtil().setHeight(44)),

              // Name, stats, and Follow / Message action buttons
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtil().setWidth(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: 'Estaico, Shane Rose S.',
                      fontSize: ScreenUtil().setSp(16),
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: ScreenUtil().setHeight(4)),
                    Row(
                      children: [
                        CustomText(
                          text: '100M',
                          fontSize: ScreenUtil().setSp(12),
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(width: ScreenUtil().setWidth(4)),
                        CustomText(
                          text: 'followers',
                          fontSize: ScreenUtil().setSp(12),
                          color: Colors.grey,
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        CustomText(
                          text: '•',
                          fontSize: ScreenUtil().setSp(12),
                          color: Colors.grey,
                        ),
                        SizedBox(width: ScreenUtil().setWidth(6)),
                        CustomText(
                          text: '0',
                          fontSize: ScreenUtil().setSp(12),
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(width: ScreenUtil().setWidth(4)),
                        CustomText(
                          text: 'following',
                          fontSize: ScreenUtil().setSp(12),
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    SizedBox(height: ScreenUtil().setHeight(12)),
                    Row(
                      children: [
                        CustomButton(
                          buttonName: 'Follow',
                          buttonType: 'filled',
                          onPressed: () {},
                        ),
                        SizedBox(width: ScreenUtil().setWidth(10)),
                        CustomButton(
                          buttonName: 'Message',
                          buttonType: 'outlined',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: ScreenUtil().setHeight(12)),

              // Tabs: Posts | About | Photos
              Localizations.override(
                context: context,
                delegates: const [
                  DefaultMaterialLocalizations.delegate,
                  DefaultWidgetsLocalizations.delegate,
                ],
                child: Material(
                  color: Colors.transparent,
                  child: TabBar(
                    indicatorColor: fbDarkPrimary,
                    labelColor: fbDarkPrimary,
                    unselectedLabelColor: Colors.black87,
                    tabs: [
                      Tab(
                        child: CustomText(
                          text: 'Posts',
                          fontSize: ScreenUtil().setSp(13),
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Tab(
                        child: CustomText(
                          text: 'About',
                          fontSize: ScreenUtil().setSp(13),
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Tab(
                        child: CustomText(
                          text: 'Photos',
                          fontSize: ScreenUtil().setSp(13),
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Tab content area
              SizedBox(
                height: ScreenUtil().setHeight(600),
                child: TabBarView(
                  children: [
                    _posts(),
                    _about(),
                    _photos(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _posts() {
    final avatarProvider = _resolveImageProvider(avatarImageSource);

    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
      children: [
        Container(
          padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
          decoration: BoxDecoration(
            color: const Color(0xFFF2EFF7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: ScreenUtil().setWidth(16),
                        backgroundColor: Colors.grey[300],
                        backgroundImage: avatarProvider,
                        onBackgroundImageError: (_, __) {},
                        child: avatarProvider == null
                            ? Icon(
                                Icons.person,
                                size: ScreenUtil().setSp(16),
                                color: Colors.black87,
                              )
                            : null,
                      ),
                      SizedBox(width: ScreenUtil().setWidth(8)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: 'Test',
                            fontSize: ScreenUtil().setSp(13),
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          Row(
                            children: [
                              CustomText(
                                text: 'Test ',
                                fontSize: ScreenUtil().setSp(11),
                                color: Colors.grey,
                              ),
                              Icon(
                                Icons.public,
                                size: ScreenUtil().setSp(11),
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  Icon(
                    Icons.more_horiz,
                    size: ScreenUtil().setSp(18),
                    color: Colors.black87,
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(8)),
              CustomText(
                text: 'Test',
                fontSize: ScreenUtil().setSp(13),
                color: Colors.black87,
              ),
              SizedBox(height: ScreenUtil().setHeight(12)),
              const Divider(height: 1),
              SizedBox(height: ScreenUtil().setHeight(8)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.thumb_up,
                        size: ScreenUtil().setSp(15),
                        color: const Color(0xFF1A73E8),
                      ),
                      SizedBox(width: ScreenUtil().setWidth(4)),
                      CustomText(
                        text: '0',
                        fontSize: ScreenUtil().setSp(12),
                        color: Colors.black87,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: ScreenUtil().setSp(15),
                        color: Colors.black87,
                      ),
                      SizedBox(width: ScreenUtil().setWidth(4)),
                      CustomText(
                        text: 'Comment',
                        fontSize: ScreenUtil().setSp(12),
                        color: Colors.black87,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.redo,
                        size: ScreenUtil().setSp(15),
                        color: Colors.black87,
                      ),
                      SizedBox(width: ScreenUtil().setWidth(4)),
                      CustomText(
                        text: 'Share',
                        fontSize: ScreenUtil().setSp(12),
                        color: Colors.black87,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(10)),
              Row(
                children: [
                  CircleAvatar(
                    radius: ScreenUtil().setWidth(14),
                    backgroundColor: Colors.grey[300],
                    backgroundImage: avatarProvider,
                    onBackgroundImageError: (_, __) {},
                    child: avatarProvider == null
                        ? Icon(
                            Icons.person,
                            size: ScreenUtil().setSp(14),
                            color: Colors.black87,
                          )
                        : null,
                  ),
                  SizedBox(width: ScreenUtil().setWidth(8)),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ScreenUtil().setWidth(12),
                        vertical: ScreenUtil().setHeight(8),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6E1EE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: CustomText(
                        text: 'Write a comment...',
                        fontSize: ScreenUtil().setSp(12),
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: ScreenUtil().setHeight(8)),
              CustomText(
                text: 'View comments',
                fontSize: ScreenUtil().setSp(12),
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _about() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
      children: [
        CustomText(
          text: 'About Cyrus Rj Robles',
          fontSize: ScreenUtil().setSp(14),
          color: Colors.black87,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: ScreenUtil().setHeight(8)),
        CustomText(
          text: 'Mobile & Web Developer • Manila, Philippines',
          fontSize: ScreenUtil().setSp(12),
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _photos() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      children: photoImageSources.map(_photoTile).toList(),
    );
  }
}