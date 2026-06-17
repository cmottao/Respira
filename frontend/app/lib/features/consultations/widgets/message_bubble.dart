import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import 'package:app/core/utils/date_format.dart';
import 'package:app/shared/widgets/respira_text.dart';
import '../models/message.dart';

/// A single chat bubble with a one-shot entrance animation (slide-up + fade).
/// Pass [animated] = false for messages that were already on screen when the
/// chat opened, so only newly arriving messages play the motion.
class MessageBubble extends StatefulWidget {
  final Message message;
  final bool animated;

  const MessageBubble({
    super.key,
    required this.message,
    this.animated = true,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _showTime = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _opacity = CurvedAnimation(parent: _enter, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic));

    if (widget.animated) {
      _enter.forward();
    } else {
      _enter.value = 1.0;
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.isUser;

    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          onTap: () => setState(() => _showTime = !_showTime),
          behavior: HitTestBehavior.opaque,
          child: _BubbleLayout(
            message: widget.message,
            isUser: isUser,
            showTime: _showTime,
          ),
        ),
      ),
    );
  }
}

class _BubbleLayout extends StatelessWidget {
  final Message message;
  final bool isUser;
  final bool showTime;

  const _BubbleLayout({
    required this.message,
    required this.isUser,
    required this.showTime,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.only(
        left: isUser ? 68 : 16,
        right: isUser ? 16 : 68,
        top: 3,
        bottom: 3,
      ),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _AssistantLabel(),
            const SizedBox(height: 5),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: screenWidth * 0.76),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration:
                  isUser ? _userDecoration() : _assistantDecoration(),
              child: Text(
                message.content,
                style: AppTypography.body(
                  size: 14,
                  color: isUser ? Colors.white : AppColors.textPrimary,
                  height: 1.55,
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 160),
            crossFadeState: showTime
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(height: 2),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 5, left: 2, right: 2),
              child: Text(
                formatTime(message.createdAt),
                style: AppTypography.body(
                  size: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static BoxDecoration _userDecoration() => BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );

  static BoxDecoration _assistantDecoration() => const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      );
}

class _AssistantLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryLight, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 11,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 5),
        Text.rich(respiraSpan(size: 11, color: AppColors.textMuted)),
      ],
    );
  }
}

/// Three-dot animated typing indicator. Each dot bounces with a staggered
/// phase offset so the motion reads as a wave rather than a sync pulse.
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key});

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _offsets;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 520),
      ),
    );
    _offsets = _controllers.map((c) {
      return TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween<double>(begin: 0, end: -5)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 45,
        ),
        TweenSequenceItem(
          tween: Tween<double>(begin: -5, end: 0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 55,
        ),
      ]).animate(c);
    }).toList();
    _startLoop();
  }

  void _startLoop() async {
    for (var i = 0; i < 3; i++) {
      await Future.delayed(Duration(milliseconds: i * 140));
      if (mounted) _controllers[i].repeat();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 68, top: 3, bottom: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AssistantLabel(),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0C000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _offsets[i],
                  builder: (_, _) => Transform.translate(
                    offset: Offset(0, _offsets[i].value),
                    child: Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
