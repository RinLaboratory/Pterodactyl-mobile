import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/di/providers.dart';
import '../dashboard_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Future<DashboardSnapshot>? _snapshot;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final active = await ref.read(activeAccountProvider.future);
    if (!mounted) return;
    if (active == null) {
      context.go('/login');
      return;
    }

    setState(() {
      _snapshot = ref.read(dashboardServiceProvider).load(active);
    });
  }

  @override
  Widget build(BuildContext context) {
    final future = _snapshot;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<DashboardSnapshot>(
          future: future,
          builder: (context, snapshot) {
            if (future == null ||
                snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _DashboardError(
                error: snapshot.error!,
                onRetry: _reload,
                onLogin: () => context.go('/login'),
              );
            }

            final data = snapshot.requireData;
            return RefreshIndicator(
              onRefresh: _reload,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: _Header(
                      snapshot: data,
                      onReload: () {
                        _reload();
                      },
                      onLogout: () {
                        _logout();
                      },
                    ),
                  ),
                  if (data.servers.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: ShadCard(
                          title: Text('Sin servidores'),
                          description: Text(
                            'Esta cuenta no tiene servidores visibles.',
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 440,
                          mainAxisExtent: 262,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _ServerCard(server: data.servers[index]),
                          childCount: data.servers.length,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final active = await ref.read(activeAccountProvider.future);
    if (active == null) {
      if (mounted) context.go('/login');
      return;
    }

    await ref.read(authSessionServiceProvider).logout(active);
    ref.invalidate(activeAccountProvider);
    if (mounted) context.go('/login');
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.snapshot,
    required this.onReload,
    required this.onLogout,
  });

  final DashboardSnapshot snapshot;
  final VoidCallback onReload;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: ShadCard(
        title: Text(snapshot.activeAccount.panel.displayName),
        description: Text(
          '${snapshot.activeAccount.account.displayName} - ${snapshot.activeAccount.account.email}',
          overflow: TextOverflow.ellipsis,
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              ShadBadge(child: Text('${snapshot.servers.length} servidores')),
              ShadButton(
                onPressed: onReload,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.refresh, size: 18),
                    SizedBox(width: 8),
                    Text('Actualizar'),
                  ],
                ),
              ),
              ShadButton(
                onPressed: () => context.go('/login'),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.person_add_alt_1, size: 18),
                    SizedBox(width: 8),
                    Text('Agregar cuenta'),
                  ],
                ),
              ),
              ShadButton(
                onPressed: onLogout,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Salir'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServerCard extends StatelessWidget {
  const _ServerCard({required this.server});

  final DashboardServer server;

  @override
  Widget build(BuildContext context) {
    final stats = server.stats;
    final allocation =
        server.server.primaryAllocation?.address ?? 'Sin allocation';
    final memoryLimit = server.server.limits.memoryMb;
    final diskLimit = server.server.limits.diskMb;

    return ShadCard(
      title: Text(
        server.server.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      description: Text(
        '${server.server.node} - $allocation',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ShadBadge(
                  child: Text(
                    _stateLabel(stats?.currentState ?? server.server.status),
                  ),
                ),
                if (server.server.isNodeUnderMaintenance)
                  const ShadBadge(child: Text('Mantenimiento')),
                if (server.server.isTransferring)
                  const ShadBadge(child: Text('Transferencia')),
              ],
            ),
            const SizedBox(height: 16),
            if (stats == null)
              Expanded(
                child: Center(
                  child: Text(
                    server.statsError == null
                        ? 'Cargando estadisticas...'
                        : 'No se pudieron cargar las estadisticas.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else ...<Widget>[
              _MetricLine(
                label: 'CPU',
                value: '${stats.resources.cpuAbsolute.toStringAsFixed(1)}%',
                fraction: _fraction(
                  stats.resources.cpuAbsolute,
                  server.server.limits.cpuPercent.toDouble(),
                ),
              ),
              _MetricLine(
                label: 'RAM',
                value:
                    '${_formatBytes(stats.resources.memoryBytes)} / $memoryLimit MB',
                fraction: _fraction(
                  stats.resources.memoryBytes / 1024 / 1024,
                  memoryLimit.toDouble(),
                ),
              ),
              _MetricLine(
                label: 'Disco',
                value:
                    '${_formatBytes(stats.resources.diskBytes)} / $diskLimit MB',
                fraction: _fraction(
                  stats.resources.diskBytes / 1024 / 1024,
                  diskLimit.toDouble(),
                ),
              ),
              const Spacer(),
              Text('Uptime ${_formatDuration(stats.resources.uptime)}'),
            ],
          ],
        ),
      ),
    );
  }

  double _fraction(double used, double limit) {
    if (limit <= 0) return 0;
    return (used / limit).clamp(0.0, 1.0).toDouble();
  }

  String _stateLabel(String? state) {
    if (state == null || state.isEmpty) return 'Desconocido';
    return switch (state) {
      'running' => 'Online',
      'starting' => 'Iniciando',
      'stopping' => 'Deteniendo',
      'offline' => 'Offline',
      _ => state,
    };
  }

  String _formatBytes(int bytes) {
    const units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit += 1;
    }
    return '${value.toStringAsFixed(value >= 10 ? 0 : 1)} ${units[unit]}';
  }

  String _formatDuration(int milliseconds) {
    if (milliseconds <= 0) return '0m';
    final duration = Duration(milliseconds: milliseconds);
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    if (days > 0) return '${days}d ${hours}h';
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.label,
    required this.value,
    required this.fraction,
  });

  final String label;
  final String value;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(label)),
              Text(value, overflow: TextOverflow.ellipsis),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: fraction, minHeight: 7),
          ),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({
    required this.error,
    required this.onRetry,
    required this.onLogin,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ShadCard(
          title: const Text('No se pudo cargar el dashboard'),
          description: Text(error.toString()),
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ShadButton(onPressed: onRetry, child: const Text('Reintentar')),
                ShadButton(
                  onPressed: onLogin,
                  child: const Text('Volver al login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
