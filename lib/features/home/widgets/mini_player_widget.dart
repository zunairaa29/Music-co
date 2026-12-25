import 'package:flutter/material.dart';

class MiniPlayerWidget extends StatelessWidget {
  final String songTitle;
  final String subtitle;
  final Widget artwork;
  final bool isPlaying;

  final Color backgroundColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color borderColor;
  final Color shadowColor;
  final Color buttonColor;
  final Color buttonIconColor;

  final VoidCallback onPlayPause;
  final VoidCallback onExpand;

  const MiniPlayerWidget({
    super.key,
    required this.songTitle,
    required this.subtitle,
    required this.artwork,
    required this.isPlaying,
    required this.backgroundColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.borderColor,
    required this.shadowColor,
    required this.buttonColor,
    required this.buttonIconColor,
    required this.onPlayPause,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onExpand,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Song artwork
            SizedBox(
              width: 55,
              height: 55,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: artwork,
              ),
            ),

            const SizedBox(width: 12),

            // Song information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    songTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Play and pause button
            GestureDetector(
              onTap: onPlayPause,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: buttonColor,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: buttonIconColor,
                  size: 26,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}