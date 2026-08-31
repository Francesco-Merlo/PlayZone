import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:latlong2/latlong.dart';

import '../l10n/localization_extensions.dart';
import '../models/event_level.dart';
import '../models/sport_category.dart';
import '../models/sport_event.dart';
import '../providers/app_provider.dart';
import '../providers/data_providers.dart';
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
  LivelloEvento _livelloSelezionato = LivelloEvento.amatoriale;
  DateTime? _dataOraSelezionata;
  bool _isLoading = false;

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

  void _mostraMessaggio(String testo, Color colore) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(testo), backgroundColor: colore));
  }

  // Controllo i campi, ricavo la posizione e salvo l'annuncio.
  Future<void> _pubblica() async {
    final l10n = context.l10n;
    final partecipantiMancanti = int.tryParse(_mancantiCtrl.text.trim());

    if (_titoloCtrl.text.trim().isEmpty ||
        _contattoCtrl.text.trim().isEmpty ||
        _luogoCtrl.text.trim().isEmpty ||
        _dataOraSelezionata == null ||
        partecipantiMancanti == null ||
        partecipantiMancanti <= 0) {
      _mostraMessaggio(l10n.requiredEventFields, Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      late final LatLng coordinateFinali;

      try {
        final locations = await geocoding.locationFromAddress(
          _luogoCtrl.text.trim(),
        );

        coordinateFinali = LatLng(
          locations.first.latitude,
          locations.first.longitude,
        );
      } catch (_) {
        if (!mounted) {
          return;
        }

        // Se l'indirizzo non viene riconosciuto usiamo la posizione corrente
        // come riferimento, senza bloccare la pubblicazione dell'annuncio.
        final posizioneAttuale = ref.read(appProvider).posizioneAttuale;

        coordinateFinali = posizioneAttuale != null
            ? LatLng(
                posizioneAttuale.latitude + 0.003,
                posizioneAttuale.longitude + 0.003,
              )
            : const LatLng(39.3, 16.2);

        _mostraMessaggio(l10n.addressNotFound, Colors.orange);
      }

      final nuovoEvento = Evento(
        id: '',
        titolo: _titoloCtrl.text.trim(),
        // Manteniamo anche il testo per le versioni precedenti dell'app.
        orario: _orarioCtrl.text,
        dataOra: _dataOraSelezionata,
        descrizione: _descCtrl.text.trim(),
        luogo: _luogoCtrl.text.trim(),
        categoria: _categoriaSelezionata,
        coordinate: coordinateFinali,
        livello: _livelloSelezionato,
        partecipantiMancanti: partecipantiMancanti,
        contatto: _contattoCtrl.text.trim(),
        creatoreId: widget.user?.uid ?? 'anonymous',
      );

      await ref.read(eventServiceProvider).creaEvento(nuovoEvento);

      if (!mounted) {
        return;
      }

      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.eventPublished),
          backgroundColor: Colors.green,
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
        _mostraMessaggio(l10n.eventCreationError, Colors.redAccent);
      }
    }
  }

  Future<void> _selezionaDataEOra() async {
    final adesso = DateTime.now();
    final data = await showDatePicker(
      context: context,
      initialDate: _dataOraSelezionata ?? adesso,
      firstDate: adesso,
      lastDate: DateTime(adesso.year + 5),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (data == null || !mounted) {
      return;
    }

    final ora = await showTimePicker(
      context: context,
      initialTime: _dataOraSelezionata == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(_dataOraSelezionata!),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (ora == null || !mounted) {
      return;
    }

    // Salvo la nuova scelta solo dopo la conferma di data e ora.
    final dataOra = DateTime(
      data.year,
      data.month,
      data.day,
      ora.hour,
      ora.minute,
    );

    setState(() {
      _dataOraSelezionata = dataOra;
      _orarioCtrl.text = formattaDataOra(context, dataOra);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      backgroundColor: AppTheme.secondaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.primaryColor, width: 1),
      ),
      title: Text(
        l10n.newEvent,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titoloCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: l10n.eventTitleLabel),
            ),
            TextField(
              controller: _luogoCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: l10n.eventPlaceLabel),
            ),
            TextField(
              controller: _orarioCtrl,
              readOnly: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: l10n.eventDateTimeLabel,
                prefixIcon: const Icon(
                  Icons.calendar_month,
                  color: AppTheme.primaryColor,
                ),
              ),
              onTap: _selezionaDataEOra,
            ),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: l10n.eventDescriptionLabel,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<LivelloEvento>(
                    dropdownColor: Colors.black,
                    initialValue: _livelloSelezionato,
                    decoration: InputDecoration(labelText: l10n.levelLabel),
                    style: const TextStyle(color: Colors.white),
                    items: LivelloEvento.values.map((livello) {
                      return DropdownMenuItem(
                        value: livello,
                        child: Text(livello.etichetta(l10n)),
                      );
                    }).toList(),
                    onChanged: (livello) {
                      if (livello != null) {
                        setState(() => _livelloSelezionato = livello);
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
                    decoration: InputDecoration(
                      labelText: l10n.missingPlayersLabel,
                    ),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _contattoCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: l10n.contactLabel),
            ),
            DropdownButtonFormField<CategoriaSport>(
              dropdownColor: Colors.black,
              initialValue: _categoriaSelezionata,
              decoration: InputDecoration(labelText: l10n.categoryLabel),
              style: const TextStyle(color: Colors.white),
              items: CategoriaSport.selezionabili.map((categoria) {
                return DropdownMenuItem(
                  value: categoria,
                  child: Text(categoria.etichetta(l10n)),
                );
              }).toList(),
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
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(
            l10n.cancelAction,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        _isLoading
            ? const CircularProgressIndicator(color: AppTheme.primaryColor)
            : ElevatedButton(
                onPressed: _pubblica,
                child: Text(l10n.publishNow),
              ),
      ],
    );
  }
}
