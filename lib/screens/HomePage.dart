import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart'; 
import 'package:latlong2/latlong.dart'; 
import 'package:playzone/theme/app_theme.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // --- VARIABILI DI NAVIGAZIONE E UTENTE ---
  // Tiene traccia di quale "scheda" stiamo guardando: 0 = Mappa, 1 = Lista Eventi, 2 = Profilo
  int _indiceSelezionato = 0; 
  final user = FirebaseAuth.instance.currentUser;
  
  // --- VARIABILI DI STATO PER IL GPS ---
  Position? _posizioneAttuale;
  bool _caricamentoPosizione = true;
  String _messaggioErroreGps = '';

  @override
  void initState() {
    super.initState();
    // Appena la schermata viene creata, lanciamo subito la ricerca del GPS in background
    _determinaPosizione();
  }

  // --- LOGICA PER OTTENERE LA POSIZIONE ---
  Future<void> _determinaPosizione() async {
    // 1. Verifica se l'antenna GPS del dispositivo è accesa
    bool servizioAbilitato = await Geolocator.isLocationServiceEnabled();
    if (!servizioAbilitato) {
      setState(() {
        _messaggioErroreGps = 'Il GPS è disabilitato. Accendilo per vedere la mappa.';
        _caricamentoPosizione = false;
      });
      return;
    }

    // 2. Verifica se l'app ha i permessi per leggere la posizione
    LocationPermission permesso = await Geolocator.checkPermission();
    if (permesso == LocationPermission.denied) {
      // Se non li ha, mostra il popup al telefono per chiederli
      permesso = await Geolocator.requestPermission();
      if (permesso == LocationPermission.denied) {
        setState(() {
          _messaggioErroreGps = 'Permesso per la posizione negato.';
          _caricamentoPosizione = false;
        });
        return;
      }
    }
    
    // 3. Gestisce il caso in cui l'utente abbia bloccato per sempre i permessi dalle impostazioni
    if (permesso == LocationPermission.deniedForever) {
      setState(() {
        _messaggioErroreGps = 'Permessi negati permanentemente.';
        _caricamentoPosizione = false;
      });
      return;
    }

    // 4. Se tutto è ok, ottiene le coordinate esatte (Latitudine e Longitudine)
    Position posizione = await Geolocator.getCurrentPosition();
    setState(() {
      _posizioneAttuale = posizione;
      _caricamentoPosizione = false; // Ferma la rotellina di caricamento
    });
  }

  // Disconnette l'utente da Firebase
  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.secondaryColor,
      
      // --- BARRA SUPERIORE (AppBar) ---
      appBar: AppBar(
        backgroundColor: AppTheme.secondaryColor,
        elevation: 0,
        title: const Text(
          'PlayZone',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.logout, color: Colors.white70), onPressed: _esci),
        ],
      ),
      
      // --- CORPO DINAMICO ---
      // Il contenuto della pagina cambia richiamando questa funzione, 
      // che decide cosa mostrare in base all'indice selezionato nella barra in basso
      body: _costruisciCorpoCentrale(),

      // --- BARRA DI NAVIGAZIONE IN BASSO (Navbar) ---
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: _indiceSelezionato, // Evidenzia l'icona attiva
        onTap: (index) {
          // Quando clicchi su un'icona, cambia l'indice e ridisegna la schermata (setState)
          setState(() {
            _indiceSelezionato = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Mappa'), // Indice 0
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Eventi'), // Indice 1
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profilo'), // Indice 2
        ],
      ),
    );
  }

  // --- MOTORE DI ROUTING INTERNO ---
  // Decide quale pezzo di interfaccia mostrare al centro dello schermo
  Widget _costruisciCorpoCentrale() {
    // Se sta ancora cercando il GPS, mostra il caricamento ovunque
    if (_caricamentoPosizione) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    // Se c'è stato un errore col GPS, blocca tutto e mostra il messaggio di errore
    if (_messaggioErroreGps.isNotEmpty) {
      return Center(
        child: Text(_messaggioErroreGps, style: const TextStyle(color: Colors.redAccent)),
      );
    }

    // Se tutto va bene, usa l'indice per scegliere la pagina
    if (_indiceSelezionato == 0) {
      return _costruisciMappa(); // Pagina Mappa
    }
    else if (_indiceSelezionato == 1) {
      return _costruisciListaEventi(); // Pagina Lista
    }
    else {
      // Pagina Profilo (Per ora è solo un testo provvisorio)
      return Center(
        child: Text("Profilo di ${user?.email}", style: const TextStyle(color: Colors.white, fontSize: 20)),
      );
    }
  }

  // --- COSTRUZIONE DELLA MAPPA ---
  Widget _costruisciMappa() {
    // Creiamo un oggetto LatLng usando le coordinate lette dal GPS
    LatLng coordinateUtente = LatLng(_posizioneAttuale!.latitude, _posizioneAttuale!.longitude);
    
    // Generiamo delle coordinate fittizie spostandoci leggermente dalla nostra posizione (+ o - gradi)
    LatLng evento1 = LatLng(_posizioneAttuale!.latitude + 0.005, _posizioneAttuale!.longitude + 0.005);
    LatLng evento2 = LatLng(_posizioneAttuale!.latitude - 0.008, _posizioneAttuale!.longitude + 0.002);
    LatLng evento3 = LatLng(_posizioneAttuale!.latitude + 0.002, _posizioneAttuale!.longitude - 0.007);

    return FlutterMap(
      options: MapOptions(
        initialCenter: coordinateUtente, // Centro iniziale della mappa
        initialZoom: 14.0, // Livello di zoom (14 è un buon compromesso per vedere un quartiere/città)
      ),
      children: [
        // 1. TileLayer: È la "carta da parati" della mappa. 
        // Scarica le immagini delle strade dai server gratuiti di OpenStreetMap.
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.playzone.app', // Buona pratica per identificare la nostra app sui loro server
        ),
        
        // 2. MarkerLayer: Il livello trasparente su cui andiamo a "spillare" i nostri segnaposto (Pin)
        MarkerLayer(
          markers: [
            // IL TUO PIN (Rosso e un po' più grande per farsi notare)
            Marker(
              point: coordinateUtente, // Dove deve essere posizionato
              width: 50,
              height: 50,
              child: const Icon(Icons.location_on, color: Colors.red, size: 45),
            ),
            // I PIN DEGLI EVENTI (Usano il colore principale del nostro tema)
            Marker(
              point: evento1,
              child: const Icon(Icons.sports_esports, color: AppTheme.primaryColor, size: 35),
            ),
            Marker(
              point: evento2,
              child: const Icon(Icons.sports_esports, color: AppTheme.primaryColor, size: 35),
            ),
            Marker(
              point: evento3,
              child: const Icon(Icons.sports_esports, color: AppTheme.primaryColor, size: 35),
            ),
          ],
        ),
      ],
    );
  }

  // --- COSTRUZIONE DELLA LISTA EVENTI ---
  Widget _costruisciListaEventi() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Prossimi Eventi', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20), // Spazio verticale per far respirare il design
        
        // Richiamiamo la funzione helper per creare i blocchetti della lista in modo pulito
        _creaCardEvento("Torneo di Briscola", "A 500m da te", "Oggi, 18:00"),
        _creaCardEvento("Serata Giochi da Tavolo", "A 1 km da te", "Domani, 21:00"),
        _creaCardEvento("Fifa 24 Lan Party", "A 2 km da te", "Sabato, 15:30"),
      ],
    );
  }

  // --- FUNZIONE HELPER PER IL DESIGN DELLA SINGOLA CARD ---
  // Prende in input 3 testi (titolo, distanza, orario) e restituisce un pezzo di interfaccia completo
  Widget _creaCardEvento(String titolo, String distanza, String orario) {
    return Card(
      color: Colors.white.withOpacity(0.05), // Sfondo leggermente trasparente (effetto vetro)
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // Bordi smussati
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        // L'icona a sinistra del testo
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.2), shape: BoxShape.circle),
          child: const Icon(Icons.sports_esports, color: AppTheme.primaryColor),
        ),
        title: Text(titolo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text("$distanza • $orario", style: const TextStyle(color: Colors.white54)),
        // L'icona a destra del testo (la freccetta)
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 16),
      ),
    );
  }
}