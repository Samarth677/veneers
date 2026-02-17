import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:veneers_app/core/theme.dart';
import 'package:veneers_app/features/auth/session_controller.dart';
import 'package:veneers_app/features/doctor/controller/doctor_workspace_controller.dart';
import 'package:veneers_app/features/doctor/models/doctor_models.dart';

class DoctorDashboardPage extends ConsumerStatefulWidget {
  const DoctorDashboardPage({super.key});

  @override
  ConsumerState<DoctorDashboardPage> createState() => _DoctorDashboardPageState();
}

class _DoctorDashboardPageState extends ConsumerState<DoctorDashboardPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  String? _loadedDoctorId;

  @override
  void initState() {
    super.initState();
    ref.listen<SessionController>(sessionProvider, (_, __) {
      _syncWorkspace();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncWorkspace();
  }

  @override
  void didUpdateWidget(covariant DoctorDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncWorkspace();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final workspace = ref.watch(doctorWorkspaceControllerProvider);
    final controller = ref.read(doctorWorkspaceControllerProvider.notifier);
    final doctorName = session.user?.displayName ?? 'Doctor';
    final activeThread = workspace.activeThread;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 64,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(doctorName),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF123B70),
        elevation: 0.5,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              controller.clear();
              session.signOut();
              context.go('/login');
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        children: [
          if (session.user?.doctorId == null) const _DoctorAssignmentBanner(),
          if (session.user?.doctorId != null) ...[
            _PatientsRibbon(
              patients: workspace.patients.map((e) => e.patient).toList(growable: false),
              activePatientId: workspace.activePatientId,
              onSelect: controller.selectPatient,
            ),
            Expanded(
              child: activeThread == null
                  ? const _EmptyWorkspace()
                  : _ConversationView(
                      thread: activeThread,
                      isTyping: workspace.isSending,
                      scrollController: _scrollController,
                    ),
            ),
            _MessageComposer(
              controller: _messageController,
              isSending: workspace.isSending,
              onSend: (value) async {
                await controller.sendMessage(value);
                _messageController.clear();
              },
            ),
          ],
          if (session.user?.doctorId == null)
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Admin has not assigned a workspace yet. Once you are paired with a case, your patients and chat threads will load automatically.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF5B6B88),
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _syncWorkspace() {
    final doctorId = ref.read(sessionProvider).user?.doctorId;
    if (doctorId == null || doctorId.isEmpty) {
      _loadedDoctorId = null;
      ref.read(doctorWorkspaceControllerProvider.notifier).clear();
      return;
    }
    if (doctorId == _loadedDoctorId) return;
    ref.read(doctorWorkspaceControllerProvider.notifier).loadDoctor(doctorId);
    _loadedDoctorId = doctorId;
  }
}

class _PatientsRibbon extends StatelessWidget {
  const _PatientsRibbon({
    required this.patients,
    required this.activePatientId,
    required this.onSelect,
  });

  final List<DoctorPatientSummary> patients;
  final String? activePatientId;
  final void Function(String id) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final patient in patients)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _PatientChip(
                  patient: patient,
                  isActive: patient.id == activePatientId,
                  onTap: () => onSelect(patient.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PatientChip extends StatelessWidget {
  const _PatientChip({
    required this.patient,
    required this.isActive,
    required this.onTap,
  });

  final DoctorPatientSummary patient;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = isActive ? scheme.primary : const Color(0xFFCBD7EA);
    final background = isActive ? scheme.primary.withValues(alpha: 0.12) : const Color(0xFFF0F4FB);
    final textColor = isActive ? const Color(0xFF0F2446) : const Color(0xFF3C4D6B);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: scheme.primary,
              child: Text(
                patient.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.name,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  patient.caseType,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.8),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationView extends StatelessWidget {
  const _ConversationView({
    required this.thread,
    required this.isTyping,
    required this.scrollController,
  });

  final DoctorPatientThread thread;
  final bool isTyping;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: _PatientSummaryCard(summary: thread.patient),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x15000000),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: isTyping ? thread.messages.length + 1 : thread.messages.length,
                    itemBuilder: (context, index) {
                      final typingRow = isTyping && index == thread.messages.length;
                      if (typingRow) return const _TypingBubble();
                      final message = thread.messages[index];
                      return _MessageBubble(message: message);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _PatientSummaryCard extends StatelessWidget {
  const _PatientSummaryCard({required this.summary});

  final DoctorPatientSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x15000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFF63A4FF),
            child: Text(
              summary.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F2446),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary.caseType,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF4B5F80),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Next milestone',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7A8CAC),
                ),
              ),
              const SizedBox(height: 4),
          Text(
            summary.nextVisit,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final DoctorMessage message;

  @override
  Widget build(BuildContext context) {
    final isDoctor = message.isDoctor;
    final alignment = isDoctor ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final scheme = Theme.of(context).colorScheme;
    final bubbleColor = isDoctor ? scheme.primary : const Color(0xFFE7F1FF);
    final textColor = isDoctor ? Colors.white : const Color(0xFF123B70);
    final time = DateFormat('MMM d • h:mm a').format(message.sentAt);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isDoctor ? 20 : 6),
                bottomRight: Radius.circular(isDoctor ? 6 : 20),
              ),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              color: isDoctor ? Colors.white70 : const Color(0xFF6A7A99),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE7F1FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SizedBox(
              height: 14,
              width: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text(
              'Patient is typing...',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF123B70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final Future<void> Function(String value) onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (value) {
                  if (value.trim().isEmpty || isSending) return;
                  onSend(value);
                },
                decoration: InputDecoration(
                  hintText: 'Send an update or attach lab instructions...',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color(0xFFCED8EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color(0xFFCED8EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color(0xFF3A7BD5), width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                gradient: AppGradients.primaryButton,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: isSending
                      ? null
                      : () {
                          final value = controller.text;
                          if (value.trim().isEmpty) return;
                          onSend(value);
                        },
                  child: Center(
                    child: isSending
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorAssignmentBanner extends StatelessWidget {
  const _DoctorAssignmentBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF4DA),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: const [
          Icon(Icons.info_outline, color: Color(0xFF8E6400)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Waiting for admin to assign a doctor profile. You can still review past cases, but live data will appear once assigned.',
              style: TextStyle(
                color: Color(0xFF8E6400),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyWorkspace extends StatelessWidget {
  const _EmptyWorkspace();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.groups_rounded, size: 64, color: Color(0xFFBFD5F5)),
          SizedBox(height: 18),
          Text(
            'No assigned patients yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2A4A),
            ),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Once an administrator pairs you with a case, the patient dashboard and chat will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF5B6B88),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
