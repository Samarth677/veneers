import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:veneers_app/features/auth/session_controller.dart';

const _bookReviewCalendlyUrl = 'https://calendly.com/1800veneers/book-review';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFE),
      body: const _MoreContent(),
      bottomNavigationBar: const _MoreNavigation(),
    );
  }
}

class _MoreContent extends StatefulWidget {
  const _MoreContent();

  @override
  State<_MoreContent> createState() => _MoreContentState();
}

class _MoreContentState extends State<_MoreContent> {
  final List<_FaqItem> _faqItems = const [
    _FaqItem(
      question: 'How much do veneers typically cost?',
      answer:
          'Costs vary depending on materials and providers. Our team will outline insurance coverage, financing, and payment plans so you can choose what works best.',
    ),
    _FaqItem(
      question: 'How long does the veneer process take?',
      answer:
          'Most patients complete preparation, impressions, and placement within 2–3 visits spread over 3–4 weeks. Rush options are available when clinically appropriate.',
    ),
    _FaqItem(
      question: 'Are veneers permanent?',
      answer:
          'Modern veneers can last 15+ years with proper hygiene. We only recommend treatment when it aligns with your goals and long-term oral health.',
    ),
    _FaqItem(
      question: 'Do you offer financing?',
      answer:
          'Yes. We partner with multiple providers for zero- or low-interest plans. Ask our concierge team for details tailored to your situation.',
    ),
  ];

  late final List<bool> _expandedFaqs;

  @override
  void initState() {
    super.initState();
    _expandedFaqs = List<bool>.filled(_faqItems.length, false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxWidth = size.width > 768 ? 440.0 : size.width * 0.92;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Align(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const _ProfileHeader(),
                const SizedBox(height: 28),
                const _QuickActions(),
                const SizedBox(height: 24),
                const _SectionTitle(text: 'My Consultations'),
                const SizedBox(height: 12),
                const _ConsultationsCard(),
                const SizedBox(height: 24),
                const _SectionTitle(text: 'My Documents'),
                const SizedBox(height: 12),
                const _DocumentsCard(),
                const SizedBox(height: 24),
                const _SectionTitle(text: 'Frequently Asked Questions'),
                const SizedBox(height: 12),
                _FaqCard(
                  items: _faqItems,
                  expandedState: _expandedFaqs,
                  onToggle: (index, value) {
                    setState(() => _expandedFaqs[index] = value);
                  },
                ),
                const SizedBox(height: 24),
                const _SectionTitle(text: 'Need Help?'),
                const SizedBox(height: 12),
                const _SupportCard(),
                const SizedBox(height: 24),
                const _SignOutCard(),
                const SizedBox(height: 32),
                const _FooterLinks(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                scheme.primary.withValues(alpha: 0.8),
                scheme.primary,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          alignment: Alignment.center,
          child: const Text(
            'JD',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Welcome Back!',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2A4A),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Your dental journey dashboard',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF5A6A87),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            label: 'New Consult',
            icon: Icons.insert_comment_outlined,
            gradient: LinearGradient(
              colors: [scheme.secondary, scheme.primary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            onTap: () => context.go('/consultations'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _QuickActionButton(
            label: 'Book Review',
            icon: Icons.event_note_outlined,
            gradient: LinearGradient(
              colors: [
                scheme.primary.withValues(alpha: 0.9),
                scheme.primary,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            onTap: () => _launchExternal(_bookReviewCalendlyUrl),
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              offset: const Offset(0, 10),
              blurRadius: 16,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2A4A),
          ),
        ),
      ],
    );
  }
}

class _ConsultationsCard extends StatefulWidget {
  const _ConsultationsCard();

  @override
  State<_ConsultationsCard> createState() => _ConsultationsCardState();
}

class _ConsultationsCardState extends State<_ConsultationsCard> {
  late final List<_ConsultationItem> _items;

  @override
  void initState() {
    super.initState();
    _items = [
      _ConsultationItem(
        title: 'AI Smile Analysis',
        date: 'Oct 15, 2024',
        status: _ConsultStatus.completed,
        detail: 'Final analysis and mockups are ready to download.',
        lastUpdated: DateTime(2024, 10, 16, 9, 30),
      ),
      _ConsultationItem(
        title: 'Premium Review',
        date: 'Oct 11, 2024',
        status: _ConsultStatus.underReview,
        detail: 'Dr. DunnAvant is reviewing your documents.',
        lastUpdated: DateTime(2024, 10, 14, 14, 5),
      ),
    ];
  }

  void _updateStatus(int index, _ConsultStatus status) {
    setState(() {
      _items[index] = _items[index].copyWith(
        status: status,
        lastUpdated: DateTime.now(),
      );
    });

    final updated = _items[index];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${updated.title} marked as ${status.label}.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = sessionController.isDoctor;

    return _ContentCard(
      child: Column(
        children: [
          for (var index = 0; index < _items.length; index++) ...[
            _ConsultationTile(
              item: _items[index],
              isDoctor: canEdit,
              onStatusChange:
                  canEdit ? (status) => _updateStatus(index, status) : null,
            ),
            if (index != _items.length - 1) const Divider(height: 24),
          ],
        ],
      ),
    );
  }
}

class _ConsultationItem {
  final String title;
  final String date;
  final _ConsultStatus status;
  final String detail;
  final DateTime lastUpdated;

  _ConsultationItem({
    required this.title,
    required this.date,
    required this.status,
    required this.detail,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  _ConsultationItem copyWith({
    _ConsultStatus? status,
    String? detail,
    DateTime? lastUpdated,
  }) {
    return _ConsultationItem(
      title: title,
      date: date,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  String get lastUpdatedLabel =>
      'Updated ${DateFormat('MMM d, h:mm a').format(lastUpdated)}';
}

enum _ConsultStatus { scheduled, underReview, needsInfo, completed }

extension _ConsultStatusX on _ConsultStatus {
  String get label {
    switch (this) {
      case _ConsultStatus.scheduled:
        return 'Scheduled';
      case _ConsultStatus.underReview:
        return 'Under Review';
      case _ConsultStatus.needsInfo:
        return 'Needs Info';
      case _ConsultStatus.completed:
        return 'Completed';
    }
  }

  Color get background {
    switch (this) {
      case _ConsultStatus.scheduled:
        return const Color(0xFFE8F2FF);
      case _ConsultStatus.underReview:
        return const Color(0xFFFFF4E8);
      case _ConsultStatus.needsInfo:
        return const Color(0xFFFFF0F0);
      case _ConsultStatus.completed:
        return const Color(0xFFE6F8EC);
    }
  }

  Color get textColor {
    switch (this) {
      case _ConsultStatus.scheduled:
        return const Color(0xFF1E88E5);
      case _ConsultStatus.underReview:
        return const Color(0xFFD68600);
      case _ConsultStatus.needsInfo:
        return const Color(0xFFCC3D3D);
      case _ConsultStatus.completed:
        return const Color(0xFF2D9D5B);
    }
  }
}

class _ConsultationTile extends StatelessWidget {
  final _ConsultationItem item;
  final bool isDoctor;
  final ValueChanged<_ConsultStatus>? onStatusChange;
  const _ConsultationTile({
    required this.item,
    this.isDoctor = false,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE9F3FF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.calendar_today_outlined,
            color: scheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF243352),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.date,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF5A6A87),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.detail,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF4B5F80),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.lastUpdatedLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF8D99AE),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _StatusChip(status: item.status),
            if (isDoctor && onStatusChange != null)
              PopupMenuButton<_ConsultStatus>(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: Color(0xFF5A6A87),
                ),
                onSelected: onStatusChange,
                itemBuilder: (context) => _ConsultStatus.values
                    .map(
                      (status) => PopupMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final _ConsultStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _DocumentsCard extends StatelessWidget {
  const _DocumentsCard();

  static const List<_DocumentItem> _documents = [
    _DocumentItem(title: 'AI Analysis Report.pdf', date: 'Oct 15, 2024'),
    _DocumentItem(title: 'Treatment Plan.pdf', date: 'Oct 12, 2024'),
    _DocumentItem(title: 'Cost Estimate.pdf', date: 'Oct 10, 2024'),
  ];

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      child: Column(
        children: [
          for (var index = 0; index < _documents.length; index++) ...[
            _DocumentTile(item: _documents[index]),
            if (index != _documents.length - 1) const Divider(height: 24),
          ],
        ],
      ),
    );
  }
}

class _DocumentItem {
  final String title;
  final String date;

  const _DocumentItem({required this.title, required this.date});
}

class _DocumentTile extends StatelessWidget {
  final _DocumentItem item;
  const _DocumentTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBEB),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.picture_as_pdf_outlined,
            color: Color(0xFFE57373),
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF243352),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.date,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF5A6A87),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        _DownloadButton(
          onPressed: () {
            final messenger = ScaffoldMessenger.of(context);
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text('Downloading ${item.title}...'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DownloadButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _DownloadButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FF),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD6E3FF)),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(
          Icons.download_outlined,
          color: Color(0xFF78A6F8),
          size: 18,
        ),
        padding: EdgeInsets.zero,
        splashRadius: 20,
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  final List<_FaqItem> items;
  final List<bool> expandedState;
  final void Function(int index, bool expanded) onToggle;

  const _FaqCard({
    required this.items,
    required this.expandedState,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ContentCard(
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            _FaqTile(
              item: items[index],
              isExpanded: expandedState[index],
              onToggle: (value) => onToggle(index, value),
            ),
            if (index != items.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;
  const _FaqItem({required this.question, required this.answer});
}

class _FaqTile extends StatelessWidget {
  final _FaqItem item;
  final bool isExpanded;
  final void Function(bool value) onToggle;

  const _FaqTile({
    required this.item,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onToggle(!isExpanded),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF243352),
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: const Icon(
                    Icons.expand_more,
                    color: Color(0xFF8D99AE),
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12, right: 4),
                child: Text(
                  item.answer,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5A6A87),
                    height: 1.45,
                  ),
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 220),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.primary,
                    width: 2.5,
                  ),
                ),
                child: const CircleAvatar(
                  radius: 26,
                  backgroundImage: AssetImage('assets/images/doctor.png'),
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Dr. DunnAvant',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: Color(0xFF1D2B4F),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'My team is here to help! Reach out anytime.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF54617B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SupportButton(
            label: 'Call 1-800-VENEERS',
            icon: Icons.call,
            onTap: () => _launchExternal('tel:1-800-836-3377'),
          ),
          const SizedBox(height: 12),
          _SupportButton(
            label: 'Email Support',
            icon: Icons.mail_outline,
            onTap: () => _launchExternal('mailto:care@1800veneers.com'),
          ),
        ],
      ),
    );
  }
}

class _SupportButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SupportButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7FE),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDFE6FC)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2A4A),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFF8D99AE),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignOutCard extends StatelessWidget {
  const _SignOutCard();

  @override
  Widget build(BuildContext context) {
    final user = sessionController.user;
    final name = user?.displayName ?? 'Guest';
    final roleLabel = sessionController.isDoctor ? 'Doctor' : 'Patient';

    return _ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Switch accounts',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2A4A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$roleLabel: $name',
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF4B5F80),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                sessionController.signOut();
                context.go('/login');
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                ),
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final Widget child;
  const _ContentCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE2E8F8), width: 1.3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            offset: Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: child,
    );
  }
}

class _FooterLinks extends StatelessWidget {
  const _FooterLinks();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(color: const Color(0xFFE3E7F2), thickness: 1),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _FooterLinkButton(label: 'Home', onTap: () => context.go('/home')),
            const SizedBox(width: 18),
            _FooterLinkButton(
              label: 'Consultations',
              onTap: () => context.go('/consultations'),
            ),
            const SizedBox(width: 18),
            _FooterLinkButton(
              label: 'Second Opinion',
              onTap: () => context.go('/second-opinion'),
            ),
            const SizedBox(width: 18),
            _FooterLinkButton(label: 'More', onTap: () => context.go('/more')),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.call, size: 16, color: Color(0xFF8D99AE)),
            SizedBox(width: 6),
            Text(
              '1-800-VENEERS',
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF8D99AE),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 18),
            Icon(Icons.public, size: 16, color: Color(0xFF8D99AE)),
            SizedBox(width: 6),
            Text(
              '1800veneers.com',
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF8D99AE),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterLinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FooterLinkButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _MoreNavigation extends StatelessWidget {
  const _MoreNavigation();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE3E7F2))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(
            label: 'Home',
            icon: Icons.home,
            onTap: () => context.go('/home'),
          ),
          _NavItem(
            label: 'Consultations',
            icon: Icons.medical_information,
            onTap: () => context.go('/consultations'),
          ),
          _NavItem(
            label: 'Second Opinion',
            icon: Icons.assignment_outlined,
            onTap: () => context.go('/second-opinion'),
          ),
          const _NavItem(label: 'More', icon: Icons.more_horiz, isActive: true),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;
  const _NavItem({
    required this.label,
    required this.icon,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isActive ? scheme.primary : const Color(0xFF8D99AE);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _launchExternal(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  }
}
