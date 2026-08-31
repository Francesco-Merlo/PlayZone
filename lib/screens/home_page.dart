import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/localization_extensions.dart';
import '../models/sport_category.dart';
import '../models/sport_event.dart';
import '../providers/app_provider.dart';
import '../providers/data_providers.dart';
import '../tabs/lista_eventi_tab.dart';
import '../tabs/mappa_tab.dart';
import '../tabs/profilo_tab.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/crea_evento_dialog.dart';
import '../widgets/dettaglio_evento.dart';
import '../widgets/language_menu_button.dart';

class HomePage extends ConsumerWidget {
  // La callback arriva da MyApp, che conserva la lingua scelta.
  final ValueChanged<Locale> onLocaleChanged;
  final User user;

  const HomePage({
    super.key,
    required this.user,
    required this.onLocaleChanged,
  });

  // Gli eventi oltre i 30 km non vengono mostrati nella mappa e nella lista.
  final double _raggioAzioneMetri = 30000;
  final List<CategoriaSport> _categorieFiltro = CategoriaSport.values;

  Future<void> _esci(WidgetRef ref) async {
    await ref.read(authServiceProvider).signOut();
  }

  void _apriDettagli(BuildContext context, Evento evento) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return DettaglioEventoBottomSheet(evento: evento, user: user);
      },
    );
  }

  void _apriDialogAggiungiEvento(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return CreaEventoDialog(user: user);
      },
    );
  }

  Widget _buildBarraFiltri(
    BuildContext context,
    WidgetRef ref,
    AppState stato,
  ) {
    final l10n = context.l10n;

    return SizedBox(
      height: 58,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        itemCount: _categorieFiltro.length,
        itemBuilder: (context, index) {
          final categoria = _categorieFiltro[index];
          final isSelected = categoria == stato.filtroCategoria;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              avatar: Icon(
                categoria.icona,
                size: 17,
                color: isSelected ? Colors.white : categoria.colore,
              ),
              label: Text(categoria.etichetta(l10n)),
              selected: isSelected,
              selectedColor: AppTheme.primaryColor,
              backgroundColor: AppTheme.surfaceColor,
              showCheckmark: false,
              side: BorderSide(
                color: isSelected
                    ? AppTheme.primaryColor
                    : Colors.white.withValues(alpha: 0.08),
              ),
              labelStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onSelected: (selected) {
                if (selected) {
                  // read richiama il metodo senza mettere il widget in ascolto.
                  ref.read(appProvider.notifier).cambiaFiltro(categoria);
                }
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch ricostruisce la schermata quando AppState cambia.
    final stato = ref.watch(appProvider);
    final eventiAsync = ref.watch(eventiProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            // Uso lo stesso logo della pagina di autenticazione,
            // ma senza animazione perché si trova nella barra superiore.
            const AppLogo(size: 36),
            const SizedBox(width: 10),
            Text(
              l10n.appTitle,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          LanguageMenuButton(onLocaleChanged: onLocaleChanged),
          if (stato.indiceSelezionato == 2)
            IconButton(
              tooltip: l10n.logoutAction,
              onPressed: () => _esci(ref),
              icon: const Icon(
                Icons.logout_rounded,
                color: AppTheme.dangerColor,
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: stato.caricamentoPosizione
          ? const Center(child: CircularProgressIndicator())
          : eventiAsync.when(
              loading: () {
                return const Center(child: CircularProgressIndicator());
              },
              error: (error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.unexpectedError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.dangerColor),
                    ),
                  ),
                );
              },
              data: (tuttiEventi) {
                final posizione = stato.posizioneAttuale;

                // Mappa e lista usano gli stessi filtri sugli eventi gia' caricati.
                final eventiFiltrati = tuttiEventi.where((evento) {
                  var isVicino = true;

                  if (posizione != null) {
                    final distanza = Geolocator.distanceBetween(
                      posizione.latitude,
                      posizione.longitude,
                      evento.coordinate.latitude,
                      evento.coordinate.longitude,
                    );

                    isVicino = distanza <= _raggioAzioneMetri;
                  }

                  final categoriaCorrisponde =
                      stato.filtroCategoria == CategoriaSport.tutti ||
                      evento.categoria == stato.filtroCategoria;

                  return isVicino && categoriaCorrisponde;
                }).toList();

                return Column(
                  children: [
                    if (stato.indiceSelezionato < 2)
                      _buildBarraFiltri(context, ref, stato),
                    Expanded(
                      // Mantengo le schede montate quando cambio sezione.
                      child: IndexedStack(
                        index: stato.indiceSelezionato,
                        children: [
                          MappaTab(
                            posizioneAttuale: stato.posizioneAttuale,
                            eventi: eventiFiltrati,
                          ),
                          ListaEventiTab(
                            eventi: eventiFiltrati,
                            onTapEvento: (evento) {
                              _apriDettagli(context, evento);
                            },
                          ),
                          ProfiloTab(
                            user: user,
                            onLogout: () => _esci(ref),
                            isActive: stato.indiceSelezionato == 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: stato.indiceSelezionato < 2
          ? FloatingActionButton.extended(
              onPressed: () {
                _apriDialogAggiungiEvento(context);
              },
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                l10n.createEvent,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: stato.indiceSelezionato,
        height: 72,
        backgroundColor: AppTheme.surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppTheme.primaryColor.withValues(alpha: 0.22),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          ref.read(appProvider.notifier).cambiaIndice(index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(
              Icons.map_rounded,
              color: AppTheme.primaryColor,
            ),
            label: l10n.mapTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.sports_soccer_outlined),
            selectedIcon: const Icon(
              Icons.sports_soccer_rounded,
              color: AppTheme.primaryColor,
            ),
            label: l10n.eventsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(
              Icons.person_rounded,
              color: AppTheme.primaryColor,
            ),
            label: l10n.profileTab,
          ),
        ],
      ),
    );
  }
}
