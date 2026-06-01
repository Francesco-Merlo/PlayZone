import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';
import '../models/sport_event.dart';
import '../theme/app_theme.dart';
import '../services/event_service.dart';
import '../providers/app_provider.dart';

class CreaEventoDialog extends StatelessWidget {
  final AppProvider provider;
  final User? user;
  final EventService _eventService = EventService();

  CreaEventoDialog({
    super.key,
    required this.provider,
    required this.user,
  });

  final List<String> _categorieDisponibili = ['Calcio', 'Tennis', 'Padel', 'Basket', 'Pallavolo', 'Videogiochi', 'Altro'];
  final List<String> _livelliDisponibili = ['Principiante', 'Amatoriale', 'Intermedio', 'Avanzato', 'Competitivo'];

  @override
  Widget build(BuildContext context) {
    final TextEditingController titoloCtrl = TextEditingController();
    final TextEditingController orarioCtrl = TextEditingController();
    final TextEditingController luogoCtrl = TextEditingController();
    final TextEditingController descCtrl = TextEditingController();
    final TextEditingController maxPartCtrl = TextEditingController(text: '10');

    String categoriaSelezionata = 'Calcio';
    String livelloSelezionato = 'Amatoriale';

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
                        decoration: const InputDecoration(labelText: 'Giocatori Max'),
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
  }
}