import 'package:assinaturas/pages/profile_page.dart';
import 'package:flutter/material.dart';

import '../dao/subscription_dao.dart';
import '../models/subscription.dart';
import 'subscription_create_page.dart';
import 'subscription_edit_page.dart';

class Home extends StatefulWidget {
  final int userId;

  const Home({
    super.key,
    required this.userId,
  });

  @override
  State<Home> createState() => _HomePageState();
}

class _HomePageState extends State<Home> {
  final _dao = SubscriptionDao();

  List<Subscription> subscriptions = [];

  double totalMonthly = 0;
  int activeCount = 0;
  int pausedCount = 0;
  int cancelledCount = 0;

  bool loading = true;
  bool yearlyView = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  List<Subscription> get activeSubscriptions {
    return subscriptions
        .where((subscription) =>
    !subscription.isCancelled && !subscription.isPaused)
        .toList();
  }

  List<Subscription> get allSubscriptions => subscriptions;

  double get displayedTotal {
    return yearlyView ? totalMonthly * 12 : totalMonthly;
  }

  String _currency(double value) {
    return 'R\$ ${value.toStringAsFixed(2)}';
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return '-';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _statusLabel(Subscription subscription) {
    if (subscription.isCancelled) {
      return 'Cancelada';
    }

    if (subscription.isPaused) {
      return 'Pausada';
    }

    return 'Ativa';
  }

  Color _statusColor(Subscription subscription) {
    if (subscription.isCancelled) {
      return Colors.red;
    }

    if (subscription.isPaused) {
      return Colors.orange;
    }

    return Colors.green;
  }

  Future<void> loadData() async {
    try {
      final items = await _dao.findByUser(widget.userId);

      final total = await _dao.getMonthlyTotal(widget.userId);
      final active = await _dao.countActiveByUser(widget.userId);
      final paused = await _dao.countPausedByUser(widget.userId);
      final cancelled = await _dao.countCancelledByUser(widget.userId);

      if (!mounted) return;

      setState(() {
        subscriptions = items;
        totalMonthly = total;
        activeCount = active;
        pausedCount = paused;
        cancelledCount = cancelled;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar assinaturas: $e'),
        ),
      );
    }
  }

  Future<void> createSubscription() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SubscriptionCreatePage(
          userId: widget.userId,
        ),
      ),
    );

    if (result == true) {
      await loadData();
    }
  }

  Future<void> editSubscription(Subscription subscription) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SubscriptionEditPage(
          subscription: subscription,
        ),
      ),
    );

    if (result == true) {
      await loadData();
    }
  }

  Future<void> deleteSubscription(Subscription subscription) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Excluir assinatura'),
          content: Text(
            'Deseja excluir "${subscription.name}" permanentemente?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirm != true || subscription.id == null) {
      return;
    }

    await _dao.delete(subscription.id!);
    await loadData();
  }

  Future<void> pauseSubscription(Subscription subscription) async {
    if (subscription.id == null) {
      return;
    }

    if (subscription.isCancelled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não é possível pausar uma assinatura cancelada.'),
        ),
      );
      return;
    }

    final controller = TextEditingController();

    try {
      final months = await showDialog<int>(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text('Pausar assinatura'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantidade de meses',
                hintText: 'Ex.: 1, 2, 3',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    int.tryParse(controller.text),
                  );
                },
                child: const Text('Pausar'),
              ),
            ],
          );
        },
      );

      if (months == null || months <= 0) {
        return;
      }

      final pausedUntil = DateTime(
        DateTime.now().year,
        DateTime.now().month + months,
        DateTime.now().day,
      );

      await _dao.pause(subscription.id!, pausedUntil);
      await loadData();
    } finally {
      controller.dispose();
    }
  }

  Future<void> resumeSubscription(Subscription subscription) async {
    if (subscription.id == null) {
      return;
    }

    await _dao.resume(subscription.id!);
    await loadData();
  }

  Future<void> cancelSubscription(Subscription subscription) async {
    if (subscription.id == null) {
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Cancelar assinatura'),
          content: Text(
            'Deseja cancelar "${subscription.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Não'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sim'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    await _dao.cancel(subscription.id!);
    await loadData();
  }

  Future<void> activateSubscription(Subscription subscription) async {
    if (subscription.id == null) {
      return;
    }

    await _dao.activate(subscription.id!);
    await loadData();
  }

  void _handleMenuSelection(
      String value,
      Subscription subscription,
      ) {
    switch (value) {
      case 'edit':
        editSubscription(subscription);
        break;
      case 'pause':
        pauseSubscription(subscription);
        break;
      case 'resume':
        resumeSubscription(subscription);
        break;
      case 'cancel':
        cancelSubscription(subscription);
        break;
      case 'activate':
        activateSubscription(subscription);
        break;
      case 'delete':
        deleteSubscription(subscription);
        break;
    }
  }

  Widget buildSubscriptionCard(Subscription subscription) {
    final statusColor = _statusColor(subscription);
    final statusLabel = _statusLabel(subscription);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        title: Text(
          subscription.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_currency(subscription.price)),
              const SizedBox(height: 2),
              Text(subscription.paymentMethod),
              const SizedBox(height: 6),
              Text(
                'Renova todo dia ${subscription.renewalDay} de cada mês',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(statusLabel),
                    backgroundColor: statusColor.withOpacity(0.12),
                    side: BorderSide(color: statusColor.withOpacity(0.35)),
                    labelStyle: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subscription.isPaused && subscription.pausedUntil != null)
                    Chip(
                      label: Text(
                        'Pausada até ${_formatDate(subscription.pausedUntil)}',
                      ),
                    ),
                  if (subscription.isCancelled && subscription.cancelledAt != null)
                    Chip(
                      label: Text(
                        'Cancelada em ${_formatDate(subscription.cancelledAt)}',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuSelection(value, subscription),
          itemBuilder: (_) {
            final items = <PopupMenuEntry<String>>[
              const PopupMenuItem(
                value: 'edit',
                child: Text('Editar'),
              ),
            ];

            if (subscription.isCancelled) {
              items.add(
                const PopupMenuItem(
                  value: 'activate',
                  child: Text('Reativar'),
                ),
              );
            } else if (subscription.isPaused) {
              items.add(
                const PopupMenuItem(
                  value: 'resume',
                  child: Text('Retomar'),
                ),
              );
              items.add(
                const PopupMenuItem(
                  value: 'cancel',
                  child: Text('Cancelar'),
                ),
              );
            } else {
              items.add(
                const PopupMenuItem(
                  value: 'pause',
                  child: Text('Pausar'),
                ),
              );
              items.add(
                const PopupMenuItem(
                  value: 'cancel',
                  child: Text('Cancelar'),
                ),
              );
            }

            items.add(
              const PopupMenuItem(
                value: 'delete',
                child: Text('Excluir'),
              ),
            );

            return items;
          },
        ),
      ),
    );
  }

  Widget _buildSubscriptionList(List<Subscription> items) {
    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.isEmpty ? 1 : items.length,
        itemBuilder: (_, index) {
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(
                child: Text(
                  'Nenhuma assinatura cadastrada nesta aba.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return buildSubscriptionCard(items[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Minhas Assinaturas',
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              tooltip: 'Perfil',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfilePage(
                      userId: widget.userId,
                    ),
                  ),
                );

                if (mounted) {
                  loadData();
                }
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Ativas'),
              Tab(text: 'Todas'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: createSubscription,
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  _buildSubscriptionList(activeSubscriptions),
                  _buildSubscriptionList(allSubscriptions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
