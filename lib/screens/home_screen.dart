import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../tabs/hadith_tab.dart';
import '../tabs/quran_tab.dart';
import '../tabs/radio_tab.dart';
import '../tabs/sebha_tab.dart';
import '../tabs/time_tab.dart';
import '../widgets/common.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _tabs = <Widget>[
    QuranTab(),
    HadithTab(),
    SebhaTab(),
    RadioTab(),
    TimeTab(),
  ];

  static const _items = <_NavItem>[
    _NavItem(Icons.menu_book_rounded, 'Quran'),
    _NavItem(Icons.auto_stories_rounded, 'Hadith'),
    _NavItem(Icons.blur_circular_rounded, 'Sebha'),
    _NavItem(Icons.radio_rounded, 'Radio'),
    _NavItem(Icons.access_time_filled_rounded, 'Time'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: _index, children: _tabs),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: AppColors.gold),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: List.generate(_items.length, (i) {
                final selected = i == _index;
                final item = _items[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _index = i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 4),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.blackTransparent
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(66),
                          ),
                          child: Icon(
                            item.icon,
                            color: selected ? AppColors.white : AppColors.black,
                            size: 24,
                          ),
                        ),
                        if (selected) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem(this.icon, this.label);
}
