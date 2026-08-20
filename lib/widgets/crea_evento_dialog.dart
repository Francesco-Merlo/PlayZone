import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';
import '../models/sport_event.dart';
import '../services/event_service.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import '../models/sport_category.dart';

class CreaEventoDialog extends StatefulWidget {
  final AppProvider provider;
  final User? user;

  const CreaEventoDialog({
    super.key,
    required this.provider,
    required this.user,
  });

  @override
  State<CreaEventoDialog> createState() => _CreaEventoDialogState();
}

class _CreaEventoDialogState extends State<CreaEventoDialog> {
  final _titoloCtrl = TextEditingController();
  final _orarioCtrl = TextEditingController();
  final _luogoCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _mancantiCtrl = TextEditingController();
  final _contattoCtrl = TextEditingController();

  CategoriaSport _categoriaSelezionata = CategoriaSport.calcio;
  String _livelloSelezionato = 'Amatoriale';
  bool _isLoading = false;

  final EventService _eventService = EventService();

  Future<void> _pubblica() async {
    if (_titoloCtrl.text.isEmpty ||
        _contattoCtrl.text.isEmpty ||
        _luogoCtrl.text.isEmpty) {
      return;
    }
    setState(() => _isLoading = true);

    LatLng coordinateFinali;

    try {
      List<geocoding.Location> locations = await geocoding.locationFromAddress(
        _luogoCtrl.text,
      );
      coordinateFinali = LatLng(
        locations.first.latitude,
        locations.first.longitude,
      );
    } catch (e) {
      coordinateFinali = widget.provider.posizioneAttuale != null
          ? LatLng(
              widget.provider.posizioneAttuale!.latitude + 0.003,
              widget.provider.posizioneAttuale!.longitude + 0.003,
            )
          : const LatLng(39.3, 16.2);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.orange,
            content: Text(
              "Indirizzo non trovato, usata posizione approssimativa.",
            ),
          ),
        );
      }
    }

    final nuovoEvento = Evento(
      id: '',
      titolo: _titoloCtrl.text,
      orario: _orarioCtrl.text,
      descrizione: _descCtrl.text,
      luogo: _luogoCtrl.text,
      categoria: _categoriaSelezionata,
      coordinate: coordinateFinali,
      livello: _livelloSelezionato,
      partecipantiMancanti: int.tryParse(_mancantiCtrl.text) ?? 1,
      contatto: _contattoCtrl.text,
      creatoreId: widget.user?.uid ?? 'Anonimo',
    );

    await _eventService.creaEvento(nuovoEvento);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Annuncio pubblicato nel Database!"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.secondaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.primaryColor, width: 1),
      ),
      title: const Text(
        'Nuovo Annuncio',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titoloCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Titolo'),
            ),
            TextField(
              controller: _luogoCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Luogo (es. Stadio)',
              ),
            ),

            TextField(
              controller: _orarioCtrl,
              readOnly: true, // L'utente non può scrivere con la tastiera
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Data e Ora',
                prefixIcon: Icon(
                  Icons.calendar_month,
                  color: AppTheme.primaryColor,
                ),
              ),
              onTap: () async {
                // 1. Scegli la Data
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

                if (data != null && context.mounted) {
                  // 2. Scegli l'Ora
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

                  // 3. Salva nel campo di testo
                  if (ora != null) {
                    setState(() {
                      _orarioCtrl.text =
                          "${data.day}/${data.month}/${data.year} - ${ora.format(context)}";
                    });
                  }
                }
              },
            ),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    dropdownColor: Colors.black,
                    initialValue: _livelloSelezionato,
                    style: const TextStyle(color: Colors.white),
                    items: ['Principiante', 'Amatoriale', 'Competitivo']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _livelloSelezionato = v!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _mancantiCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Mancanti'),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _contattoCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Contatto (IG / WA)',
              ),
            ),
            DropdownButtonFormField<CategoriaSport>(
              dropdownColor: Colors.black,
              initialValue: _categoriaSelezionata,
              style: const TextStyle(color: Colors.white),
              items: CategoriaSport.selezionabili
                  .map(
                    (categoria) => DropdownMenuItem(
                      value: categoria,
                      child: Text(categoria.nome),
                    ),
                  )
                  .toList(),
              onChanged: (categoria) {
                if (categoria != null) {
                  setState(() => _categoriaSelezionata = categoria);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annulla', style: TextStyle(color: Colors.grey)),
        ),
        _isLoading
            ? const CircularProgressIndicator(color: AppTheme.primaryColor)
            : ElevatedButton(
                onPressed: _pubblica,
                child: const Text('Pubblica Ora'),
              ),
      ],
    );
  }
}
