import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:dekaza_app/view/pages/home_page.dart';
import 'package:dekaza_app/view/pages/favorites_page.dart';
import 'package:dekaza_app/view/pages/cart_page.dart';
import 'package:dekaza_app/view/pages/profile_page.dart';
import 'package:dekaza_app/view/pages/cards_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late PersistentTabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
  }

  List<Widget> _buildScreens() {
    return [const HomePage(), const FavoritesPage(), const CardsPage(), const CartPage(), const ProfilePage()];
  }

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.home),
        title: "Ana Sayfa",
        activeColorPrimary: Colors.red,
        inactiveColorPrimary: Colors.grey,
        activeColorSecondary: Colors.white,
        inactiveColorSecondary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.favorite),
        title: "Favoriler",
        activeColorPrimary: Colors.red,
        inactiveColorPrimary: Colors.grey,
        activeColorSecondary: Colors.white,
        inactiveColorSecondary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.credit_card),
        title: "Kartlarım",
        activeColorPrimary: Colors.red,
        inactiveColorPrimary: Colors.grey,
        activeColorSecondary: Colors.white,
        inactiveColorSecondary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.shopping_cart),
        title: "Sepet",
        activeColorPrimary: Colors.red,
        inactiveColorPrimary: Colors.grey,
        activeColorSecondary: Colors.white,
        inactiveColorSecondary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.person),
        title: "Profil",
        activeColorPrimary: Colors.red,
        inactiveColorPrimary: Colors.grey,
        activeColorSecondary: Colors.white,
        inactiveColorSecondary: Colors.grey,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PersistentTabView(
        context,
        controller: _controller,
        screens: _buildScreens(),
        items: _navBarsItems(),
        decoration: NavBarDecoration(
          borderRadius: BorderRadius.circular(50.0),
          colorBehindNavBar: Colors.black,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 10)],
        ),
        margin: const EdgeInsets.all(16),
        navBarHeight: 80,
        confineToSafeArea: false,
        backgroundColor: Colors.white,
        handleAndroidBackButtonPress: true,
        resizeToAvoidBottomInset: true,
        stateManagement: true,
        hideNavigationBarWhenKeyboardAppears: true,
        popBehaviorOnSelectedNavBarItemPress: PopBehavior.all,
        animationSettings: const NavBarAnimationSettings(navBarItemAnimation: ItemAnimationSettings(duration: Duration(milliseconds: 200), curve: Curves.ease)),
        navBarStyle: NavBarStyle.style7,
      ),
    );
  }
}
