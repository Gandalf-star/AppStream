import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ClaymorphismButton extends StatelessWidget {
  const ClaymorphismButton({
    super.key,
    required this.text,
    this.onTap,
    this.isLoading = false,
    this.icon,
    this.color = AppColors.neonGreen,
  });

  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: onTap == null || isLoading ? 0.65 : 1,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: onTap == null || isLoading,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 22,
                spreadRadius: 1,
                offset: const Offset(0, 10),
              ),
              const BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.black,
                          ),
                        ),
                      )
                    else if (icon != null)
                      Icon(icon, color: Colors.black, size: 22),
                    if (isLoading || icon != null) const SizedBox(width: 10),
                    Text(
                      text,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
