import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as purchases;

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/revenuecat/revenuecat_service.dart';
import '../../../shared/presentation/app_widgets.dart';
import '../../../shared/presentation/async_value_view.dart';

class ProScreen extends ConsumerStatefulWidget {
  const ProScreen({super.key});

  @override
  ConsumerState<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends ConsumerState<ProScreen> {
  bool isLoadingRevenueCat = true;
  bool isBuying = false;
  String? revenueCatError;
  List<purchases.Package> packages = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadRevenueCat);
  }

  Future<void> _loadRevenueCat() async {
    if (!mounted) return;
    setState(() {
      isLoadingRevenueCat = true;
      revenueCatError = null;
    });

    try {
      final uid = ref.read(currentUidProvider);
      if (uid != null) {
        await RevenueCatService.loginUser(uid);
      }

      final loadedPackages = await RevenueCatService.getAvailablePackages();
      final customerInfo = await RevenueCatService.getCustomerInfo();
      await _syncFirestoreProStatus(customerInfo);

      if (!mounted) return;
      setState(() {
        packages = loadedPackages;
        isLoadingRevenueCat = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        isLoadingRevenueCat = false;
        revenueCatError = RevenueCatService.errorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Bolso Jovem Pro'),
      ),
      body: AsyncValueView(
        value: userAsync,
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Perfil não encontrado.'));
          }

          final selectedPackage = packages.isEmpty ? null : packages.first;
          final price = selectedPackage?.storeProduct.priceString;

          return AppScroll(
            children: [
              const Icon(
                Icons.workspace_premium,
                color: yellowAccent,
                size: 92,
              ),
              Text(
                user.isPro ? 'Plano Pro ativo' : 'Plano Pro',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: darkBlue,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                user.isPro
                    ? 'Sua assinatura Pro já está liberada neste perfil.'
                    : 'Assine pelo RevenueCat para liberar recursos avançados no app.',
                textAlign: TextAlign.center,
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shopping_bag, color: primaryGreen),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              price == null
                                  ? 'Produto Pro'
                                  : 'Produto Pro • $price',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        selectedPackage == null
                            ? 'Nenhum pacote foi carregado ainda. Confira se existe uma Offering padrão com um produto ligado ao entitlement "pro" no RevenueCat.'
                            : 'Pacote carregado do RevenueCat: ${selectedPackage.identifier}',
                      ),
                    ],
                  ),
                ),
              ),
              for (final feature in [
                'Mais quizzes',
                'Relatórios mensais',
                'Metas ilimitadas',
                'Conteúdos avançados',
                'Simulação de investimentos',
              ])
                ListTile(
                  leading: const Icon(Icons.check_circle, color: primaryGreen),
                  title: Text(feature),
                ),
              if (isLoadingRevenueCat)
                const Center(child: CircularProgressIndicator())
              else if (revenueCatError != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RevenueCat ainda não está pronto',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(revenueCatError!),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _loadRevenueCat,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                ),
              FilledButton.icon(
                onPressed: user.isPro ||
                        selectedPackage == null ||
                        isLoadingRevenueCat ||
                        isBuying
                    ? null
                    : () => _purchasePro(selectedPackage),
                icon: isBuying
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.workspace_premium),
                label: Text(
                  user.isPro
                      ? 'Pro ativo'
                      : isBuying
                          ? 'Processando...'
                          : 'Ativar Pro',
                ),
              ),
              OutlinedButton.icon(
                onPressed: isBuying ? null : _restorePurchases,
                icon: const Icon(Icons.restore),
                label: const Text('Restaurar compra'),
              ),
              const Text(
                'Em teste, use a Test Store do RevenueCat. Para cobrança real no Android, configure também o produto no Google Play Console.',
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _purchasePro(purchases.Package package) async {
    setState(() => isBuying = true);
    try {
      final customerInfo = await RevenueCatService.purchasePackage(package);
      final isPro = RevenueCatService.isPro(customerInfo);
      if (!isPro) {
        throw Exception(
          'Compra concluída, mas o entitlement "${RevenueCatService.entitlementId}" não ficou ativo. Confira o vínculo entre produto e entitlement no RevenueCat.',
        );
      }

      await _syncFirestoreProStatus(customerInfo, forceActive: true);

      if (mounted) {
        showAppSnack(context, 'Plano Pro ativado com sucesso.');
      }
    } on Object catch (error) {
      if (mounted) {
        showAppSnack(context, RevenueCatService.errorMessage(error));
      }
    } finally {
      if (mounted) setState(() => isBuying = false);
    }
  }

  Future<void> _restorePurchases() async {
    if (kIsWeb) {
      showAppSnack(
        context,
        'No Web, gerencie a assinatura pelo portal do RevenueCat/Web Billing.',
      );
      return;
    }

    setState(() => isBuying = true);
    try {
      final customerInfo = await RevenueCatService.restorePurchases();
      final isPro = RevenueCatService.isPro(customerInfo);
      await _syncFirestoreProStatus(customerInfo, forceActive: isPro);

      if (mounted) {
        showAppSnack(
          context,
          isPro
              ? 'Compra restaurada. Pro ativo.'
              : 'Nenhuma compra Pro ativa encontrada.',
        );
      }
    } on Object catch (error) {
      if (mounted) {
        showAppSnack(context, RevenueCatService.errorMessage(error));
      }
    } finally {
      if (mounted) setState(() => isBuying = false);
    }
  }

  Future<void> _syncFirestoreProStatus(
    purchases.CustomerInfo customerInfo, {
    bool forceActive = false,
  }) async {
    final user = ref.read(currentUserProvider).whenOrNull(data: (value) => value);
    final uid = user?.id ?? ref.read(currentUidProvider);
    if (uid == null) return;

    final shouldBePro = forceActive || RevenueCatService.isPro(customerInfo);
    if (shouldBePro && user?.isPro != true) {
      await ref.read(userRepositoryProvider).activateProDemo(uid);
    }
  }
}
