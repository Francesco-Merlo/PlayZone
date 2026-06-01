import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'dart:math';

import '../theme/app_theme.dart';
import '../services/event_service.dart';
import '../providers/app_provider.dart';
import '../tabs/mappa_tab.dart';
import '../tabs/lista_eventi_tab.dart';
import '../tabs/profilo_tab.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final user = FirebaseAuth.instance.currentUser;
  final EventService _eventService = EventService();
  final double _raggioAzioneMetri = 30000;

  // Spostate le costanti fuori dallo stato
  final List<String> _categorieDisponibili = ['Calcio', 'Tennis', 'Padel', 'Basket', 'Pallavolo', 'Videogiochi', 'Altro'];
  final List<String> _livelliDisponibili = ['Principiante', 'Amatoriale', 'Intermedio', 'Avanzato', 'Competitivo'];
  final List<String> _categorieFiltro = ['Tutti', 'Calcio', 'Tennis', 'Padel', 'Basket', 'Pallavolo', 'Videogiochi', 'Altro'];

  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _contattaOrganizzatore(BuildContext context, String email, String titoloEvento) async {
    final Uri emailLaunchUri = Uri(scheme: 'mailto', path: email, query: 'subject=PlayZone: Info per evento "$titoloEvento"&body=Ciao, sono interessato!');
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossibile aprire l'app email.")));
    }
  }

  void _mostraDettagli(BuildContext context, EventoFirebase evento) {
    if (user == null) return;

    bool isCreatore = evento.creatorId == user!.uid;
    bool isPartecipante = evento.partecipantiId.contains(user!.uid);
    bool isCompleto = evento.isCompleto;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 25),
              Text(evento.titolo, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 15),
              _rigaInfo(Icons.calendar_today, evento.orario),
              _rigaInfo(Icons.location_on, evento.luogo),
              _rigaInfo(Icons.category, evento.categoria),
              _rigaInfo(Icons.leaderboard, "Livello: ${evento.livello}"),
              _rigaInfo(Icons.people, "${evento.partecipanti} / ${evento.maxPartecipanti} Giocatori confermati", coloreTesto: isCompleto ? Colors.redAccent : Colors.white70),
              const Divider(color: Colors.white24, height: 40),
              const Text("DESCRIZIONE", style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              Text(evento.descrizione.isEmpty ? "Nessuna descrizione." : evento.descrizione, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4)),
              const SizedBox(height: 30),

              if (isCreatore)
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                      child: const Text("👑 Sei l'organizzatore di questo evento", style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          bool conferma = await showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: AppTheme.secondaryColor,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.redAccent)),
                                title: const Text("Elimina Evento", style: TextStyle(color: Colors.white)),
                                content: const Text("Sei sicuro di voler annullare questo evento?", style: TextStyle(color: Colors.white70)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Indietro", style: TextStyle(color: Colors.white54))),
                                  ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent), onPressed: () => Navigator.pop(ctx, true), child: const Text("Si, Elimina", style: TextStyle(color: Colors.white))),
                                ],
                              )
                          ) ?? false;

                          if (conferma) {
                            await _eventService.eliminaEvento(evento.id!, user!.uid);
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Evento eliminato!'), backgroundColor: Colors.redAccent));
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_forever, color: Colors.white),
                        label: const Text("ELIMINA EVENTO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (isPartecipante) {
                            await _eventService.abbandonaEvento(evento.id!, user!.uid);
                            if (context.mounted) Navigator.pop(context);
                          } else if (!isCompleto) {
                            await _eventService.partecipaEvento(evento.id!, user!.uid);
                            if (context.mounted) Navigator.pop(context);
                          }
                        },
                        icon: Icon(isPartecipante ? Icons.remove_circle_outline : (isCompleto ? Icons.block : Icons.check_circle_outline), color: Colors.white,),
                        label: Text(isPartecipante ? "ABBANDONA EVENTO" : (isCompleto ? "EVENTO AL COMPLETO" : "PARTECIPA ALL'EVENTO"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: isPartecipante ? Colors.redAccent : (isCompleto ? Colors.grey : Colors.green), padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _contattaOrganizzatore(context, evento.creatorEmail, evento.titolo),
                        icon: const Icon(Icons.email, color: Colors.white),
                        label: const Text("CONTATTA ORGANIZZATORE", style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                  ],
                )
            ],
          ),
        );
      },
    );
  }

  Widget _rigaInfo(IconData icona, String testo, {Color coloreTesto = Colors.white70}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icona, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Text(testo, style: TextStyle(color: coloreTesto, fontSize: 15, fontWeight: coloreTesto == Colors.redAccent ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  void _mostraDialogAggiungiEvento(BuildContext context, AppProvider provider) {
    final TextEditingController titoloCtrl = TextEditingController();
    final TextEditingController orarioCtrl = TextEditingController();
    final TextEditingController luogoCtrl = TextEditingController();
    final TextEditingController descCtrl = TextEditingController();
    final TextEditingController maxPartCtrl = TextEditingController(text: '10');

    String categoriaSelezionata = 'Calcio';
    String livelloSelezionato = 'Amatoriale';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: AppTheme.secondaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.primaryColor)),
              title: const Text('Nuovo Annuncio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: titoloCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Titolo')),
                    const SizedBox(height: 15),
                    TextField(controller: luogoCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Luogo (es. Campetto Roma)')),
                    const SizedBox(height: 15),
                    TextField(
                      controller: orarioCtrl, readOnly: true, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Data e Ora', prefixIcon: Icon(Icons.calendar_month, color: AppTheme.primaryColor)),
                      onTap: () async {
                        DateTime? data = await showDatePicker(
                          context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2030),
                          builder: (context, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor)), child: child!),
                        );
                        if (data != null && context.mounted) {
                          TimeOfDay? ora = await showTimePicker(
                            context: context, initialTime: TimeOfDay.now(),
                            builder: (context, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor)), child: child!),
                          );
                          if (ora != null) setStateDialog(() => orarioCtrl.text = "${data.day}/${data.month}/${data.year} - ${ora.format(context)}");
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            dropdownColor: Colors.black, value: categoriaSelezionata, style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(labelText: 'Sport'),
                            items: _categorieDisponibili.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                            onChanged: (val) => setStateDialog(() => categoriaSelezionata = val!),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: maxPartCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(labelText: 'Giocatori Max', hintText: 'Es: 10'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      dropdownColor: Colors.black, value: livelloSelezionato, style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Livello di Gioco'),
                      items: _livelliDisponibili.map((liv) => DropdownMenuItem(value: liv, child: Text(liv))).toList(),
                      onChanged: (val) => setStateDialog(() => livelloSelezionato = val!),
                    ),
                    const SizedBox(height: 15),
                    TextField(controller: descCtrl, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Descrizione (opzionale)')),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annulla', style: TextStyle(color: Colors.white54))),
                ElevatedButton(
                  onPressed: () async {
                    if (titoloCtrl.text.isEmpty || orarioCtrl.text.isEmpty || user == null) return;

                    int maxP = int.tryParse(maxPartCtrl.text) ?? 10;
                    if(maxP < 2) maxP = 2;

                    // Calcolo di un offset casuale più efficiente e sicuro
                    double latOffset = (Random().nextDouble() - 0.5) * 0.002;
                    double lngOffset = (Random().nextDouble() - 0.5) * 0.002;

                    final nuovoEvento = EventoFirebase(
                      titolo: titoloCtrl.text,
                      orario: orarioCtrl.text,
                      descrizione: descCtrl.text,
                      luogo: luogoCtrl.text,
                      categoria: categoriaSelezionata,
                      creatorEmail: user!.email ?? 'sconosciuto',
                      creatorId: user!.uid,
                      livello: livelloSelezionato,
                      maxPartecipanti: maxP,
                      coordinate: LatLng(provider.posizioneAttuale!.latitude + latOffset, provider.posizioneAttuale!.longitude + lngOffset),
                    );

                    await _eventService.salvaEvento(nuovoEvento);

                    if(context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Evento creato!'), backgroundColor: Colors.green));
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('PUBBLICA'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- WIDGET DELLA BARRA DEI FILTRI CON PROVIDER ---
  Widget _buildBarraFiltri(BuildContext context, AppProvider provider) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categorieFiltro.length,
        itemBuilder: (context, index) {
          final cat = _categorieFiltro[index];
          final isSelected = cat == provider.filtroCategoria;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(cat, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.black : Colors.white)),
              selected: isSelected,
              selectedColor: AppTheme.primaryColor,
              backgroundColor: Colors.grey.shade900,
              showCheckmark: false,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.transparent)),
              onSelected: (selected) {
                if (selected) {
                  // Comunichiamo il cambio filtro al Provider
                  context.read<AppProvider>().cambiaFiltro(cat);
                }
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ⚡Qui diciamo all'interfaccia di ascoltare le variabili dell'AppProvider
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppTheme.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppTheme.secondaryColor, elevation: 0,
        title: const Text('PlayZone', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)),
        actions: [
          if (provider.indiceSelezionato == 2)
            IconButton(onPressed: _esci, icon: const Icon(Icons.logout, color: Colors.redAccent))
        ],
      ),

      body: provider.caricamentoPosizione
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : StreamBuilder<List<EventoFirebase>>(
        stream: _eventService.getEventiInTempoReale(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));

          final tuttiEventi = snapshot.data ?? [];

          // DOPPIO FILTRO: Distanza + Categoria
          List<EventoFirebase> eventiFiltrati = tuttiEventi.where((evento) {
            bool isVicino = true;
            if (provider.posizioneAttuale != null) {
              double distanza = Geolocator.distanceBetween(
                provider.posizioneAttuale!.latitude, provider.posizioneAttuale!.longitude,
                evento.coordinate.latitude, evento.coordinate.longitude,
              );
              isVicino = distanza <= _raggioAzioneMetri;
            }

            bool isCategoriaGiusta = provider.filtroCategoria == 'Tutti' || evento.categoria == provider.filtroCategoria;

            return isVicino && isCategoriaGiusta;
          }).toList();

          return Column(
            children: [
              if (provider.indiceSelezionato < 2)
                _buildBarraFiltri(context, provider),

              Expanded(
                child: IndexedStack(
                  index: provider.indiceSelezionato, // L'IndexedStack tiene tutto in memoria
                  children: [
                    MappaTab(posizioneAttuale: provider.posizioneAttuale, eventi: eventiFiltrati),
                    ListaEventiTab(eventi: eventiFiltrati, onTapEvento: (evento) => _mostraDettagli(context, evento)),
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
        onPressed: () => _mostraDialogAggiungiEvento(context, provider),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white), label: const Text("CREA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ) : null,

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black, selectedItemColor: AppTheme.primaryColor, unselectedItemColor: Colors.grey.shade700,
        currentIndex: provider.indiceSelezionato, type: BottomNavigationBarType.fixed,
        onTap: (index) {
          // Aggiorniamo l'indice passando per il Provider, niente più setState!
          context.read<AppProvider>().cambiaIndice(index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Mappa'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_soccer_rounded), label: 'Eventi'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profilo'),
        ],
      ),
    );
  }
}