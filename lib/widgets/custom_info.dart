import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:estacio_mobprog1/constant.dart';
import 'package:estacio_mobprog1/screens/detail_screen.dart';
import 'package:estacio_mobprog1/widgets/custom_text.dart';

class CustomInfo extends StatelessWidget {
  const CustomInfo({
    super.key,
    required this.name,
    required this.post,
    required this.description,
    this.avatarImage,
    this.icon = const Icon(Icons.person),
    this.date = '',
    this.numOfLikes = 0,
    this.atProfiles = false,
    this.imageUrl = '',
  });

  final String? avatarImage;
  final String name;
  final String post;
  final String description;

  final Icon icon;
  final String date;
  final int numOfLikes;
  final bool atProfiles;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = avatarImage?.trim() ?? '';

    return Container(
      padding: EdgeInsets.all(ScreenUtil().setSp(15)),
      child: InkWell(
        onTap: atProfiles
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(
                      userName: name,
                      postContent: post,
                      date: date,
                      numOfLikes: numOfLikes,
                      imageUrl: imageUrl,
                      profileImageUrl: avatarUrl,
                    ),
                  ),
                );
              },
        child: Row(
          children: [
            CircleAvatar(
              radius: ScreenUtil().setSp(25),
              backgroundImage: avatarUrl.isNotEmpty
                  ? NetworkImage(avatarUrl)
                  : null,
              child: avatarUrl.isNotEmpty ? null : icon,
            ), // CircleAvatar
            SizedBox(width: ScreenUtil().setSp(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: name,
                    fontSize: ScreenUtil().setSp(20),
                    color: fbDarkPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                  CustomText(
                    text: 'Posted: $post',
                    fontSize: ScreenUtil().setSp(13),
                    color: fbDarkPrimary,
                  ),
                  CustomText(
                    text: description,
                    fontSize: ScreenUtil().setSp(12),
                    color: fbDarkPrimary,
                    fontStyle: FontStyle.italic,
                  ),
                ],
              ),
            ),
            SizedBox(width: ScreenUtil().setSp(8)),
            const Icon(Icons.more_horiz),
          ],
        ), // Row
      ), // InkWell
    ); // Container
  }
}
