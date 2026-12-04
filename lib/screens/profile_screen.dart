import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:estacio_mobprog1/constant.dart';
import 'package:estacio_mobprog1/widgets/custom_button.dart';
import 'package:estacio_mobprog1/widgets/custom_text.dart';

class ProfilePostItem {
  const ProfilePostItem({
    required this.author,
    required this.subtitle,
    required this.text,
    required this.imageSource,
    this.likes = 0,
  });

  final String author;
  final String subtitle;
  final String text;
  final String imageSource;
  final int likes;
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.userName = 'Estaico, Shane Rose S.',
    this.avatarImage,
    this.coverImage,
    this.followersCount = '100M',
    this.followingCount = '0',
    this.postAuthor = 'Haikiyu!',
    this.postSubtitle = 'I love Anime',
    this.postText = 'Cant wait for the next season of Haikiyu!',
    this.postImage = 'https://wallpaperaccess.com/full/1991387.jpg',
    this.posts,
    this.initialLikes = 1718,
    this.aboutBio = 'Mobile & Web Developer • Manila, Philippines',
  });

  final String userName;
  final String? avatarImage;
  final String? coverImage;
  final String followersCount;
  final String followingCount;
  final String postAuthor;
  final String postSubtitle;
  final String postText;
  final String postImage;
  final List<ProfilePostItem>? posts;
  final int initialLikes;
  final String aboutBio;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String avatarImageSource;
  late String coverImageSource;
  late List<String> photoImageSources;
  late List<ProfilePostItem> _feedPosts;
  late List<int> _likesCounts;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    final passedAvatar = widget.avatarImage?.trim() ?? '';
    final passedCover = widget.coverImage?.trim() ?? '';
    final passedPostImage = widget.postImage.trim();

    avatarImageSource =
        passedAvatar.isNotEmpty ? passedAvatar : 'assets/images/profile.jpg';
    coverImageSource =
        passedCover.isNotEmpty ? passedCover : 'assets/images/background.jpg';

    final defaultPostImage =
        passedPostImage.isNotEmpty ? passedPostImage : coverImageSource;

    if (widget.posts != null && widget.posts!.isNotEmpty) {
      _feedPosts = widget.posts!
          .map(
            (p) => ProfilePostItem(
              author: p.author,
              subtitle: p.subtitle,
              text: p.text,
              imageSource:
                  p.imageSource.trim().isNotEmpty ? p.imageSource.trim() : coverImageSource,
              likes: p.likes,
            ),
          )
          .toList();
    } else {
      _feedPosts = [
        ProfilePostItem(
          author: widget.postAuthor,
          subtitle: widget.postSubtitle,
          text: widget.postText,
          imageSource: defaultPostImage,
          likes: widget.initialLikes,
        ),
      ];
    }

    _likesCounts = _feedPosts.map((p) => p.likes).toList();

    final allPhotos = <String>[
      avatarImageSource,
      coverImageSource,
      ..._feedPosts.map((p) => p.imageSource),
    ];
    photoImageSources = allPhotos.toSet().toList();
  }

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
        if (!photoImageSources.contains(avatarImageSource)) {
          photoImageSources = [avatarImageSource, ...photoImageSources];
        }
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
    final tabHeight = (_feedPosts.length * 360.0).clamp(650.0, 2000.0);

    return DefaultTabController(
      length: 3,
      child: Material(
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
                child: Row(
                  children: [
                    if (Navigator.canPop(context))
                      Padding(
                        padding: EdgeInsets.only(
                          right: ScreenUtil().setWidth(8),
                        ),
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Color(0xFF1A73E8),
                          ),
                        ),
                      ),
                    CustomText(
                      text: 'ShinSocial',
                      fontSize: ScreenUtil().setSp(16),
                      color: const Color(0xFF1A73E8),
                      fontWeight: FontWeight.bold,
                    ),
                  ],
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
                            onBackgroundImageError:
                                avatarProvider != null ? (_, __) {} : null,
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
                      text: widget.userName,
                      fontSize: ScreenUtil().setSp(16),
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: ScreenUtil().setHeight(4)),
                    Row(
                      children: [
                        CustomText(
                          text: widget.followersCount,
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
                          text: widget.followingCount,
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
                          buttonName: _isFollowing ? 'Following' : 'Follow',
                          buttonType: 'filled',
                          onPressed: () {
                            setState(() {
                              _isFollowing = !_isFollowing;
                            });
                          },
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
                height: ScreenUtil().setHeight(tabHeight),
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

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(ScreenUtil().setWidth(12)),
      itemCount: _feedPosts.length,
      separatorBuilder: (_, __) => SizedBox(height: ScreenUtil().setHeight(12)),
      itemBuilder: (context, index) {
        final post = _feedPosts[index];
        final currentLikes = _likesCounts[index];

        return Container(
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
                        onBackgroundImageError:
                            avatarProvider != null ? (_, __) {} : null,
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
                            text: post.author,
                            fontSize: ScreenUtil().setSp(13),
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                          Row(
                            children: [
                              CustomText(
                                text: '${post.subtitle} ',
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
                text: post.text,
                fontSize: ScreenUtil().setSp(13),
                color: Colors.black87,
              ),
              SizedBox(height: ScreenUtil().setHeight(10)),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildSmartImage(
                  post.imageSource,
                  width: double.infinity,
                  height: ScreenUtil().setHeight(190),
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(height: ScreenUtil().setHeight(12)),
              const Divider(height: 1),
              SizedBox(height: ScreenUtil().setHeight(8)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        _likesCounts[index] = _likesCounts[index] + 1;
                      });
                    },
                    child: Row(
                      children: [
                        Icon(
                          Icons.thumb_up,
                          size: ScreenUtil().setSp(15),
                          color: const Color(0xFF1A73E8),
                        ),
                        SizedBox(width: ScreenUtil().setWidth(4)),
                        CustomText(
                          text: '$currentLikes',
                          fontSize: ScreenUtil().setSp(12),
                          color: Colors.black87,
                        ),
                      ],
                    ),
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
                    onBackgroundImageError:
                        avatarProvider != null ? (_, __) {} : null,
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
        );
      },
    );
  }

  Widget _about() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(ScreenUtil().setWidth(16)),
      children: [
        CustomText(
          text: 'About ${widget.userName}',
          fontSize: ScreenUtil().setSp(14),
          color: Colors.black87,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: ScreenUtil().setHeight(8)),
        CustomText(
          text: widget.aboutBio,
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