import 'dart:io';

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/profile/models/child_profile.dart';
import 'package:app/features/profile/services/profile_photo_service.dart';
import '../models/consultation.dart';
import '../viewmodels/consultations_viewmodel.dart';

/// Opens the "New Consultation" child picker. Returns the freshly created
/// [Consultation] when the tutor selects an eligible child, or `null` if the
/// sheet is dismissed.
Future<Consultation?> showChildPickerSheet(
  BuildContext context,
  ConsultationsViewModel vm,
) {
  return showModalBottomSheet<Consultation>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _ChildPickerSheet(vm: vm),
  );
}

class _ChildPickerSheet extends StatefulWidget {
  final ConsultationsViewModel vm;

  const _ChildPickerSheet({required this.vm});

  @override
  State<_ChildPickerSheet> createState() => _ChildPickerSheetState();
}

class _ChildPickerSheetState extends State<_ChildPickerSheet> {
  late Future<List<ChildProfile>> _childrenFuture;
  String? _creatingChildId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _childrenFuture = widget.vm.fetchChildren();
  }

  Future<void> _onSelect(ChildProfile child) async {
    if (_creatingChildId != null) return;
    setState(() {
      _creatingChildId = child.id;
      _error = null;
    });
    try {
      final consultation = await widget.vm.createConsultation(child.id);
      if (mounted) Navigator.of(context).pop(consultation);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _creatingChildId = null;
        _error = 'No se pudo crear la consulta. Intenta de nuevo';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeIds = widget.vm.activeChildIds;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  'Nueva consulta',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Selecciona el niño para iniciar la consulta',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.badgeBadFg,
                    ),
                  ),
                ),
              Flexible(child: _buildList(activeIds)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(Set<String> activeIds) {
    return FutureBuilder<List<ChildProfile>>(
      future: _childrenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No se pudieron cargar los niños. Intenta de nuevo',
              style: TextStyle(color: AppColors.textMuted),
            ),
          );
        }
        final children = snapshot.data ?? const [];
        if (children.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Primero registra un niño en la pestaña Perfil',
              style: TextStyle(color: AppColors.textMuted),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: children.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final child = children[index];
            final hasActive = activeIds.contains(child.id);
            return _ChildTile(
              child: child,
              disabled: hasActive,
              isCreating: _creatingChildId == child.id,
              onTap: hasActive ? null : () => _onSelect(child),
            );
          },
        );
      },
    );
  }
}

class _ChildTile extends StatelessWidget {
  final ChildProfile child;
  final bool disabled;
  final bool isCreating;
  final VoidCallback? onTap;

  const _ChildTile({
    required this.child,
    required this.disabled,
    required this.isCreating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Opacity(
        opacity: disabled ? 0.55 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              _ChildPhoto(child: child),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      child.ageLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isCreating)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else if (disabled)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: const Text(
                    'Consulta activa',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small photo/initials avatar for the picker sheet ─────────────────────────

class _ChildPhoto extends StatelessWidget {
  final ChildProfile child;
  const _ChildPhoto({required this.child});

  static String _initials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = ProfilePhotoService.getPhotoPath(child.id);
    if (photoPath != null) {
      return ClipOval(
        child: Image.file(
          File(photoPath),
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _initials(child.shortName),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
