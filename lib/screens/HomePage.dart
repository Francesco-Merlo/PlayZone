import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math'; 
import 'package:playzone/theme/app_theme.dart'; // Assicurati che il path sia corretto per il tuo progetto

class Evento {
  final String titolo;
  final String orario;
  final String descrizione;
  final String luogo;
  final String categoria;
  final LatLng coordinate;
  int partecipanti;

  Evento({
    required this.titolo,
    required this.orario,
    required this.descrizione,
    required this.luogo,
    required this.categoria,
    required this.coordinate,
    this.partecipanti = 1,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // --- STATO DELLA PAGINA ---
  int _indiceSelezionato = 0; // Gestisce la BottomNavigationBar
  final user = FirebaseAuth.instance.currentUser;
  
  Position? _posizioneAttuale;
  bool _caricamentoPosizione = true;
  String _messaggioErroreGps = '';

  // Lista dinamica che fungerà da "database locale" temporaneo
  List<Evento> _eventiAttivi = [];

  // Variabili per il form di creazione
  String _categoriaSelezionata = 'Videogiochi';
  final List<String> _categorieDisponibili = ['Videogiochi', 'Calcio', 'Tennis', 'Giochi da Tavolo', 'Altro'];

  @override
  void initState() {
    super.initState();
    _determinaPosizione(); // Bootstrap della geolocalizzazione
  }

  // --- LOGICA GPS & PERMESSI ---
  Future<void> _determinaPosizione() async {
    bool servizioAbilitato = await Geolocator.isLocationServiceEnabled();
    if (!servizioAbilitato) {
      setState(() {
        _messaggioErroreGps = 'GPS disattivato. Accendilo per proseguire.';
        _caricamentoPosizione = false;
      });
      return;
    }

    LocationPermission permesso = await Geolocator.checkPermission();
    if (permesso == LocationPermission.denied) {
      permesso = await Geolocator.requestPermission();
      if (permesso == LocationPermission.denied) {
        setState(() {
          _messaggioErroreGps = 'Permessi di posizione negati.';
          _caricamentoPosizione = false;
        });
        return;
      }
    }
    
    if (permesso == LocationPermission.deniedForever) {
      setState(() {
        _messaggioErroreGps = 'Permessi negati permanentemente.';
        _caricamentoPosizione = false;
      });
      return;
    }

    Position posizione = await Geolocator.getCurrentPosition();
    
    // Una volta ottenuta la posizione, generiamo dei dati "dummy" per popolare la mappa
    _generaEventiDiProva(posizione);

    setState(() {
      _posizioneAttuale = posizione;
      _caricamentoPosizione = false;
    });
  }

  void _generaEventiDiProva(Position pos) {
    _eventiAttivi = [
      Evento(
        titolo: "Torneo di Fifa 24", orario: "Oggi, 18:00",
        descrizione: "Sfida all'ultimo gol. Quota 5€.",
        luogo: "Sala Giochi Centrale", categoria: "Videogiochi",
        coordinate: LatLng(pos.latitude + 0.005, pos.longitude + 0.005), partecipanti: 12
      ),
      Evento(
        titolo: "Partitella 5vs5", orario: "Domani, 20:30",
        descrizione: "Mancano 2 persone, livello amatoriale.",
        luogo: "Campetti San Siro", categoria: "Calcio",
        coordinate: LatLng(pos.latitude - 0.008, pos.longitude + 0.002), partecipanti: 8
      ),
    ];
  }

  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  IconData _getIconaCategoria(String categoria) {
    switch (categoria) {
      case 'Videogiochi': return Icons.sports_esports;
      case 'Calcio': return Icons.sports_soccer;
      case 'Tennis': return Icons.sports_tennis;
      case 'Giochi da Tavolo': return Icons.casino;
      default: return Icons.location_on;
    }
  }

  Color _getColoreCategoria(String categoria) {
    switch (categoria) {
      case 'Videogiochi': return Colors.deepPurpleAccent;
      case 'Calcio': return Colors.greenAccent;
      case 'Tennis': return Colors.yellowAccent;
      case 'Giochi da Tavolo': return Colors.orangeAccent;
      default: return Colors.redAccent;
    }
  }
  
  //Dettagli evento e logica pulsante "Partecipa"
  void _mostraDettagliEvento(Evento evento) {
    showDialog(
      context: context,
      builder: (context) {
        // Usiamo StatefulBuilder per poter aggiornare il numero di partecipanti in tempo reale dentro il popup
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              backgroundColor: AppTheme.secondaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Intestazione con Icona e Titolo
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _getColoreCategoria(
                            evento.categoria,
                          ).withOpacity(0.2),
                          child: Icon(
                            _getIconaCategoria(evento.categoria),
                            color: _getColoreCategoria(evento.categoria),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            evento.titolo,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24, height: 30),

                    // Dettagli
                    _rigaDettaglio(Icons.access_time, evento.orario),
                    const SizedBox(height: 10),
                    _rigaDettaglio(Icons.place, evento.luogo),
                    const SizedBox(height: 10),
                    // Il numero di partecipanti ora si aggiorna!
                    _rigaDettaglio(
                      Icons.people,
                      "${evento.partecipanti} Partecipanti attualmente",
                    ),
                    const SizedBox(height: 20),

                    // Descrizione
                    Text(
                      "Descrizione:",
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      evento.descrizione,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 25),

                    // BOTTONE PARTECIPA INTERATTIVO
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // 1. Aumentiamo il contatore dei partecipanti
                          setStateDialog(() {
                            evento.partecipanti++;
                          });
                          // Aggiorniamo anche la mappa/lista in background
                          setState(() {});

                          // 2. Chiudiamo il popup
                          Navigator.pop(context);

                          // 3. Mostriamo la conferma al giocatore
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.green,
                              content: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.white),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      "Iscritto! PlayZone sta avvisando l'organizzatore.",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );

                          // 4. SIMULAZIONE: Cosa vedrà l'organizzatore dopo 2 secondi
                          Future.delayed(const Duration(seconds: 2), () {
                            // Controllo di sicurezza se l'app è ancora aperta
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppTheme
                                      .primaryColor, // Colore viola PlayZone
                                  duration: const Duration(
                                    seconds: 5,
                                  ), // Dura un po' di più per farsi leggere
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(
                                            Icons.sports_esports,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            "MESSAGGIO DA PLAYZONE",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "Il giocatore ${user?.email ?? 'Anonimo'} si è appena iscritto a '${evento.titolo}'. Usa la chat per accordarvi sui dettagli!",
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          });
                        },
                        child: const Text(
                          'Partecipa all\'Evento',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _rigaDettaglio(IconData icona, String testo) {
    return Row(
      children: [
        Icon(icona, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 10),
        Text(testo, style: const TextStyle(color: Colors.white, fontSize: 15)),
      ],
    );
  }

  //Aggiornato quando l'utente clicca su data esce il calendario a schermo e poi il suggerimento del luogo con autocompletamento e cambio categoria automatico in base al luogo scelto.
  void _mostraDialogAggiungiEvento() {
    final TextEditingController titoloCtrl = TextEditingController();
    final TextEditingController orarioCtrl = TextEditingController();
    final TextEditingController luogoCtrl = TextEditingController();
    final TextEditingController descCtrl = TextEditingController();

    // Lista di luoghi suggeriti con la loro categoria associata
    final Map<String, String> suggerimentiLuoghi = {
      "Stadio Comunale": "Calcio",
      "Campetto di Periferia": "Calcio",
      "Palazzetto dello Sport": "Videogiochi",
      "Sala LAN Gaming Zone": "Videogiochi",
      "Circolo del Tennis": "Tennis",
      "Ludoteca Jolly": "Giochi da Tavolo",
    };

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: AppTheme.secondaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(
                  color: AppTheme.primaryColor,
                  width: 1,
                ), // Modificato qui!
              ),
              title: const Text(
                'Nuovo Annuncio',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- CAMPO TITOLO ---
                    TextField(
                      controller: titoloCtrl,
                      style: const TextStyle(
                        color: Colors.white,
                      ), // SCRITTA BIANCA
                      decoration: const InputDecoration(
                        labelText: 'Titolo',
                        labelStyle: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // --- CAMPO LUOGO CON SUGGERIMENTI ---
                    Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text == '')
                          return const Iterable<String>.empty();
                        return suggerimentiLuoghi.keys.where(
                          (String option) => option.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          ),
                        );
                      },
                      onSelected: (String selection) {
                        luogoCtrl.text = selection;
                        // AUTO-CAMBIO CATEGORIA IN BASE AL LUOGO!
                        setStateDialog(
                          () => _categoriaSelezionata =
                              suggerimentiLuoghi[selection]!,
                        );
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onFieldSubmitted) {
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              style: const TextStyle(
                                color: Colors.white,
                              ), // SCRITTA BIANCA
                              decoration: const InputDecoration(
                                labelText: 'Luogo (es. Stadio...)',
                                labelStyle: TextStyle(color: Colors.white70),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            );
                          },
                    ),
                    const SizedBox(height: 15),

                    // --- CAMPO DATA CON CALENDARIO ---
                    TextField(
                      controller: orarioCtrl,
                      readOnly: true, // Impedisce di scrivere a mano
                      style: const TextStyle(
                        color: Colors.white,
                      ), // SCRITTA BIANCA
                      onTap: () async {
                        DateTime? dataScelta = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );
                        if (dataScelta != null) {
                          setStateDialog(
                            () => orarioCtrl.text =
                                "${dataScelta.day}/${dataScelta.month}/${dataScelta.year}",
                          );
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Data Evento',
                        labelStyle: TextStyle(color: Colors.white70),
                        prefixIcon: Icon(
                          Icons.calendar_today,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // --- SELETTORE CATEGORIA ---
                    DropdownButtonFormField<String>(
                      dropdownColor: Colors.black,
                      value: _categoriaSelezionata,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        labelStyle: TextStyle(color: Colors.white70),
                      ),
                      items: _categorieDisponibili
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setStateDialog(() => _categoriaSelezionata = val!),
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
                  onPressed: () {
                    if (titoloCtrl.text.isEmpty) return;

                    // Creazione marker sulla città (simulazione posizione vicina)
                    final nuovo = Evento(
                      titolo: titoloCtrl.text,
                      orario: orarioCtrl.text,
                      descrizione: descCtrl.text,
                      luogo: luogoCtrl.text,
                      categoria: _categoriaSelezionata,
                      coordinate: LatLng(
                        _posizioneAttuale!.latitude + 0.003,
                        _posizioneAttuale!.longitude + 0.003,
                      ),
                    );

                    setState(() => _eventiAttivi.add(nuovo));
                    Navigator.pop(context);

                    // MESSAGGIO DI SUCCESSO
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppTheme.primaryColor,
                        content: Text(
                          "Annuncio pubblicato a ${nuovo.luogo}! Notifica inviata ai giocatori vicini (30km).",
                        ),
                      ),
                    );
                  },
                  child: const Text('Pubblica Ora'),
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
        title: const Text('PlayZone', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [ IconButton(icon: const Icon(Icons.logout), onPressed: _esci) ],
      ),
      body: _costruisciCorpoCentrale(),
      floatingActionButton: (_indiceSelezionato < 2)
          ? FloatingActionButton.extended(
              onPressed: _mostraDialogAggiungiEvento,
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text("Crea", style: TextStyle(color: Colors.white)),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: _indiceSelezionato,
        onTap: (index) => setState(() => _indiceSelezionato = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Mappa'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Eventi'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profilo'),
        ],
      ),
    );
  }

  Widget _costruisciCorpoCentrale() {
    if (_caricamentoPosizione && _indiceSelezionato < 2) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }
    switch (_indiceSelezionato) {
      case 0: return _costruisciMappa();
      case 1: return _costruisciListaEventi();
      default: return _costruisciProfilo();
    }
  }

  // --- PAGINA 0: MAPPA ---
  Widget _costruisciMappa() {
    return FlutterMap(
      options: MapOptions(initialCenter: LatLng(_posizioneAttuale!.latitude, _posizioneAttuale!.longitude), initialZoom: 14.0),
      children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
        MarkerLayer(
          markers: [
            // Marker Utente
            Marker(point: LatLng(_posizioneAttuale!.latitude, _posizioneAttuale!.longitude), 
                   child: const Icon(Icons.my_location, color: Colors.blueAccent, size: 30)),
            // Marker Eventi Dinamici
            ..._eventiAttivi.map((e) => Marker(
                  point: e.coordinate,
                  width: 50, height: 50,
                  child: GestureDetector(
                    onTap: () => _mostraDettagliEvento(e),
                    child: Icon(_getIconaCategoria(e.categoria), color: _getColoreCategoria(e.categoria), size: 40),
                  ),
                )),
          ],
        ),
      ],
    );
  }

  // --- PAGINA 1: LISTA ---
  Widget _costruisciListaEventi() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _eventiAttivi.length,
      itemBuilder: (context, index) {
        final e = _eventiAttivi[index];
        return Card(
          color: Colors.white.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 15),
          child: ListTile(
            leading: Icon(_getIconaCategoria(e.categoria), color: _getColoreCategoria(e.categoria)),
            title: Text(e.titolo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text("${e.luogo} • ${e.orario}", style: const TextStyle(color: Colors.white54)),
            onTap: () => _mostraDettagliEvento(e),
          ),
        );
      },
    );
  }

  // --- PAGINA 2: PROFILO ---
  Widget _costruisciProfilo() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(radius: 65, backgroundImage: NetworkImage('https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png')),
            const SizedBox(height: 20),
            Text(user?.email ?? 'giocatore@playzone.it', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('4.8/5 ⭐ Affidabilità', style: TextStyle(color: Colors.amber)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statWidget("12", "Creati"),
                _statWidget("45", "Partecipati"),
                _statWidget("3", "Vinti"),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(onPressed: _esci, icon: const Icon(Icons.logout), label: const Text('Logout'), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent)),
          ],
        ),
      ),
    );
  }

  Widget _statWidget(String n, String t) => Column(children: [
    Text(n, style: const TextStyle(color: AppTheme.primaryColor, fontSize: 24, fontWeight: FontWeight.bold)),
    Text(t, style: const TextStyle(color: Colors.grey, fontSize: 12)),
  ]);
}