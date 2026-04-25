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

  // --- UI HELPERS: Colori e Icone dinamiche basate sulla categoria ---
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

  // --- DIALOGS (Creazione e Dettagli) ---
  
  // Mostra i dettagli dell'evento cliccato
  void _mostraDettagliEvento(Evento evento) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.secondaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getColoreCategoria(evento.categoria).withOpacity(0.2),
                    child: Icon(_getIconaCategoria(evento.categoria), color: _getColoreCategoria(evento.categoria)),
                  ),
                  const SizedBox(width: 15),
                  Expanded(child: Text(evento.titolo, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
                ],
              ),
              const Divider(color: Colors.white24, height: 30),
              _rigaDettaglio(Icons.access_time, evento.orario),
              const SizedBox(height: 10),
              _rigaDettaglio(Icons.place, evento.luogo),
              const SizedBox(height: 10),
              _rigaDettaglio(Icons.people, "${evento.partecipanti} Partecipanti"),
              const SizedBox(height: 20),
              Text(evento.descrizione, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Partecipa')),
              )
            ],
          ),
        ),
      ),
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

  // Dialog per l'aggiunta di un evento con StatefulBuilder per gestire il Dropdown
  void _mostraDialogAggiungiEvento() {
    final titoloCtrl = TextEditingController();
    final luogoCtrl = TextEditingController();
    final orarioCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: AppTheme.secondaryColor,
          scrollable: true,
          title: const Text('Nuovo Evento', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            children: [
              DropdownButton<String>(
                dropdownColor: Colors.black87,
                isExpanded: true,
                value: _categoriaSelezionata,
                style: const TextStyle(color: Colors.white),
                items: _categorieDisponibili.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setStateDialog(() => _categoriaSelezionata = val!),
              ),
              TextField(controller: titoloCtrl, decoration: const InputDecoration(labelText: 'Titolo')),
              TextField(controller: luogoCtrl, decoration: const InputDecoration(labelText: 'Luogo')),
              TextField(controller: orarioCtrl, decoration: const InputDecoration(labelText: 'Orario')),
              TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Descrizione')),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (titoloCtrl.text.isEmpty) return;
                // Simuliamo il posizionamento sulla mappa con un offset random
                final rnd = Random();
                setState(() {
                  _eventiAttivi.add(Evento(
                    titolo: titoloCtrl.text,
                    orario: orarioCtrl.text,
                    luogo: luogoCtrl.text,
                    descrizione: descCtrl.text,
                    categoria: _categoriaSelezionata,
                    coordinate: LatLng(_posizioneAttuale!.latitude + (rnd.nextDouble() * 0.01 - 0.005), 
                                       _posizioneAttuale!.longitude + (rnd.nextDouble() * 0.01 - 0.005)),
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text('Pubblica'),
            ),
          ],
        ),
      ),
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