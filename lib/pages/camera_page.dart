//****************************************************************************
// camera_page.dart - camera page implementation
//
// Boise State University CS 402
// Dr. Henderson
// Lab 8
//
// Allows the user to see the camera preview and snap a picture
//----------------------------------------------------------------------------
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPage extends StatefulWidget {

  final CameraDescription camera;

  const CameraPage({super.key, required this.camera});

  @override
  CameraPageState createState() => CameraPageState();
}

class CameraPageState extends State<CameraPage> {

  // TODO: Create local vars to hold the camera controller and a Future void to signal the camera is ready
  // Both will be initialized late
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    // TODO: Set the camera controller to an instance of the CameraController class.
    //  Set the camera ready var to the value returned from the CameraController::initialize() function
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
    );
    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    // TODO: Dispose of the camera controller here using the CamerController::dispose() function
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Return a center widget with the child parameter set to a FutureBuilder<void> with the following properties:
    // future: set this to your camera ready var
    // builder: set to a builder function (taking context and snapshot) that does the following:
    //    if the snapshot.connectionState is not ConnectionState.done, then return a progress indicator
    //    else show the camera preview by calling CameraPreview and passing it the camera controller
    //         show a button that takes a picture when pressed and navigates to DisplayPictureScreen (below)
    //            to take a picture use your camera controller's takePicture() function which returns a file path
    //            of the new picture.
    //            Use a try/catch when taking a picture in case any errors occur
    //            You will need to await CameraController.pauseReview() before displaying the picture and
    //            use CameraController.resumeReview() when the user dismisses the picture display (using the back button)
    return Center(
      child: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const CircularProgressIndicator();
          } else {
            return Column(
              children: [
                Expanded(
                  child: CameraPreview(_controller),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await _initializeControllerFuture;
                      final image = await _controller.takePicture();
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => DisplayPictureScreen(imagePath: image.path),
                        ),
                      );
                    } catch (e) {
                      print(e);
                    }
                  },
                  child: const Text('Take Picture'),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

// A widget that displays the picture taken by the user.
class DisplayPictureScreen extends StatelessWidget {
  // TODO: Implement the class so that it takes a string representing the image path.
  //   The build function should use a scaffold where the body is set to
  //   an Image from the file (hint: use the Image.file factory and pass it
  //   an instance of the File class using the image path.
  final String imagePath;
  const DisplayPictureScreen({super.key, required this.imagePath});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Photo')),
      body: Image.file(File(imagePath
      )),
    );
  }
}