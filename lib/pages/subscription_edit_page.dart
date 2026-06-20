import 'package:flutter/material.dart';

import '../dao/subscription_dao.dart';
import '../models/subscription.dart';

class SubscriptionEditPage extends StatefulWidget {
  final Subscription subscription;

  const SubscriptionEditPage({
    super.key,
    required this.subscription,
  });

  @override
  State<SubscriptionEditPage> createState() =>
      _SubscriptionEditPageState();
}

class _SubscriptionEditPageState
    extends State<SubscriptionEditPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  final _dao = SubscriptionDao();

  late String _paymentMethod;

  late bool _autoRenew;
  late bool _isCancelled;
  late bool _isPaused;

  late DateTime _signedAt;

  DateTime? _pausedUntil;
  DateTime? _cancelledAt;

  final List<String> _paymentMethods = [
    'Cartão de Crédito',
    'Cartão de Débito',
    'PIX',
    'Boleto',
  ];

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.subscription.name;

    _priceController.text =
        widget.subscription.price.toStringAsFixed(2);

    _paymentMethod = widget.subscription.paymentMethod;

    _autoRenew = widget.subscription.autoRenew;

    _signedAt = widget.subscription.signedAt;

    _isCancelled = widget.subscription.isCancelled;

    _isPaused = widget.subscription.isPaused;

    _pausedUntil = widget.subscription.pausedUntil;

    _cancelledAt = widget.subscription.cancelledAt;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  Future<void> _selectDate(
    DateTime initialDate,
    Function(DateTime) onSelected,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      onSelected(date);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return '-';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final updated = widget.subscription.copyWith(
        name: _nameController.text.trim(),
        price: double.parse(
          _priceController.text.replaceAll(',', '.'),
        ),
        paymentMethod: _paymentMethod,
        signedAt: _signedAt,
        renewalDay: _signedAt.day,
        autoRenew: _autoRenew,
        isPaused: _isPaused,
        pausedUntil: _isPaused ? _pausedUntil : null,
        isCancelled: _isCancelled,
        cancelledAt:
            _isCancelled ? (_cancelledAt ?? DateTime.now()) : null,
      );

      await _dao.update(updated);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Assinatura atualizada com sucesso.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erro ao atualizar assinatura: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final renewalDay = _signedAt.day;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Editar Assinatura',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome da assinatura',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o nome';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Preço',
                  prefixText: 'R\$ ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o preço';
                  }

                  final parsed = double.tryParse(
                    value.replaceAll(',', '.'),
                  );

                  if (parsed == null) {
                    return 'Preço inválido';
                  }

                  if (parsed <= 0) {
                    return 'O preço deve ser maior que zero';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Método de pagamento',
                  border: OutlineInputBorder(),
                ),
                items: _paymentMethods.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _paymentMethod = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text(
                    'Data da assinatura',
                  ),
                  subtitle: Text(
                    _formatDate(_signedAt),
                  ),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () {
                    _selectDate(
                      _signedAt,
                      (date) {
                        setState(() {
                          _signedAt = date;
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.repeat),
                  title: const Text(
                    'Dia de renovação',
                  ),
                  subtitle: Text(
                    'Todo dia $renewalDay do mês',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text(
                  'Renovação automática',
                ),
                value: _autoRenew,
                onChanged: (value) {
                  setState(() {
                    _autoRenew = value;
                  });
                },
              ),
              SwitchListTile(
                title: const Text(
                  'Assinatura cancelada',
                ),
                value: _isCancelled,
                onChanged: (value) {
                  setState(() {
                    _isCancelled = value;

                    if (value && _cancelledAt == null) {
                      _cancelledAt = DateTime.now();
                    }

                    if (!value) {
                      _cancelledAt = null;
                    }
                  });
                },
              ),
              if (_isCancelled)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cancel),
                    title: const Text(
                      'Data do cancelamento',
                    ),
                    subtitle: Text(
                      _formatDate(_cancelledAt),
                    ),
                    trailing: const Icon(
                      Icons.calendar_month,
                    ),
                    onTap: () {
                      _selectDate(
                        _cancelledAt ?? DateTime.now(),
                        (date) {
                          setState(() {
                            _cancelledAt = date;
                          });
                        },
                      );
                    },
                  ),
                ),
              SwitchListTile(
                title: const Text(
                  'Assinatura pausada',
                ),
                value: _isPaused,
                onChanged: (value) {
                  setState(() {
                    _isPaused = value;

                    if (value && _pausedUntil == null) {
                      _pausedUntil = DateTime.now().add(
                        const Duration(days: 30),
                      );
                    }

                    if (!value) {
                      _pausedUntil = null;
                    }
                  });
                },
              ),
              if (_isPaused)
                Card(
                  child: ListTile(
                    title: const Text(
                      'Pausada até',
                    ),
                    subtitle: Text(
                      _formatDate(_pausedUntil),
                    ),
                    trailing: const Icon(
                      Icons.calendar_month,
                    ),
                    onTap: () {
                      _selectDate(
                        _pausedUntil ?? DateTime.now(),
                        (date) {
                          setState(() {
                            _pausedUntil = date;
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Salvar Alterações',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
