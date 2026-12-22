# 📍 PlayZone

Applicazione mobile cross-platform sviluppata in **Flutter & Dart** per la creazione, la scoperta e la partecipazione in tempo reale a eventi sportivi locali georeferenziati.

---

## ✨ Funzionalità Principali

* **Autenticazione & Profilo:** Login e registrazione tramite **Firebase Authentication**, con gestione del profilo utente (`UserProfile`, `UserService`) e upload media (`StorageService`).
* **Eventi in Tempo Reale:** Creazione (`crea_evento_dialog.dart`), dettaglio (`dettaglio_evento.dart`), lista (`lista_eventi_tab.dart`) e visualizzazione su mappa (`mappa_tab.dart`).
* **Gestione dello Stato:** Architettura reattiva basata su **Provider** (`app_provider.dart`, `data_providers.dart`).
* **Multilingua (i18n / l10n):** Supporto nativo per **5 lingue** (Italiano, Inglese, Spagnolo, Francese, Tedesco) tramite file `.arb` e `localization_extensions.dart`.
* **Sicurezza Lato Server:** Regole **Cloud Firestore** (`firestore.rules`) per il controllo accessi, validazione dello schema dati e gestione atomica delle partecipazioni.
* **Test Automatizzati:** Suite di unit e widget test in `test/`.

---

## 🏗️ Struttura del Progetto

```text
lib/
├── l10n/          # File di traduzione (.arb) per IT, EN, ES, FR, DE e classi generate
├── models/        # Modelli dati (SportEvent, UserProfile, SportCategory, EventLevel)
├── providers/     # Gestione dello stato (app_provider, data_providers)
├── screens/       # Schermate principali (auth_page, home_page)
├── services/      # Servizi backend (auth_service, event_service, user_service, storage_service)
├── tabs/          # Schede principali (mappa_tab, lista_eventi_tab, profilo_tab)
├── theme/         # Tema dell'applicazione (app_theme)
├── widgets/       # Componenti riutilizzabili (crea_evento_dialog, dettaglio_evento, app_logo, language_menu_button)
└── main.dart
test/              # Unit test e Widget test (auth_gate, data_providers, models, services, widget)
firestore.rules    # Regole di sicurezza Cloud Firestore
```

---

## 🔒 Sicurezza & Data Integrity

* **Accesso Autenticato:** Tutte le operazioni su `utenti` ed `eventi` richiedono autenticazione (`request.auth != null`).
* **Ownership:** Ogni utente può leggere/creare solo il proprio profilo e modificare esclusivamente `username`, `fotoProfilo` e `bio`.
* **Validazione Schema & Limiti:** Controllo server-side su tipi, campi ammessi (`hasAll`/`hasOnly`), date future (`dataOra > request.time`) e limite massimo di 200 documenti per query.
* **Partecipazioni Coerenti:** Logica atomica (`ingressoValido` / `uscitaValida`) per impedire doppie iscrizioni, iscrizione al proprio evento o alterazione dei posti disponibili.

---

## 🚀 Avvio Locale

1. **Clona la repository:**

   ```bash
   git clone https://github.com/TUO_USERNAME/PlayZone.git
   cd PlayZone
   ```

2. **Installa le dipendenze:**

   ```bash
   flutter pub get
   ```

3. **Configura Firebase** (se usi un tuo progetto):

   ```bash
   flutterfire configure
   ```

4. **Avvia l'app / esegui i test:**

   ```bash
   flutter run
   flutter test
   ```
