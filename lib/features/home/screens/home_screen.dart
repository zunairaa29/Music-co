
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_colors.dart';
import '../../search/screens/search_screen.dart';
import '../services/audio_player_service.dart';
import '../widgets/mini_player_widget.dart';

class HomeScreen extends StatefulWidget {
  final String? firstName;
  final bool? isDarkMode;
  final ValueChanged<bool>? onThemeChanged;

  // Active room information.
  final String? activeRoomCode;
  final String? roomPartnerName;

  // Room navigation callbacks.
  final VoidCallback? onCreateRoom;
  final VoidCallback? onJoinRoom;
  final VoidCallback? onOpenRoom;

  const HomeScreen({
    super.key,
    this.firstName,
    this.isDarkMode,
    this.onThemeChanged,
    this.activeRoomCode,
    this.roomPartnerName,
    this.onCreateRoom,
    this.onJoinRoom,
    this.onOpenRoom,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {
  int _selectedTab = 0;

  String? _currentSong;
  String? _currentArtwork;

  bool _isPlaying = false;
  bool _isLoadingAudio = false;

  int? _currentSongIndex;

  Duration _audioDuration = Duration.zero;

  final AudioPlayerService _audioService = AudioPlayerService();

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<dynamic>? _playerStateSubscription;

  // DEMO SONGS

  final List<Map<String, String>> songs = [
    {
      'title': 'Neon Chai Afternoon',
      'duration': '1:05',
      'artwork': 'neon',
      'audioUrl': 'https://wsos.app/media/music/porch-light.m4a',
    },
    {
      'title': 'Midnight Rickshaw',
      'duration': '1:03',
      'artwork': 'midnight',
      'audioUrl': 'https://wsos.app/media/music/sunday-steam.m4a',
    },
    {
      'title': 'Paper Moon Cassette',
      'duration': '1:05',
      'artwork': 'moon',
      'audioUrl': 'https://wsos.app/media/music/slow-burn-signal.m4a',
    },
    {
      'title': 'Lahore Rain',
      'duration': '1:05',
      'artwork': 'rain',
      'audioUrl': 'https://wsos.app/media/music/ember-lounge.m4a',
    },
  ];

  // MORE TO EXPLORE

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
    {
      'title': 'DJ Mode',
      'description': 'Take turns controlling playback.',
    },
    {
      'title': 'Daily Song',
      'description': 'A new song to discover each day.',
    },
    {
      'title': 'Music Roulette',
      'description': 'Random songs to enjoy together.',
    },
    {
      'title': 'Listening Streak',
      'description': 'Count your days of shared listening.',
    },
    {
      'title': 'Sleep Timer',
      'description': 'Stop the music after a set time.',
    },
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

  // INITIALIZE AUDIO PLAYER

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _positionSubscription = _audioService.positionStream.listen((position) {
      if (!mounted) return;
      setState(() {});
    });

    _durationSubscription = _audioService.durationStream.listen((duration) {
      if (!mounted) return;

      setState(() {
        _audioDuration = duration ?? Duration.zero;
      });
    });

    _playerStateSubscription =
        _audioService.playerStateStream.listen((state) {
      if (!mounted) return;

      setState(() {
        _isPlaying = state.playing;
      });
    });
  }

  // REBUILD WHEN THE KEYBOARD OPENS OR CLOSES

  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  // DISPOSE AUDIO PLAYER

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();

    unawaited(_audioService.dispose());

    super.dispose();
  }

  // GET SIGNED-IN USER'S NAME

  String get _displayName {
    final name = widget.firstName?.trim();

    return name == null || name.isEmpty ? 'there' : name;
  }

  // CHECK WHETHER A ROOM IS ACTIVE

  bool get _hasActiveRoom {
    return widget.activeRoomCode != null &&
        widget.activeRoomCode!.trim().isNotEmpty;
  }

  // THEME COLORS

  bool get isDark =>
      widget.isDarkMode ?? Theme.of(context).brightness == Brightness.dark;

  Color get background =>
      isDark ? AppColors.darkBackground : Colors.white;

  Color get surface =>
      isDark ? AppColors.darkSurface : Colors.white;

  Color get textColor =>
      isDark ? AppColors.darkTextColor : AppColors.darkText;

  Color get secondaryText =>
      isDark ? const Color(0xFFAAA1C5) : const Color(0xFF777091);

  Color get borderColor =>
      isDark ? const Color(0xFF080611) : const Color(0xFF211A35);

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    final bool isKeyboardVisible =
        MediaQueryData.fromView(View.of(context)).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _selectedTab == 1
                        ? SearchScreen(
                            isDark: isDark,
                            firstName: widget.firstName,
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              12,
                              20,
                              20,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTopBar(),
                                const SizedBox(height: 24),
                                _buildWelcome(),
                                const SizedBox(height: 22),

                                // NORMAL OR ACTIVE ROOM CARD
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

                  // FLOATING CHAT BUTTON

                  if (!isKeyboardVisible)
                    Positioned(
                      right: 22,
                      bottom: 20,
                      child: _buildQuickActionButton(),
                    ),
                ],
              ),
            ),

            // MINI PLAYER

            if (_currentSong != null) _buildMiniPlayer(),

            // BOTTOM NAVIGATION

            if (!isKeyboardVisible) _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // TOP BAR

  Widget _buildTopBar() {
    return Row(
      children: [
        SizedBox(
          width: 42,
          height: 42,
          child: SvgPicture.asset(
            'assets/images/music_co_logo.svg',
            fit: BoxFit.contain,
          ),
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
              widget.firstName != null &&
                      widget.firstName!.trim().isNotEmpty
                  ? widget.firstName!.trim()[0].toUpperCase()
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
          widget.onThemeChanged?.call(!isDark);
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
            isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
            color: const Color(0xFF211A35),
            size: 23,
          ),
        ),
      ),
    );
  }

  // WELCOME SECTION

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5),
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
          'Hi $_displayName, listen to the same song at the same time, '
          'wherever you both are.',
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: secondaryText,
          ),
        ),
      ],
    );
  }

  // ROOM SECTION
  // Shows the normal room card when no room is active.
  // Shows the Your Room card when an active room code is provided.

  Widget _buildRoomSection() {
    if (_hasActiveRoom) {
      return _buildActiveRoomCard();
    }

    return _buildCreateJoinRoomCard();
  }

  // NORMAL CREATE OR JOIN ROOM CARD

  Widget _buildCreateJoinRoomCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2.3),
        borderRadius: BorderRadius.circular(21),
        boxShadow: const [
          BoxShadow(
            color: AppColors.orange,
            offset: Offset(0, 5),
          ),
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
            style: TextStyle(
              fontSize: 14,
              color: secondaryText,
            ),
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
                  onTap: _handleCreateRoom,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRoomButton(
                  'Join with code',
                  surface,
                  textColor,
                  const Color(0xFF80D0C7),
                  onTap: _handleJoinRoom,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ACTIVE ROOM CARD

  Widget _buildActiveRoomCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: borderColor, width: 2.3),
        borderRadius: BorderRadius.circular(21),
        boxShadow: const [
          BoxShadow(
            color: AppColors.orange,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Color(0xFF36B87A),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'YOUR ROOM',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.activeRoomCode!,
            style: TextStyle(
              color: textColor,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          if (widget.roomPartnerName != null &&
              widget.roomPartnerName!.trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              'Listening with ${widget.roomPartnerName}',
              style: TextStyle(
                color: secondaryText,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: _buildRoomButton(
              'Open room',
              AppColors.primary,
              Colors.white,
              AppColors.yellow,
              onTap: _handleOpenRoom,
            ),
          ),
        ],
      ),
    );
  }

  // ROOM BUTTON

  Widget _buildRoomButton(
    String title,
    Color buttonColor,
    Color foreground,
    Color shadowColor, {
    required VoidCallback onTap,
  }) {
    return Material(
      color: buttonColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: buttonColor,
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: const Offset(0, 4),
              ),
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

  // ROOM BUTTON ACTIONS

  void _handleCreateRoom() {
    if (widget.onCreateRoom != null) {
      widget.onCreateRoom!();
    } else {
      _showComingSoon('Create Room');
    }
  }

  void _handleJoinRoom() {
    if (widget.onJoinRoom != null) {
      widget.onJoinRoom!();
    } else {
      _showComingSoon('Join Room');
    }
  }

  void _handleOpenRoom() {
    if (widget.onOpenRoom != null) {
      widget.onOpenRoom!();
    } else {
      _showComingSoon('Open Room');
    }
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature screen is not connected yet.'),
      ),
    );
  }

  // PICK A SONG SECTION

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

  // SECTION HEADING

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
        Text(
          subtitle,
          style: TextStyle(
            color: secondaryText,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // SONG CARD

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
            style: TextStyle(
              fontSize: 12,
              color: secondaryText,
            ),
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
                  if (isCurrentSong) {
                    _togglePlayback();
                  } else {
                    _playSong(index);
                  }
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
                    color: isDark
                        ? const Color(0xFF211A35)
                        : Colors.white,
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
                border: Border.all(
                  color: AppColors.yellow,
                  width: 17,
                ),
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
              child: Container(
                height: 65,
                color: const Color(0xFF292633),
              ),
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
                border: Border.all(
                  color: AppColors.pink,
                  width: 17,
                ),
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

  // MORE TO EXPLORE SECTION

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

  // FLOATING HOME SHORTCUT

  Widget _buildQuickActionButton() {
    return Semantics(
      label: 'Open listening activity',
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Listening activity coming soon!'),
            ),
          );
        },
        child: SizedBox(
          width: 62,
          height: 72,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    border: Border.all(color: borderColor, width: 2),
                    borderRadius: BorderRadius.circular(21),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.primary,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.album_rounded,
                    color: Color(0xFF211A35),
                    size: 34,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: -3,
                child: Container(
                  width: 25,
                  height: 25,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.pink,
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor, width: 2),
                  ),
                  child: const Text(
                    '1',
                    style: TextStyle(
                      color: Color(0xFF211A35),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PLAY A SONG

  Future<void> _playSong(int index) async {
    final song = songs[index];

    setState(() {
      _currentSongIndex = index;
      _currentSong = song['title'];
      _currentArtwork = song['artwork'];
      _audioDuration = Duration.zero;
      _isPlaying = false;
      _isLoadingAudio = true;
    });

    try {
      await _audioService.loadSong(song['audioUrl']!);

      if (!mounted) return;

      setState(() {
        _isLoadingAudio = false;
      });

      _startPlayback();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingAudio = false;
        _isPlaying = false;
      });

      _showAudioError();
    }
  }

  // START PLAYBACK

  void _startPlayback() {
    _audioService.play().catchError((error) {
      if (!mounted) return;

      setState(() {
        _isPlaying = false;
      });

      _showAudioError();
    });
  }

  // TOGGLE PLAY AND PAUSE

  void _togglePlayback() {
    if (_isLoadingAudio) return;
    if (_currentSongIndex == null) return;

    if (_audioService.isPlaying) {
      _audioService.pause();
    } else {
      _startPlayback();
    }
  }

  // CHANGE SONG

  void _changeSong(int direction) {
    if (songs.isEmpty) return;

    final currentIndex = _currentSongIndex ?? 0;

    final nextIndex =
        (currentIndex + direction + songs.length) % songs.length;

    _playSong(nextIndex);
  }

  // SEEK THROUGH SONG

  void _seekTo(double seconds) {
    _audioService.seek(
      Duration(milliseconds: (seconds * 1000).round()),
    );
  }

  // SHOW AUDIO ERROR

  void _showAudioError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Unable to play this demo track. Please check your internet connection.',
        ),
      ),
    );
  }

  // FORMAT DURATION

  String _formatDuration(double seconds) {
    final total = seconds.floor();

    final minutes = total ~/ 60;
    final remainingSeconds = total % 60;

    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // MINI PLAYER

  Widget _buildMiniPlayer() {
    final partner = widget.roomPartnerName?.trim();

    final subtitle = partner != null && partner.isNotEmpty
        ? 'With $partner · '
            '${_formatDuration(_audioService.currentPosition.inMilliseconds / 1000)}'
        : 'With Sara · '
            '${_formatDuration(_audioService.currentPosition.inMilliseconds / 1000)}';

    return MiniPlayerWidget(
      songTitle: _currentSong ?? '',
      subtitle: subtitle,
      artwork: _buildArtwork(_currentArtwork ?? 'neon'),
      isPlaying: _isPlaying,
      backgroundColor:
          isDark ? AppColors.darkSurface : const Color(0xFFF5F0FF),
      textColor: textColor,
      secondaryTextColor: secondaryText,
      borderColor: borderColor,
      shadowColor: AppColors.orange,
      buttonColor: AppColors.orange,
      buttonIconColor: const Color(0xFF211A35),
      onPlayPause: _togglePlayback,
      onExpand: _showExpandedPlayer,
    );
  }

  // EXPANDED MUSIC PLAYER

  void _showExpandedPlayer() {
    if (_currentSongIndex == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final song = songs[_currentSongIndex!];

            final actualDuration =
                _audioDuration.inMilliseconds > 0
                    ? _audioDuration.inMilliseconds / 1000
                    : 65.0;

            final safeDuration =
                actualDuration > 0 ? actualDuration : 1.0;

            return Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                24,
                14,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: BoxDecoration(
                color: background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                border: Border.all(color: borderColor, width: 2),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // HEADER

                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: textColor,
                            size: 30,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'NOW PLAYING',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ALBUM ARTWORK

                    AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: _buildArtwork(
                          song['artwork'] ?? 'neon',
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // SONG TITLE

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        song['title'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'With Sara',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // LIVE PROGRESS SLIDER

                    StreamBuilder<Duration>(
                      stream: _audioService.positionStream,
                      initialData: _audioService.currentPosition,
                      builder: (context, positionSnapshot) {
                        final currentPosition =
                            positionSnapshot.data?.inMilliseconds
                                    .toDouble() ??
                                0;

                        final currentSeconds =
                            (currentPosition / 1000)
                                .clamp(0.0, safeDuration);

                        return SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.primary,
                            inactiveTrackColor:
                                secondaryText.withValues(alpha: 0.25),
                            thumbColor: AppColors.orange,
                            overlayColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            trackHeight: 4,
                          ),
                          child: Slider(
                            min: 0,
                            max: safeDuration,
                            value: currentSeconds,
                            onChanged: (value) {
                              _seekTo(value);
                              setSheetState(() {});
                            },
                            onChangeEnd: _seekTo,
                          ),
                        );
                      },
                    ),

                    // PLAYBACK TIME

                    StreamBuilder<Duration>(
                      stream: _audioService.positionStream,
                      initialData: _audioService.currentPosition,
                      builder: (context, snapshot) {
                        final seconds =
                            (snapshot.data?.inMilliseconds ?? 0) / 1000;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(seconds),
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                _formatDuration(safeDuration),
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    // PLAYBACK CONTROLS

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () {
                            _changeSong(-1);
                            setSheetState(() {});
                          },
                          icon: Icon(
                            Icons.skip_previous_rounded,
                            color: textColor,
                            size: 38,
                          ),
                        ),

                        const SizedBox(width: 24),

                        GestureDetector(
                          onTap: () {
                            _togglePlayback();
                            setSheetState(() {});
                          },
                          child: Container(
                            width: 66,
                            height: 66,
                            decoration: BoxDecoration(
                              color: AppColors.orange,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: borderColor,
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.primary,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              _isLoadingAudio
                                  ? Icons.hourglass_top_rounded
                                  : _isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                              color: const Color(0xFF211A35),
                              size: 36,
                            ),
                          ),
                        ),

                        const SizedBox(width: 24),

                        IconButton(
                          onPressed: () {
                            _changeSong(1);
                            setSheetState(() {});
                          },
                          icon: Icon(
                            Icons.skip_next_rounded,
                            color: textColor,
                            size: 38,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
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
          BoxShadow(
            color: AppColors.yellow,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = _selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (index == 2 || index == 3) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${items[index]['label']} screen is not connected yet.',
                      ),
                    ),
                  );
                  return;
                }

                setState(() {
                  _selectedTab = index;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.yellow
                      : Colors.transparent,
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
                      color: selected
                          ? const Color(0xFF211A35)
                          : Colors.white,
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
