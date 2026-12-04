import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:estacio_mobprog1/constant.dart';
import 'package:estacio_mobprog1/widgets/custom_text.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.userName,
    required this.postContent,
    required this.date,
    required this.numOfLikes,
    required this.imageUrl,
    required this.profileImageUrl,
  });

  final String userName;
  final String postContent;
  final String date;
  final int numOfLikes;
  final String imageUrl;
  final String profileImageUrl;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late int _likesCount;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.numOfLikes;
  }

  bool _isNetworkUrl(String source) {
    final trimmed = source.trim();
    return trimmed.startsWith('http://') || trimmed.startsWith('https://');
  }

  ImageProvider? _resolveImageProvider(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return null;
    if (_isNetworkUrl(trimmed)) {
      return NetworkImage(trimmed);
    }
    return AssetImage(trimmed);
  }

  Widget _buildPostImage(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) {
      return SizedBox(height: ScreenUtil().setHeight(0));
    }

    if (_isNetworkUrl(trimmed)) {
      return Image.network(
        trimmed,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }

    return Image.asset(
      trimmed,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }

  void _toggleLike() {
    setState(() {
      if (_isLiked) {
        _likesCount--;
        _isLiked = false;
      } else {
        _likesCount++;
        _isLiked = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = _resolveImageProvider(widget.profileImageUrl);

    return Localizations.override(
      context: context,
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          title: Text(widget.userName),
        ),
        body: Container(
          color: Colors.white,
          height: ScreenUtil().screenHeight,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildPostImage(widget.imageUrl),
                SizedBox(height: ScreenUtil().setHeight(20)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      profileProvider == null
                          ? const Icon(Icons.person)
                          : CircleAvatar(
                              radius: ScreenUtil().setWidth(20),
                              backgroundImage: profileProvider,
                              onBackgroundImageError: (_, __) {},
                            ),
                      SizedBox(width: ScreenUtil().setWidth(10)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: widget.userName,
                              fontSize: ScreenUtil().setSp(15),
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            Row(
                              children: [
                                if (widget.date.isNotEmpty)
                                  CustomText(
                                    text: widget.date,
                                    fontSize: ScreenUtil().setSp(13),
                                    color: Colors.grey,
                                  ),
                                SizedBox(width: ScreenUtil().setWidth(3)),
                                Icon(
                                  Icons.public,
                                  color: Colors.grey,
                                  size: ScreenUtil().setSp(18),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: ScreenUtil().setWidth(8)),
                      const Icon(Icons.more_horiz, color: Colors.grey),
                    ],
                  ),
                ),
                SizedBox(height: ScreenUtil().setHeight(15)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(20),
                  ),
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    text: widget.postContent,
                    fontSize: ScreenUtil().setSp(14),
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: ScreenUtil().setHeight(15)),
                const Divider(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil().setWidth(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      TextButton.icon(
                        onPressed: _toggleLike,
                        icon: Icon(
                          _isLiked
                              ? Icons.thumb_up
                              : Icons.thumb_up_alt_outlined,
                          color: fbDarkPrimary,
                          size: ScreenUtil().setSp(20),
                        ),
                        label: CustomText(
                          text: (_likesCount == 0)
                              ? 'Like'
                              : _likesCount.toString(),
                          fontSize: ScreenUtil().setSp(12),
                          color: fbDarkPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        icon: Icon(
                          Icons.comment,
                          color: fbDarkPrimary,
                          size: ScreenUtil().setSp(12),
                        ),
                        label: CustomText(
                          text: 'Comment',
                          fontSize: ScreenUtil().setSp(12),
                          color: fbDarkPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        icon: Icon(
                          Icons.share,
                          color: fbDarkPrimary,
                          size: ScreenUtil().setSp(12),
                        ),
                        label: CustomText(
                          text: 'Share',
                          fontSize: ScreenUtil().setSp(12),
                          color: fbDarkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}