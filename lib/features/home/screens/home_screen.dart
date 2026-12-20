import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';

class HomeScreen extends StatefulWidget {
  final String? firstName;
  final bool? isDarkMode;
  final ValueChanged<bool>? onThemeChanged;

  const HomeScreen({
    super.key,
    this.firstName,
    this.isDarkMode,
    this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;

  String? _currentSong;
  String? _currentArtwork;
  bool _isPlaying = false;

  final List<Map<String, String>> songs = [
    {'title': 'Neon Chai Afternoon', 'duration': '3:42', 'artwork': 'neon'},
    {'title': 'Midnight Rickshaw', 'duration': '4:18', 'artwork': 'midnight'},
    {'title': 'Paper Moon Cassette', 'duration': '3:05', 'artwork': 'moon'},
    {'title': 'Lahore Rain', 'duration': '5:01', 'artwork': 'rain'},
  ];

  final List<Map<String, String>> features = [
    {
      'title': 'Collaborative Playlist',
      'description': 'Add, remove and manage songs together.',
    },
    {
      'title': 'Live Lyrics',
      'description': 'Synced lyrics while a song plays.',
    },
    {
      'title': 'Guess the Song',
      'description': 'A music guessing game for two.',
    },
    {
      'title': 'Our Music Memories',
      'description': 'Songs and listening stats you share.',
    },
    {'title': 'DJ Mode', 'description': 'Take turns controlling playback.'},
    {'title': 'Daily Song', 'description': 'A new song to discover each day.'},
    {
      'title': 'Music Roulette',
      'description': 'Random songs to enjoy together.',
    },
    {
      'title': 'Listening Streak',
      'description': 'Count your days of shared listening.',
    },
    {'title': 'Sleep Timer', 'description': 'Stop the music after a set time.'},
    {
      'title': 'Personal Profiles',
      'description': 'Favourite artists, songs and genres.',
    },
    {
      'title': 'Recently Played',
      'description': 'Your history and shared history.',
    },
    {
      'title': 'Make Playlist',
      'description': 'Build playlists of favourite songs.',
    },
  ];

  final List<Color> shadowColors = [
    AppColors.yellow,
    AppColors.teal,
    AppColors.primary,
    AppColors.orange,
  ];

  bool get isDark =>
      widget.isDarkMode ?? Theme.of(context).brightness == Brightness.dark;

  Color get background => isDark ? AppColors.darkBackground : Colors.white;

  Color get surface => isDark ? AppColors.darkSurface : Colors.white;

  Color get textColor => isDark ? AppColors.darkTextColor : AppColors.darkText;

  Color get secondaryText =>
      isDark ? const Color(0xFFAAA1C5) : const Color(0xFF777091);

  Color get borderColor =>
      isDark ? const Color(0xFF080611) : const Color(0xFF211A35);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 24),
                    _buildWelcome(),
                    const SizedBox(height: 22),
                    _buildRoomSection(),
                    const SizedBox(height: 22),
                    _buildSongSection(),
                    const SizedBox(height: 22),
                    _buildFeaturesSection(),
                    const SizedBox(height: 95),
                  ],
                ),
              ),
            ),

            if (_currentSong != null) _buildMiniPlayer(),

            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // TOP BAR

  Widget _buildTopBar() {
    return Row(
      children: [
        const Icon(
          Icons.graphic_eq_rounded,
          color: AppColors.primary,
          size: 36,
        ),
        const Spacer(),
        Text(
          'Home',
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
              widget.firstName != null && widget.firstName!.isNotEmpty
                  ? widget.firstName![0].toUpperCase()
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

  Widget _buildThemeButton() {
    return Material(
      color: AppColors.orange,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          widget.onThemeChanged?.call(!isDark);
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(color: AppColors.yellow, offset: Offset(0, 4)),
            ],
          ),
          child: Icon(
            isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
            color: const Color(0xFF211A35),
            size: 23,
          ),
        ),
      ),
    );
  }

  // WELCOME

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
          decoration: BoxDecoration(
            color: AppColors.yellow,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Welcome',
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: Color(0xFF211A35),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Hi Alex, listen to the same song at the same time, '
          'wherever you both are.',
          style: TextStyle(fontSize: 15, height: 1.5, color: secondaryText),
        ),
      ],
    );
  }

  // ROOM SECTION

  Widget _buildRoomSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2.3),
        borderRadius: BorderRadius.circular(21),
        boxShadow: const [
          BoxShadow(color: AppColors.orange, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Listen with someone',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Start a private room and share the code.',
            style: TextStyle(fontSize: 14, color: secondaryText),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildRoomButton(
                  'Create room',
                  AppColors.primary,
                  Colors.white,
                  AppColors.yellow,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRoomButton(
                  'Join with code',
                  surface,
                  textColor,
                  const Color(0xFF80D0C7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomButton(
    String title,
    Color buttonColor,
    Color foreground,
    Color shadowColor,
  ) {
    return Material(
      color: buttonColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title feature coming soon!')),
          );
        },
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: buttonColor,
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(color: shadowColor, offset: const Offset(0, 4)),
            ],
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: foreground,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // SONG SECTION

  Widget _buildSongSection() {
    return Column(
      children: [
        _buildSectionHeading('Pick a song', '6 in the queue'),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: songs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 16,
            childAspectRatio: 0.76,
          ),
          itemBuilder: (context, index) {
            final song = songs[index];

            return _buildSongCard(song, index);
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: textColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(subtitle, style: TextStyle(color: secondaryText, fontSize: 14)),
      ],
    );
  }

  Widget _buildSongCard(Map<String, String> song, int index) {
    final isCurrentSong = _currentSong == song['title'];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: shadowColors[index % shadowColors.length],
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildArtwork(song['artwork']!),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            song['duration']!,
            style: TextStyle(fontSize: 12, color: secondaryText),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  song['title']!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  setState(() {
                    if (isCurrentSong) {
                      _isPlaying = !_isPlaying;
                    } else {
                      _currentSong = song['title'];
                      _currentArtwork = song['artwork'];
                      _isPlaying = true;
                    }
                  });
                },
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: isDark
                      ? const Color(0xFFDCD5EF)
                      : const Color(0xFF211A35),
                  child: Icon(
                    isCurrentSong && _isPlaying
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: isDark ? const Color(0xFF211A35) : Colors.white,
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CUSTOM SONG ARTWORK

  Widget _buildArtwork(String type) {
    switch (type) {
      case 'neon':
        return Container(
          color: AppColors.magenta,
          child: Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.yellow, width: 17),
              ),
              child: const Center(
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: AppColors.yellow,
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
              child: Container(height: 65, color: const Color(0xFF292633)),
            ),
            Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );

      case 'moon':
        return Stack(
          children: [
            Container(color: AppColors.pink),
            Positioned(
              right: 22,
              top: 28,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFF392653),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -10,
              right: -10,
              child: Container(
                height: 95,
                decoration: const BoxDecoration(
                  color: Color(0xFF392653),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.elliptical(150, 75),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -48,
              left: -15,
              right: -15,
              child: Container(
                height: 70,
                decoration: const BoxDecoration(
                  color: Color(0xFF302344),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.elliptical(150, 75),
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
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.pink, width: 17),
              ),
              child: const Center(
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.pink,
                ),
              ),
            ),
          ),
        );

      default:
        return Container(color: AppColors.primary);
    }
  }

  // FEATURES

  Widget _buildFeaturesSection() {
    return Column(
      children: [
        _buildSectionHeading('More to explore', '12 features'),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: features.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 16,
            childAspectRatio: 1.55,
          ),
          itemBuilder: (context, index) {
            final feature = features[index];

            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surface,
                border: Border.all(color: borderColor, width: 2),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: shadowColors[index % shadowColors.length],
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    feature['title']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    feature['description']!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // MINI PLAYER

  Widget _buildMiniPlayer() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF5F0FF),
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.orange, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 55,
            height: 55,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _buildArtwork(_currentArtwork ?? 'neon'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentSong ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'With Sara · 0:05',
                  style: TextStyle(color: secondaryText, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildThemeButtonForPlayer(),
        ],
      ),
    );
  }

  Widget _buildThemeButtonForPlayer() {
    return InkWell(
      onTap: () {
        setState(() {
          _isPlaying = !_isPlaying;
        });
      },
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: AppColors.orange,
          border: Border.all(color: borderColor, width: 2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(color: AppColors.primary, offset: Offset(0, 4)),
          ],
        ),
        child: Icon(
          _isPlaying ? Icons.pause : Icons.play_arrow,
          color: const Color(0xFF211A35),
          size: 28,
        ),
      ),
    );
  }

  // BOTTOM NAVIGATION

  Widget _buildBottomNavigation() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.search_rounded, 'label': 'Search'},
      {'icon': Icons.radio_button_checked, 'label': 'Room'},
      {'icon': Icons.person_outline_rounded, 'label': 'Profile'},
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.primary,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: AppColors.yellow, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = _selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTab = index;
                });

                if (index != 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${items[index]['label']} screen coming soon!',
                      ),
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? AppColors.yellow : Colors.transparent,
                  border: selected
                      ? Border.all(color: borderColor, width: 2)
                      : null,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[index]['icon'] as IconData,
                      color: selected ? const Color(0xFF211A35) : Colors.white,
                      size: 24,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      items[index]['label'] as String,
                      style: TextStyle(
                        color: selected
                            ? const Color(0xFF211A35)
                            : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
