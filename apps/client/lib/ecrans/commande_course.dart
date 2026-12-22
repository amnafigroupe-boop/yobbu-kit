import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:yobbu_core/yobbu_core.dart';
import 'package:yobbu_i18n/yobbu_i18n.dart';
import 'package:yobbu_ui/yobbu_ui.dart';
import '../main.dart';
import 'suivi_course.dart';

/// Commander une moto sans rien taper (EF-ACC-03) :
/// départ = position GPS ; arrivée = un lieu favori (icône) ou un point touché sur la carte.
/// Le prix s'affiche en gros chiffres et la voix l'annonce (EF-ACC-08).
class EcranCommandeCourse extends StatefulWidget {
  const EcranCommandeCourse({super.key});

  @override
  State<EcranCommandeCourse> createState() => _EcranCommandeCourseState();
}

class _EcranCommandeCourseState extends State<EcranCommandeCourse> {
  final _courses = CourseService();
  LatLng? _depart;
  LatLng? _arrivee;
  int? _prix;
  bool _occupe = false;
  List<Lieu> _lieux = const [];

  @override
  void initState() {
    super.initState();
    _localiser();
    _courses.mesLieux().then((l) => setState(() => _lieux = l)).catchError((_) {});
    WidgetsBinding.instance.addPostFrameCallback((_) => session.consigneAuto(Consigne.choisirDestination));
  }

  Future<void> _localiser() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;
    final p = await Geolocator.getCurrentPosition();
    setState(() => _depart = LatLng(p.latitude, p.longitude));
  }

  Future<void> _choisirArrivee(LatLng point) async {
    if (_depart == null) return;
    setState(() {
      _arrivee = point;
      _prix = null;
      _occupe = true;
    });
    try {
      final prix = await _courses.estimer(
          depLon: _depart!.longitude, depLat: _depart!.latitude, arrLon: point.longitude, arrLat: point.latitude);
      setState(() => _prix = prix);
      if (session.guidageVocal) {
        await session.voix.consigne(Consigne.confirmerPrix);
      }
      session.voix.montant(prix); // le prix est toujours annoncé, même en mode lecture
    } catch (_) {
      setState(() => _arrivee = null);
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _commander() async {
    setState(() => _occupe = true);
    try {
      final id = await _courses.commander(
          depLon: _depart!.longitude, depLat: _depart!.latitude, arrLon: _arrivee!.longitude, arrLat: _arrivee!.latitude);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => EcranSuiviCourse(courseId: id)));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Icon(Icons.two_wheeler_rounded, size: 36), actions: [
        BoutonHautParleur(
          onTap: () => session.voix.consigne(_prix == null ? Consigne.choisirDestination : Consigne.confirmerPrix),
        ),
      ]),
      body: Column(children: [
        // Lieux favoris : une rangée de grosses pastilles reconnaissables à leur icône
        if (_lieux.isNotEmpty)
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: [
                for (final l in _lieux)
                  PastilleLieu(
                    icone: l.icone,
                    libelle: l.libelle,
                    onTap: () => _choisirArrivee(LatLng(l.lat, l.lon)),
                  ),
              ],
            ),
          ),
        Expanded(
          child: _depart == null
              ? const Center(child: CircularProgressIndicator())
              : FlutterMap(
                  options: MapOptions(
                    initialCenter: _depart!,
                    initialZoom: 15,
                    onTap: (_, point) => _choisirArrivee(point),
                  ),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'sn.yobbu.client'),
                    MarkerLayer(markers: [
                      Marker(point: _depart!, width: 56, height: 56, child: const Icon(Icons.person_pin_circle, size: 56, color: Couleurs.indigo)),
                      if (_arrivee != null)
                        Marker(point: _arrivee!, width: 56, height: 56, child: const Icon(Icons.flag_circle, size: 56, color: Couleurs.ocre)),
                    ]),
                  ],
                ),
        ),
        if (_occupe) const LinearProgressIndicator(),
        if (_prix != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: MontantAffiche(fcfa: _prix!, onEcouter: () => session.voix.montant(_prix!)),
          ),
          BarreValiderAnnuler(
            libelleValider: session.t('confirmer'),
            libelleAnnuler: session.t('annuler'),
            onValider: _occupe ? null : _commander,
            onAnnuler: () => setState(() {
              _arrivee = null;
              _prix = null;
            }),
          ),
        ],
      ]),
    );
  }
}
