// ============================================================================
// profile_page.dart
// Findy – "Your profile" screen (UI only, business-logic ready)
//
// Dependencies (pubspec.yaml):
//   google_fonts: ^6.2.1      -> Plus Jakarta Sans, same font as the other pages
//
// ARCHITECTURE IN ONE GLANCE
//   1. Design tokens   (_C, _S)      -> colors / spacing in ONE place
//   2. Models          (UserProfile, ProfileItem, ItemStatus)
//                      -> plain data classes; the future BL/API will fill them
//   3. ProfilePage     -> stateless, receives data + callbacks from outside
//                      -> NO logic inside: it only DISPLAYS and FORWARDS taps
//   4. Small private widgets -> one widget = one visual block (easy to reuse)
//
// DUMMY DATA FOR NOW
//   `ProfilePage()` can be used with NO parameters: every data parameter has
//   a dummy default value (see section 5 at the bottom of this file).
//   You can also pass your own data: ProfilePage(user: ..., postedItems: ...)
//
// HOW TO PLUG THE BUSINESS LOGIC LATER
//   Wrap <ProfilePage> with your state management (Provider / Riverpod / Bloc)
//   and pass real data + real callbacks. Look for the "TODO(BL)" comments.
//   Then simply delete section 5 (the dummy data).
//
// NOTE: the bottom navigation bar and the center "+" button are NOT built
// here – they belong to the app shell (same as the Home / Browse pages).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hello_ensia/features/auth/login_screen.dart';
import 'package:hello_ensia/screens/communities/item_details_page.dart';

// TODO: adjust this path/class name to match your real login page file.


// ----------------------------------------------------------------------------
// 1. DESIGN TOKENS
// If you already have a global theme file (app_colors.dart), delete this block
// and import yours instead – the names are kept short on purpose.
// ----------------------------------------------------------------------------
class _C {
  static const background = Color(0xFF14040A); // page background (near black red)
  static const card = Color(0xFF2A0A14); // cards / tiles surface
  static const cardBorder = Color(0xFF4A1524); // subtle card outline
  static const primary = Color(0xFFB91C3C); // avatar, main red
  static const accent = Color(0xFFFF4D6D); // icons, "See all", outlines
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB7A3A9); // subtitles / captions
  static const foundBg = Color(0xFF1F3A2A); // "Found" chip background
  static const foundFg = Color(0xFF7DE3A0); // "Found" chip text + icon
  static const lostBg = Color(0xFF3F1020); // "Lost" chip background
  static const lostFg = Color(0xFFFF6B81); // "Lost" chip text + icon
}

class _S {
  // Spacing scale – use these instead of "magic numbers" everywhere.
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double radius = 20; // big rounded cards
  static const double radiusSm = 14; // thumbnails / small buttons
}

// ----------------------------------------------------------------------------
// 2. MODELS
// Plain immutable classes. When the backend arrives, add fromJson()/toJson()
// here without touching any widget.
// ----------------------------------------------------------------------------

/// Status of an item. Drives the chip color, icon and label.
enum ItemStatus { found, lost }  //will be later managed through backend 

/// The currently logged-in user (top card of the page).
class UserProfile {
  final String fullName;
  final String email;
  final String? photoUrl; // null -> we show the initials avatar

  const UserProfile({
    required this.fullName,
    required this.email,
    this.photoUrl,
  });

  /// "Amira Mansouri" -> "AM". Computed here so widgets stay dumb.
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }
}

/// One row of "Your posted items" or "Your lost items".
class ProfileItem {
  final String id; // needed later to open the details page
  final String title; // "Black wallet"
  final String category; // "Wallets"
  final String place; // "Library"
  final String? imageUrl; // asset path or network url (optional)
  final ItemStatus status;

  const ProfileItem({
    required this.id,
    required this.title,
    required this.category,
    required this.place,
    required this.status,
    this.imageUrl,
  });
}

IconData _profileCategoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'wallet':
    case 'wallets':
      return Icons.account_balance_wallet_outlined;
    case 'phone':
    case 'phones':
      return Icons.smartphone_rounded;
    case 'key':
    case 'keys':
      return Icons.vpn_key_outlined;
    case 'bag':
    case 'bags':
      return Icons.shopping_bag_outlined;
    case 'tech':
      return Icons.power_outlined;
    case 'document':
    case 'documents':
      return Icons.description_outlined;
    default:
      return Icons.category_outlined;
  }
}

// ----------------------------------------------------------------------------
// 3. THE PAGE
// ----------------------------------------------------------------------------
class ProfilePage extends StatelessWidget {
  /// Data (comes from the future BL layer).
  /// For now each one falls back to the dummy data defined in section 5.
  final UserProfile user;
  final List<ProfileItem> postedItems;
  final List<ProfileItem> lostItems;

  /// Events (the page only reports taps; the BL decides what happens).
  final VoidCallback? onSettingsTap;
  final VoidCallback? onEditProfileTap;
  final VoidCallback? onChangePhotoTap;
  final VoidCallback? onSeeAllPostedTap;
  final VoidCallback? onSeeAllLostTap;
  final VoidCallback? onLogoutTap;
  final ValueChanged<ProfileItem>? onItemTap;

  const ProfilePage({
    super.key,
    // Default values must be compile-time constants -> that is why the
    // dummy data below is declared with `const`.
    this.user = _dummyUser,
    this.postedItems = _dummyPostedItems,
    this.lostItems = _dummyLostItems,
    this.onSettingsTap,
    this.onEditProfileTap,
    this.onChangePhotoTap,
    this.onSeeAllPostedTap,
    this.onSeeAllLostTap,
    this.onLogoutTap,
    this.onItemTap,
  });

  void _openItemDetails(BuildContext context, ProfileItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemDetailsPage(
          title: item.title,
          category: item.category,
          categoryIcon: _profileCategoryIcon(item.category),
          location: item.place,
          reportedAt: DateTime.now(),
          isFound: item.status == ItemStatus.found,
          showContactSection: false,
        ),
      ),
    );
  }

  void _openAllItems(
    BuildContext context, {
    required String title,
    required List<ProfileItem> items,
    required ValueChanged<ProfileItem> onItemTap,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileItemsPage(
          title: title,
          items: items,
          onItemTap: onItemTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final handleItemTap =
        onItemTap ?? (item) => _openItemDetails(context, item);

    return Scaffold(
      backgroundColor: _C.background,
      // SafeArea keeps content away from the status bar / notch.
      body: SafeArea(
        // CustomScrollView + slivers = one single scrollable that lazily
        // builds the long lists (more efficient than Column + ListView).
        child: CustomScrollView(
          slivers: [
            // ---- Title row: back button + "Your profile" + settings icon --
            SliverToBoxAdapter(
              child: _TopBar(onSettingsTap: onSettingsTap),
            ),

            // ---- User card (avatar, name, email, change photo, edit) -----
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _S.lg),
                child: _UserCard(
                  user: user,
                  onEditTap: onEditProfileTap,
                  onChangePhotoTap: onChangePhotoTap,
                ),
              ),
            ),

            // ---- Counters: posted items / lost items ----------------------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(_S.lg, _S.md, _S.lg, 0),
                child: Row(
                  children: [
                    // Expanded -> both cards share the width equally.
                    Expanded(
                      child: _StatCard(
                        icon: Icons.ios_share_rounded,
                        // TODO(BL): replace with a value from the backend if
                        // the list is paginated (list.length may be partial).
                        value: postedItems.length,
                        label: 'Posted items',
                      ),
                    ),
                    const SizedBox(width: _S.md),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.search_rounded,
                        value: lostItems.length,
                        label: 'Lost items',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ---- Section 1: posted items ----------------------------------
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Your posted items',
                onSeeAllTap: onSeeAllPostedTap ??
                    () => _openAllItems(
                      context,
                      title: 'Your posted items',
                      items: postedItems,
                      onItemTap: handleItemTap,
                    ),
              ),
            ),
            _ItemsSliver(items: postedItems, onItemTap: handleItemTap),

            // ---- Section 2: lost items ------------------------------------
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Your lost items',
                onSeeAllTap: onSeeAllLostTap ??
                    () => _openAllItems(
                      context,
                      title: 'Your lost items',
                      items: lostItems,
                      onItemTap: handleItemTap,
                    ),
              ),
            ),
            _ItemsSliver(items: lostItems, onItemTap: handleItemTap),

            // ---- Logout button, centered at the bottom of the page --------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: _S.xl),
                // Center -> puts the button in the middle of the page width.
                child: Center(
                  child: _LogoutButton(onTap: () => _logout(context)),
                ),
              ),
            ),

            // Bottom space so the last tile is never hidden behind the
            // floating "+" button / navbar of the app shell.
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }

  /// Logout flow: 1) let the BL do its work (clear session / token),
  /// 2) open the login page on top of the current one.
  void _logout(BuildContext context) {
    // TODO(BL): sign the user out here (or inside onLogoutTap).
    onLogoutTap?.call();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }
}

class ProfileItemsPage extends StatelessWidget {
  const ProfileItemsPage({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
  });

  final String title;
  final List<ProfileItem> items;
  final ValueChanged<ProfileItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(_S.lg, _S.lg, _S.lg, _S.md),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: 'Back to profile',
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: _C.textPrimary,
                    ),
                  ),
                  const SizedBox(width: _S.sm),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: _C.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'No items yet',
                        style: GoogleFonts.plusJakartaSans(
                          color: _C.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        _S.lg,
                        0,
                        _S.lg,
                        _S.lg,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: _S.md),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _ItemTile(
                          item: item,
                          onTap: () => onItemTap(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// 4. PRIVATE WIDGETS (one per visual block)
// ----------------------------------------------------------------------------

/// Back button (left) + "Your profile" title + settings button (right).
/// The back button pops the current route, so it returns to whichever page
/// navigated here. maybePop does nothing if there is no previous page.
class _TopBar extends StatelessWidget {
  final VoidCallback? onSettingsTap;
  const _TopBar({this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_S.lg, _S.lg, _S.sm, _S.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ---- Back button: returns to whatever page opened this one ----
          Material(
            color: _C.card,
            shape: const CircleBorder(
              side: BorderSide(color: _C.cardBorder),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: _C.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: _S.md),

          // ---- Title (takes the remaining width, pushes settings right) --
          Expanded(
            child: Text(
              'Your profile',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _C.textPrimary,
              ),
            ),
          ),

          // ---- Settings button ----
          IconButton(
            onPressed: onSettingsTap,
            tooltip: 'Settings', // accessibility
            icon: const Icon(Icons.settings_outlined,
                color: _C.accent, size: 30),
          ),
        ],
      ),
    );
  }
}

/// Centered "Log out" pill. The tap is detected by a GestureDetector and
/// forwarded to the outside (the page itself contains no logout logic).
class _LogoutButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _LogoutButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // TODO(BL): sign the user out and go to the login page.
      behavior: HitTestBehavior.opaque, // the whole pill area is tappable
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: _S.xl,
          vertical: _S.md,
        ),
        decoration: BoxDecoration(
          color: _C.lostBg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _C.lostFg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // pill hugs its content
          children: [
            const Icon(Icons.logout_rounded, color: _C.lostFg, size: 20),
            const SizedBox(width: _S.sm),
            Text(
              'Log out',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _C.lostFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big rounded card with avatar, name, email and actions.
class _UserCard extends StatelessWidget {
  final UserProfile user;
  final VoidCallback? onEditTap;
  final VoidCallback? onChangePhotoTap;

  const _UserCard({
    required this.user,
    this.onEditTap,
    this.onChangePhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    return _Surface(
      padding: const EdgeInsets.all(_S.lg),
      child: Row(
        children: [
          _Avatar(user: user, onCameraTap: onChangePhotoTap),
          const SizedBox(width: _S.lg),

          // Name / email / change photo take all the remaining width.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, // avoids overflow errors
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _C.textPrimary,
                  ),
                ),
                const SizedBox(height: _S.xs),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: _C.textSecondary,
                  ),
                ),
                const SizedBox(height: _S.md),
                // Outlined pill button "Change photo".
                OutlinedButton.icon(
                  onPressed: onChangePhotoTap,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Change photo'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _C.accent,
                    side: const BorderSide(color: _C.accent),
                    shape: const StadiumBorder(),
                    visualDensity: VisualDensity.compact,
                    textStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Thin vertical divider + square "edit" button on the right.
          const SizedBox(width: _S.sm),
          Container(width: 1, height: 70, color: _C.cardBorder),
          const SizedBox(width: _S.md),
          _SquareIconButton(icon: Icons.edit_outlined, onTap: onEditTap),
        ],
      ),
    );
  }
}

/// Circle avatar: photo if available, initials otherwise, + camera badge.
class _Avatar extends StatelessWidget {
  final UserProfile user;
  final VoidCallback? onCameraTap;
  const _Avatar({required this.user, this.onCameraTap});

  static const double _size = 84;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      // Stack lets us overlap the camera badge on the avatar corner.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: _size / 2,
            backgroundColor: _C.primary,
            // TODO(BL): swap for CachedNetworkImageProvider if you use
            // network photos (better caching).
            backgroundImage:
                user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
            child: user.photoUrl == null
                ? Text(
                    user.initials,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
          // Camera badge, bottom-right.
          Positioned(
            right: -4,
            bottom: -4,
            child: GestureDetector(
              onTap: onCameraTap,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: _C.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: _C.accent, width: 1.5),
                ),
                child: const Icon(Icons.photo_camera_outlined,
                    size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Counter card: icon + big number + label.
class _StatCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return _Surface(
      padding: const EdgeInsets.symmetric(horizontal: _S.lg, vertical: _S.lg),
      child: Row(
        children: [
          Icon(icon, color: _C.accent, size: 34),
          const SizedBox(width: _S.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: _C.textPrimary,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: _C.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Section title + "See all >" link.
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAllTap;
  const _SectionHeader({required this.title, this.onSeeAllTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_S.lg, _S.xl, _S.lg, _S.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: _C.textPrimary,
            ),
          ),
          // InkWell gives the ripple effect on tap.
          InkWell(
            onTap: onSeeAllTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(_S.xs),
              child: Row(
                children: [
                  Text(
                    'See all',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _C.accent,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: _C.accent, size: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lazy list of item tiles, used for BOTH sections (posted + lost).
/// SliverList.separated builds only the rows that are visible -> efficient.
class _ItemsSliver extends StatelessWidget {
  final List<ProfileItem> items;
  final ValueChanged<ProfileItem>? onItemTap;
  const _ItemsSliver({required this.items, this.onItemTap});

  @override
  Widget build(BuildContext context) {
    // TODO(BL): when loading, show a skeleton here; when empty, show an
    // "empty state" widget instead of nothing.
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: _S.lg),
      sliver: SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: _S.md),
        itemBuilder: (context, index) {
          final item = items[index];
          return _ItemTile(item: item, onTap: () => onItemTap?.call(item));
        },
      ),
    );
  }
}

/// One item row: thumbnail | title + "category · place" | status chip.
class _ItemTile extends StatelessWidget {
  final ProfileItem item;
  final VoidCallback? onTap;
  const _ItemTile({required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return _Surface(
      onTap: onTap,
      padding: const EdgeInsets.all(_S.sm + 2),
      child: Row(
        children: [
          _Thumbnail(imageUrl: item.imageUrl),
          const SizedBox(width: _S.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _C.textPrimary,
                  ),
                ),
                const SizedBox(height: _S.xs),
                Text(
                  '${item.category} · ${item.place}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: _C.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: _S.sm),
          _StatusChip(status: item.status),
        ],
      ),
    );
  }
}

/// Square rounded thumbnail with a safe fallback icon.
class _Thumbnail extends StatelessWidget {
  final String? imageUrl;
  const _Thumbnail({this.imageUrl});

  static const double _size = 68;

  @override
  Widget build(BuildContext context) {
    // Shown when there is no image OR the image fails to load.
    const fallback = Icon(Icons.image_outlined, color: _C.accent, size: 28);

    Widget content = fallback;
    if (imageUrl != null) {
      // Works with network urls and with local assets.
      final isNetwork = imageUrl!.startsWith('http');
      content = isNetwork
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              cacheWidth: 200, // decode small -> saves memory
              errorBuilder: (_, __, ___) => fallback,
            )
          : Image.asset(
              imageUrl!,
              fit: BoxFit.cover,
              cacheWidth: 200,
              errorBuilder: (_, __, ___) => fallback,
            );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(_S.radiusSm),
      child: Container(
        width: _size,
        height: _size,
        color: _C.primary.withOpacity(0.55),
        alignment: Alignment.center,
        child: content,
      ),
    );
  }
}

/// "Found" (green + check) or "Lost" (red + alert) pill.
class _StatusChip extends StatelessWidget {
  final ItemStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    // Map the enum to its visual style in ONE place.
    final isFound = status == ItemStatus.found;
    final bg = isFound ? _C.foundBg : _C.lostBg;
    final fg = isFound ? _C.foundFg : _C.lostFg;
    final icon = isFound ? Icons.check_rounded : Icons.error_rounded;
    final label = isFound ? 'Found' : 'Lost';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _S.md, vertical: _S.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // chip hugs its content
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small square outlined icon button (the "edit" button in the user card).
class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _SquareIconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_S.radiusSm),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _C.primary.withOpacity(0.25),
            borderRadius: BorderRadius.circular(_S.radiusSm),
            border: Border.all(color: _C.cardBorder),
          ),
          child: Icon(icon, color: _C.accent, size: 22),
        ),
      ),
    );
  }
}

/// Reusable card surface (background + border + radius + optional tap).
/// Every card on this page uses it, so the look is changed in ONE place.
class _Surface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const _Surface({
    required this.child,
    required this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_S.radius);
    return Material(
      color: _C.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: _C.cardBorder),
      ),
      // InkWell inside Material -> ripple stays clipped to the rounded shape.
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// 5. DUMMY DATA
// Default values used by ProfilePage() until the BL provides real data.
// DELETE this section (and the `= _dummy...` defaults in the constructor)
// when the backend is connected.
//
// Image paths are optional: uncomment and add the files to your assets folder
// (and declare them in pubspec.yaml) to see real thumbnails.
// ----------------------------------------------------------------------------
const _dummyUser = UserProfile(
  fullName: 'Amira mehaj',
  email: 'amira.mehaj@ensi.edu.dz',
  // photoUrl: 'https://example.com/avatar.jpg',
);

const _dummyPostedItems = <ProfileItem>[
  ProfileItem(
    id: '1',
    title: 'Black wallet',
    category: 'Wallets',
    place: 'Library',
    status: ItemStatus.found,
    // imageUrl: 'assets/images/wallet.png',
  ),
  ProfileItem(
    id: '2',
    title: 'Silver keys',
    category: 'Keys',
    place: 'Cafeteria',
    status: ItemStatus.found,
    // imageUrl: 'assets/images/keys.png',
  ),
];

const _dummyLostItems = <ProfileItem>[
  ProfileItem(
    id: '3',
    title: 'Blue headphones',
    category: 'Tech',
    place: 'Block B',
    status: ItemStatus.lost,
    // imageUrl: 'assets/images/headphones.png',
  ),
  ProfileItem(
    id: '4',
    title: 'Student ID card',
    category: 'Documents',
    place: 'Main hall',
    status: ItemStatus.lost,
    // imageUrl: 'assets/images/student_id.png',
  ),
];