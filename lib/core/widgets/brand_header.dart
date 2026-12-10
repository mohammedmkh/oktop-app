import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';

/// The green top of a main screen: a small line (the business), the title, something at the end (the sync state) and,
/// under it, room for a card that sits half on the green ([overlap]).
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
    this.bottom,
    this.overlap = 0,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;

  /// Shown under the title on the green (the cash figure).
  final Widget? bottom;

  /// Green space left under everything, covered by the card that follows.
  final double overlap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brand,
      padding: EdgeInsetsDirectional.only(
          start: 16,
          end: 16,
          top: MediaQuery.paddingOf(context).top + 10,
          bottom: 14 + overlap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Color(0xCCFFFFFF), fontSize: 12.5)),
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (bottom != null) ...[const SizedBox(height: 12), bottom!],
        ],
      ),
    );
  }
}
