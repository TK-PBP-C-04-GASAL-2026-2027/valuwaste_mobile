// =============================================================================
// app_shell.dart - kerangka navigasi: top bar + menu panel + bottom navbar
//
// Hak akses tab & menu mengikuti layout web ValuWaste:
//   - Guest (belum login): Market, Profile (Sign in / Register)
//   - Buyer:               Market, Orders, Transactions, Profile
//   - Seller:              Market, Listings, Transactions, Profile
//   - Admin:               Market, Categories, Transactions, Profile
// =============================================================================
import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../features/aggregation/pages/requests_page.dart';
import '../../features/auth/data/account_client.dart';
import '../../features/auth/data/transport_native.dart'
    if (dart.library.js_interop) '../../features/auth/data/transport_web.dart';
import '../../features/auth/pages/profile_page.dart';
import '../../features/discovery/data/discovery_api.dart';
import '../../features/discovery/models/saved_store.dart';
import '../../features/discovery/pages/market_page.dart';
import '../../features/listings/data/listings_api.dart';
import '../../features/listings/pages/categories_page.dart';
import '../../features/listings/pages/listings_page.dart';
import '../../features/transactions/pages/orders_page.dart';
import '../theme/vw_colors.dart';
import 'app_menu.dart';
import 'shell_scope.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.discoveryApi,
    this.initialRole,
    this.hydrateSession = true,
  });

  final DiscoveryApi? discoveryApi;
  final DemoAccount? initialRole;
  final bool hydrateSession;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _ShellPage {
  const _ShellPage({
    required this.label,
    required this.navLabel,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final String label;
  final String navLabel;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

class _AppShellState extends State<AppShell> {
  late final DiscoveryApi _discoveryApi =
      widget.discoveryApi ?? DiscoveryApi(context.read<CookieRequest>());

  List<_ShellPage> get _pages => [
    _ShellPage(
      label: 'Community market',
      navLabel: 'Market',
      icon: Icons.storefront_outlined,
      selectedIcon: Icons.storefront,
      page: MarketPage(api: _discoveryApi),
    ),
    _ShellPage(
      label: 'My listings',
      navLabel: 'Listings',
      icon: Icons.sell_outlined,
      selectedIcon: Icons.sell,
      page: ListingsPage(),
    ),
    _ShellPage(
      label: 'Orders',
      navLabel: 'Orders',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      page: RequestsPage(),
    ),
    _ShellPage(
      label: 'Transactions',
      navLabel: 'Transactions',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      page: OrdersPage(),
    ),
    _ShellPage(
      label: 'Profile',
      navLabel: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      page: ProfilePage(
        active: _index == 4,
        onSessionChanged: _resetAccountPages,
      ),
    ),
  ];

  int _index = 0;
  final Set<int> _opened = {0};
  DemoAccount? _role;
  int _sessionEpoch = 0;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    SavedStore.instance.attachApi(_discoveryApi);
    if (widget.initialRole != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          SavedStore.instance.syncSession(
            widget.initialRole,
            api: _discoveryApi,
          );
        }
      });
    } else if (widget.hydrateSession) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _hydrateSession();
      });
    }
  }

  Future<void> _hydrateSession() async {
    try {
      final info = await _discoveryApi.fetchSession();
      if (!mounted) return;
      final nextRole = info.authenticated ? info.role : null;
      await SavedStore.instance.syncSession(
        nextRole,
        api: _discoveryApi,
        userId: info.userId,
      );
      if (!mounted) return;
      if (_role != nextRole) {
        setState(() {
          _role = nextRole;
          if (!_canAccessTab(_index, nextRole)) {
            _index = 0;
            _opened.add(0);
          }
        });
      }
    } catch (_) {
      // Tetap sebagai guest jika server tidak terjangkau saat startup.
    }
  }

  bool _canAccessTab(int tabIndex, DemoAccount? role) {
    return switch (tabIndex) {
      0 => true, // Community market (public)
      1 => role == DemoAccount.seller || role == DemoAccount.admin,
      2 => role == DemoAccount.buyer,
      3 => role != null, // Transactions requires login
      4 => true, // Profile / Sign in / Register
      _ => false,
    };
  }

  List<int> get _visibleTabIndices => [
    for (var i = 0; i < _pages.length; i++)
      if (_canAccessTab(i, _role)) i,
  ];

  void _resetAccountPages(DemoAccount? role) {
    SavedStore.instance.syncSession(role, api: _discoveryApi);
    setState(() {
      _role = role;
      _sessionEpoch++;
      if (!_canAccessTab(_index, role)) {
        _index = 0;
      }
      _opened.removeWhere((index) => index != 4);
      _opened.add(_index);
    });
  }

  Future<void> _signOut() async {
    final transport = accountTransport();
    try {
      final client = AccountClient(context.read<CookieRequest>(), transport);
      final profilePage = await client.load('/auth/profile/');
      final logoutForm = profilePage.document.querySelector(
        'form[action*="logout"]',
      );
      if (logoutForm != null) {
        await client.submit(profilePage, logoutForm, {
          for (final input in logoutForm.querySelectorAll('input[name]'))
            input.attributes['name']!: input.attributes['value'] ?? '',
        }, const []);
      }
      if (!mounted) return;
      _resetAccountPages(null);
      setState(() {
        _index = 0;
        _opened.remove(4);
        _opened.add(0);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not sign out. Please try again from Profile.'),
        ),
      );
    } finally {
      transport.close();
    }
  }

  void _select(int index) {
    if (!_canAccessTab(index, _role)) return;
    setState(() {
      _index = index;
      _opened.add(index);
    });
  }

  void _openMenu() {
    showAppMenu(
      context,
      items: [
        for (final i in _visibleTabIndices)
          AppMenuItem(
            label: i == 1 && _role == DemoAccount.admin
                ? 'Waste Categories'
                : _pages[i].label,
            selected: i == _index,
            onTap: () => _select(i),
          ),
      ],
      onSignOut: _role != null ? _signOut : null,
    );
  }

  NavigationDestination _destinationFor(int tabIndex) {
    if (tabIndex == 1 && _role == DemoAccount.admin) {
      return const NavigationDestination(
        icon: Icon(Icons.category_outlined),
        selectedIcon: Icon(Icons.category),
        label: 'Categories',
      );
    }
    final page = _pages[tabIndex];
    return NavigationDestination(
      icon: Icon(page.icon),
      selectedIcon: Icon(page.selectedIcon),
      label: page.navLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    final visibleTabs = _visibleTabIndices;
    final selectedNavIndex = visibleTabs
        .indexOf(_index)
        .clamp(0, visibleTabs.length - 1);

    return ShellScope(
      openMenu: _openMenu,
      selectTab: _select,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _pages.length; i++)
              if (!_opened.contains(i))
                const SizedBox.shrink()
              else if (i == 1 && _role == DemoAccount.admin)
                CategoriesPage(
                  key: ValueKey('categories-$_sessionEpoch'),
                  api: ListingsApi(context.read<CookieRequest>()),
                  showMenu: true,
                )
              else if (i == 4)
                _pages[i].page
              else
                KeyedSubtree(
                  key: ValueKey('tab-$i-$_sessionEpoch'),
                  child: _pages[i].page,
                ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: vw.paper,
            border: Border(top: BorderSide(color: vw.line)),
          ),
          child: NavigationBar(
            selectedIndex: selectedNavIndex,
            onDestinationSelected: (navIndex) => _select(visibleTabs[navIndex]),
            destinations: [
              for (final tabIndex in visibleTabs) _destinationFor(tabIndex),
            ],
          ),
        ),
      ),
    );
  }
}
