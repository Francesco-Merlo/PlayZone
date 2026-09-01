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

    if (!_dataOraSelezionata!.isAfter(DateTime.now())) {
      _mostraMessaggio(l10n.eventDateMustBeFuture, Colors.orange);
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
        orario: _orarioCtrl.text,
        dataOra: _dataOraSelezionata,
        descrizione: _descCtrl.text.trim(),
        luogo: _luogoCtrl.text.trim(),
        categoria: _categoriaSelezionata,
        coordinate: coordinateFinali,
        livello: _livelloSelezionato,
        partecipantiMancanti: partecipantiMancanti,
        postiTotali: partecipantiMancanti,
        partecipantiIds: const [],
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

    final dataOra = DateTime(
      data.year,
      data.month,
      data.day,
      ora.hour,
      ora.minute,
    );

    if (!dataOra.isAfter(DateTime.now())) {
      _mostraMessaggio(context.l10n.eventDateMustBeFuture, Colors.orange);
      return;
    }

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
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _titoloCtrl,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(labelText: l10n.eventTitleLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _luogoCtrl,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(labelText: l10n.eventPlaceLabel),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: l10n.eventDescriptionLabel,
                ),
              ),
              const SizedBox(height: 12),

              // I campi sono disposti verticalmente per evitare
              // l'errore RenderIntrinsicWidth di AlertDialog sul Web.
              DropdownButtonFormField<LivelloEvento>(
                initialValue: _livelloSelezionato,
                isExpanded: true,
                dropdownColor: Colors.black,
                decoration: InputDecoration(labelText: l10n.levelLabel),
                style: const TextStyle(color: Colors.white),
                items: LivelloEvento.values.map((livello) {
                  return DropdownMenuItem(
                    value: livello,
                    child: Text(livello.etichetta(l10n)),
                  );
                }).toList(),
                onChanged: _isLoading
                    ? null
                    : (livello) {
                        if (livello != null) {
                          setState(() {
                            _livelloSelezionato = livello;
                          });
                        }
                      },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _mancantiCtrl,
                enabled: !_isLoading,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: l10n.missingPlayersLabel,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _contattoCtrl,
                enabled: !_isLoading,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(labelText: l10n.contactLabel),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<CategoriaSport>(
                initialValue: _categoriaSelezionata,
                isExpanded: true,
                dropdownColor: Colors.black,
                decoration: InputDecoration(labelText: l10n.categoryLabel),
                style: const TextStyle(color: Colors.white),
                items: CategoriaSport.selezionabili.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria.etichetta(l10n)),
                  );
                }).toList(),
                onChanged: _isLoading
                    ? null
                    : (categoria) {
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
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(
            l10n.cancelAction,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _pubblica,
          child: _isLoading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(l10n.publishNow),
        ),
      ],
    );
  }
}
