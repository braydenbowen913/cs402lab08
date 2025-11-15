//****************************************************************************
// main.dart - Main entry point for Lab 8
//
// Boise State University CS 402
// Dr. Henderson
// Lab 8
//
// Initializes the list of available cameras, then sets a material app with two routes defined:
// '/songs' - display a list of songs in the db
// '/artists' - display a list of artists in the db
//----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import 'pages/camera_page.dart';
import 'pages/location_page.dart';

// A list of the available cameras on the device.
late final List<CameraDescription> _cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //**************************************************************************************************
  // Obtain a list of the available cameras on the device.
  //--------------------------------------------------------------------------------------------------
  _cameras = await availableCameras();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
        title: 'Lab 8',
        theme: ThemeData.dark(),
        home: MainScaffold(title: 'PictureThis', child: PictureThis()),
        // TODO: Add routes to the camera and location pages (wrap with MainScaffold)
        // Note the camera page will need the camera parameter - use _cameras.first
        routes: {
          '/camera': (context) => MainScaffold(
                title: 'Camera',
                child: CameraPage(camera: _cameras.first),
              ),
          '/location': (context) => MainScaffold(
                title: 'Location',
                child: LocationPage(),
              ),
        }
    );
  }
}

class PictureThis extends StatelessWidget {
  const PictureThis();

  @override
  Widget build(BuildContext context) {
    return Center( child: Wrap( children: [
      Text("")
    ]));
  }
}

//**************************************************************************************************
// MainScaffold is a custom widget to enforce the same scaffold settings for all routes
//--------------------------------------------------------------------------------------------------
class MainScaffold extends StatelessWidget {

  final Widget child;
  final String title;

  MainScaffold({super.key, required this.child, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(title),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.home),
              onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
            ),
          ]
      ),
      body: child,
      // TODO: Add a bottom nav bar with two items: a camera item,  and a location item
      // Use Icons.camera and Icons.location_data for the icons
      // set the onTap property to a lambda that navigates to the respective page
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.camera),
            label: 'Camera',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Location',
          ),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushReplacementNamed('/camera');
          } else if (index == 1) {
            Navigator.of(context).pushReplacementNamed('/location');
          }
        },
      ),
    );
  }
}
