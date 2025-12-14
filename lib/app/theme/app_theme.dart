import 'package:flutter/material.dart';

/// Theme dan konstanta design untuk aplikasi RT/RW Manager
class AppTheme {
  //Privat constructor agar class ini tidak bisa diinstansiasi
  AppTheme._();

  // ========== WARNA ==========

  /// Warna utama aplikasi (biru tua)
  static const Color primaryBlue = Color.fromARGB(255, 23, 63, 123);

  /// Warna biru muda untuk accent dan border
  static const Color accentBlue = Color.fromARGB(255, 51, 87, 142);

  /// Warna background cream/beige
  static const Color backgroundColor = Color(0xFFEFECE3);

  /// Warna putih untuk card dan container
  static const Color cardWhite = Colors.white;

  /// Warna text hitam default
  static const Color textBlack = Colors.black;

  /// Warna text abu-abu
  static const Color textGrey = Color(0xFF666666);

  // ========== TEXT STYLES ==========

  /// Style untuk judul besar (contoh: "RT/RW Manager")
  static const TextStyle titleLarge = TextStyle(
    color: cardWhite,
    fontSize: 24,
    fontFamily: 'Arimo',
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// Style untuk judul sedang (contoh: "Dashboard")
  static const TextStyle titleMedium = TextStyle(
    color: backgroundColor,
    fontSize: 20,
    fontWeight: FontWeight.w400,
  );

  /// Style untuk subtitle/caption (contoh: "RT 03 / RW 05")
  static const TextStyle subtitle = TextStyle(
    color: accentBlue,
    fontSize: 16,
    fontFamily: 'Arimo',
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// Style untuk subtitle kecil
  static const TextStyle subtitleSmall = TextStyle(
    color: accentBlue,
    fontSize: 14,
  );

  /// Style untuk label/text normal
  static const TextStyle bodyText = TextStyle(
    color: textBlack,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  /// Style untuk value/angka di stat card
  static const TextStyle statValue = TextStyle(
    color: textBlack,
    fontSize: 18,
    fontWeight: FontWeight.w400,
  );

  /// Style untuk judul stat card
  static TextStyle statTitle(Color color) =>
      TextStyle(color: color, fontSize: 14);

  // ========== DECORATIONS ==========

  /// Dekorasi untuk card putih dengan shadow
  static BoxDecoration cardDecoration({
    Color? borderColor,
    double borderWidth = 1.7,
    double borderRadius = 12,
  }) {
    return BoxDecoration(
      color: cardWhite,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A000000),
          offset: Offset(4, 4),
          blurRadius: 7,
          spreadRadius: 3,
        ),
      ],
    );
  }

  /// Dekorasi untuk container dengan background biru
  static BoxDecoration primaryContainer({double borderRadius = 0}) {
    return BoxDecoration(
      color: primaryBlue,
      borderRadius: borderRadius > 0
          ? BorderRadius.circular(borderRadius)
          : null,
    );
  }

  /// Dekorasi untuk avatar/circle dengan warna biru
  static const BoxDecoration circleDecoration = BoxDecoration(
    color: accentBlue,
    shape: BoxShape.circle,
  );

  /// Dekorasi untuk circle dengan warna primary
  static const BoxDecoration circlePrimary = BoxDecoration(
    color: primaryBlue,
    shape: BoxShape.circle,
  );

  /// Border radius untuk card utama (rounded top)
  static const BorderRadius cardTopRadius = BorderRadius.only(
    topLeft: Radius.circular(24),
    topRight: Radius.circular(24),
  );

  // ========== INPUT DECORATION ==========

  /// Dekorasi untuk TextField dengan border rounded
  static InputDecoration textFieldDecoration({
    String? hintText,
    String? labelText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    double borderRadius = 8,
  }) {
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      filled: true,
      fillColor: cardWhite,
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    );
  }

  // ========== SPACING ==========

  /// Spacing horizontal default untuk container
  static const double paddingHorizontal = 16.0;

  /// Spacing vertical default untuk container
  static const double paddingVertical = 18.0;

  /// Spacing kecil antar elemen
  static const double spacingSmall = 8.0;

  /// Spacing medium antar elemen
  static const double spacingMedium = 12.0;

  /// Spacing besar antar section
  static const double spacingLarge = 24.0;

  // ========== SIZES ==========

  /// Ukuran icon/avatar kecil
  static const double iconSizeSmall = 44.0;

  /// Ukuran icon/avatar sedang
  static const double iconSizeMedium = 60.0;

  /// Ukuran icon/avatar besar
  static const double iconSizeLarge = 80.0;

  /// Lebar minimum untuk stat card
  static const double statCardMinWidth = 150.0;

  /// Lebar maksimum untuk stat card
  static const double statCardMaxWidth = 240.0;

  // ========== HELPER WIDGETS ==========

  /// Widget untuk membuat stat card dengan style konsisten
  /// [subtitle] bersifat opsional, jika tidak diberikan maka tidak akan ditampilkan
  static Widget buildStatCard(String title, String amount, [String? subtitle]) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(2, 2),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  size: 20,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.accentBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              color: AppTheme.textBlack,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }

  /// Widget untuk membuat circular avatar dengan icon
  static Widget buildCircleAvatar({
    required IconData icon,
    Color? backgroundColor,
    Color? iconColor,
    double? size,
  }) {
    final avatarSize = size ?? iconSizeSmall;
    return Container(
      width: avatarSize,
      height: avatarSize,
      decoration: BoxDecoration(
        color: backgroundColor ?? accentBlue,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: iconColor ?? cardWhite, size: avatarSize * 0.5),
    );
  }

  /// Widget untuk membuat circular avatar dengan padding container (default logout icon)
  static Widget buildPaddedAvatar({
    IconData? icon,
    Color? backgroundColor,
    Color? iconColor,
    double? size,
    double padding = 10,
  }) {
    return Container(
      padding: EdgeInsets.all(padding),
      child: buildCircleAvatar(
        icon: icon ?? Icons.logout,
        backgroundColor: backgroundColor,
        iconColor: iconColor,
        size: size ?? iconSizeSmall,
      ),
    );
  }

  /// Widget untuk membuat header section dengan title dan subtitle
  static Widget buildSectionHeader({
    required String title,
    String? subtitle,
    Color? backgroundColor,
    EdgeInsets? padding,
  }) {
    return Container(
      color: backgroundColor ?? primaryBlue,
      padding: padding ?? const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: titleMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: subtitleSmall),
          ],
        ],
      ),
    );
  }

  /// Widget untuk membuat custom title bar dengan avatar
  static PreferredSize buildTitleBar({
    required String title,
    String? subtitle,
    String? userRole,
    Widget? avatar,
    double height = 100,
    VoidCallback? onAvatarTap,
  }) {
    return PreferredSize(
      preferredSize: Size.fromHeight(height),
      child: Container(
        color: primaryBlue,
        child: SafeArea(
          bottom: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: titleMedium),
                    if (userRole != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Role: $userRole',
                        style: const TextStyle(color: accentBlue, fontSize: 12),
                      ),
                    ],
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(color: accentBlue, fontSize: 14),
                      ),
                    ],
                  ],
                ),
              ),
              GestureDetector(
                onTap: onAvatarTap,
                child: avatar ?? buildPaddedAvatar(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Menampilkan dialog konfirmasi logout
  static void showLogoutConfirmation({
    required BuildContext context,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: primaryBlue),
              const SizedBox(width: 8),
              const Text('Konfirmasi Logout'),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari aplikasi?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal', style: TextStyle(color: textGrey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  /// Widget untuk membuat BottomNavigationBar dengan style konsisten
  static Widget buildBottomNavigationBar({
    required BuildContext context,
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      backgroundColor: cardWhite,
      selectedItemColor: primaryBlue,
      unselectedItemColor: primaryBlue.withValues(alpha: 0.5),
      type: BottomNavigationBarType.shifting,
      items: [
        BottomNavigationBarItem(
          backgroundColor: cardWhite,
          icon: const Icon(Icons.home),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          backgroundColor: cardWhite,
          icon: const Icon(Icons.people),
          label: 'Warga',
        ),
        BottomNavigationBarItem(
          backgroundColor: cardWhite,
          icon: const Icon(Icons.store),
          label: 'Market',
        ),
        BottomNavigationBarItem(
          backgroundColor: cardWhite,
          icon: const Icon(Icons.account_balance_wallet),
          label: 'Keuangan',
        ),
        BottomNavigationBarItem(
          backgroundColor: cardWhite,
          icon: const Icon(Icons.history),
          label: 'Riwayat',
        ),
      ],
    );
  }

  // Navigation helper - instant navigation without animation
  static void navigateTo(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  // Navigation replacement helper - for peer navigation
  static void navigateReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  // Dashboard navigation handler - returns from other pages to dashboard
  static void handleDashboardNavigation({
    required BuildContext context,
    required int index,
    required Function(int) setIndex,
    required Widget Function(int) getPage,
  }) {
    if (index == 0) return;
    setIndex(index);

    final page = getPage(index);
    navigateTo(context, page);
    Future.delayed(Duration.zero, () => setIndex(0));
  }

  // Other pages navigation handler - navigate between peer pages
  static void handlePageNavigation({
    required BuildContext context,
    required int index,
    required int currentPageIndex,
    required Function(int) setIndex,
    required Widget Function(int) getPage,
  }) {
    if (index == 0) {
      Navigator.pop(context);
    } else if (index == currentPageIndex) {
      setIndex(currentPageIndex);
    } else {
      navigateReplace(context, getPage(index));
    }
  }

  // ========== THEME DATA ==========

  /// ThemeData lengkap untuk aplikasi
  static ThemeData get themeData {
    return ThemeData(
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: backgroundColor,
      fontFamily: 'Arimo',

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        elevation: 0,
        iconTheme: IconThemeData(color: backgroundColor),
        titleTextStyle: titleMedium,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: cardWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: accentBlue, width: 1.7),
        ),
      ),

      // Input Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardWhite,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: primaryBlue,
        selectedItemColor: cardWhite,
        unselectedItemColor: cardWhite.withValues(alpha: 0.7),
        type: BottomNavigationBarType.shifting,
      ),

      colorScheme: const ColorScheme(
        primary: primaryBlue,
        secondary: accentBlue,
        surface: cardWhite,
        error: Colors.red,
        onPrimary: backgroundColor,
        onSecondary: textBlack,
        onSurface: textBlack,
        onError: Colors.white,
        brightness: Brightness.light,
      ),
    );
  }
}
