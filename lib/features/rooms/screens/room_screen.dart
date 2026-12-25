import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_colors.dart';
import '../../../models/room.dart';
import '../services/room_repository.dart';

class RoomScreen extends StatefulWidget {
  final bool isDark;
  final String? firstName;
  final ValueChanged<bool>? onThemeChanged;
  final ValueChanged<Room>? onRoomOpened;

  final VoidCallback? onHomeTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onChatTap;

  const RoomScreen({
    super.key,
    required this.isDark,
    this.firstName,
    this.onThemeChanged,
    this.onRoomOpened,
    this.onHomeTap,
    this.onSearchTap,
    this.onProfileTap,
    this.onChatTap,
  });

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen>
    with WidgetsBindingObserver {

  final RoomRepository _roomRepository = RoomRepository();
  final TextEditingController _codeController = TextEditingController();

  bool _isCreating = false;
  bool _isJoining = false;

  bool get _isLoading => _isCreating || _isJoining;

  Color get background =>
      widget.isDark ? AppColors.darkBackground : Colors.white;

  Color get surface =>
      widget.isDark ? AppColors.darkSurface : Colors.white;

  Color get textColor =>
      widget.isDark ? AppColors.darkTextColor : AppColors.darkText;

  Color get secondaryText => widget.isDark
      ? const Color(0xFFAAA1C5)
      : const Color(0xFF777091);

  Color get borderColor =>
      widget.isDark ? const Color(0xFF080611) : const Color(0xFF211A35);

  String get _profileInitial {
    final name = widget.firstName?.trim();

    return name == null || name.isEmpty
        ? 'A'
        : name[0].toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible =
        MediaQuery.of(context).viewInsets.bottom > 0;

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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        110,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTopBar(),

                          const SizedBox(height: 30),

                          _buildHeading(),

                          const SizedBox(height: 28),

                          // CREATE ROOM CARD

                          _buildCard(
                            title: 'Create a room',
                            description:
                                'You get a code. Send it to the other person.',
                            shadowColor: AppColors.orange,
                            child: _buildButton(
                              title: 'Create room',
                              onPressed: _createRoom,
                              isLoading: _isCreating,
                            ),
                          ),

                          const SizedBox(height: 22),

                          // JOIN ROOM CARD

                          _buildCard(
                            title: 'Join a room',
                            description:
                                'Enter the code you were sent, like MC-4821.',
                            shadowColor: AppColors.teal,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildCodeField(),
                                ),

                                const SizedBox(width: 12),

                                SizedBox(
                                  width: 78,
                                  child: _buildButton(
                                    title: 'Join',
                                    onPressed: _joinRoom,
                                    isLoading: _isJoining,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // FLOATING CHAT BUTTON

                  if (!keyboardVisible)
                    Positioned(
                      right: 22,
                      bottom: 20,
                      child: _buildChatButton(),
                    ),
                ],
              ),
            ),

            // BOTTOM NAVIGATION

            if (!keyboardVisible)
              _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // TOP BAR
  // --------------------------------------------------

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
          'Room',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),

        const Spacer(),

        _buildThemeButton(),

        const SizedBox(width: 12),

        _buildProfileAvatar(),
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
            border: Border.all(
              color: borderColor,
              width: 2,
            ),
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

  // PROFILE AVATAR

  Widget _buildProfileAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            AppColors.pink,
            AppColors.orange,
          ],
        ),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          _profileInitial,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HEADING
  // --------------------------------------------------

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Listening rooms',
          style: TextStyle(
            color: textColor,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Two people, one private room, one shared playlist position.',
          style: TextStyle(
            color: secondaryText,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // ROOM CODE FIELD
  // --------------------------------------------------

  Widget _buildCodeField() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.yellow,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _codeController,
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.done,
        maxLength: 16,
        onSubmitted: (_) => _joinRoom(),
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
        decoration: InputDecoration(
          hintText: 'Room code',
          hintStyle: TextStyle(
            color: secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.normal,
            letterSpacing: 0,
          ),
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 13,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ROOM CARD
  // --------------------------------------------------

  Widget _buildCard({
    required String title,
    required String description,
    required Color shadowColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            description,
            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 18),

          child,
        ],
      ),
    );
  }

  // --------------------------------------------------
  // PURPLE ROOM BUTTON
  // --------------------------------------------------

  Widget _buildButton({
    required String title,
    required VoidCallback onPressed,
    required bool isLoading,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: _isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: borderColor,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.yellow,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: isLoading
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FLOATING CHAT BUTTON
  // --------------------------------------------------

  Widget _buildChatButton() {
    return Semantics(
      label: 'Open listening activity',
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          if (widget.onChatTap != null) {
            widget.onChatTap!();
          } else {
            _showMessage('Listening activity coming soon!');
          }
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
                    border: Border.all(
                      color: borderColor,
                      width: 2,
                    ),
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
                    border: Border.all(
                      color: borderColor,
                      width: 2,
                    ),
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

  // --------------------------------------------------
  // BOTTOM NAVIGATION
  // --------------------------------------------------

  Widget _buildBottomNavigation() {
    final items = [
      {
        'icon': Icons.home_rounded,
        'label': 'Home',
      },
      {
        'icon': Icons.search_rounded,
        'label': 'Search',
      },
      {
        'icon': Icons.radio_button_checked,
        'label': 'Room',
      },
      {
        'icon': Icons.person_outline_rounded,
        'label': 'Profile',
      },
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.primary,
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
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
          final selected = index == 2;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                switch (index) {
                  case 0:
                    widget.onHomeTap?.call();
                    break;

                  case 1:
                    widget.onSearchTap?.call();
                    break;

                  case 2:
                    break;

                  case 3:
                    widget.onProfileTap?.call();
                    break;
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.yellow
                      : Colors.transparent,
                  border: selected
                      ? Border.all(
                          color: borderColor,
                          width: 2,
                        )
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

  // --------------------------------------------------
  // CREATE ROOM
  // --------------------------------------------------

  Future<void> _createRoom() async {
    if (_isLoading) return;

    setState(() => _isCreating = true);

    try {
      final userId =
          _roomRepository.requireCurrentUserId(context);

      final room = await _roomRepository.createRoom(
        hostUserId: userId,
      );

      if (!mounted) return;

      setState(() => _isCreating = false);

      _showRoomSuccess(
        title: 'Your room is ready!',
        message:
            'Share this code with the person you want to listen with.',
        room: room,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _isCreating = false);
      _showError(error);
    }
  }

  // --------------------------------------------------
  // JOIN ROOM
  // --------------------------------------------------

  Future<void> _joinRoom() async {
    if (_isLoading) return;

    final code = _codeController.text.trim().toUpperCase();

    if (code.isEmpty) {
      _showMessage('Please enter a room code.');
      return;
    }

    setState(() => _isJoining = true);

    try {
      final userId =
          _roomRepository.requireCurrentUserId(context);

      final room = await _roomRepository.joinRoomByCode(
        code: code,
        userId: userId,
      );

      if (!mounted) return;

      setState(() => _isJoining = false);
      _codeController.clear();

      _showRoomSuccess(
        title: 'You joined the room!',
        message: 'You can now listen together.',
        room: room,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _isJoining = false);
      _showError(error);
    }
  }

  // --------------------------------------------------
  // SUCCESS DIALOG
  // --------------------------------------------------

  void _showRoomSuccess({
    required String title,
    required String message,
    required Room room,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: borderColor,
              width: 2,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? AppColors.darkBackground
                      : const Color(0xFFF1ECFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'ROOM CODE',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    SelectableText(
                      room.code,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                widget.onRoomOpened?.call(room);
              },
              child: const Text(
                'Continue',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // ERROR MESSAGE
  // --------------------------------------------------

  void _showError(Object error) {
    _showMessage(
      error.toString().replaceFirst('Exception: ', ''),
    );
  }

  // --------------------------------------------------
  // SNACKBAR
  // --------------------------------------------------

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}