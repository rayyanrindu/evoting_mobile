import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_theme.dart';
import 'pages/login_page.dart';

// ==========================================
// TEMA WARNA E-VOTING PREMIUM
// ==========================================

const Color primaryColor = Color(0xFF245B91);
const Color secondaryColor = Color(0xFF3D7FB5);

const Color backgroundColor = Color(0xFFE9ECEF);
const Color surfaceColor = Color(0xFFFFFFFF);

const Color textColor = Color(0xFF26364A);
const Color mutedColor = Color(0xFF8492A6);

const Color borderColor = Color(0xFFD2DAE5);
const Color inputColor = Color(0xFFF5F7FA);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Voting System',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: kIsWeb ? TextScaler.linear(1.2) : mediaQuery.textScaler,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,

        scaffoldBackgroundColor: kIsWeb
            ? AppTheme.webPageBackground
            : backgroundColor,
        primaryColor: primaryColor,
        fontFamily: GoogleFonts.poppins().fontFamily,

        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: secondaryColor,
          surface: surfaceColor,
          error: const Color(0xFFD9534F),
          brightness: Brightness.light,
        ),

        // APP BAR
        appBarTheme: AppBarTheme(
          backgroundColor: kIsWeb ? Colors.white : backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: textColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        // KARTU FITUR
        cardTheme: CardThemeData(
          color: surfaceColor,
          elevation: 3,
          shadowColor: Color(0x1A26364A),
          surfaceTintColor: Colors.transparent,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            side: BorderSide(color: borderColor, width: 1),
          ),
        ),

        // TOMBOL UTAMA
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // TOMBOL OUTLINED
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryColor,
            minimumSize: const Size(48, 46),
            side: const BorderSide(color: borderColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // TEXT BUTTON
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: primaryColor,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),

        // INPUT FIELD
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: inputColor,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          hintStyle: const TextStyle(color: mutedColor, fontSize: 12),
          labelStyle: const TextStyle(color: mutedColor, fontSize: 13),
          prefixIconColor: primaryColor,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: borderColor),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: borderColor),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
        ),

        // NAVIGATION BAR
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surfaceColor,
          elevation: 3,
          indicatorColor: const Color(0xFFE3EDF8),

          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              );
            }

            return const TextStyle(fontSize: 11, color: mutedColor);
          }),

          iconTheme: WidgetStateProperty.resolveWith((states) {
            return IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? primaryColor
                  : mutedColor,
              size: 22,
            );
          }),
        ),

        // CHIP
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFEAF1F8),
          selectedColor: primaryColor,
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        // DIALOG
        dialogTheme: DialogThemeData(
          backgroundColor: surfaceColor,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
          contentTextStyle: const TextStyle(fontSize: 13, color: mutedColor),
        ),

        // SNACKBAR
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: textColor,
          contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        // DIVIDER
        dividerTheme: const DividerThemeData(color: borderColor, thickness: 1),

        // ICON
        iconTheme: const IconThemeData(color: primaryColor),
      ),

      home: const LoginPage(),
    );
  }
}
