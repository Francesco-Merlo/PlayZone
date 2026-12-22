# 📍 PlayZone (App Eventi Georeferenziati)

Applicazione mobile cross-platform sviluppata in **Flutter & Dart**, progettata per la creazione, la scoperta e la visualizzazione in tempo reale di eventi locali filtrati per prossimità geografica.

---

## ✨ Funzionalità Principali

* **Autenticazione Sicura:** Registrazione e login utenti tramite **Firebase Authentication**, con generazione automatica del documento profilo su Cloud Firestore al primo accesso (`UserService`).
* **Database Real-Time:** Aggiornamento istantaneo della lista eventi senza ricaricamento manuale tramite **Cloud Firestore** e widget **`StreamBuilder`**.
* **Geolocalizzazione e Filtro di Prossimità:**
  * Conversione automatica degli indirizzi testuali in coordinate (latitudine/longitudine) tramite **Geocoding**.
  * Calcolo dinamico della distanza utente-evento (`Geolocator.distanceBetween`) con visualizzazione mirata degli annunci entro un **raggio di 30 km**.
* **Esplorazione & Interazione:**
  * Navigazione a schede (**Mappa, Eventi, Profilo**) tramite `BottomNavigationBar`.
  * Filtri per categoria direttamente nell'`AppBar`.
  * Creazione di nuovi eventi tramite `AlertDialog` dedicato e visualizzazione dei dettagli del singolo annuncio tramite `BottomSheet`.

---

## 🔒 Sicurezza & Data Integrity

L'architettura cloud implementa **Firestore Security Rules** rigorose lato server per prevenire accessi non autorizzati e manomissioni dei dati:

* **Controllo degli Accessi (RBAC / Ownership):** Tutte le operazioni richiedono autenticazione (`request.auth != null`). Ogni utente può leggere e creare esclusivamente il proprio profilo (`request.auth.uid == uid`) e modificare solo i campi consentiti (`username`, `fotoProfilo`, `bio`).
* **Validazione dello Schema & Tipizzazione:** Controllo server-side su chiavi ammesse (`hasAll`/`hasOnly`), tipi di dato (`string`, `timestamp`, `latlng`, `int`) e vincoli temporali (`dataOra > request.time`).
* **Protezione contro Abuse & Query DoS:** Le query sulle liste di eventi sono limitate a un massimo di **200 documenti** (`request.query.limit <= 200`).
* **Logica di Partecipazione Atomica:** In fase di aggiornamento di un evento è impedita la modifica dei metadati dell'annuncio. Le regole verificano lato server che l'utente non possa iscriversi al proprio evento, effettuare doppie iscrizioni o alterare il conteggio di `partecipantiMancanti` e `postiTotali`.

---

## 🏗️ Architettura del Progetto

Il codice segue una separazione chiara tra schermate principali e logica/componenti riutilizzabili:

* `lib/screens/`
  * `authPage.dart` — Interfaccia di login e registrazione, collegamento ai metodi `signIn`/`createUser` e creazione automatica del profilo utente su Firestore.
  * `HomePage.dart` — Impalcatura principale dell'app (`AppBar` con filtri, `BottomNavigationBar`, `FloatingActionButton`) e motore reattivo `StreamBuilder` con filtro spaziale (30 km).
* `lib/widgets/`
  * Componenti dedicati alla creazione eventi (`AlertDialog` con `TextField` e `DropdownButtonFormField`), visualizzazione reattiva e `BottomSheet` di dettaglio con calcolo della distanza.
* `lib/firebase_options.dart`
  * Configurazione generata tramite `firebase_core` (`DefaultFirebaseOptions`) per il collegamento al backend cloud Firebase.

---

## 🛠️ Stack Tecnologico

* **Frontend:** Flutter, Dart (Null Safety)
* **Backend & Database:** Firebase Core, Firebase Authentication, Cloud Firestore (NoSQL Real-time)
* **Servizi di Localizzazione:** `geolocator`, `geocoding`
* **UI & Reattività:** Material Design, `StreamBuilder`

---

## 🚀 Avvio Locale

1. **Clona la repository:**
   ```bash
   git clone [https://github.com/TUO_USERNAME/TUO_REPO.git](https://github.com/TUO_USERNAME/TUO_REPO.git)
   cd TUO_REPO
Installa le dipendenze:
flutter pub get
Configura Firebase:
Assicurati di collegare il progetto alla tua istanza Firebase (abilitando Email/Password Auth e Cloud Firestore):
flutterfire configure
Avvia l'app:
flutter run
