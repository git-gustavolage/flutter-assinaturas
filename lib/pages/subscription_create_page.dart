import 'package:flutter/material.dart';

import '../dao/subscription_dao.dart';
import '../models/subscription.dart';

class SubscriptionCreatePage extends StatefulWidget {
  final int userId;

  const SubscriptionCreatePage({
    super.key,
    required this.userId,
  });

  @override
  State<SubscriptionCreatePage> createState() =>
      _SubscriptionCreatePageState();
}

class _SubscriptionCreatePageState
    extends State<SubscriptionCreatePage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  final _dao = SubscriptionDao();

  String _paymentMethod = 'Cartão de Crédito';
  bool _autoRenew = false;

  DateTime? _signedAt;

  final List<String> _paymentMethods = [
    'Cartão de Crédito',
    'Cartão de Débito',
    'PIX',
    'Boleto',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        _signedAt = selected;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Selecionar';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_signedAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecione a data da assinatura.',
          ),
        ),
      );

      return;
    }

    try {
      final subscription = Subscription(
        userId: widget.userId,
        name: _nameController.text.trim(),
        price: double.parse(
          _priceController.text.replaceAll(',', '.'),
        ),
        paymentMethod: _paymentMethod,

        signedAt: _signedAt!,
        renewalDay: _signedAt!.day,

        autoRenew: _autoRenew,

        isPaused: false,
        pausedUntil: null,

        isCancelled: false,
        cancelledAt: null,
      );

      await _dao.create(subscription);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Assinatura cadastrada com sucesso.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erro ao salvar assinatura: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final renewalDay = _signedAt?.day;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nova Assinatura',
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
                  if (value == null ||
                      value.trim().isEmpty) {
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
                  labelText: 'Preço mensal',
                  prefixText: 'R\$ ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Informe o preço';
                  }

                  final number = double.tryParse(
                    value.replaceAll(',', '.'),
                  );

                  if (number == null) {
                    return 'Valor inválido';
                  }

                  if (number <= 0) {
                    return 'O valor deve ser maior que zero';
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
                  trailing: const Icon(
                    Icons.calendar_month,
                  ),
                  onTap: _selectDate,
                ),
              ),

              if (renewalDay != null) ...[
                const SizedBox(height: 8),

                Card(
                  color:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: ListTile(
                    leading: const Icon(
                      Icons.repeat,
                    ),
                    title: const Text(
                      'Próxima cobrança',
                    ),
                    subtitle: Text(
                      'Todo dia $renewalDay de cada mês',
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              SwitchListTile(
                value: _autoRenew,
                title: const Text(
                  'Renovação automática',
                ),
                subtitle: Text(
                  _autoRenew
                      ? 'Ativada'
                      : 'Desativada',
                ),
                onChanged: (value) {
                  setState(() {
                    _autoRenew = value;
                  });
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Salvar Assinatura',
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
