// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppColors {
  // Background layers
  static const Color bgDeep    = Color(0xFF060B1A);
  static const Color bgCard    = Color(0xFF0D1526);
  static const Color bgPanel   = Color(0xFF111D35);
  static const Color bgSurface = Color(0xFF162040);

  // Brand / Accent
  static const Color teal      = Color(0xFF00D4AA);
  static const Color tealDark  = Color(0xFF009E7F);
  static const Color blue      = Color(0xFF2979FF);
  static const Color blueDark  = Color(0xFF1A55CC);

  // Status
  static const Color statusOn   = Color(0xFF00C896);
  static const Color statusOff  = Color(0xFF6B7280);
  static const Color statusErr  = Color(0xFFFF4444);
  static const Color statusDisc = Color(0xFFFF9800);

  // Safety / Iron
  static const Color danger  = Color(0xFFFF6B35);
  static const Color warning = Color(0xFFFFB300);

  // Text
  static const Color textPrimary   = Color(0xFFF1F5FF);
  static const Color textSecondary = Color(0xFF8A9FBF);
  static const Color textMuted     = Color(0xFF4A5568);

  // Gradients
  static const LinearGradient tealGradient = LinearGradient(
    colors: [Color(0xFF00D4AA), Color(0xFF0077CC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient ironGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFF3D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF060B1A), Color(0xFF0D1526)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.teal,
        secondary: AppColors.blue,
        surface: AppColors.bgCard,
        error: AppColors.statusErr,
      ),
      scaffoldBackgroundColor: AppColors.bgDeep,
      fontFamily: 'Roboto',

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),

      // Cards
      cardTheme: CardTheme(
        color: AppColors.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: Color(0xFF1E3050),
            width: 1,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      ),

      // BottomNavigationBar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.bgCard,
        selectedItemColor: AppColors.teal,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color: Color(0xFF1E3050),
        thickness: 1,
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.teal;
          return AppColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.teal.withOpacity(0.3);
          }
          return AppColors.bgSurface;
        }),
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgSurface,
        labelStyle: const TextStyle(
            color: AppColors.textSecondary, fontSize: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF1E3050)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      ),

      // Text themes
      textTheme: const TextTheme(
        displayLarge: TextStyle(
            color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w700),
        displayMedium: TextStyle(
            color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w700),
        headlineLarge: TextStyle(
            color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(
            color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w600),
        headlineSmall: TextStyle(
            color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w500),
        titleLarge: TextStyle(
            color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(
            color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(
            color: AppColors.textPrimary, fontSize: 14),
        bodyMedium: TextStyle(
            color: AppColors.textSecondary, fontSize: 13),
        bodySmall: TextStyle(
            color: AppColors.textMuted, fontSize: 12),
        labelLarge: TextStyle(
            color: AppColors.teal, fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// Glassmorphism card decorator
class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsets? padding;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0D1526).withOpacity(0.85),
            const Color(0xFF111D35).withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: borderColor ?? const Color(0xFF1E3050),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      ),
    );
  }
}
