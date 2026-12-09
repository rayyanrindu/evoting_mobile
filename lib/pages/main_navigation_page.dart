import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'dashboard_page.dart';
import 'election_page.dart';
import 'history_page.dart';
import 'user_management_page.dart';
import 'announcement_page.dart';
import 'profile_page.dart';

class MainNavigationPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;

  const MainNavigationPage({
    super.key,
    required this.token,
    required this.user,
  });

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int selectedIndex = 0;
  int? pressedIndex;

  static const Color primaryColor = Color(0xFF245B91);
  static Color get backgroundColor => AppTheme.pageBackground;
  static const Color mutedColor = Color(0xFF8492A6);
  static const Color borderColor = Color(0xFFC5D0DE);

  bool get isAdmin => widget.user['role'] == 'admin';

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      DashboardPage(token: widget.token, user: widget.user),
      ElectionPage(token: widget.token, user: widget.user),
      if (isAdmin)
        UserManagementPage(token: widget.token)
      else
        HistoryPage(token: widget.token),
      AnnouncementPage(token: widget.token, user: widget.user),
      ProfilePage(token: widget.token),
    ];
  }

  final List<_NavItem> adminItems = const [
    _NavItem(label: 'Beranda', icon: Icons.home_rounded),
    _NavItem(label: 'Pemilihan', icon: Icons.how_to_vote_rounded),
    _NavItem(label: 'Pengguna', icon: Icons.groups_rounded),
    _NavItem(label: 'Pengumuman', icon: Icons.campaign_rounded),
    _NavItem(label: 'Profil', icon: Icons.person_rounded),
  ];

  final List<_NavItem> voterItems = const [
    _NavItem(label: 'Beranda', icon: Icons.home_rounded),
    _NavItem(label: 'Pemilihan', icon: Icons.how_to_vote_rounded),
    _NavItem(label: 'Riwayat', icon: Icons.history_rounded),
    _NavItem(label: 'Pengumuman', icon: Icons.campaign_rounded),
    _NavItem(label: 'Profil', icon: Icons.person_rounded),
  ];

  void changePage(int index) {
    if (selectedIndex == index && pressedIndex == null) return;

    setState(() {
      selectedIndex = index;
      pressedIndex = null;
    });
  }

  Widget buildNavItem(_NavItem item, int index) {
    final bool isSelected = selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => changePage(index),
        onTapDown: (_) => setState(() => pressedIndex = index),
        onTapCancel: () {
          if (pressedIndex == index) {
            setState(() => pressedIndex = null);
          }
        },
        borderRadius: BorderRadius.circular(15),
        child: AnimatedScale(
          scale: pressedIndex == index ? 0.94 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEAF1F8) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isSelected ? 39 : 34,
                  height: 29,
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    size: isSelected ? 21 : 20,
                    color: isSelected ? Colors.white : mutedColor,
                  ),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected ? primaryColor : mutedColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBottomNavigation(List<_NavItem> items) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: List.generate(
                items.length,
                (index) => buildNavItem(items[index], index),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDesktopNavigation(
    List<_NavItem> items, {
    required bool extended,
  }) {
    return Container(
      color: Colors.white,
      child: NavigationRail(
        backgroundColor: Colors.white,
        extended: extended,
        labelType: extended ? null : NavigationRailLabelType.all,
        selectedIndex: selectedIndex,
        onDestinationSelected: changePage,
        groupAlignment: -1,
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
          child: Row(
            mainAxisSize: extended ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1F8),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.how_to_vote_rounded,
                  color: primaryColor,
                ),
              ),
              if (extended) ...[
                const SizedBox(width: 12),
                const Flexible(
                  child: Text(
                    'E-Voting',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        destinations: [
          for (final item in items)
            NavigationRailDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.icon),
              label: Text(item.label),
            ),
        ],
      ),
    );
  }

  Widget buildWebNavigation(List<_NavItem> items, {required double width}) {
    const Color muted = Color(0xFF9FB0C5);

    return Container(
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF101A2D), Color(0xFF162B47)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 16, 24),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3977E8), Color(0xFF21A7A1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF21A7A1)
                              .withValues(alpha: 0.24),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.how_to_vote_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'E-Voting',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'PORTAL PEMILIHAN',
                          style: TextStyle(
                            color: muted,
                            fontSize: 9,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                'MENU UTAMA',
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            for (var index = 0; index < items.length; index++)
              _WebNavigationItem(
                item: items[index],
                selected: selectedIndex == index,
                onTap: () => changePage(index),
              ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF245B91),
                    child: Text(
                      (widget.user['name']?.toString().isNotEmpty == true
                              ? widget.user['name'].toString()[0]
                              : 'U')
                          .toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user['name']?.toString() ?? 'Pengguna',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isAdmin ? 'Administrator' : 'Pemilih',
                          style: const TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = isAdmin ? adminItems : voterItems;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          backgroundColor: backgroundColor,
          extendBody: false,
          body: isDesktop
              ? Row(
                  children: [
                    buildDesktopNavigation(
                      items,
                      extended: constraints.maxWidth >= 1200,
                    ),
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: borderColor,
                    ),
                    Expanded(
                      child: IndexedStack(
                        index: selectedIndex,
                        children: pages,
                      ),
                    ),
                  ],
                )
              : IndexedStack(index: selectedIndex, children: pages),
          bottomNavigationBar: isDesktop ? null : buildBottomNavigation(items),
        );
      },
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;

  const _NavItem({required this.label, required this.icon});
}

class _WebNavigationItem extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _WebNavigationItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const Color muted = Color(0xFF9FB0C5);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(
                      colors: [Color(0xFF3977E8), Color(0xFF2F5FD1)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              color: selected ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF3977E8).withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 19,
                  color: selected ? Colors.white : muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? Colors.white : muted,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white70,
                    size: 17,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
