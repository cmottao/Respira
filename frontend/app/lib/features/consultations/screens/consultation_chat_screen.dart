import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import 'package:app/shared/widgets/respira_text.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import '../models/consultation.dart';
import '../services/consultation_service.dart';
import '../viewmodels/consultation_detail_viewmodel.dart';
import '../widgets/consultation_summary_card.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_composer.dart';

/// The consultation chat. Reused for both ACTIVE and CLOSED consultations: when
/// closed it shows the same summary + history but disables sending.
class ConsultationChatScreen extends StatefulWidget {
  final Consultation consultation;
  final AuthController authController;

  const ConsultationChatScreen({
    super.key,
    required this.consultation,
    required this.authController,
  });

  @override
  State<ConsultationChatScreen> createState() => _ConsultationChatScreenState();
}

class _ConsultationChatScreenState extends State<ConsultationChatScreen> {
  late final ConsultationDetailViewModel _vm;
  final _scrollController = ScrollController();

  /// External controller shared with the composer so suggestion chips can
  /// pre-fill it without breaking composer encapsulation.
  final _composerController = TextEditingController();

  /// Message count when the screen was first opened. Messages at indices
  /// below this value existed historically and skip the entrance animation;
  /// only newly arriving ones animate in.
  late final int _initialMessageCount;

  @override
  void initState() {
    super.initState();
    _initialMessageCount = widget.consultation.messages.length;
    _vm = ConsultationDetailViewModel(
      ConsultationService(widget.authController),
      widget.consultation,
    );
    _vm.addListener(_onVmChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChanged);
    _vm.dispose();
    _scrollController.dispose();
    _composerController.dispose();
    super.dispose();
  }

  void _onVmChanged() {
    final error = _vm.takeError();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error,
              style: AppTypography.body(size: 13, color: Colors.white),
            ),
            backgroundColor: AppColors.textPrimary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _prefillComposer(String text) {
    _composerController.text = text;
    _composerController.selection =
        TextSelection.collapsed(offset: text.length);
  }

  Future<void> _confirmClose() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.badgeBadBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.badgeBadFg,
                  size: 24,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Cerrar consulta',
                style: AppTypography.display(
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '¿Seguro que quieres cerrar esta consulta? No podrás enviar más mensajes.',
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 14,
                  color: AppColors.textMuted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Cancelar',
                        style: AppTypography.body(
                          size: 14,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.badgeBadFg,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Cerrar',
                        style: AppTypography.body(
                          size: 14,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true) await _vm.close();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final consultation = _vm.consultation;
        final messages = _vm.messages;

        return Scaffold(
          backgroundColor: const Color(0xFFF2F1F6),
          appBar: _buildAppBar(consultation),
          body: Column(
            children: [
              if (consultation.isClosed) const _ClosedBanner(),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: _itemCount(messages),
                  itemBuilder: (context, index) =>
                      _buildItem(context, index, consultation, messages),
                ),
              ),
              if (consultation.isActive)
                MessageComposer(
                  controller: _composerController,
                  onSend: _vm.sendMessage,
                  isSending: _vm.isSending,
                )
              else
                const _ClosedComposer(),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(Consultation consultation) {
    final name = consultation.childFullName.isEmpty
        ? 'Consulta'
        : consultation.childFullName;
    final initials = _initials(name);

    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 0,
      leadingWidth: 56,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initials,
                style: AppTypography.display(
                  size: 14,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.display(
                  size: 15,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: consultation.isActive
                          ? const Color(0xFF4ADE80)
                          : Colors.white38,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    consultation.isActive
                        ? 'Consulta activa'
                        : 'Consulta cerrada',
                    style: AppTypography.body(
                      size: 11,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (consultation.isActive)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _confirmClose,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Cerrar',
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  int _itemCount(List messages) {
    // index 0 = summary card
    // index 1..n = messages
    // +1 for typing bubble when sending
    // +1 for suggestion chips when no messages and active
    final hasSuggestions =
        messages.isEmpty && _vm.consultation.isActive && !_vm.isSending;
    return 1 + messages.length + (_vm.isSending ? 1 : 0) + (hasSuggestions ? 1 : 0);
  }

  Widget _buildItem(
    BuildContext context,
    int index,
    Consultation consultation,
    List messages,
  ) {
    if (index == 0) {
      return ConsultationSummaryCard(
        consultation: consultation,
        initiallyExpanded: consultation.hasAssessment,
      );
    }

    // Suggestion chips: shown as item 1 when conversation is empty and active
    final hasSuggestions =
        messages.isEmpty && consultation.isActive && !_vm.isSending;
    if (hasSuggestions && index == 1) {
      return _SuggestionChips(onSuggestion: _prefillComposer);
    }

    // Offset by 1 (summary card) + 1 (suggestion chips when present)
    final offset = 1 + (hasSuggestions ? 1 : 0);
    final msgIndex = index - offset;

    if (msgIndex < messages.length) {
      final message = messages[msgIndex];
      // Only animate messages that arrived after the screen was opened.
      final shouldAnimate = msgIndex >= _initialMessageCount;
      return MessageBubble(
        key: _messageKey(message),
        message: message,
        animated: shouldAnimate,
      );
    }

    return const TypingBubble();
  }

  /// Stable key based on message id (or role+timestamp for local optimistic bubbles).
  static Key _messageKey(dynamic message) {
    final id = message.id as String;
    if (id.isNotEmpty) return ValueKey(id);
    return ValueKey(
      '${message.role}_${(message.createdAt as DateTime).millisecondsSinceEpoch}',
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

// ─── Suggestion chips ────────────────────────────────────────────────────────

class _SuggestionChips extends StatelessWidget {
  final ValueChanged<String> onSuggestion;

  const _SuggestionChips({required this.onSuggestion});

  static const _suggestions = [
    'Mi hijo tiene fiebre alta',
    '¿Qué síntomas debo reportar?',
    'Tiene dificultad para respirar',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryLight, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    style: AppTypography.display(
                      size: 17,
                      color: AppColors.textPrimary,
                    ),
                    children: [
                      const TextSpan(text: 'Hola, soy '),
                      respiraSpan(size: 17, color: AppColors.textPrimary),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cuéntame cómo se siente tu hijo',
                  style: AppTypography.body(
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Sugerencias',
            style: AppTypography.body(
              size: 11,
              weight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions
                .map((s) => _Chip(text: s, onTap: () => onSuggestion(s)))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _Chip({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider, width: 0.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          text,
          style: AppTypography.body(
            size: 13,
            weight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

// ─── Closed states ───────────────────────────────────────────────────────────

class _ClosedBanner extends StatelessWidget {
  const _ClosedBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF8E1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 13,
            color: Color(0xFFB45309),
          ),
          const SizedBox(width: 6),
          Text(
            'Esta consulta está cerrada',
            style: AppTypography.body(
              size: 12,
              weight: FontWeight.w600,
              color: const Color(0xFFB45309),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosedComposer extends StatelessWidget {
  const _ClosedComposer();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F4F8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider, width: 0.5),
                ),
                child: Text(
                  'Consulta cerrada',
                  style: AppTypography.body(
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
