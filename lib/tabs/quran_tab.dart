import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/suras_data.dart';
import '../models/sura.dart';
import '../screens/sura_details_screen.dart';
import '../services/recent_suras_service.dart';
import '../widgets/common.dart';

class QuranTab extends StatefulWidget {
  const QuranTab({super.key});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  final TextEditingController _search = TextEditingController();
  List<Sura> _filtered = suras;
  List<Sura> _recent = const [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final numbers = await RecentSurasService.load();
    if (!mounted) return;
    setState(() {
      _recent = numbers.map((n) => suras[n - 1]).toList();
    });
  }

  void _onSearch(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = suras;
      } else {
        _filtered = suras
            .where((s) =>
                s.nameEn.toLowerCase().contains(q) ||
                s.nameAr.contains(q) ||
                s.meaning.toLowerCase().contains(q) ||
                s.number.toString() == q)
            .toList();
      }
    });
  }

  Future<void> _openSura(Sura sura) async {
    FocusScope.of(context).unfocus();
    await RecentSurasService.add(sura.number);
    if (!mounted) return;
    await Navigator.pushNamed(
      context,
      SuraDetailsScreen.routeName,
      arguments: sura,
    );
    _loadRecent();
  }

  @override
  Widget build(BuildContext context) {
    final searching = _search.text.trim().isNotEmpty;
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: TabHeader()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              style: const TextStyle(color: AppColors.white),
              cursorColor: AppColors.gold,
              decoration: InputDecoration(
                hintText: 'Sura Name',
                hintStyle: const TextStyle(color: AppColors.grey),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: AppColors.gold),
                filled: true,
                fillColor: AppColors.blackTransparent,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.gold),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.gold, width: 2),
                ),
              ),
            ),
          ),
        ),
        if (!searching && _recent.isNotEmpty) ...[
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(child: SectionTitle('Most Recently')),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _recent.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) => _RecentCard(
                  sura: _recent[i],
                  onTap: () => _openSura(_recent[i]),
                ),
              ),
            ),
          ),
        ],
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
          sliver: SliverToBoxAdapter(child: SectionTitle('Suras List')),
        ),
        if (_filtered.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('No sura matches your search',
                    style: TextStyle(color: AppColors.grey)),
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => _SuraTile(
              sura: _filtered[i],
              onTap: () => _openSura(_filtered[i]),
            ),
            childCount: _filtered.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}

class _SuraTile extends StatelessWidget {
  final Sura sura;
  final VoidCallback onTap;

  const _SuraTile({required this.sura, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0x1FFFFFFF)),
          ),
        ),
        child: Row(
          children: [
            NumberBadge(text: '${sura.number}'),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sura.nameEn,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${sura.versesCount} Verses  •  ${sura.isMeccan ? 'Meccan' : 'Medinan'}',
                    style: const TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            Text(
              sura.nameAr,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  final Sura sura;
  final VoidCallback onTap;

  const _RecentCard({required this.sura, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gold,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 250,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      sura.nameEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      sura.nameAr,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${sura.versesCount} Verses',
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.menu_book_rounded,
                  size: 64, color: Color(0x66121212)),
            ],
          ),
        ),
      ),
    );
  }
}
