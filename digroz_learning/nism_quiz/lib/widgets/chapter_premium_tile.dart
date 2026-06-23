import 'package:flutter/material.dart';

class ChapterPremiumTile extends StatelessWidget {
  final int index;
  final String name;
  final bool isLocked;
  final bool isDownloaded;
  final bool isDownloading;
  final Color themeColor;
  final IconData modeIcon;
  final VoidCallback onTap;

  const ChapterPremiumTile({
    Key? key,
    required this.index,
    required this.name,
    required this.isLocked,
    required this.isDownloaded,
    required this.isDownloading,
    required this.themeColor,
    required this.modeIcon,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color activeColor = isLocked ? Colors.grey.shade400 : themeColor;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activeColor.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: activeColor.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: activeColor.withOpacity(0.1),
          highlightColor: activeColor.withOpacity(0.05),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: activeColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isLocked ? Icons.lock_rounded : modeIcon, 
                    color: activeColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name, 
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: -0.3,
                          color: isLocked ? Colors.grey.shade700 : Colors.black87,
                        )
                      ),
                      const SizedBox(height: 6),
                      isLocked 
                          ? _buildPriceTag()
                          : Text(
                              isDownloaded ? "Ready to Open" : "Tap to Download", 
                              style: TextStyle(
                                fontSize: 13, 
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade500,
                              )
                            ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _buildTrailingAction(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: themeColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.diamond_rounded, size: 12, color: Color(0xFF3B82F6)),
          const SizedBox(width: 4),
          Text(
            "5 Crystals", 
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: themeColor),
          ),
        ],
      ),
    );
  }

  Widget _buildTrailingAction() {
    if (isLocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text("Unlock", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w700, fontSize: 13)),
      );
    }
    
    if (isDownloading) {
      return SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(themeColor),
            ),
          ),
        ),
      );
    }
    
    if (isDownloaded) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: themeColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: themeColor),
      );
    }
    
    return Icon(Icons.cloud_download_outlined, size: 28, color: Colors.grey.shade400);
  }
}