import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:latlong2/latlong.dart';

import '../models/sport_category.dart';
import '../models/sport_event.dart';
import '../providers/app_provider.dart';
import '../services/event_service.dart';
import '../theme/app_theme.dart';

class CreaEventoDialog extends ConsumerStatefulWidget {
  final User? user;

  const CreaEventoDialog({super.key, required this.user});

  @override
  ConsumerState<CreaEventoDialog> createState() {
    return _CreaEventoDialogState();
  }
}

class _CreaEventoDialogState extends ConsumerState<CreaEventoDialog> {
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

  @override
  void dispose() {
    // I controller vengono eliminati quando il dialogo viene chiuso.
    _titoloCtrl.dispose();
    _orarioCtrl.dispose();
    _luogoCtrl.dispose();
    _descCtrl.dispose();
    _mancantiCtrl.dispose();
    _contattoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pubblica() async {
    if (_titoloCtrl.text.trim().isEmpty ||
        _contattoCtrl.text.trim().isEmpty ||
        _luogoCtrl.text.trim().isEmpty) {
      return;
    }

    setState(() => _isLoading = true);

    LatLng coordinateFinali;

    try {
      final locations = await geocoding.locationFromAddress(
        _luogoCtrl.text.trim(),
      );

      coordinateFinali = LatLng(
        locations.first.latitude,
        locations.first.longitude,
      );
    } catch (_) {
      // Con read prendiamo la posizione corrente senza ascoltare
      // continuamente i cambiamenti del provider.
      final posizioneAttuale = ref.read(appProvider).posizioneAttuale;

      coordinateFinali = posizioneAttuale != null
          ? LatLng(
              posizioneAttuale.latitude + 0.003,
              posizioneAttuale.longitude + 0.003,
            )
          : const LatLng(39.3, 16.2);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.orange,
            content: Text(
              'Indirizzo non trovato, usata posizione approssimativa.',
            ),
          ),
        );
      }
    }

    final nuovoEvento = Evento(
      id: '',
      titolo: _titoloCtrl.text.trim(),
      orario: _orarioCtrl.text,
      descrizione: _descCtrl.text.trim(),
      luogo: _luogoCtrl.text.trim(),
      categoria: _categoriaSelezionata,
      coordinate: coordinateFinali,
      livello: _livelloSelezionato,
      partecipantiMancanti: int.tryParse(_mancantiCtrl.text) ?? 1,
      contatto: _contattoCtrl.text.trim(),
      creatoreId: widget.user?.uid ?? 'Anonimo',
    );

    await _eventService.creaEvento(nuovoEvento);

    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);

      Navigator.pop(context);

      messenger.showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Annuncio pubblicato nel Database!'),
        ),
      );
    }
  }

  Future<void> _selezionaDataEOra() async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (data == null || !context.mounted) {
      return;
    }

    final ora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (ora == null || !context.mounted) {
      return;
    }

    setState(() {
      _orarioCtrl.text =
          '${data.day}/${data.month}/${data.year} - '
          '${ora.format(context)}';
    });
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
              readOnly: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Data e Ora',
                prefixIcon: Icon(
                  Icons.calendar_month,
                  color: AppTheme.primaryColor,
                ),
              ),
              onTap: _selezionaDataEOra,
            ),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    dropdownColor: Colors.black,
                    initialValue: _livelloSelezionato,
                    style: const TextStyle(color: Colors.white),
                    items: ['Principiante', 'Amatoriale', 'Competitivo'].map((
                      livello,
                    ) {
                      return DropdownMenuItem(
                        value: livello,
                        child: Text(livello),
                      );
                    }).toList(),
                    onChanged: (livello) {
                      if (livello != null) {
                        setState(() {
                          _livelloSelezionato = livello;
                        });
                      }
                    },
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
              items: CategoriaSport.selezionabili.map((categoria) {
                return DropdownMenuItem(
                  value: categoria,
                  child: Text(categoria.nome),
                );
              }).toList(),
              onChanged: (categoria) {
                if (categoria != null) {
                  setState(() {
                    _categoriaSelezionata = categoria;
                  });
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
