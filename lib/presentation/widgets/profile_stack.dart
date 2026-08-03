import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';
import '../../domain/entity/user_entity.dart';
import 'profile_card.dart';

class ProfileStack extends StatefulWidget {
  final List<UserEntity> users;
  final int currentIndex;
  final Function(bool isLike) onSwipe;
  final VoidCallback onUndo;
  final Function(UserEntity) onDetailTap;
  final VoidCallback onRoseTap;

  const ProfileStack({
    super.key,
    required this.users,
    required this.currentIndex,
    required this.onSwipe,
    required this.onUndo,
    required this.onDetailTap,
    required this.onRoseTap,
  });

  @override
  State<ProfileStack> createState() => _ProfileStackState();
}

class _ProfileStackState extends State<ProfileStack> with TickerProviderStateMixin {
  Offset _dragOffset = Offset.zero;
  Offset? _touchPosition;
  bool _isDragging = false;
  double _cardScrollOffset = 0.0;
  late AnimationController _springController;
  late Animation<Offset> _springAnimation;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _springAnimation = Tween<Offset>(begin: Offset.zero, end: Offset.zero).animate(
      CurvedAnimation(parent: _springController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _springController.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails details) {
    if (_springController.isAnimating) return;
    setState(() {
      _isDragging = true;
      _touchPosition = details.localPosition;
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_springController.isAnimating) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onDragEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
    });

    final threshold = 120.0;
    if (_dragOffset.dx > threshold) {
      // Swipe Right (Like)
      _animateExit(true);
    } else if (_dragOffset.dx < -threshold) {
      // Swipe Left (Nope)
      _animateExit(false);
    } else {
      // Spring back
      _springAnimation = Tween<Offset>(
        begin: _dragOffset,
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: _springController, curve: Curves.easeOutBack),
      )..addListener(() {
          setState(() {
            _dragOffset = _springAnimation.value;
          });
        });
      _springController.forward(from: 0.0);
    }
  }

  void _animateExit(bool isLike) {
    final exitX = isLike ? 500.0 : -500.0;
    final exitY = _dragOffset.dy;

    _springAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(exitX, exitY),
    ).animate(
      CurvedAnimation(parent: _springController, curve: Curves.easeOut),
    )..addListener(() {
        setState(() {
          _dragOffset = _springAnimation.value;
        });
      });

    _springController.forward(from: 0.0).then((_) {
      widget.onSwipe(isLike);
      setState(() {
        _dragOffset = Offset.zero;
        _touchPosition = null;
        _cardScrollOffset = 0.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final users = widget.users;
    final index = widget.currentIndex;

    if (index >= users.length) return const SizedBox.shrink();

    final cardCount = users.length - index;

    return Stack(
      clipBehavior: Clip.none,
      children: List.generate(
        min(cardCount, 3), // max 3 cards rendered
        (i) {
          final reverseIndex = min(cardCount, 3) - 1 - i;
          final userIndex = index + reverseIndex;
          final user = users[userIndex];

          if (reverseIndex == 0) {
            // TOP DRAGGABLE CARD
            final angle = (_dragOffset.dx / 200.0) * (15 * pi / 180);
            final rotationMatrix = Matrix4.rotationZ(angle);
            final double marginRatio = _springController.isAnimating || _isDragging
                ? 1.0 
                : max(0.0, 1.0 - (_cardScrollOffset / 120.0));
            final double currentMargin = 16.0 * marginRatio;
            final double currentBorderRadius = AppRadius.photoCard * marginRatio;

            return Positioned.fill(
              child: GestureDetector(
                onHorizontalDragStart: _onDragStart,
                onHorizontalDragUpdate: _onDragUpdate,
                onHorizontalDragEnd: _onDragEnd,
                child: Transform(
                  transform: rotationMatrix..translate(_dragOffset.dx, _dragOffset.dy),
                  alignment: Alignment.center,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (ScrollNotification notification) {
                            if (notification.depth == 0) {
                              setState(() {
                                _cardScrollOffset = notification.metrics.pixels;
                              });
                            }
                            return false;
                          },
                          child: Padding(
                            padding: EdgeInsets.all(currentMargin),
                            child: ProfileCard(
                              user: user,
                              onUndoTap: widget.onUndo,
                              onInfoTap: () => widget.onDetailTap(user),
                              onCardTap: () => widget.onDetailTap(user),
                              onRoseTap: widget.onRoseTap,
                              borderRadius: currentBorderRadius,
                            ),
                          ),
                        ),
                      ),

                      // Swipe Stamp overlays
                      if (_dragOffset.dx.abs() > 20)
                        _buildStampOverlay(_dragOffset.dx > 0),

                      // Touch Thumb indicator
                      if (_isDragging && _touchPosition != null)
                        Positioned(
                          left: _touchPosition!.dx - 13.0,
                          top: _touchPosition!.dy - 13.0,
                          child: Container(
                            width: 26.0,
                            height: 26.0,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.0),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40000000),
                                  blurRadius: 6.0,
                                  offset: Offset(0, 2),
                                )
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          } else {
            // BACKGROUND PEEKING CARDS
            final double scale = 1.0 - (reverseIndex * 0.04);
            final double offset = reverseIndex * -6.0;

            return Positioned.fill(
              child: Transform.translate(
                offset: Offset(0, offset),
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.bottomCenter,
                  child: IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ProfileCard(
                        user: user,
                        onUndoTap: () {},
                        onInfoTap: () {},
                        onRoseTap: () {},
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildStampOverlay(bool isLike) {
    final stampText = isLike ? 'LIKE' : 'NOPE';
    final stampColor = isLike ? AppColors.accentGreen : AppColors.accentRed;
    final alignment = isLike ? Alignment.topRight : Alignment.topLeft;
    final double angle = isLike ? -18.0 : 18.0;
    
    // Fade stamp in as drag distance increases
    final double opacity = min(_dragOffset.dx.abs() / 100.0, 1.0);

    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.only(top: 40.0, left: 24.0, right: 24.0),
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: angle * pi / 180,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                decoration: BoxDecoration(
                  border: Border.all(color: stampColor, width: 3.0),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  stampText,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    color: stampColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
