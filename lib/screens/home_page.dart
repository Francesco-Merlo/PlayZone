import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/sport_category.dart';
import '../models/sport_event.dart';
import '../providers/app_provider.dart';
import '../services/event_service.dart';
import '../tabs/lista_eventi_tab.dart';
import '../tabs/mappa_tab.dart';
import '../tabs/profilo_tab.dart';
import '../theme/app_theme.dart';
import '../widgets/crea_evento_dialog.dart';
import '../widgets/dettaglio_evento.dart';

class HomePage extends ConsumerWidget {
  // La callback arriva da MyApp, che conserva la lingua scelta.
  final ValueChanged<Locale> onLocaleChanged;

  HomePage({super.key, required this.onLocaleChanged});

  final user = FirebaseAuth.instance.currentUser;
  final EventService _eventService = EventService();

  // Gli eventi oltre i 30 km non vengono mostrati nella mappa e nella lista.
  final double _raggioAzioneMetri = 30000;
  final List<CategoriaSport> _categorieFiltro = CategoriaSport.values;

  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  PopupMenuItem<Locale> _buildLanguageItem({
    required Locale locale,
    required Locale selectedLocale,
    required String label,
  }) {
    // La spunta permette di riconoscere subito la lingua attiva.
    final isSelected = selectedLocale.languageCode == locale.languageCode;

    return PopupMenuItem(
      value: locale,
      child: Row(
        children: [
          Icon(isSelected ? Icons.check : Icons.language, size: 18),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }

  void _apriDettagli(BuildContext context, Evento evento) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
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

  Widget _buildBarraFiltri(WidgetRef ref, AppState stato) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categorieFiltro.length,
        itemBuilder: (context, index) {
          final categoria = _categorieFiltro[index];
          final isSelected = categoria == stato.filtroCategoria;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(
                categoria.nome,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
              selected: isSelected,
              selectedColor: AppTheme.primaryColor,
              backgroundColor: Colors.grey.shade900,
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.transparent),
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

    // Tengo traduzioni e lingua corrente in due variabili per non ripetere
    // le stesse chiamate nella costruzione del menu.
    final l10n = AppLocalizations.of(context);
    final selectedLocale = Localizations.localeOf(context);

    return Scaffold(
      backgroundColor: AppTheme.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppTheme.secondaryColor,
        elevation: 0,
        title: Text(
          l10n.appTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          // Il menu cambia la lingua senza dover riavviare l'app.
          PopupMenuButton<Locale>(
            tooltip: l10n.languageTooltip,
            icon: const Icon(Icons.translate),
            onSelected: onLocaleChanged,
            itemBuilder: (context) => [
              _buildLanguageItem(
                locale: const Locale('it'),
                selectedLocale: selectedLocale,
                label: l10n.languageItalian,
              ),
              _buildLanguageItem(
                locale: const Locale('en'),
                selectedLocale: selectedLocale,
                label: l10n.languageEnglish,
              ),
              _buildLanguageItem(
                locale: const Locale('es'),
                selectedLocale: selectedLocale,
                label: l10n.languageSpanish,
              ),
              _buildLanguageItem(
                locale: const Locale('fr'),
                selectedLocale: selectedLocale,
                label: l10n.languageFrench,
              ),
              _buildLanguageItem(
                locale: const Locale('de'),
                selectedLocale: selectedLocale,
                label: l10n.languageGerman,
              ),
            ],
          ),
          if (stato.indiceSelezionato == 2)
            IconButton(
              onPressed: _esci,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
            ),
        ],
      ),
      body: stato.caricamentoPosizione
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            )
          : StreamBuilder<List<Evento>>(
              stream: _eventService.getEventiInTempoReale(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  );
                }

                final tuttiEventi = snapshot.data ?? [];
                final posizione = stato.posizioneAttuale;

                // Manteniamo solo gli eventi vicini e appartenenti
                // alla categoria scelta dall'utente.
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
                      _buildBarraFiltri(ref, stato),
                    Expanded(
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
                          ProfiloTab(user: user, onLogout: _esci),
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
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text(
                l10n.createEvent,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey.shade700,
        currentIndex: stato.indiceSelezionato,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          ref.read(appProvider.notifier).cambiaIndice(index);
        },
        // Anche le etichette della navigazione arrivano dai file ARB.
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.map_rounded),
            label: l10n.mapTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.sports_soccer_rounded),
            label: l10n.eventsTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_rounded),
            label: l10n.profileTab,
          ),
        ],
      ),
    );
  }
}
