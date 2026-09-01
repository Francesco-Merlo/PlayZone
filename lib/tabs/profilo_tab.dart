import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/localization_extensions.dart';
import '../models/sport_event.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/dettaglio_evento.dart';

class ProfiloTab extends ConsumerStatefulWidget {
  final User? user;
  final VoidCallback onLogout;
  final bool isActive;

  const ProfiloTab({
    super.key,
    required this.user,
    required this.onLogout,
    required this.isActive,
  });

  @override
  ConsumerState<ProfiloTab> createState() => _ProfiloTabState();
}

class _ProfiloTabState extends ConsumerState<ProfiloTab> {
  bool _caricamentoFoto = false;

  void _mostraSceltaFoto() {
    final l10n = context.l10n;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.changeProfilePhoto,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: AppTheme.primaryColor,
              ),
              title: Text(
                l10n.takePhoto,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _caricaFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppTheme.primaryColor,
              ),
              title: Text(
                l10n.chooseFromGallery,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _caricaFoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _caricaFoto(ImageSource sorgente) async {
    final user = widget.user;
    if (_caricamentoFoto || user == null) {
      return;
    }

    final l10n = context.l10n;
    final picker = ImagePicker();
    final storageService = ref.read(storageServiceProvider);
    final userService = ref.read(userServiceProvider);
    setState(() => _caricamentoFoto = true);

    try {
      final image = await picker.pickImage(source: sorgente, imageQuality: 50);
      if (image == null || !mounted) {
        return;
      }

      // Carico prima l'immagine; nel profilo salvo il link restituito dal servizio.
      final bytes = await image.readAsBytes();
      final downloadUrl = await storageService.caricaFotoProfilo(
        user.uid,
        bytes,
        contentType: image.mimeType,
      );

      await userService.aggiornaFotoProfilo(user.uid, downloadUrl);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.photoUpdated),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.photoUploadError),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _caricamentoFoto = false);
      }
    }
  }

  Future<void> _mostraDialogUsername(String nomeAttuale) async {
    final l10n = context.l10n;
    final TextEditingController nomeCtrl = TextEditingController(
      text: nomeAttuale,
    );

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.secondaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: AppTheme.primaryColor),
        ),
        title: Text(
          l10n.editUsername,
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: nomeCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(hintText: l10n.usernameHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancelAction,
              style: const TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nomeCtrl.text.trim().isNotEmpty) {
                await ref
                    .read(userServiceProvider)
                    .aggiornaUsername(widget.user!.uid, nomeCtrl.text.trim());
              }
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );

    nomeCtrl.dispose();
  }

  Future<void> _mostraDialogBio(String bioAttuale) async {
    final l10n = context.l10n;
    final TextEditingController bioCtrl = TextEditingController(
      text: bioAttuale,
    );

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.secondaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: AppTheme.primaryColor),
        ),
        title: Text(l10n.editBio, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: bioCtrl,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(hintText: l10n.bioHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancelAction,
              style: const TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(userServiceProvider)
                  .aggiornaBio(widget.user!.uid, bioCtrl.text.trim());
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );

    bioCtrl.dispose();
  }

  Widget _buildMieiEventi() {
    final eventiAsync = ref.watch(eventiUtenteProvider(widget.user!.uid));
    final l10n = context.l10n;

    return eventiAsync.when(
      loading: () {
        return const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        );
      },
      error: (error, stackTrace) {
        return Center(
          child: Text(
            l10n.eventsLoadingError,
            style: const TextStyle(color: Colors.redAccent),
          ),
        );
      },
      data: (mieiEventi) {
        return _buildListaEventi(
          mieiEventi,
          messaggioVuoto: l10n.noPublishedEvents,
          iconaFinale: Icons.star_rounded,
          coloreIcona: Colors.amber,
        );
      },
    );
  }

  Widget _buildEventiPartecipati() {
    final eventiAsync = ref.watch(eventiPartecipatiProvider(widget.user!.uid));
    final l10n = context.l10n;

    return eventiAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      ),
      error: (error, stackTrace) => Center(
        child: Text(
          l10n.eventsLoadingError,
          style: const TextStyle(color: Colors.redAccent),
        ),
      ),
      data: (eventi) => _buildListaEventi(
        eventi,
        messaggioVuoto: l10n.noJoinedEvents,
        iconaFinale: Icons.check_circle_rounded,
        coloreIcona: Colors.greenAccent,
      ),
    );
  }

  Widget _buildListaEventi(
    List<Evento> eventi, {
    required String messaggioVuoto,
    required IconData iconaFinale,
    required Color coloreIcona,
  }) {
    if (eventi.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            messaggioVuoto,
            style: const TextStyle(
              color: Colors.white54,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: eventi.length,
      itemBuilder: (context, index) {
        final evento = eventi[index];

        return Card(
          color: Colors.white.withValues(alpha: 0.05),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: AppTheme.primaryColor, width: 1),
          ),
          child: ListTile(
            onTap: () => _apriDettaglioEvento(evento),
            leading: CircleAvatar(
              backgroundColor: evento.categoria.colore.withValues(alpha: 0.2),
              child: Icon(
                evento.categoria.icona,
                color: evento.categoria.colore,
              ),
            ),
            title: Text(
              evento.titolo,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${evento.orarioLocalizzato(context)}\n'
              '${context.l10n.missingPlayers(evento.partecipantiMancanti)}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            trailing: Icon(iconaFinale, color: coloreIcona, size: 24),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  void _apriDettaglioEvento(Evento evento) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.secondaryColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) =>
          DettaglioEventoBottomSheet(evento: evento, user: widget.user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (widget.user == null) {
      return Center(child: Text(l10n.userNotFound));
    }

    // IndexedStack conserva la scheda, ma i listener partono solo quando serve.
    if (!widget.isActive) {
      return const SizedBox.shrink();
    }

    final profiloAsync = ref.watch(profiloUtenteProvider(widget.user!.uid));

    return profiloAsync.when(
      loading: () {
        return const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        );
      },
      error: (error, stackTrace) {
        return Center(
          child: Text(
            l10n.profileLoadingError,
            style: const TextStyle(color: Colors.redAccent),
          ),
        );
      },
      data: (profilo) {
        if (profilo == null) {
          return Center(
            child: Text(
              l10n.profileUnavailable,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }

        final username = profilo.username;
        final bioSalvata = profilo.bio.trim();
        // I vecchi profili contengono la frase italiana nel database: la
        // riconosciamo e mostriamo la versione tradotta senza migrazioni.
        final usaBioPredefinita =
            bioSalvata.isEmpty || bioSalvata == 'Appassionato di sport!';
        final bio = usaBioPredefinita ? l10n.defaultProfileBio : profilo.bio;
        final hasFotoProfilo = profilo.fotoProfilo.trim().isNotEmpty;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: AppTheme.secondaryColor,
                      backgroundImage: hasFotoProfilo
                          ? NetworkImage(profilo.fotoProfilo)
                          : null,
                      child: _caricamentoFoto
                          ? const CircularProgressIndicator(color: Colors.white)
                          : !hasFotoProfilo
                          ? Text(
                              username.isNotEmpty
                                  ? username[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 50,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryColor,
                    child: IconButton(
                      tooltip: l10n.changePhotoTooltip,
                      icon: const Icon(Icons.camera_alt, color: Colors.white),
                      onPressed: _mostraSceltaFoto,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.editUsernameTooltip,
                    icon: const Icon(
                      Icons.edit,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                    onPressed: () => _mostraDialogUsername(username),
                  ),
                ],
              ),
              Text(
                profilo.email,
                style: const TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 25),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: InkWell(
                  onTap: () =>
                      _mostraDialogBio(usaBioPredefinita ? '' : profilo.bio),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.format_quote,
                          color: AppTheme.primaryColor,
                        ),
                        Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l10n.tapToEdit,
                          style: const TextStyle(
                            color: Colors.white30,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.myAnnouncements,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              _buildMieiEventi(),

              const SizedBox(height: 40),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.myParticipations,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              _buildEventiPartecipati(),

              const SizedBox(height: 40),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onLogout,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: Text(
                      l10n.logoutAction,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }
}
