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
        _messaggioErroreGps =
            'Il GPS è disabilitato. Accendilo per vedere la mappa.';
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

  // funzione dettagli evento
  void _mostraDettagliEvento(String titolo, String orario, String descrizione) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titolo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    orario,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(descrizione, style: const TextStyle(color: Colors.white60)),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () => Navigator.pop(context), // Chiude la tendina
                child: const Text('Partecipa'),
              ),
            ],
          ),
        );
      },
    );
  }

  // Funzione aggiunta evento
  void _mostraDialogAggiungiEvento() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.secondaryColor,
          title: const Text(
            'Nuovo Evento',
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TextField(
                decoration: InputDecoration(labelText: 'Nome Evento'),
              ),
              const SizedBox(height: 15),
              const TextField(
                decoration: InputDecoration(labelText: 'Orario (es. 21:00)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Annulla',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Evento creato! (Da collegare al DB)'),
                  ),
                );
              },
              child: const Text('Crea'),
            ),
          ],
        );
      },
    );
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
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: _esci,
          ),
        ],
      ),

      // --- CORPO DINAMICO ---
      // Il contenuto della pagina cambia richiamando questa funzione,
      // che decide cosa mostrare in base all'indice selezionato nella barra in basso
      body: _costruisciCorpoCentrale(),

      // Aggiunta bottone "+"
      floatingActionButton: (_indiceSelezionato == 0 || _indiceSelezionato == 1)
          ? FloatingActionButton(
              onPressed: _mostraDialogAggiungiEvento,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null, // Impostandolo a null, scompare nel Profilo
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
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Mappa',
          ), // Indice 0
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Eventi',
          ), // Indice 1
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profilo',
          ), // Indice 2
        ],
      ),
    );
  }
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
        child: Text(
          _messaggioErroreGps,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }

    // Se tutto va bene, usa l'indice per scegliere la pagina
    if (_indiceSelezionato == 0) {
      return _costruisciMappa(); // Pagina Mappa
    } else if (_indiceSelezionato == 1) {
      return _costruisciListaEventi(); // Pagina Lista
    } else {
      // --- NOVITÀ: Pagina Profilo ora mostra il vero widget del Profilo!
      return _costruisciProfilo();
    }
  }

  // --- COSTRUZIONE DELLA MAPPA ---
  Widget _costruisciMappa() {
    // Creiamo un oggetto LatLng usando le coordinate lette dal GPS
    LatLng coordinateUtente = LatLng(
      _posizioneAttuale!.latitude,
      _posizioneAttuale!.longitude,
    );

    // Generiamo delle coordinate fittizie spostandoci leggermente dalla nostra posizione (+ o - gradi)
    LatLng evento1 = LatLng(
      _posizioneAttuale!.latitude + 0.005,
      _posizioneAttuale!.longitude + 0.005,
    );
    LatLng evento2 = LatLng(
      _posizioneAttuale!.latitude - 0.008,
      _posizioneAttuale!.longitude + 0.002,
    );
    LatLng evento3 = LatLng(
      _posizioneAttuale!.latitude + 0.002,
      _posizioneAttuale!.longitude - 0.007,
    );

    return FlutterMap(
      options: MapOptions(
        initialCenter: coordinateUtente, // Centro iniziale della mappa
        initialZoom:
            14.0, // Livello di zoom (14 è un buon compromesso per vedere un quartiere/città)
      ),
      children: [
        // 1. TileLayer: È la "carta da parati" della mappa.
        // Scarica le immagini delle strade dai server gratuiti di OpenStreetMap.
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName:
              'com.playzone.app', // Buona pratica per identificare la nostra app sui loro server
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
            Marker(
              point: evento1,
              width: 50,
              height: 50, // Allarghiamo l'area cliccabile
              child: GestureDetector(
                onTap: () => _mostraDettagliEvento(
                  "Torneo di Briscola",
                  "Oggi, 18:00",
                  "Vieni a sfidare i campioni locali! Quota: 5€",
                ),
                child: const Icon(
                  Icons.sports_esports,
                  color: AppTheme.primaryColor,
                  size: 40,
                ),
              ),
            ),
            Marker(
              point: evento2,
              width: 50,
              height: 50,
              child: GestureDetector(
                onTap: () => _mostraDettagliEvento(
                  "Serata Giochi da Tavolo",
                  "Domani, 21:00",
                  "Porta il tuo gioco preferito e unisciti a noi!",
                ),
                child: const Icon(
                  Icons.sports_esports,
                  color: AppTheme.primaryColor,
                  size: 40,
                ),
              ),
            ),
            Marker(
              point: evento3,
              width: 50,
              height: 50,
              child: GestureDetector(
                onTap: () => _mostraDettagliEvento(
                  "Fifa 24 Lan Party",
                  "Sabato, 15:30",
                  "Torneo competitivo di Fifa 24 con premi in palio.",
                ),
                child: const Icon(
                  Icons.sports_esports,
                  color: AppTheme.primaryColor,
                  size: 40,
                ),
              ),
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
        const Text(
          'Prossimi Eventi',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(
          height: 20,
        ), // Spazio verticale per far respirare il design
        // Richiamiamo la funzione helper per creare i blocchetti della lista in modo pulito
        _creaCardEvento("Torneo di Briscola", "A 500m da te", "Oggi, 18:00"),
        _creaCardEvento(
          "Serata Giochi da Tavolo",
          "A 1 km da te",
          "Domani, 21:00",
        ),
        _creaCardEvento("Fifa 24 Lan Party", "A 2 km da te", "Sabato, 15:30"),
      ],
    );
  }

  // --- FUNZIONE HELPER PER IL DESIGN DELLA SINGOLA CARD ---
  // Prende in input 3 testi (titolo, distanza, orario) e restituisce un pezzo di interfaccia completo
  Widget _creaCardEvento(String titolo, String distanza, String orario) {
    return Card(
      color: Colors.white.withOpacity(
        0.05,
      ), // Sfondo leggermente trasparente (effetto vetro)
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ), // Bordi smussati
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        // L'icona a sinistra del testo
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.sports_esports, color: AppTheme.primaryColor),
        ),
        title: Text(
          titolo,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          "$distanza • $orario",
          style: const TextStyle(color: Colors.white54),
        ),
        // L'icona a destra del testo (la freccetta)
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white30,
          size: 16,
        ),

        onTap: () => _mostraDettagliEvento(
          titolo,
          orario,
          "Premi su 'Partecipa' per iscriverti a questo evento!",
        ),
      ),
    );
  }

  // Widget pagina profilo
  Widget _costruisciProfilo() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: AppTheme.primaryColor,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              user?.email ?? 'Giocatore Ignoto',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Livello 1: Principiante',
                style: TextStyle(color: AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 40),

            // Bottone Logout messo comodo qui nel profilo
            ElevatedButton.icon(
              onPressed: _esci,
              icon: const Icon(Icons.logout),
              label: const Text('Esci dall\'account'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
