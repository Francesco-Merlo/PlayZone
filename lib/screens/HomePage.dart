import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../services/event_service.dart';
import '../providers/app_provider.dart';
import '../models/sport_event.dart';

import '../tabs/mappa_tab.dart';
import '../tabs/lista_eventi_tab.dart';
import '../tabs/profilo_tab.dart';

import '../widgets/dettaglio_evento.dart';
import '../widgets/crea_evento_dialog.dart';

import '../models/sport_category.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final user = FirebaseAuth.instance.currentUser;
  final EventService _eventService = EventService();
  final double _raggioAzioneMetri = 30000;

  final List<CategoriaSport> _categorieFiltro = CategoriaSport.values;

  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  // Richiama il BottomSheet del tuo amico
  void _apriDettagli(BuildContext context, Evento evento) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) =>
          DettaglioEventoBottomSheet(evento: evento, user: user),
    );
  }

  // Richiama il Dialog di creazione del tuo amico
  void _apriDialogAggiungiEvento(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => CreaEventoDialog(provider: provider, user: user),
    );
  }

  Widget _buildBarraFiltri(BuildContext context, AppProvider provider) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categorieFiltro.length,
        itemBuilder: (context, index) {
          final categoria = _categorieFiltro[index];
          final isSelected = categoria == provider.filtroCategoria;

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
                if (selected)
                  context.read<AppProvider>().cambiaFiltro(categoria);
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppTheme.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppTheme.secondaryColor,
        elevation: 0,
        title: const Text(
          'PlayZone',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          if (provider.indiceSelezionato == 2)
            IconButton(
              onPressed: _esci,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
            ),
        ],
      ),

      body: provider.caricamentoPosizione
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            )
          : StreamBuilder<List<Evento>>(
              stream: _eventService.getEventiInTempoReale(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  );

                final tuttiEventi = snapshot.data ?? [];

                List<Evento> eventiFiltrati = tuttiEventi.where((evento) {
                  bool isVicino = true;
                  if (provider.posizioneAttuale != null) {
                    double distanza = Geolocator.distanceBetween(
                      provider.posizioneAttuale!.latitude,
                      provider.posizioneAttuale!.longitude,
                      evento.coordinate.latitude,
                      evento.coordinate.longitude,
                    );
                    isVicino = distanza <= _raggioAzioneMetri;
                  }
                  return isVicino &&
                      (provider.filtroCategoria == CategoriaSport.tutti ||
                          evento.categoria == provider.filtroCategoria);
                }).toList();

                return Column(
                  children: [
                    if (provider.indiceSelezionato < 2)
                      _buildBarraFiltri(context, provider),
                    Expanded(
                      child: IndexedStack(
                        index: provider.indiceSelezionato,
                        children: [
                          MappaTab(
                            posizioneAttuale: provider.posizioneAttuale,
                            eventi: eventiFiltrati,
                          ),
                          ListaEventiTab(
                            eventi: eventiFiltrati,
                            onTapEvento: (evento) =>
                                _apriDettagli(context, evento),
                          ),
                          ProfiloTab(user: user, onLogout: _esci),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

      floatingActionButton: (provider.indiceSelezionato < 2)
          ? FloatingActionButton.extended(
              onPressed: () => _apriDialogAggiungiEvento(context, provider),
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "CREA",
                style: TextStyle(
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
        currentIndex: provider.indiceSelezionato,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => context.read<AppProvider>().cambiaIndice(index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map_rounded),
            label: 'Mappa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer_rounded),
            label: 'Eventi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profilo',
          ),
        ],
      ),
    );
  }
}
