import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProfileHeaderShimmer extends StatelessWidget {
  final bool isMe;

  const ProfileHeaderShimmer({Key? key, this.isMe = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Banner shimmer
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white),
          ),

          // Profile picture shimmer
          Positioned(
            top: 100,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: CircleAvatar(radius: 40, backgroundColor: Colors.white),
            ),
          ),

          // Button shimmer (Edit Profile or Follow)
          Positioned(
            top: 150,
            right: 16,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMe ? 24 : 25,
                vertical: isMe ? 12 : 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(isMe ? 25 : 20),
                border: isMe
                    ? Border.all(color: Colors.grey[300]!, width: 1.5)
                    : null,
              ),
              child: Text(
                isMe ? 'Edit Profile' : 'Follow',
                style: TextStyle(
                  color: Colors.transparent,
                  fontSize: isMe ? 16 : 15,
                  fontWeight: isMe ? FontWeight.w500 : FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
