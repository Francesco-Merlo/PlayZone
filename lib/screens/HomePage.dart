import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart'; // Importante per il GPS

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _indiceSelezionato = 0;
  final user = FirebaseAuth.instance.currentUser;
 
  // Variabili per gestire il GPS
  Position? _posizioneAttuale;  //Conterrà latitudine e longitudine
  bool _caricamentoPosizione = true;  //Mostra la rotellina di caricamento finché è true
  String _messaggioErroreGps = '';  //Salva eventuali messaggi se l'utente nega i permessi

  @override
  void initState() {
    super.initState();
    // Appena la pagina si carica, chiediamo la posizione
    _determinaPosizione();
  }

  // LOGICA PER CHIEDERE I PERMESSI E TROVARE L'UTENTE
  Future<void> _determinaPosizione() async {
    bool servizioAbilitato; //Controlla l'hardware (antenna GPS)
    LocationPermission permesso;  //Controlla il software (permessi dell'app)

    // 1. Controlla se il GPS del telefono è acceso
    servizioAbilitato = await Geolocator.isLocationServiceEnabled();
    if (!servizioAbilitato) {
      //Se è spento, aggiorniamo l'interfaccia mostrando un errore e fermiamo il caricamento
      setState(() {
        _messaggioErroreGps = 'Il GPS è disabilitato. Accendilo per vedere gli eventi.';
        _caricamentoPosizione = false;
      });
      return; //Interrompe la  funziona, non va avanti
    }

    // 2. Controlla se abbiamo il permesso
    permesso = await Geolocator.checkPermission();
    if (permesso == LocationPermission.denied) {
      //Se non ce l'ha, mostriamo il popup di sistema per richiederlo
      permesso = await Geolocator.requestPermission();
      if (permesso == LocationPermission.denied) {
        //Se l'utente clicca "Rfiuta" sul popup
        setState(() {
          _messaggioErroreGps = 'Permesso per la posizione negato.';
          _caricamentoPosizione = false;
        });
        return;
      }
    }
   
    //l'utente ha bloccato l'app per sempre dalle impostazioni
    if (permesso == LocationPermission.deniedForever) {
      setState(() {
        _messaggioErroreGps = 'Permessi negati permanentemente. Cambiali nelle impostazioni del telefono.';
        _caricamentoPosizione = false;
      });
      return;
    }

    // 3. Se tutto è ok, prendiamo le coordinate!
    Position posizione = await Geolocator.getCurrentPosition();
    //Aggiorniamo l'UI: salviamo le coordinate e togliamo il caricamento
    setState(() {
      _posizioneAttuale = posizione;
      _caricamentoPosizione = false;
    });
  }

  //Funzione per scollegare l'utente dall'app
  Future<void> _esci() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    //Definizione dei colori principali del tema per mantenere coerenza
    final Color primaryColor = Colors.deepPurpleAccent;
    final Color secondaryColor = Colors.black87;

    return Scaffold(
      backgroundColor: secondaryColor,
     
      // LA BARRA IN ALTO
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'PlayZone',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white),
        ),
        actions: [
        //tasto di logout in alto a destra
          IconButton(icon: const Icon(Icons.logout, color: Colors.white70), onPressed: _esci),
        ],
      ),

      // CORPO CENTRALE
      body: Container(
        //Sfondo sfumato (Gradient) dal nero al viola scuro
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [secondaryColor, primaryColor.withOpacity(0.2)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Saluto personalizzato recuperando l'email da Firebase
              Text('Bentornato,', style: TextStyle(color: Colors.grey[400], fontSize: 16)),
              Text(
                user?.email ?? 'Giocatore', // Il '??' serve a mettere "Giocatore" se l'email è nulla
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30), //Spazio vuoto
             
              const Text('Eventi vicino a te', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 15),

              // SEZIONE GPS E EVENTI
              Expanded(
              //Expanded fa in modo che la lista occupi tutto lo spazio rimanente nello schermo
                child: _costruisciSezioneEventi(),
              ),
            ],
          ),
        ),
      ),

      // LA BARRA DI NAVIGAZIONE IN BASSO (NAVBAR)
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: _indiceSelezionato,
        onTap: (index) {
          setState(() {
            _indiceSelezionato = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Mappa'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Eventi'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profilo'),
        ],
      ),
    );
  }

  // WIDGET DINAMICO CHE CAMBIA IN BASE ALLO STATO DEL GPS
  Widget _costruisciSezioneEventi() {
    // 1. Se sta ancora cercando...
    if (_caricamentoPosizione) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.deepPurpleAccent),
            SizedBox(height: 15),
            Text("Ricerca posizione in corso...", style: TextStyle(color: Colors.white70)),
          ],
        ),
      );
    }

    // 2. Se c'è stato un errore o i permessi sono negati...
    if (_messaggioErroreGps.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, color: Colors.redAccent, size: 60),
            const SizedBox(height: 15),
            Text(
              _messaggioErroreGps,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                setState(() { _caricamentoPosizione = true; _messaggioErroreGps = ''; });
                _determinaPosizione();
              },
              child: const Text("Riprova"),
            )
          ],
        ),
      );
    }

    // 3. Se abbiamo le coordinate, mostriamo gli eventi "finti" per ora
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
          child: Text(
            "📍 Posizione trovata!\nLat: ${_posizioneAttuale!.latitude.toStringAsFixed(4)}\nLng: ${_posizioneAttuale!.longitude.toStringAsFixed(4)}",
            style: const TextStyle(color: Colors.greenAccent),
          ),
        ),
        const SizedBox(height: 20),
        _creaCardEvento("Torneo di Briscola", "A 2 km da te", "Oggi, 18:00"),
        _creaCardEvento("Serata Giochi da Tavolo", "A 5 km da te", "Domani, 21:00"),
        _creaCardEvento("Fifa 24 Lan Party", "A 12 km da te", "Sabato, 15:30"),
      ],
    );
  }

  // WIDGET PER LA GRAFICA DEGLI EVENTI
  Widget _creaCardEvento(String titolo, String distanza, String orario) {
    return Card(
      color: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.deepPurpleAccent.withOpacity(0.2), shape: BoxShape.circle),
          child: const Icon(Icons.sports_esports, color: Colors.deepPurpleAccent),
        ),
        title: Text(titolo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text("$distanza • $orario", style: const TextStyle(color: Colors.white54)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 16),
        onTap: () {
          // Qui in futuro metteremo la navigazione ai dettagli dell'evento
        },
      ),
    );
  }
}