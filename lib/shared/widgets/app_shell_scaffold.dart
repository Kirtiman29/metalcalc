import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo_mark.dart';

/// Persistent 5-tab navigation shell matching the Stitch UI mobile tab layout:
/// Home, Calculate, History, Reports, Settings.
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static const List<({String title, IconData icon, IconData activeIcon, String label})>
      _tabs = [
    (
      title: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Home',
    ),
    (
      title: 'Calculate',
      icon: Icons.calculate_outlined,
      activeIcon: Icons.calculate,
      label: 'Calculate',
    ),
    (
      title: 'Calculation History',
      icon: Icons.history_outlined,
      activeIcon: Icons.history,
      label: 'History',
    ),
    (
      title: 'Reports',
      icon: Icons.description_outlined,
      activeIcon: Icons.description,
      label: 'Reports',
    ),
    (
      title: 'Settings Dashboard',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
      label: 'Settings',
    ),
  ];

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final activeTab = _tabs[navigationShell.currentIndex];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: metrology.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: Row(
          children: [
            const AppLogoMark(size: 36, borderRadius: 9),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activeTab.title,
                    style: AppTextStyles.headlineSm(scheme.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: scheme.tertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'METROLOGY CORE ${AppConstants.coreVersion.toUpperCase()}',
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: metrology.calibratedBorder,
          ),
        ),
      ),
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: metrology.surfaceContainerLowest,
          border: Border(
            top: BorderSide(color: metrology.calibratedBorder, width: 1),
          ),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.0,
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
                final isSelected = states.contains(WidgetState.selected);
                final isNarrow = MediaQuery.sizeOf(context).width < 360;
                return AppTextStyles.labelSm(
                  isSelected ? scheme.primary : scheme.onSurfaceVariant,
                ).copyWith(
                  fontSize: isNarrow ? 9.5 : 11,
                  letterSpacing: isNarrow ? 0 : null,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                );
              }),
            ),
            child: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              destinations: _tabs
                  .map(
                    (tab) => NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.activeIcon),
                      label: tab.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}
