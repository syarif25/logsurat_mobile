import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dashboard_controller.dart';
import '../../core/services/theme_service.dart';
import 'package:timeago/timeago.dart' as timeago;

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final DashboardController controller = Get.put(DashboardController());

  static const List<({String title, Color color})> _posisiItems = [
    (title: 'Staf Evaluasi', color: Color(0xFF3B82F6)),
    (title: 'Ka. TU', color: Color(0xFF8B5CF6)),
    (title: 'Kabag', color: Color(0xFF14B8A6)),
    (title: 'Waka Bendahara', color: Color(0xFFF97316)),
    (title: 'Bendahara', color: Color(0xFFF43F5E)),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;
            final maxWidth = constraints.maxWidth;
            final isTablet = maxWidth >= 600;
            final isCompactHeight = maxHeight < 620;
            final isVeryCompactHeight = maxHeight < 520;
            final useScrollFallback = maxHeight < 430;

            final horizontalPadding = isTablet
                ? 32.0
                : (maxWidth < 360 ? 16.0 : 20.0);
            final topPadding = isVeryCompactHeight
                ? 6.0
                : (isCompactHeight ? 8.0 : 12.0);
            // Extra bottom clearance so the last card sits cleanly above the raised center bottom-nav button.
            final bottomPadding = isVeryCompactHeight ? 16.0 : 22.0;

            final content = Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                topPadding,
                horizontalPadding,
                bottomPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopActionRow(
                    isDark: isDark,
                    isCompact: isCompactHeight,
                    isVeryCompact: isVeryCompactHeight,
                  ),
                  SizedBox(
                    height: isVeryCompactHeight
                        ? 6
                        : (isCompactHeight ? 10 : 16),
                  ),
                  _buildProfileSection(
                    isDark: isDark,
                    maxHeight: maxHeight,
                    isCompact: isCompactHeight,
                    isVeryCompact: isVeryCompactHeight,
                  ),
                  SizedBox(
                    height: isVeryCompactHeight
                        ? 8
                        : (isCompactHeight ? 12 : 20),
                  ),
                  if (useScrollFallback)
                    _buildPosisiSection(
                      context: context,
                      isDark: isDark,
                      isTablet: isTablet,
                      isCompact: isCompactHeight,
                      isVeryCompact: isVeryCompactHeight,
                      expandCards: false,
                    )
                  else
                    Expanded(
                      child: _buildPosisiSection(
                        context: context,
                        isDark: isDark,
                        isTablet: isTablet,
                        isCompact: isCompactHeight,
                        isVeryCompact: isVeryCompactHeight,
                        expandCards: true,
                      ),
                    ),
                ],
              ),
            );

            return RefreshIndicator(
              onRefresh: controller.fetchStats,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: useScrollFallback
                    ? content
                    : SizedBox(
                        height: maxHeight,
                        width: maxWidth,
                        child: content,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopActionRow({
    required bool isDark,
    required bool isCompact,
    required bool isVeryCompact,
  }) {
    final btnSize = isVeryCompact ? 34.0 : (isCompact ? 38.0 : 42.0);
    final iconSize = isVeryCompact ? 18.0 : 20.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (Get.isRegistered<ThemeService>())
          Obx(() {
            final isDarkMode = Get.find<ThemeService>().isDarkMode.value;
            return _buildActionButton(
              isDark: isDarkMode,
              btnSize: btnSize,
              iconSize: iconSize,
              icon: isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              iconColor: isDarkMode
                  ? const Color(0xFFFBBF24)
                  : const Color(0xFF374151),
              tooltip: isDarkMode ? 'Mode Terang' : 'Mode Gelap',
              onPressed: () => Get.find<ThemeService>().toggleTheme(),
            );
          })
        else
          _buildActionButton(
            isDark: isDark,
            btnSize: btnSize,
            iconSize: iconSize,
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            iconColor: isDark
                ? const Color(0xFFFBBF24)
                : const Color(0xFF374151),
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () {},
          ),
      ],
    );
  }

  Widget _buildActionButton({
    required bool isDark,
    required double btnSize,
    required double iconSize,
    required IconData icon,
    required Color iconColor,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: btnSize,
      height: btnSize,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: iconColor, size: iconSize),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildProfileSection({
    required bool isDark,
    required double maxHeight,
    required bool isCompact,
    required bool isVeryCompact,
  }) {
    final avatarSize = isVeryCompact
        ? 42.0
        : (isCompact ? 50.0 : (maxHeight < 700 ? 56.0 : 64.0));
    final nameFontSize = isVeryCompact
        ? 19.0
        : (isCompact ? 22.0 : (maxHeight < 700 ? 24.0 : 26.0));
    final jabatanFontSize = isCompact ? 12.0 : 13.5;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.authService.currentUser.value?.name ?? 'Logsurat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFF9FAFB)
                        : const Color(0xFF111827),
                    fontSize: nameFontSize,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  controller.authService.currentUser.value?.jabatan ??
                      'Kantor Bendahara',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF9CA3AF),
                    fontSize: jabatanFontSize,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: const BoxDecoration(
            color: Color(0xFF5C6BC0),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.file_copy,
            color: Colors.white,
            size: avatarSize * 0.52,
          ),
        ),
      ],
    );
  }

  Widget _buildPosisiSection({
    required BuildContext context,
    required bool isDark,
    required bool isTablet,
    required bool isCompact,
    required bool isVeryCompact,
    required bool expandCards,
  }) {
    final headerSpacing = isVeryCompact ? 6.0 : (isCompact ? 10.0 : 14.0);
    final cardGap = isVeryCompact ? 6.0 : (isCompact ? 8.0 : 10.0);

    return Obx(() {
      final stats = controller.stats.value?.posisiSurat ?? {};
      final totalPosisi = _posisiItems.fold<int>(
        0,
        (sum, item) => sum + (stats[item.title] ?? 0),
      );

      final header = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Posisi Surat Saat Ini',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: isVeryCompact ? 16 : (isCompact ? 18 : 20),
                  color: isDark
                      ? const Color(0xFFF9FAFB)
                      : const Color(0xFF111827),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 9 : 10,
              vertical: isCompact ? 4 : 5,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF0F766E).withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              'Total: $totalPosisi Berkas',
              style: TextStyle(
                color: isDark
                    ? const Color(0xFF2DD4BF)
                    : const Color(0xFF0F766E),
                fontWeight: FontWeight.bold,
                fontSize: isCompact ? 11 : 12,
              ),
            ),
          ),
        ],
      );

      Widget cardsWidget;
      if (controller.isLoadingStats.value) {
        cardsWidget = const Center(child: CircularProgressIndicator());
      } else if (isTablet) {
        cardsWidget = _buildTabletGrid(
          context: context,
          stats: stats,
          gap: 12.0,
          expandRows: expandCards,
        );
      } else if (expandCards) {
        cardsWidget = Column(
          children: [
            for (int i = 0; i < _posisiItems.length; i++) ...[
              Expanded(
                child: _buildStatCard(
                  context,
                  _posisiItems[i].title,
                  stats[_posisiItems[i].title] ?? 0,
                  _posisiItems[i].color,
                ),
              ),
              if (i < _posisiItems.length - 1) SizedBox(height: cardGap),
            ],
          ],
        );
      } else {
        cardsWidget = Column(
          children: [
            for (int i = 0; i < _posisiItems.length; i++) ...[
              SizedBox(
                height: 56,
                child: _buildStatCard(
                  context,
                  _posisiItems[i].title,
                  stats[_posisiItems[i].title] ?? 0,
                  _posisiItems[i].color,
                ),
              ),
              if (i < _posisiItems.length - 1) SizedBox(height: cardGap),
            ],
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          SizedBox(height: headerSpacing),
          if (expandCards) Expanded(child: cardsWidget) else cardsWidget,
        ],
      );
    });
  }

  Widget _buildTabletGrid({
    required BuildContext context,
    required Map<String, int> stats,
    required double gap,
    required bool expandRows,
  }) {
    Widget buildRow(List<({String title, Color color})> rowItems) {
      final row = Row(
        children: [
          for (int i = 0; i < rowItems.length; i++) ...[
            Expanded(
              child: _buildStatCard(
                context,
                rowItems[i].title,
                stats[rowItems[i].title] ?? 0,
                rowItems[i].color,
              ),
            ),
            if (i < rowItems.length - 1) SizedBox(width: gap),
          ],
        ],
      );
      return expandRows ? Expanded(child: row) : SizedBox(height: 96, child: row);
    }

    return Column(
      children: [
        buildRow([_posisiItems[0], _posisiItems[1]]),
        SizedBox(height: gap),
        buildRow([_posisiItems[2], _posisiItems[3]]),
        SizedBox(height: gap),
        buildRow([_posisiItems[4]]),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    int count,
    Color themeColor,
  ) {
    return LayoutBuilder(
      builder: (context, cardConstraints) {
        final rawHeight = cardConstraints.maxHeight.isFinite
            ? cardConstraints.maxHeight
            : 56.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final effectiveHeight = rawHeight / (textScale > 1.0 ? textScale : 1.0);

        final isSingleRow = effectiveHeight < 66;
        final isTight = effectiveHeight < 88;
        final radius = isSingleRow ? 12.0 : (isTight ? 14.0 : 16.0);

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: themeColor.withValues(alpha: 0.28),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: themeColor,
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              onTap: () => _showDetailModal(context, title),
              borderRadius: BorderRadius.circular(radius),
              child: Padding(
                padding: isSingleRow
                    ? EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: rawHeight < 50 ? 4 : 8,
                      )
                    : EdgeInsets.symmetric(
                        horizontal: isTight ? 16 : 18,
                        vertical: isTight ? 9 : (rawHeight >= 106 ? 16 : 12),
                      ),
                child: isSingleRow
                    ? Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_outline,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$count Berkas',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTight ? 14.5 : 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$count Berkas',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: isTight ? 14.5 : 16,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Lihat Detail',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: isTight ? 12 : 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.all(isTight ? 4.5 : 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.person_outline,
                                  color: Colors.white,
                                  size: isTight ? 14 : 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDetailModal(BuildContext context, String title) {
    controller.fetchSuratList(posisi: title); // Fetch data when modal opens
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Detail: $title',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? const Color(0xFFF9FAFB) : const Color(0xFF374151),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                Divider(color: isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB)),
                Flexible(
                  child: Obx(() {
                    if (controller.isLoadingSurat.value) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (controller.suratList.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text(
                            'Tidak ada berkas.',
                            style: TextStyle(
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: controller.suratList.length,
                      itemBuilder: (context, index) {
                        final item = controller.suratList[index];
                        final date = DateTime.tryParse(item.tglMasuk) ?? DateTime.now();
                        final timeAgoStr = timeago.format(date, locale: 'id');
                        
                        return _buildMobileListItem(
                          context,
                          item.nomorPengajuan, 
                          item.namaLembaga, 
                          item.perihal, 
                          '${date.day}/${date.month}/${date.year}', 
                          timeAgoStr.toUpperCase(), 
                          Colors.blue,
                        );
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileListItem(BuildContext context, String no, String lembaga, String perihal, String tgl, String waktu, MaterialColor badgeColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      no,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lembaga.isEmpty ? '-' : lembaga,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? badgeColor.withValues(alpha: 0.2) : badgeColor.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: isDark ? badgeColor.withValues(alpha: 0.4) : badgeColor.shade200),
                ),
                child: Text(
                  waktu,
                  style: TextStyle(
                    color: isDark ? badgeColor.shade200 : badgeColor.shade700,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            perihal,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF4B5563),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 12, color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF)),
              const SizedBox(width: 4),
              Text(
                tgl,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

