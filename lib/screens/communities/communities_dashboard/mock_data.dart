import 'dart:typed_data';

import 'package:flutter/material.dart';

enum ReportType { lost, found }

/// open -> pendingReview -> resolved
/// Resolved is used for LOST reports only.
enum ReportStatus { open, pendingReview, resolved }

class Report {
  Report({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.date,
    required this.location,
    required this.reporter,
    required this.description,
    this.reporterPhone = '',
    this.status = ReportStatus.open,
    this.pinned = false,
    this.photoPath,
    this.returnReportedBy,
    this.returnNote,
  });

  final String id;
  final String name;
  final String category;
  final ReportType type;
  final DateTime date;
  final String location;

  /// Person who submitted the lost/found report.
  final String reporter;

  /// Phone number of the person who submitted the report.
  final String reporterPhone;

  final String description;

  ReportStatus status;
  bool pinned;

  /// Stores image bytes for Flutter Web and mobile.
  Uint8List? photoPath;

  /// Member return report awaiting admin review.
  String? returnReportedBy;
  String? returnNote;

  /// Information for a LOST item that has been recovered.
  String? resolvedBy;
  String? resolvedByPhone;
  DateTime? resolvedOn;

  /// Information for a FOUND item that has been handed over.
  /// Recording a handover does not change the report status.
  String? handedOverTo;
  String? handedOverToPhone;
  DateTime? handedOverOn;
}

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.joined,
  });

  final String id;
  final String name;
  final String phone;
  final DateTime joined;
}

class JoinRequest {
  const JoinRequest({
    required this.id,
    required this.name,
    required this.phone,
    required this.requestedOn,
  });

  final String id;
  final String name;
  final String phone;
  final DateTime requestedOn;
}

class Activity {
  const Activity(this.icon, this.text, this.date);

  final IconData icon;
  final String text;
  final DateTime date;
}

/// Single in-memory store for the mock community.
class AppData extends ChangeNotifier {
  AppData._() {
    _seed();
  }

  static final AppData instance = AppData._();

  // Community info
  late String name;
  late String description;
  late String phone;
  late String address;
  late String guidelines;

  late bool requiresApproval;

  Uint8List? communityPhoto;

  late String status;
  late String creator;
  late DateTime createdOn;
  late bool deleted;

  late List<Report> reports;
  late List<Member> members;
  late List<JoinRequest> requests;
  late List<Activity> activity;

  void _seed() {
    name = 'University Campus';
    description =
        'Lost and found for students and staff of the campus. Report what you lose, return what you find.';
    phone = '+213 555 20 30 40';
    address = 'University Campus, Block A, Main Entrance';
    guidelines =
        '1. Only post real lost or found items.\n'
        '2. No spam, ads or personal attacks.\n'
        '3. Do not share private documents or ID numbers in photos.\n'
        '4. Mark lost reports as resolved once the item is recovered.';

    requiresApproval = true;
    communityPhoto = null;
    status = 'Approved';
    creator = 'Amine Belkacem';
    createdOn = DateTime(2026, 9, 2);
    deleted = false;

    reports = [
      Report(
        id: 'r1',
        name: 'Black leather wallet',
        category: 'Wallets',
        type: ReportType.lost,
        date: DateTime(2026, 11, 26),
        location: 'Library - 2nd floor',
        reporter: 'Lina Bouzid',
        reporterPhone: '0726262631',
        description: 'Contains a student card and some cash.',
        pinned: true,
      ),
      Report(
        id: 'r2',
        name: 'Grey backpack',
        category: 'Bags',
        type: ReportType.found,
        date: DateTime(2026, 11, 25),
        location: 'Block C - Room 14',
        reporter: 'Sara Haddad',
        reporterPhone: '0563782293',
        description: 'Notebooks and a water bottle inside.',
      ),
      Report(
        id: 'r3',
        name: 'iPhone 14 (blue case)',
        category: 'Technology',
        type: ReportType.lost,
        date: DateTime(2026, 11, 24),
        location: 'Cafeteria',
        reporter: 'Karim Djaballah',
        reporterPhone: '0655372828',
        description: 'Cracked corner on the case.',
        status: ReportStatus.pendingReview,
        returnReportedBy: 'Karim Djaballah',
        returnNote:
            'A student brought it to the cafeteria desk, I have it back.',
      ),
      Report(
          id: 'r4',
          name: 'Set of 3 keys',
          category: 'Keys',
          type: ReportType.found,
          date: DateTime(2026, 11, 23),
          location: 'Main entrance',
          reporter: 'Yacine Merah',
          reporterPhone: '0794839298',
          description: 'Silver keys on a red ring.',
        )
        ..handedOverTo = 'Omar Cherif'
        ..handedOverToPhone = '+213 555 16 17 18'
        ..handedOverOn = DateTime(2026, 11, 24),
      Report(
          id: 'r5',
          name: 'Calculus textbook',
          category: 'Books',
          type: ReportType.lost,
          date: DateTime(2026, 11, 21),
          location: 'Lecture hall A',
          reporter: 'Amine Belkacem',
          reporterPhone: '0738382731',
          description: 'Name written on the first page.',
          status: ReportStatus.resolved,
        )
        ..resolvedBy = 'Amine Belkacem'
        ..resolvedByPhone = '+213 555 04 05 06'
        ..resolvedOn = DateTime(2026, 11, 22),
      Report(
          id: 'r6',
          name: 'Wireless earbuds',
          category: 'Electronics',
          type: ReportType.found,
          date: DateTime(2026, 11, 20),
          location: 'Sports hall',
          reporter: 'Lina Bouzid',
          reporterPhone: '0748362823',
          description: 'White charging case, one earbud inside.',
        )
        ..handedOverTo = 'Omar Cherif'
        ..handedOverToPhone = '+213 555 16 17 18'
        ..handedOverOn = DateTime(2026, 11, 21),
      Report(
        id: 'r7',
        name: 'Win a free phone!!! click here',
        category: 'Other',
        type: ReportType.found,
        date: DateTime(2026, 11, 19),
        location: 'Unknown',
        reporter: 'Unknown user',
        reporterPhone: '0537282781',
        description: 'Looks like a spam report.',
      ),
    ];

    members = [
      Member(
        id: 'm1',
        name: 'Amine Belkacem',
        phone: '+213 555 04 05 06',
        joined: DateTime(2026, 9, 2),
      ),
      Member(
        id: 'm2',
        name: 'Sara Haddad',
        phone: '+213 555 01 02 03',
        joined: DateTime(2026, 9, 10),
      ),
      Member(
        id: 'm3',
        name: 'Yacine Merah',
        phone: '+213 555 07 08 09',
        joined: DateTime(2026, 9, 28),
      ),
      Member(
        id: 'm4',
        name: 'Lina Bouzid',
        phone: '+213 555 10 11 12',
        joined: DateTime(2026, 10, 5),
      ),
      Member(
        id: 'm5',
        name: 'Karim Djaballah',
        phone: '+213 555 13 14 15',
        joined: DateTime(2026, 10, 19),
      ),
      Member(
        id: 'm6',
        name: 'Omar Cherif',
        phone: '+213 555 16 17 18',
        joined: DateTime(2026, 11, 8),
      ),
    ];

    requests = [
      JoinRequest(
        id: 'q1',
        name: 'Nadia Ferhat',
        phone: '+213 555 21 22 23',
        requestedOn: DateTime(2026, 11, 25),
      ),
      JoinRequest(
        id: 'q2',
        name: 'Walid Benali',
        phone: '+213 555 24 25 26',
        requestedOn: DateTime(2026, 11, 26),
      ),
      JoinRequest(
        id: 'q3',
        name: 'Ines Mansouri',
        phone: '+213 555 27 28 29',
        requestedOn: DateTime(2026, 11, 27),
      ),
    ];

    activity = [
      Activity(
        Icons.campaign,
        'Announcement: Lost & found desk is open 9-17',
        DateTime(2026, 11, 26),
      ),
      Activity(
        Icons.check_circle,
        'Set of 3 keys handover recorded',
        DateTime(2026, 11, 24),
      ),
      Activity(
        Icons.person_add,
        'Omar Cherif joined the community',
        DateTime(2026, 11, 8),
      ),
      Activity(
        Icons.verified,
        'Community approved by Findy Admin',
        DateTime(2026, 9, 3),
      ),
    ];
  }

  // ---- Derived --------------------------------------------------------

  int get lostCount => reports.where((r) => r.type == ReportType.lost).length;

  int get foundCount => reports.where((r) => r.type == ReportType.found).length;

  /// Pinned reports first, then newest first.
  List<Report> get sortedReports {
    final list = [...reports];

    list.sort((a, b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }

      return b.date.compareTo(a.date);
    });

    return list;
  }

  // ---- Actions --------------------------------------------------------

  void _log(IconData icon, String text) {
    activity.insert(0, Activity(icon, text, DateTime.now()));
  }

  void updateInfo({
    required String newName,
    required String newDescription,
    required String newPhone,
    required String newAddress,
    required String newGuidelines,
  }) {
    name = newName;
    description = newDescription;
    phone = newPhone;
    address = newAddress;
    guidelines = newGuidelines;

    _log(Icons.edit, 'Community information updated');
    notifyListeners();
  }

  void setCommunityPhoto(Uint8List? photo) {
    communityPhoto = photo;
    notifyListeners();
  }

  void setRequiresApproval(bool value) {
    requiresApproval = value;

    _log(
      Icons.lock_outline,
      value ? 'Joining now requires approval' : 'Community is now public',
    );

    notifyListeners();
  }

  void setReportPhoto(Report r, Uint8List photo) {
    r.photoPath = photo;
    notifyListeners();
  }

  void togglePin(Report r) {
    r.pinned = !r.pinned;

    _log(Icons.push_pin, '${r.name} ${r.pinned ? 'pinned' : 'unpinned'}');

    notifyListeners();
  }

  /// Resolve a LOST report after its recovery.
  void resolveReport(Report r, String by, String byPhone, DateTime on) {
    if (r.type != ReportType.lost) return;

    r.status = ReportStatus.resolved;
    r.resolvedBy = by;
    r.resolvedByPhone = byPhone.isEmpty ? null : byPhone;
    r.resolvedOn = on;

    _log(Icons.check_circle, '${r.name} recovered by $by');

    notifyListeners();
  }

  /// Record who received a FOUND item.
  /// This does not change the report status.
  void recordHandover(
    Report r,
    String recipient,
    String recipientPhone,
    DateTime on,
  ) {
    if (r.type != ReportType.found) return;

    r.handedOverTo = recipient;
    r.handedOverToPhone = recipientPhone.isEmpty ? null : recipientPhone;
    r.handedOverOn = on;

    _log(Icons.handshake, '${r.name} handed over to $recipient');

    notifyListeners();
  }

  /// Admin rejects a member's return report.
  void rejectReturnReport(Report r) {
    r.status = ReportStatus.open;
    r.returnReportedBy = null;
    r.returnNote = null;

    _log(Icons.report_off, 'Return report rejected for ${r.name}');

    notifyListeners();
  }

  void removeReport(Report r) {
    reports.remove(r);

    _log(Icons.delete_outline, 'Report removed: ${r.name}');

    notifyListeners();
  }

  void removeMember(Member m) {
    members.remove(m);

    _log(Icons.person_remove, '${m.name} was removed from the community');

    notifyListeners();
  }

  void approveRequest(JoinRequest q) {
    requests.remove(q);

    members.add(
      Member(
        id: 'm${DateTime.now().microsecondsSinceEpoch}',
        name: q.name,
        phone: q.phone,
        joined: DateTime.now(),
      ),
    );

    _log(Icons.person_add, '${q.name} joined the community');

    notifyListeners();
  }

  void rejectRequest(JoinRequest q) {
    requests.remove(q);

    _log(Icons.person_off, 'Join request from ${q.name} rejected');

    notifyListeners();
  }

  void postAnnouncement(String text) {
    _log(Icons.campaign, 'Announcement: $text');

    notifyListeners();
  }

  void deleteCommunity() {
    deleted = true;
    notifyListeners();
  }

  void reset() {
    _seed();
    notifyListeners();
  }
}
