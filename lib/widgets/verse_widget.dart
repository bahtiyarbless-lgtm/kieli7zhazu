import 'package:flutter/material.dart';
import '../models/bible_models.dart';
import '../models/user_data_models.dart';
import '../themes/app_theme.dart';

class VerseWidget extends StatelessWidget {
  final Verse verse;
  final bool isSelected;
  final Highlight? highlight;
  final bool hasNote;
  final bool showVerseNumbers;
  final double fontSize;
  final double lineHeight;
  final bool isSepia;
  final bool isAmoled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const VerseWidget({
    super.key,
    required this.verse,
    this.isSelected = false,
    this.highlight,
    this.hasNote = false,
    this.showVerseNumbers = true,
    this.fontSize = 18,
    this.lineHeight = 1.5,
    this.isSepia = false,
    this.isAmoled = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    // Determine background color
    Color? backgroundColor;
    if (isSelected) {
      backgroundColor = (isSepia ? AppTheme.sepiaText : AppTheme.primaryColor)
          .withOpacity(0.15);
    } else if (highlight != null) {
      backgroundColor = highlight!.color.color.withOpacity(0.4);
    }

    // Determine text color
    Color textColor;
    if (isSepia) {
      textColor = AppTheme.sepiaText;
    } else if (isAmoled) {
      textColor = Colors.white.withOpacity(0.95);
    } else {
      textColor = Theme.of(context).brightness == Brightness.dark
          ? Colors.white.withOpacity(0.9)
          : Colors.black87;
    }

    // Verse number color
    Color verseNumberColor;
    if (isSepia) {
      verseNumberColor = AppTheme.sepiaSecondary;
    } else if (isAmoled) {
      verseNumberColor = AppTheme.primaryLight;
    } else {
      verseNumberColor = Theme.of(context).brightness == Brightness.dark
          ? AppTheme.primaryLight
          : AppTheme.primaryColor;
    }

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Verse number
            if (showVerseNumbers)
              SizedBox(
                width: 32,
                child: Text(
                  '${verse.number}',
                  style: TextStyle(
                    fontSize: fontSize * 0.7,
                    fontWeight: FontWeight.bold,
                    color: verseNumberColor,
                  ),
                ),
              ),

            // Verse text
            Expanded(
              child: Stack(
                children: [
                  Text(
                    verse.text,
                    style: TextStyle(
                      fontSize: fontSize,
                      height: lineHeight,
                      color: textColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                  
                  // Note indicator
                  if (hasNote)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isSepia 
                              ? AppTheme.sepiaText 
                              : AppTheme.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Selection indicator
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.check_circle,
                  size: 20,
                  color: isSepia ? AppTheme.sepiaText : AppTheme.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Widget for displaying a verse in search results or bookmarks
class VersePreviewWidget extends StatelessWidget {
  final String reference;
  final String text;
  final String? highlightText;
  final VoidCallback? onTap;

  const VersePreviewWidget({
    super.key,
    required this.reference,
    required this.text,
    this.highlightText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reference
              Text(
                reference,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              
              // Verse text
              if (highlightText != null)
                _buildHighlightedText(text, highlightText!)
              else
                Text(
                  text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(height: 1.4),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedText(String text, String highlight) {
    final lowerText = text.toLowerCase();
    final lowerHighlight = highlight.toLowerCase();
    final index = lowerText.indexOf(lowerHighlight);

    if (index == -1) {
      return Text(
        text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(height: 1.4),
      );
    }

    return RichText(
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(
          color: Colors.black87,
          height: 1.4,
        ),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + highlight.length),
            style: TextStyle(
              backgroundColor: Colors.yellow.withOpacity(0.5),
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text.substring(index + highlight.length)),
        ],
      ),
    );
  }
}
