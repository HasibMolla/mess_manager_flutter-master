import 'package:flutter/material.dart';
import 'package:mass_manager/core/constants/colors.dart';
import 'package:mass_manager/features/chat/screens/chat_screen.dart';
import 'package:mass_manager/features/group/screens/group_dashboard_screen.dart';
import 'package:mass_manager/features/notice/screens/notice_screen.dart';
import 'package:mass_manager/features/settings/screens/settings_screen.dart';

class NavigationBarWidgets extends StatefulWidget {
  final int? selectedIndex;

  NavigationBarWidgets({this.selectedIndex});

  @override
  _NavigationBarWidgetsState createState() => _NavigationBarWidgetsState();
}

class _NavigationBarWidgetsState extends State<NavigationBarWidgets> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Widget _currentScreen;

  int _selectedIndex = 0;
  bool _hideNavigationBar = false;

  @override
  void initState() {
    super.initState();

    if (widget.selectedIndex != null) {
      _selectedIndex = widget.selectedIndex!;
    }

    _currentScreen = _getScreenByIndex(_selectedIndex);
  }

  Widget _getScreenByIndex(int index) {
    switch (index) {
      case 0:
        return GroupDashboardScreen();
      case 1:
        return NoticeScreen();
      case 2:
        return GroupChatScreen();
      case 3:
        return SettingsScreen();
      default:
        return GroupDashboardScreen();
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _currentScreen = _getScreenByIndex(index);
      _hideNavigationBar = true;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && _selectedIndex == index) {
        setState(() {
          _hideNavigationBar = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        key: _scaffoldKey,
        body: Stack(
          children: [
            _currentScreen,
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              left: 0,
              right: 0,
              bottom: _hideNavigationBar ? -kBottomNavigationBarHeight : 0,
              child: BottomNavigationBar(
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.notifications_outlined),
                    activeIcon: Icon(Icons.notifications),
                    label: 'Notices',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.chat_bubble_outline),
                    activeIcon: Icon(Icons.chat_bubble),
                    label: 'Chat',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings_outlined),
                    activeIcon: Icon(Icons.settings),
                    label: 'Settings',
                  ),
                ],
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                backgroundColor: Colors.white,
                unselectedItemColor: Colors.grey,
                selectedItemColor: AppColors.primary,
                selectedFontSize: 14,
                unselectedFontSize: 12,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}