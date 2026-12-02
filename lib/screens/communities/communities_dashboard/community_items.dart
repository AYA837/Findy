import 'package:flutter/material.dart';

import 'mock_data.dart';
import 'community_home.dart';

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key});

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  String _query = '';
  ReportType? _filter;

  Widget _filterChip(String label, ReportType? value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      selectedColor: FindyColors.primary,
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppData.instance,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();

        final list = AppData.instance.sortedReports.where((r) {
          if (_filter != null && r.type != _filter) return false;
          if (q.isEmpty) return true;

          return r.name.toLowerCase().contains(q) ||
              r.category.toLowerCase().contains(q) ||
              r.location.toLowerCase().contains(q) ||
              r.reporter.toLowerCase().contains(q) ||
              r.reporterPhone.toLowerCase().contains(q);
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const PageHeader(title: 'Lost & Found Items', subtitle: 'Browse'),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search items',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _filterChip('All', null),
                _filterChip('Lost', ReportType.lost),
                _filterChip('Found', ReportType.found),
              ],
            ),
            const SizedBox(height: 16),
            SectionTitle('Items (${list.length})'),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No items match',
                    style: TextStyle(color: FindyColors.muted),
                  ),
                ),
              ),
            for (final r in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FindyCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportDetailPage(report: r),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ItemThumb(r.category, size: 56, photoPath: r.photoPath),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (r.pinned)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 6),
                                    child: Icon(
                                      Icons.push_pin,
                                      size: 16,
                                      color: FindyColors.accent,
                                    ),
                                  ),
                                Expanded(
                                  child: Text(
                                    r.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [typeChip(r.type), statusChip(r)],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${r.category} • ${r.location}',
                              style: const TextStyle(
                                color: FindyColors.muted,
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              'Reported by: ${r.reporter}',
                              style: const TextStyle(
                                color: FindyColors.muted,
                                fontSize: 12.5,
                              ),
                            ),
                            if (r.reporterPhone.isNotEmpty)
                              Text(
                                'Reporter phone: ${r.reporterPhone}',
                                style: const TextStyle(
                                  color: FindyColors.muted,
                                  fontSize: 12.5,
                                ),
                              ),
                            Text(
                              'Reported on: ${fmtDate(r.date)}',
                              style: const TextStyle(
                                color: FindyColors.muted,
                                fontSize: 12.5,
                              ),
                            ),
                            if (r.type == ReportType.found &&
                                r.handedOverTo != null)
                              const Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: Text(
                                  'Handover information recorded',
                                  style: TextStyle(
                                    color: FindyColors.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Resolve / handover dialog
// ---------------------------------------------------------------------------

class ResolveInfo {
  const ResolveInfo(this.name, this.phone, this.date);

  final String name;
  final String phone;
  final DateTime date;
}

class _ResolveDialog extends StatefulWidget {
  const _ResolveDialog({
    required this.report,
    this.initialName = '',
    this.initialPhone = '',
  });

  final Report report;
  final String initialName;
  final String initialPhone;

  @override
  State<_ResolveDialog> createState() => _ResolveDialogState();
}

class _ResolveDialogState extends State<_ResolveDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );

  late final TextEditingController _phone = TextEditingController(
    text: widget.initialPhone,
  );

  final _formKey = GlobalKey<FormState>();

  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(
        context,
        ResolveInfo(_name.text.trim(), _phone.text.trim(), _date),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final found = widget.report.type == ReportType.found;

    return AlertDialog(
      backgroundColor: FindyColors.card,
      title: Text(found ? 'Who took this item?' : 'Who recovered this item?'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                found
                    ? 'Record who received "${widget.report.name}".'
                    : 'Record who recovered "${widget.report.name}".',
                style: const TextStyle(color: FindyColors.muted),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: found ? 'Receiver full name' : 'Full name',
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Phone is required' : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event, size: 18),
                label: Text('Date: ${fmtDate(_date)}'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(found ? 'Record handover' : 'Mark as resolved'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Report details
// ---------------------------------------------------------------------------

class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({super.key, required this.report});

  final Report report;

  /// Lost: resolve the report.
  /// Found: record the receiver without changing report status.
  Future<void> _resolve(
    BuildContext context, {
    String initialName = '',
    String initialPhone = '',
  }) async {
    final info = await showDialog<ResolveInfo>(
      context: context,
      builder: (_) => _ResolveDialog(
        report: report,
        initialName: initialName,
        initialPhone: initialPhone,
      ),
    );

    if (info == null) return;

    if (report.type == ReportType.lost) {
      AppData.instance.resolveReport(report, info.name, info.phone, info.date);
    } else {
      AppData.instance.recordHandover(report, info.name, info.phone, info.date);
    }
  }

  Future<void> _rejectReturn(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Reject return report?',
      message:
          'The item will go back to Open. '
          '${report.returnReportedBy ?? 'The member'} '
          'will not be recorded as having received it.',
      confirmLabel: 'Reject',
    );

    if (ok) {
      AppData.instance.rejectReturnReport(report);
    }
  }

  Future<void> _remove(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Remove this report?',
      message:
          '"${report.name}" will be removed from the community. '
          'Use this for spam or inappropriate reports.',
      confirmLabel: 'Remove',
    );

    if (ok) {
      AppData.instance.removeReport(report);

      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _addPhoto(BuildContext context) async {
    final photo = await pickPhoto(context);

    if (photo != null) {
      AppData.instance.setReportPhoto(report, photo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report details')),
      body: ListenableBuilder(
        listenable: AppData.instance,
        builder: (context, _) {
          final found = report.type == ReportType.found;
          final open = report.status == ReportStatus.open;
          final review = report.status == ReportStatus.pendingReview;
          final resolved = report.status == ReportStatus.resolved;

          final photo = report.photoPath;

          final hasHandover = found && report.handedOverTo != null;

          final placeholder = Center(
            child: Icon(
              categoryIcon(report.category),
              size: 72,
              color: FindyColors.accent,
            ),
          );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    height: 200,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: FindyColors.primary.withAlpha(60),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: FindyColors.border),
                    ),
                    child: photo == null
                        ? placeholder
                        : Image.memory(
                            photo,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => placeholder,
                          ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => _addPhoto(context),
                      icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                      label: Text(photo == null ? 'Add photo' : 'Change photo'),
                    ),
                  ),
                  Row(
                    children: [
                      if (report.pinned)
                        const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Icon(
                            Icons.push_pin,
                            color: FindyColors.accent,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          report.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [typeChip(report.type), statusChip(report)],
                  ),
                  const SizedBox(height: 12),

                  // Original report information
                  FindyCard(
                    child: Column(
                      children: [
                        InfoRow('Category', report.category),
                        InfoRow('Report date', fmtDate(report.date)),
                        InfoRow('Location', report.location),
                        InfoRow('Reported by', report.reporter),
                        InfoRow(
                          'Reporter phone',
                          report.reporterPhone.isEmpty
                              ? '-'
                              : report.reporterPhone,
                        ),
                        InfoRow('Description', report.description),
                        InfoRow('Status', statusLabel(report)),
                      ],
                    ),
                  ),

                  // Member says the lost item was recovered.
                  if (review) ...[
                    const SizedBox(height: 12),
                    FindyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Return reported by a member',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InfoRow('Member', report.returnReportedBy ?? '-'),
                          InfoRow('Note', report.returnNote ?? '-'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _rejectReturn(context),
                                  child: const Text('Reject'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => _resolve(
                                    context,
                                    initialName: report.returnReportedBy ?? '',
                                  ),
                                  child: const Text('Verify'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Recovery information for LOST reports.
                  if (resolved && !found) ...[
                    const SizedBox(height: 12),
                    FindyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Recovery information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InfoRow('Recovered by', report.resolvedBy ?? '-'),
                          InfoRow('Phone', report.resolvedByPhone ?? '-'),
                          InfoRow(
                            'Recovery date',
                            report.resolvedOn == null
                                ? '-'
                                : fmtDate(report.resolvedOn!),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Handover information for FOUND reports.
                  if (hasHandover) ...[
                    const SizedBox(height: 12),
                    FindyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Handover information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InfoRow('Received by', report.handedOverTo ?? '-'),
                          InfoRow(
                            'Receiver phone',
                            report.handedOverToPhone ?? '-',
                          ),
                          InfoRow(
                            'Handover date',
                            report.handedOverOn == null
                                ? '-'
                                : fmtDate(report.handedOverOn!),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // LOST: only open lost reports can be resolved.
                  if (open && !found) ...[
                    FilledButton.icon(
                      onPressed: () => _resolve(context),
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Mark as resolved'),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // FOUND: record the person who received it.
                  // Its status remains Open.
                  if (open && found) ...[
                    FilledButton.icon(
                      onPressed: () => _resolve(
                        context,
                        initialName: report.handedOverTo ?? '',
                        initialPhone: report.handedOverToPhone ?? '',
                      ),
                      icon: const Icon(Icons.handshake),
                      label: Text(
                        hasHandover
                            ? 'Update handover information'
                            : 'Record who took this item',
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  OutlinedButton.icon(
                    onPressed: () => AppData.instance.togglePin(report),
                    icon: Icon(
                      report.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                    ),
                    label: Text(report.pinned ? 'Unpin' : 'Pin to top'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _remove(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: FindyColors.red,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove report'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
