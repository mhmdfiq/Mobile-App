import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'live_condition_page.dart';
import 'live_home_page.dart';
import 'live_warning_page.dart';
import 'splash_screen.dart';

void main() => runApp(const AquaPredictApp());

class AquaPredictApp extends StatelessWidget {
  const AquaPredictApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AquaPredict',
        debugShowCheckedModeBanner: false,
        theme: buildAquaTheme(),
        home: AquaSplashScreen(
          destinationBuilder: (_) => const MainShell(),
        ),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final List<Widget?> _pages = List<Widget?>.filled(4, null);

  @override
  void initState() {
    super.initState();
    _pages[0] = const LiveHomePage();
  }

  Widget _pageFor(int index) => switch (index) {
        0 => const LiveHomePage(),
        1 => const LiveWarningsPage(),
        2 => const LiveConditionsPage(),
        _ => const SafetyMapPage(),
      };

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
      _pages[index] ??= _pageFor(index);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('AquaPredict')),
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages
              .map((page) => page ?? const SizedBox.shrink())
              .toList(growable: false),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectPage,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.warning_amber_outlined),
              selectedIcon: Icon(Icons.warning_amber_rounded),
              label: 'Warnings',
            ),
            NavigationDestination(
              icon: Icon(Icons.water_drop_outlined),
              selectedIcon: Icon(Icons.water_drop_rounded),
              label: 'Conditions',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map_rounded),
              label: 'Map',
            ),
          ],
        ),
      );
}

class SafetyMapPage extends StatefulWidget {
  const SafetyMapPage({super.key});

  @override
  State<SafetyMapPage> createState() => _SafetyMapPageState();
}

class _SafetyMapPageState extends State<SafetyMapPage> {
  static const LatLng _site = LatLng(3.2976, 101.6238);
  GoogleMapController? _controller;

  void _centerOnSite() {
    _controller?.animateCamera(
      CameraUpdate.newCameraPosition(
        const CameraPosition(target: _site, zoom: 15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        children: [
          Container(
            height: 390,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              border: Border.all(color: aquaLine),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: const CameraPosition(
                    target: _site,
                    zoom: 14,
                  ),
                  markers: {
                    const Marker(
                      markerId: MarkerId('monitoring-site'),
                      position: _site,
                      infoWindow: InfoWindow(title: 'Taman Rimba Templer'),
                    ),
                  },
                  mapToolbarEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onMapCreated: (controller) => _controller = controller,
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: const [
                        BoxShadow(color: Color(0x22000000), blurRadius: 5),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on, color: aquaBlue, size: 16),
                        SizedBox(width: 5),
                        Text(
                          'Taman Rimba Templer',
                          style: TextStyle(
                            color: aquaInk,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 58,
                  child: FloatingActionButton.small(
                    heroTag: 'center-on-monitoring-site',
                    backgroundColor: Colors.white,
                    foregroundColor: aquaBlue,
                    elevation: 2,
                    onPressed: _centerOnSite,
                    child: const Icon(Icons.my_location),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .96),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Taman Rimba Templer · Monitoring site',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: aquaInk,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Map centered on the monitoring site · Map data © Google',
            textAlign: TextAlign.center,
            style: TextStyle(color: aquaMuted, fontSize: 10),
          ),
        ],
      );
}
