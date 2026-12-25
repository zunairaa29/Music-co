import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_colors.dart';
import '../../../models/track_metadata.dart';
import '../services/yt_music_metadata_service.dart';

class SearchScreen extends StatefulWidget {
  final bool isDark;
  final String? firstName;
  final ValueChanged<bool>? onThemeChanged;

  const SearchScreen({
    super.key,
    required this.isDark,
    this.firstName,
    this.onThemeChanged,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  late final YtMusicMetadataService _metadataService;

  Timer? _debounce;

  bool _isLoading = false;
  String? _errorMessage;

  List<TrackMetadata> _searchResults = [];

  String _selectedGenre = 'All';

  final List<String> _genres = [
    'All',
    'Lo-fi',
    'Jazz',
    'Retro',
    'Sufi',
    'Indie',
    'Pop',
  ];

  // FEATURED DEMO TRACKS

  final List<Map<String, String>> _featuredTracks = [
    {
      'title': 'Neon Chai Afternoon',
      'genre': 'Lo-fi',
      'duration': '3:42',
      'artwork': 'neon',
    },
    {
      'title': 'Midnight Rickshaw',
      'genre': 'Jazz',
      'duration': '4:18',
      'artwork': 'midnight',
    },
    {
      'title': 'Paper Moon Cassette',
      'genre': 'Retro',
      'duration': '3:05',
      'artwork': 'moon',
    },
    {
      'title': 'Lahore Rain',
      'genre': 'Sufi',
      'duration': '5:01',
      'artwork': 'rain',
    },
    {
      'title': 'Sunday Static',
      'genre': 'Indie',
      'duration': '3:36',
      'artwork': 'static',
    },
    {
      'title': 'Glass Orchard',
      'genre': 'Pop',
      'duration': '4:27',
      'artwork': 'orchard',
    },
  ];

  final List<Color> _shadowColors = [
    AppColors.yellow,
    AppColors.teal,
    AppColors.primary,
    AppColors.orange,
  ];

  @override
  void initState() {
    super.initState();
    _metadataService = YtMusicMetadataService();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _metadataService.dispose();
    super.dispose();
  }

  // THEME COLORS

  Color get background =>
      widget.isDark ? AppColors.darkBackground : Colors.white;

  Color get surface =>
      widget.isDark ? AppColors.darkSurface : Colors.white;

  Color get textColor =>
      widget.isDark ? AppColors.darkTextColor : AppColors.darkText;

  Color get secondaryText =>
      widget.isDark ? const Color(0xFFAAA1C5) : const Color(0xFF777091);

  Color get borderColor =>
      widget.isDark ? const Color(0xFF080611) : const Color(0xFF211A35);

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(),
            const SizedBox(height: 24),
            _buildHeading(),
            const SizedBox(height: 22),
            _buildSearchField(),
            const SizedBox(height: 22),
            _buildGenreFilters(),
            const SizedBox(height: 26),
            _buildResults(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  // TOP BAR

  Widget _buildTopBar() {
    final name = widget.firstName?.trim();

    return Row(
      children: [
        SizedBox(
          width: 42,
          height: 42,
          child: SvgPicture.asset(
            'assets/images/music_co_logo.svg',
            width: 42,
            height: 42,
            fit: BoxFit.contain,
          ),
        ),
        const Spacer(),
        Text(
          'Search',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const Spacer(),
        _buildThemeButton(),
        const SizedBox(width: 12),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.pink, AppColors.orange],
            ),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Center(
            child: Text(
              name != null && name.isNotEmpty
                  ? name[0].toUpperCase()
                  : 'A',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // THEME BUTTON

  Widget _buildThemeButton() {
    return Material(
      color: AppColors.orange,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          widget.onThemeChanged?.call(!widget.isDark);
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(
                color: AppColors.yellow,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            widget.isDark
                ? Icons.wb_sunny_rounded
                : Icons.nightlight_round,
            color: const Color(0xFF211A35),
            size: 23,
          ),
        ),
      ),
    );
  }

  // SEARCH HEADING

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search',
          style: TextStyle(
            color: textColor,
            fontSize: 40,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Find a song to play in your room.',
          style: TextStyle(
            color: secondaryText,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  // SEARCH INPUT

  Widget _buildSearchField() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2.3),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.yellow,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
          color: textColor,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: 'Song or genre',
          hintStyle: TextStyle(color: secondaryText),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.close, color: secondaryText),
                  onPressed: () {
                    _searchController.clear();
                    _debounce?.cancel();

                    setState(() {
                      _searchResults.clear();
                      _errorMessage = null;
                      _isLoading = false;
                    });
                  },
                ),
        ),
        onChanged: _onSearchChanged,
        onSubmitted: (_) => _searchTracks(),
      ),
    );
  }

  // SEARCH INPUT HANDLER

  void _onSearchChanged(String value) {
    setState(() {});

    _debounce?.cancel();

    if (value.trim().isEmpty) {
      setState(() {
        _searchResults.clear();
        _errorMessage = null;
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 500),
      _searchTracks,
    );
  }

  // FETCH SEARCH RESULTS

  Future<void> _searchTracks() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) return;

    _debounce?.cancel();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final searchQuery = _selectedGenre == 'All'
          ? query
          : '$query $_selectedGenre';

      final results = await _metadataService.searchTracks(
        searchQuery,
        limit: 20,
      );

      if (!mounted) return;

      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _searchResults.clear();
        _errorMessage =
            'Unable to search right now. Please try again.';
      });
    }
  }

  // GENRE FILTERS

  Widget _buildGenreFilters() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _genres.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final genre = _genres[index];
          final selected = _selectedGenre == genre;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedGenre = genre;
              });

              if (_searchController.text.trim().isNotEmpty) {
                _searchTracks();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.yellow : surface,
                border: Border.all(
                  color: borderColor,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: AppColors.primary,
                          offset: Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                genre,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF211A35)
                      : textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // SEARCH RESULTS

  Widget _buildResults() {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 50),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Search unavailable',
        description: _errorMessage!,
      );
    }

    if (_searchController.text.trim().isNotEmpty) {
      if (_searchResults.isEmpty) {
        final query = _searchController.text.trim();

        return _buildMessage(
          icon: Icons.music_off_rounded,
          title: 'No songs found',
          description:
              'No songs match “$query”. Try another name or genre.',
        );
      }

      return Column(
        children: _searchResults.map((track) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _buildMetadataTrackCard(track),
          );
        }).toList(),
      );
    }

    final visibleTracks = _selectedGenre == 'All'
        ? _featuredTracks
        : _featuredTracks
            .where((track) => track['genre'] == _selectedGenre)
            .toList();

    return Column(
      children: visibleTracks.asMap().entries.map((entry) {
        final index = _featuredTracks.indexOf(entry.value);

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildFeaturedTrackCard(entry.value, index),
        );
      }).toList(),
    );
  }

  // FEATURED TRACK CARD

  Widget _buildFeaturedTrackCard(
    Map<String, String> track,
    int index,
  ) {
    return Container(
      height: 78,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: _shadowColors[index % _shadowColors.length],
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 53,
            height: 53,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _buildArtwork(track['artwork']!),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track['title']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${track['genre']} · ${track['duration']}',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _buildMetadataOnlyButton(),
        ],
      ),
    );
  }

  // METADATA RESULT CARD

  Widget _buildMetadataTrackCard(TrackMetadata track) {
    return Container(
      height: 78,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: AppColors.yellow,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 53,
            height: 53,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: track.artworkUrl != null
                  ? Image.network(
                      track.artworkUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildArtwork('neon');
                      },
                    )
                  : _buildArtwork('neon'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${track.artist} · ${_formatDuration(track.durationMs)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _buildMetadataOnlyButton(),
        ],
      ),
    );
  }

  // METADATA-ONLY BUTTON

  Widget _buildMetadataOnlyButton() {
    return Tooltip(
      message: 'Playback will be available when an audio source is connected.',
      child: CircleAvatar(
        radius: 16,
        backgroundColor: widget.isDark
            ? const Color(0xFFDCD5EF)
            : const Color(0xFF211A35),
        child: Icon(
          Icons.play_arrow_rounded,
          color: widget.isDark
              ? const Color(0xFF211A35)
              : Colors.white,
          size: 21,
        ),
      ),
    );
  }

  // EMPTY AND ERROR MESSAGES

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 55),
      child: Center(
        child: Column(
          children: [
            Icon(
              icon,
              color: secondaryText,
              size: 48,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: secondaryText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ARTWORK

  Widget _buildArtwork(String type) {
    switch (type) {
      case 'neon':
        return Container(
          color: AppColors.magenta,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.yellow,
                  width: 6,
                ),
              ),
            ),
          ),
        );

      case 'midnight':
        return Stack(
          children: [
            Container(color: AppColors.orange),
            Center(
              child: Container(
                height: 25,
                color: const Color(0xFF292633),
              ),
            ),
            const Positioned(
              right: 7,
              top: 7,
              child: CircleAvatar(
                radius: 7,
                backgroundColor: Colors.white,
              ),
            ),
          ],
        );

      case 'moon':
        return Stack(
          children: [
            Container(color: AppColors.pink),
            const Positioned(
              right: 9,
              top: 8,
              child: CircleAvatar(
                radius: 7,
                backgroundColor: Color(0xFF392653),
              ),
            ),
            Positioned(
              bottom: -12,
              left: -5,
              right: -5,
              child: Container(
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFF392653),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.elliptical(70, 35),
                  ),
                ),
              ),
            ),
          ],
        );

      case 'rain':
        return Container(
          color: AppColors.teal,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.pink,
                  width: 6,
                ),
              ),
            ),
          ),
        );

      case 'static':
        return Container(
          color: AppColors.primary,
          child: Column(
            children: [
              Container(height: 10, color: AppColors.yellow),
              const Spacer(),
              Container(height: 10, color: AppColors.pink),
            ],
          ),
        );

      case 'orchard':
        return Container(
          color: AppColors.teal,
          child: Stack(
            children: [
              const Positioned(
                right: 8,
                top: 8,
                child: CircleAvatar(
                  radius: 6,
                  backgroundColor: AppColors.orange,
                ),
              ),
              Positioned(
                bottom: -12,
                left: -5,
                right: -5,
                child: Container(
                  height: 25,
                  decoration: const BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.elliptical(70, 35),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

      default:
        return Container(color: AppColors.primary);
    }
  }

  // FORMAT DURATION

  String _formatDuration(int? milliseconds) {
    if (milliseconds == null || milliseconds <= 0) {
      return 'Duration unavailable';
    }

    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}