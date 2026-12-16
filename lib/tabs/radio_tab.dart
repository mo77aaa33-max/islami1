import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../core/app_theme.dart';
import '../models/radio_station.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSub;

  late Future<List<RadioStation>> _future;
  String _query = '';
  int? _currentId; // station selected in the player
  int? _loadingId; // station currently buffering
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchRadios();
    _stateSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      final buffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      setState(() {
        _playing = state.playing;
        if (!buffering) _loadingId = null;
      });
    });
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() => _future = ApiService.fetchRadios());
  }

  Future<void> _toggle(RadioStation station) async {
    try {
      if (_currentId == station.id) {
        if (_playing) {
          await _player.pause();
        } else {
          await _player.play();
        }
        return;
      }
      setState(() {
        _currentId = station.id;
        _loadingId = station.id;
      });
      await _player.stop();
      await _player.setUrl(station.url);
      _player.play(); // don't await: play() completes only when stopped
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingId = null;
        _currentId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not play this station')),
      );
    }
  }

  Future<void> _stop() async {
    await _player.stop();
    if (!mounted) return;
    setState(() {
      _currentId = null;
      _loadingId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TabHeader(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            textDirection: TextDirection.rtl,
            style: const TextStyle(color: AppColors.white),
            cursorColor: AppColors.gold,
            decoration: InputDecoration(
              hintText: 'Search reciter / ابحث عن قارئ',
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
                borderSide: const BorderSide(color: AppColors.gold, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FutureBuilder<List<RadioStation>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return ErrorRetry(
                  message:
                      'Could not load the radio stations.\nCheck your internet connection.',
                  onRetry: _retry,
                );
              }
              final stations = snapshot.data!
                  .where((s) => _query.isEmpty || s.name.contains(_query))
                  .toList();
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: stations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final s = stations[i];
                  return _StationCard(
                    station: s,
                    selected: _currentId == s.id,
                    playing: _currentId == s.id && _playing,
                    loading: _loadingId == s.id,
                    onToggle: () => _toggle(s),
                    onStop: _stop,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StationCard extends StatelessWidget {
  final RadioStation station;
  final bool selected;
  final bool playing;
  final bool loading;
  final VoidCallback onToggle;
  final VoidCallback onStop;

  const _StationCard({
    required this.station,
    required this.selected,
    required this.playing,
    required this.loading,
    required this.onToggle,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: selected ? AppColors.gold : AppColors.blackTransparent,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.black,
                    ),
                  )
                : IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor:
                          selected ? AppColors.black : AppColors.gold,
                      foregroundColor:
                          selected ? AppColors.gold : AppColors.black,
                    ),
                    onPressed: onToggle,
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    ),
                  ),
          ),
          if (selected)
            IconButton(
              onPressed: onStop,
              icon: const Icon(Icons.stop_rounded, color: AppColors.black),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              station.name,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.black : AppColors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.radio_rounded,
            color: selected ? AppColors.black : AppColors.gold,
          ),
        ],
      ),
    );
  }
}
