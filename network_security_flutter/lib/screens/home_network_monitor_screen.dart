import 'dart:math';

import 'package:flutter/material.dart';
import 'package:network_security_client/network_security_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../main.dart';
import '../theme/liquid_glass_theme.dart';
import '../widgets/ai_copilot_bento_slot.dart';
import '../widgets/device_bento_tile.dart';
import '../widgets/radar_bento_tile.dart';
import '../widgets/security_alerts_bento_slot.dart';

class HomeNetworkMonitorScreen extends StatefulWidget {
  const HomeNetworkMonitorScreen({super.key});

  @override
  State<HomeNetworkMonitorScreen> createState() =>
      _HomeNetworkMonitorScreenState();
}

class _HomeNetworkMonitorScreenState extends State<HomeNetworkMonitorScreen>
    with TickerProviderStateMixin {
  NetworkScanSnapshot? _snapshot;
  bool _isScanning = false;
  bool _alertsExpanded = true;
  bool _copilotExpanded = false;
  int _copilotTriggerCounter = 0;
  String? _errorMessage;
  String _selectedMode = 'live';
  int _scanGeneration = 0;

  late final AnimationController _ambientOrbController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    client.auth.authInfoListenable.addListener(_onAuthChanged);
    _loadInitialDashboard();
  }

  @override
  void dispose() {
    client.auth.authInfoListenable.removeListener(_onAuthChanged);
    _ambientOrbController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    _triggerApartmentScan();
  }

  Future<void> _loadInitialDashboard() async {
    setState(() {
      _isScanning = true;
      _errorMessage = null;
    });
    try {
      final result = await client.network.getDashboardStatus();
      if (!mounted) return;
      setState(() {
        _snapshot = result;
        _selectedMode = result.scanMode;
        _isScanning = false;
        _scanGeneration++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to reach Serverpod backend: $e';
        _isScanning = false;
      });
    }
  }

  Future<void> _switchMode(String nextMode) async {
    if (_isScanning || _selectedMode == nextMode) return;
    setState(() {
      _selectedMode = nextMode;
      _isScanning = true;
      _errorMessage = null;
    });
    try {
      final result = await client.network.getDashboardStatus(mode: nextMode);
      if (!mounted) return;
      setState(() {
        _snapshot = result;
        _selectedMode = result.scanMode;
        _isScanning = false;
        _scanGeneration++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Mode switch failed: $e';
        _isScanning = false;
      });
    }
  }

  Future<void> _triggerApartmentScan() async {
    if (_isScanning) return;
    setState(() {
      _isScanning = true;
      _errorMessage = null;
    });

    try {
      final result = await client.network.scanApartment(mode: _selectedMode);
      if (!mounted) return;
      setState(() {
        _snapshot = result;
        _selectedMode = result.scanMode;
        _isScanning = false;
        _scanGeneration++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Apartment scan error: $e';
        _isScanning = false;
      });
    }
  }

  Future<void> _handleToggleQuarantine(int deviceId, bool quarantine) async {
    final current = _snapshot;
    if (current != null) {
      final updatedDevices = current.devices.map((d) {
        if (d.id == deviceId) {
          return d.copyWith(
            isQuarantined: quarantine,
            bandwidthMbps: quarantine ? 0.0 : d.bandwidthMbps,
            statusNote: quarantine
                ? 'QUARANTINED • Isolated on Sandbox VLAN, outbound packets dropped'
                : 'RESTORED • Verified on apartment mesh',
          );
        }
        return d;
      }).toList();
      setState(() {
        _snapshot = current.copyWith(devices: updatedDevices);
      });
    }

    try {
      final refreshed = await client.network.toggleQuarantine(
        deviceId,
        quarantine,
      );
      if (!mounted) return;
      setState(() {
        _snapshot = refreshed;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not persist quarantine toggle: $e';
      });
    }
  }

  Future<void> _handleResolveIncident(int incidentId) async {
    try {
      final refreshed = await client.network.resolveIncident(incidentId);
      if (!mounted) return;
      setState(() {
        _snapshot = refreshed;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to resolve incident: $e';
      });
    }
  }

  void _triggerAiCopilot() {
    setState(() {
      _copilotExpanded = true;
      _copilotTriggerCounter++;
    });
  }

  Future<void> _handleResolveAuthTask(String taskId, bool approve) async {
    try {
      final result = await client.agent.resolveAuthRequiredTask(
        taskId,
        approve,
      );
      if (!mounted) return;
      setState(() {
        _snapshot = result.snapshot;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not resolve A2A approval task: $e';
      });
    }
  }

  void _openAuthModal() {
    final palette = LiquidGlassPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.modalSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final modalPalette = LiquidGlassPalette.of(ctx);
        final isSignedIn = client.auth.isAuthenticated;
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isSignedIn
                          ? 'Authenticated Operator Profile'
                          : 'Sign In to Isolate Your Apartment Mesh',
                      style: LiquidGlassTokens.displayTitle(
                        size: 18,
                        color: modalPalette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: modalPalette.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Each signed-in Serverpod user manages their own isolated PostgreSQL set of apartment devices and quarantine policies.',
                style: LiquidGlassTokens.sansLabel(
                  size: 12.5,
                  color: modalPalette.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              if (isSignedIn)
                FilledButton.icon(
                  onPressed: () async {
                    await client.auth.signOutDevice();
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out of Current Device'),
                )
              else
                Center(
                  child: SignInWidget(
                    client: client,
                    onAuthenticated: () {
                      Navigator.of(ctx).pop();
                      _triggerApartmentScan();
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = LiquidGlassPalette.of(context);
    final devices = _snapshot?.devices ?? const <NetworkDevice>[];
    final incidents = _snapshot?.incidents ?? const <SecurityIncident>[];
    final totalBandwidth = _snapshot?.totalBandwidthMbps ?? 0.0;
    final quarantinedCount = _snapshot?.quarantinedCount ?? 0;

    return Scaffold(
      backgroundColor: palette.bgTop,
      body: Stack(
        children: [
          // Refractive ambient background canvas for Liquid Glass blur
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ambientOrbController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _LiquidCausticBackgroundPainter(
                    progress: _ambientOrbController.value,
                    palette: palette,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: RefreshIndicator(
              color: palette.cyanBio,
              backgroundColor: palette.modalSurface,
              onRefresh: _triggerApartmentScan,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
                    sliver: SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1280),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTopNavigationHeader(palette),
                              const SizedBox(height: 18),
                              if (_errorMessage != null) ...[
                                _buildErrorBanner(palette, _errorMessage!),
                                const SizedBox(height: 14),
                              ],
                              // Top Expandable Bento Slot for Live Security Alerts
                              SecurityAlertsBentoSlot(
                                incidents: incidents,
                                isExpanded: _alertsExpanded,
                                onToggleExpand: () {
                                  setState(() {
                                    _alertsExpanded = !_alertsExpanded;
                                  });
                                },
                                onQuarantineDevice: (deviceId) {
                                  _handleToggleQuarantine(deviceId, true);
                                },
                                onResolveIncident: _handleResolveIncident,
                              ),
                              const SizedBox(height: 16),
                              // Expandable AI COPILOT Bento Slot (A2UI v1.0 streamed surface)
                              AiCopilotBentoSlot(
                                scanMode: _selectedMode,
                                isExpanded: _copilotExpanded,
                                triggerCounter: _copilotTriggerCounter,
                                onToggleExpand: () {
                                  setState(() {
                                    _copilotExpanded = !_copilotExpanded;
                                  });
                                },
                                onResolveAuthTask: _handleResolveAuthTask,
                              ),
                              const SizedBox(height: 16),
                              // Asymmetric Bento Grid (Radar Tile + 8 Apartment Devices)
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  return _buildAsymmetricBentoGrid(
                                    maxWidth: constraints.maxWidth,
                                    devices: devices,
                                    totalBandwidth: totalBandwidth,
                                    quarantinedCount: quarantinedCount,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopNavigationHeader(LiquidGlassPalette palette) {
    final isSignedIn = client.auth.isAuthenticated;

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.cyanBio,
                    boxShadow: [
                      BoxShadow(
                        color: palette.cyanBio.withValues(alpha: 0.55),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  'AETHERGLASS • APARTMENT MESH',
                  style: LiquidGlassTokens.monoReadout(
                    size: 10,
                    weight: FontWeight.w700,
                    color: palette.cyanBio,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Home Network Sentinel',
                maxLines: 1,
                style: LiquidGlassTokens.displayTitle(
                  size: 25,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Live LAN vs Demo Lab mode toggle
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: palette.pillBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.pillBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeSegmentChip(
                    label: 'LIVE LAN',
                    icon: Icons.wifi_tethering_rounded,
                    isSelected: _selectedMode == 'live',
                    accent: palette.cyanBio,
                    palette: palette,
                    onTap: () => _switchMode('live'),
                  ),
                  _ModeSegmentChip(
                    label: 'DEMO LAB',
                    icon: Icons.science_outlined,
                    isSelected: _selectedMode == 'demo',
                    accent: palette.irisGlow,
                    palette: palette,
                    onTap: () => _switchMode('demo'),
                  ),
                ],
              ),
            ),
            // AI Copilot A2UI v1.0 Trigger Button
            FilledButton.tonalIcon(
              onPressed: _triggerAiCopilot,
              style: FilledButton.styleFrom(
                backgroundColor: palette.irisGlow.withValues(
                  alpha: palette.isDark ? 0.18 : 0.12,
                ),
                foregroundColor: palette.irisGlow,
                side: BorderSide(
                  color: palette.irisGlow.withValues(
                    alpha: palette.isDark ? 0.45 : 0.35,
                  ),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_rounded, size: 15),
              label: Text(
                'AI COPILOT',
                style: LiquidGlassTokens.monoReadout(
                  size: 11,
                  weight: FontWeight.w700,
                  color: palette.irisGlow,
                ),
              ),
            ),
            // Scan Apartment Button
            FilledButton.tonalIcon(
              onPressed: _isScanning ? null : _triggerApartmentScan,
              style: FilledButton.styleFrom(
                backgroundColor: palette.cyanBio.withValues(
                  alpha: palette.isDark ? 0.16 : 0.12,
                ),
                foregroundColor: palette.cyanBio,
                side: BorderSide(
                  color: palette.cyanBio.withValues(
                    alpha: palette.isDark ? 0.45 : 0.35,
                  ),
                ),
              ),
              icon: const Icon(Icons.radar_rounded, size: 16),
              label: Text(
                _isScanning ? 'SCANNING...' : 'RESCAN MESH',
                style: LiquidGlassTokens.monoReadout(
                  size: 11,
                  weight: FontWeight.w700,
                  color: palette.cyanBio,
                ),
              ),
            ),
            // Light / Dark Theme Switcher (works in browser & deployed Cloud!)
            OutlinedButton.icon(
              onPressed: () {
                appThemeModeNotifier.value = palette.isDark
                    ? ThemeMode.light
                    : ThemeMode.dark;
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.textPrimary,
                side: BorderSide(
                  color: palette.pillBorder,
                ),
              ),
              icon: Icon(
                palette.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                size: 16,
                color: palette.isDark ? palette.amberAlert : palette.irisGlow,
              ),
              label: Text(
                palette.isDark ? 'LIGHT' : 'DARK',
                style: LiquidGlassTokens.monoReadout(
                  size: 11,
                  color: palette.textPrimary,
                ),
              ),
            ),
            // Multi-user Serverpod Auth button
            OutlinedButton.icon(
              onPressed: _openAuthModal,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.textPrimary,
                side: BorderSide(
                  color: palette.pillBorder,
                ),
              ),
              icon: Icon(
                isSignedIn
                    ? Icons.verified_user_rounded
                    : Icons.person_outline_rounded,
                size: 16,
                color: isSignedIn
                    ? palette.emeraldHealthy
                    : palette.textSecondary,
              ),
              label: Text(
                isSignedIn ? 'OPERATOR' : 'SIGN IN',
                style: LiquidGlassTokens.monoReadout(
                  size: 11,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(LiquidGlassPalette palette, String message) {
    return LiquidGlassCard(
      accentColor: palette.crimsonQuarantine,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: palette.crimsonQuarantine,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: LiquidGlassTokens.sansLabel(
                size: 12.5,
                color: palette.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: _triggerApartmentScan,
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }

  /// Asymmetric Bento Grid that adapts from 1/2 columns on phone portrait
  /// to a 3-column asymmetric mosaic on wide desktop/tablet viewports.
  Widget _buildAsymmetricBentoGrid({
    required double maxWidth,
    required List<NetworkDevice> devices,
    required double totalBandwidth,
    required int quarantinedCount,
  }) {
    const gap = 16.0;
    final isDesktop = maxWidth >= 960;
    final isTablet = maxWidth >= 620 && maxWidth < 960;

    final radarTile = RadarBentoTile(
      devices: devices,
      isScanning: _isScanning,
      totalBandwidthMbps: totalBandwidth,
      quarantinedCount: quarantinedCount,
      subnetCidr: _snapshot?.subnetCidr ?? '192.168.1.0/24',
      scanMode: _snapshot?.scanMode ?? _selectedMode,
      scanDurationMs: _snapshot?.scanDurationMs ?? 0,
      onTriggerScan: _triggerApartmentScan,
    );

    if (devices.isEmpty) {
      final palette = LiquidGlassPalette.of(context);
      final privacyCard = LiquidGlassCard(
        accentColor: palette.electricAzure,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: palette.electricAzure,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'LIVE LAN Is Local-Only (Disabled on Public Cloud Demo)',
                    style: LiquidGlassTokens.displayTitle(
                      size: 18,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'For privacy and security, real Wi-Fi and Bluetooth discovery runs strictly on localhost on your own computer—never on a public cloud URL. Switch to DEMO LAB to explore the 8-device sandbox and AI Copilot, or run this project locally in Serverpod App Studio to scan your own network.',
              style: LiquidGlassTokens.sansLabel(
                size: 13.5,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _switchMode('demo'),
              style: FilledButton.styleFrom(
                backgroundColor: palette.electricAzure,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.science_outlined, size: 18),
              label: const Text('SWITCH TO DEMO LAB'),
            ),
          ],
        ),
      );

      if (isDesktop) {
        final colWidth = (maxWidth - (gap * 2)) / 3;
        final twoColWidth = (colWidth * 2) + gap;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(width: colWidth, child: radarTile),
            SizedBox(width: twoColWidth, child: privacyCard),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          radarTile,
          const SizedBox(height: gap),
          privacyCard,
        ],
      );
    }

    Widget buildAnimatedDeviceTile(
      int index,
      NetworkDevice device, {
      bool isHeroWide = false,
    }) {
      return _StaggeredSpringTile(
        key: ValueKey('gen_${_scanGeneration}_device_${device.id ?? index}'),
        index: index,
        child: DeviceBentoTile(
          device: device,
          isHeroWide: isHeroWide,
          onToggleQuarantine: (quarantine) {
            if (device.id != null) {
              _handleToggleQuarantine(device.id!, quarantine);
            }
          },
        ),
      );
    }

    if (isDesktop) {
      final colWidth = (maxWidth - (gap * 2)) / 3;
      final twoColWidth = (colWidth * 2) + gap;

      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          SizedBox(width: colWidth, child: radarTile),
          for (var i = 0; i < devices.length; i++)
            SizedBox(
              width: (i == 2 || i == 7) ? twoColWidth : colWidth,
              child: buildAnimatedDeviceTile(
                i,
                devices[i],
                isHeroWide: i == 2 || i == 7,
              ),
            ),
        ],
      );
    } else if (isTablet) {
      final colWidth = (maxWidth - gap) / 2;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          SizedBox(width: colWidth, child: radarTile),
          for (var i = 0; i < devices.length; i++)
            SizedBox(
              width: (i == 1) ? maxWidth : colWidth,
              child: buildAnimatedDeviceTile(
                i,
                devices[i],
                isHeroWide: i == 1,
              ),
            ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          radarTile,
          const SizedBox(height: gap),
          for (var i = 0; i < devices.length; i++) ...[
            buildAnimatedDeviceTile(i, devices[i], isHeroWide: i < 2),
            if (i < devices.length - 1) const SizedBox(height: gap),
          ],
        ],
      );
    }
  }
}

/// Segmented Liquid Glass pill for toggling between Live LAN and Demo Lab modes.
class _ModeSegmentChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color accent;
  final LiquidGlassPalette palette;
  final VoidCallback onTap;

  const _ModeSegmentChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.accent,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withValues(alpha: palette.isDark ? 0.22 : 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? accent.withValues(alpha: 0.55)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected ? accent : palette.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: LiquidGlassTokens.monoReadout(
                size: 10,
                weight: FontWeight.w700,
                color: isSelected ? accent : palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Staggered spring-physics entrance wrapper triggered whenever the radar scans.
class _StaggeredSpringTile extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredSpringTile({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final durationMs = 480 + (index * 75);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        final clampedOpacity = value.clamp(0.0, 1.0);
        final translateY = (1.0 - value) * 26.0;
        final scale = 0.92 + (0.08 * value);
        return Opacity(
          opacity: clampedOpacity,
          child: Transform.translate(
            offset: Offset(0, translateY),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _LiquidCausticBackgroundPainter extends CustomPainter {
  final double progress;
  final LiquidGlassPalette palette;

  _LiquidCausticBackgroundPainter({
    required this.progress,
    required this.palette,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Base adaptive obsidian (dark) or pearl-white (light) gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.bgTop,
          palette.bgMid,
          palette.bgBottom,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Drifting cyan/glacial caustic orb
    final orb1Center = Offset(
      size.width * (0.20 + 0.12 * sin(progress * pi)),
      size.height * (0.18 + 0.08 * cos(progress * pi)),
    );
    final orb1Radius = min(size.width, size.height) * 0.48;
    canvas.drawCircle(
      orb1Center,
      orb1Radius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                palette.cyanBio.withValues(alpha: palette.isDark ? 0.14 : 0.12),
                palette.electricAzure.withValues(
                  alpha: palette.isDark ? 0.04 : 0.06,
                ),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: orb1Center, radius: orb1Radius),
            ),
    );

    // Drifting iris/rose caustic orb
    final orb2Center = Offset(
      size.width * (0.82 - 0.10 * cos(progress * pi)),
      size.height * (0.62 + 0.10 * sin(progress * pi)),
    );
    final orb2Radius = min(size.width, size.height) * 0.52;
    canvas.drawCircle(
      orb2Center,
      orb2Radius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                palette.irisGlow.withValues(
                  alpha: palette.isDark ? 0.13 : 0.10,
                ),
                palette.crimsonQuarantine.withValues(
                  alpha: palette.isDark ? 0.05 : 0.04,
                ),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: orb2Center, radius: orb2Radius),
            ),
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidCausticBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.palette.isDark != palette.isDark;
  }
}
