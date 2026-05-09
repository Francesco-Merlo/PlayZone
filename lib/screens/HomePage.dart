import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../services/event_service.dart';
import '../tabs/mappa_tab.dart';
import '../tabs/lista_eventi_tab.dart';
import '../tabs/profilo_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _indiceSelezionato = 0;
  final user = FirebaseAuth.instance.currentUser;
  final EventService _eventService = EventService();

  Position? _posizioneAttuale;
  bool _caricamentoPosizione = true;

  String _categoriaSelezionata = 'Videogiochi';
  final List<String> _categorieDisponibili = [
    'Videogiochi',
    'Calcio',
    'Tennis',
    'Giochi da Tavolo',
    'Altro',
  ];

  @override
  void initState() {
    super.initState();
    _determinaPosizione();
  }

  Future<void> _determinaPosizione() async {
    try {
      bool servizioAbilitato = await Geolocator.isLocationServiceEnabled();
      if (!servizioAbilitato) throw Exception("GPS disattivato");

      LocationPermission permesso = await Geolocator.checkPermission();
      if (permesso == LocationPermission.denied) {
        permesso = await Geolocator.requestPermission();
        if (permesso == LocationPermission.denied)
          throw Exception("Permessi negati");
      }
      if (permesso == LocationPermission.deniedForever)
        throw Exception("Permessi negati permanentemente");

      _posizioneAttuale = await Geolocator.getCurrentPosition();
    } catch (e) {
      _posizioneAttuale = Position(
        longitude: 12.4964,
        latitude: 41.9028,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
    } finally {
      if (mounted) setState(() => _caricamentoPosizione = false);
    }
  }

  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _contattaOrganizzatore(String email, String titoloEvento) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      query:
          'subject=PlayZone: Info per evento "$titoloEvento"&body=Ciao, sono interessato!',
    );
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossibile aprire l'app email.")),
        );
    }
  }

  // --- POPUP DETTAGLI CON BOTTONI DINAMICI ---
  void _mostraDettagli(EventoFirebase evento) {
    if (user == null) return;

    // Controlli per i pulsanti logici
    bool isCreatore = evento.creatorId == user!.uid;
    bool isPartecipante = evento.partecipantiId.contains(user!.uid);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                evento.titolo,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              _rigaInfo(Icons.calendar_today, evento.orario),
              _rigaInfo(Icons.location_on, evento.luogo),
              _rigaInfo(Icons.category, evento.categoria),

              // NUOVO: Mostra il numero dei partecipanti!
              _rigaInfo(
                Icons.people,
                "${evento.partecipanti} Giocatori confermati",
              ),

              const Divider(color: Colors.white24, height: 40),
              const Text(
                "DESCRIZIONE",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                evento.descrizione.isEmpty
                    ? "Nessuna descrizione."
                    : evento.descrizione,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 30),

              // BOTTONI LOGICI
              if (isCreatore)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      "👑 Sei l'organizzatore di questo evento",
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    // Bottone Partecipa/Abbandona
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (isPartecipante) {
                            await _eventService.abbandonaEvento(
                              evento.id!,
                              user!.uid,
                            );
                          } else {
                            await _eventService.partecipaEvento(
                              evento.id!,
                              user!.uid,
                            );
                          }
                          if (context.mounted)
                            Navigator.pop(context); // Chiude il popup
                        },
                        icon: Icon(
                          isPartecipante
                              ? Icons.remove_circle_outline
                              : Icons.check_circle_outline,
                          color: Colors.white,
                        ),
                        label: Text(
                          isPartecipante
                              ? "ABBANDONA EVENTO"
                              : "PARTECIPA ALL'EVENTO",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPartecipante
                              ? Colors.redAccent
                              : Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Bottone Contatta
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _contattaOrganizzatore(
                          evento.creatorEmail,
                          evento.titolo,
                        ),
                        icon: const Icon(Icons.email, color: Colors.white),
                        label: const Text(
                          "CONTATTA ORGANIZZATORE",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _rigaInfo(IconData icona, String testo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icona, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Text(
            testo,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }

  void _mostraDialogAggiungiEvento() {
    final TextEditingController titoloCtrl = TextEditingController();
    final TextEditingController orarioCtrl = TextEditingController();
    final TextEditingController luogoCtrl = TextEditingController();
    final TextEditingController descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: AppTheme.secondaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppTheme.primaryColor),
              ),
              title: const Text(
                'Nuovo Annuncio',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titoloCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Titolo'),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: luogoCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Luogo'),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: orarioCtrl,
                      readOnly: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Data e Ora',
                        prefixIcon: Icon(
                          Icons.calendar_month,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      onTap: () async {
                        DateTime? data = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                          builder: (context, child) => Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: AppTheme.primaryColor,
                              ),
                            ),
                            child: child!,
                          ),
                        );
                        if (data != null && mounted) {
                          TimeOfDay? ora = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                            builder: (context, child) => Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppTheme.primaryColor,
                                ),
                              ),
                              child: child!,
                            ),
                          );
                          if (ora != null)
                            setStateDialog(
                              () => orarioCtrl.text =
                                  "${data.day}/${data.month}/${data.year} - ${ora.format(context)}",
                            );
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      dropdownColor: Colors.black,
                      value: _categoriaSelezionata,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: _categorieDisponibili
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setStateDialog(() => _categoriaSelezionata = val!),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Descrizione',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Annulla',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titoloCtrl.text.isEmpty ||
                        orarioCtrl.text.isEmpty ||
                        user == null)
                      return;

                    final nuovoEvento = EventoFirebase(
                      titolo: titoloCtrl.text,
                      orario: orarioCtrl.text,
                      descrizione: descCtrl.text,
                      luogo: luogoCtrl.text,
                      categoria: _categoriaSelezionata,
                      creatorEmail: user!.email ?? 'sconosciuto',
                      creatorId: user!.uid, // <-- INSERITO L'ID DEL CREATORE
                      coordinate: LatLng(
                        _posizioneAttuale!.latitude + 0.002,
                        _posizioneAttuale!.longitude + 0.002,
                      ),
                    );

                    await _eventService.salvaEvento(nuovoEvento);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Evento creato! Controlla le tue statistiche profilo.',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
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

  @override
  Widget build(BuildContext context) {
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
          if (_indiceSelezionato == 2)
            IconButton(
              onPressed: _esci,
              icon: const Icon(Icons.logout, color: Colors.redAccent),
            ),
        ],
      ),
      body: _caricamentoPosizione
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            )
          : StreamBuilder<List<EventoFirebase>>(
              stream: _eventService.getEventiInTempoReale(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  );

                final eventi = snapshot.data ?? [];
                switch (_indiceSelezionato) {
                  case 0:
                    return MappaTab(
                      posizioneAttuale: _posizioneAttuale,
                      eventi: eventi,
                    );
                  case 1:
                    return ListaEventiTab(
                      eventi: eventi,
                      onTapEvento: (evento) => _mostraDettagli(evento),
                    );
                  default:
                    return ProfiloTab(user: user, onLogout: _esci);
                }
              },
            ),
      floatingActionButton: (_indiceSelezionato < 2)
          ? FloatingActionButton.extended(
              onPressed: _mostraDialogAggiungiEvento,
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "CREA EVENTO",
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
        currentIndex: _indiceSelezionato,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _indiceSelezionato = index),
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
