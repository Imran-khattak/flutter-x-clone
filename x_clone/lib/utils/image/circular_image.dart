import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:x_clone/utils/common/colors.dart';
import 'package:x_clone/utils/helpers/helperfunction.dart';
import 'package:x_clone/utils/shimmer/image_shimmer.dart';

class CircularImage extends StatelessWidget {
  const CircularImage({
    super.key,
    this.fit = BoxFit.cover,
    this.widht = 56,
    this.heigth = 56,
    this.padding = 0, // Changed default to 0
    required this.image,
    this.isNetworkImage = false,
    this.overlayColor,
    this.backgroundColor,
  });

  final BoxFit? fit;
  final double widht, heigth, padding;
  final String image;
  final bool isNetworkImage;
  final Color? overlayColor, backgroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = THelperFunctions.isDarkMode(context);
    return Container(
      width: widht,
      height: heigth,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? (isDark ? TColors.black : TColors.white),
      ),
      child: ClipOval(
        child: isNetworkImage
            ? CachedNetworkImage(
                fit: BoxFit.cover, // Force cover fit
                color: overlayColor,
                imageUrl: image,
                progressIndicatorBuilder: (context, url, downloadProgress) =>
                    ShimmerEffect(
                      width: widht,
                      height: heigth,
                      radius: widht / 2,
                    ),
                errorWidget: (context, url, error) =>
                    Center(child: Icon(Icons.error, size: widht / 2)),
              )
            : Image(
                fit: BoxFit.cover, // Force cover fit
                image: AssetImage(image),
                color: overlayColor,
              ),
      ),
    );
  }
}
