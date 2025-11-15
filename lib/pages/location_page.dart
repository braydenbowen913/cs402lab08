//****************************************************************************
// location_page.dart - location page implementation
//
// Boise State University CS 402
// Dr. Henderson
// Lab 8
//
// Calls location services to get the current longitude and latitude, and
// then calls a reverse-geo lookup service to get the nearest address
//----------------------------------------------------------------------------
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;

// TODO: Create a typedef called LocationResponse for a record with three fields:
//   - a boolean for location services enabled
//   - a boolean for location permissions granted
//   - a map from strings to dynamic data
typedef LocationResponse = (bool enabled, bool hasPermission, Map<String, dynamic>? data);

// TODO: Create a constant called locationUnavailable which is an instance of LocationResponse
//  with all fields false/null
const locationUnavailable = (false, false, null);

//**************************************************************************************************
// Function to get current location
//--------------------------------------------------------------------------------------------------
Future<LocationResponse> getLocation() async {

  // TODO: Remove this line once you implement this function.
  //return (false, false, null);

  // TODO: Create a new instance of a Location object
  final location = Location();

  // TODO: Use the Location::serviceEnabled() method to check if location services are enabled.
  // If not, use the Location::requestService() method to request them
  // If they are still not enabled after requesting them, return a record with all fields false or null
  bool serviceEnabled = await location.serviceEnabled();
  if (!serviceEnabled) {
    serviceEnabled = await location.requestService();
    if (!serviceEnabled) {
      return (false, false, null);
    }
  }

  // TODO: Use the Location::hasPermission() method to check if permission is denied (PermissionStatus.denied).
  // If not, use the Location::requestPermission() method to request permission
  // If is still denied after requesting them, return a record with enabled = true, and all other fields false or null
  PermissionStatus permissionGranted = await location.hasPermission();
  if (permissionGranted == PermissionStatus.denied) {
    permissionGranted = await location.requestPermission();
    if (permissionGranted == PermissionStatus.denied) {
      return (true, false, null);
    }
  }

  // TODO: Use the Location::getLocation() method to get the current location.
  final locData = await location.getLocation();

  // TODO: Use the Nominatim API to get data about the current location. The URL should take the form:
  // https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$latitude&lon=$longitude"
  // Where latitude and longitude are the values returned from Location::getLocation
  // You must set the "User-Agent" property in the request or nominatum will reject it
  // The response.body of the API will contain a json string that needs to be decoded and cast as a Map
  final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${locData.latitude}&lon=${locData.longitude}');
  final response = await http.get(url, headers: {
    'User-Agent': 'CS402Lab8/1.0 (https://github.com/braydenbowen913/lab8)'
  });

  // TODO: Return a record with enabled=true, hasPermission=true, and data set to the decoded json string from the API
  final data = json.decode(response.body) as Map<String, dynamic>;
  return (true, true, data);
}

class LocationPage extends StatefulWidget {
  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  Future _future = getLocation();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: FutureBuilder(
          future: _future,
          builder: (context, snapshot) {

            // TODO: If the snapshot.connectionState is not ConnectionState.done return a progress indicator.
            //  or snapshot.hasData is false
            if (snapshot.connectionState != ConnectionState.done) return CircularProgressIndicator();
            if (!snapshot.hasData) return Text("Error: No data available");

            // TODO: If snapshot.hasData is false return an appropriate error message
            final (enabled, hasPermission, data) = snapshot.data as LocationResponse;

            // TODO: Unpack the snapshot.data, which contains the record returned from getLocation(), into appropriate vars
            // If location services are not enabled, return a Text widget asking the user to turn them on
            // If location permission has not be granted, return a Text widget asking the user to grant permissions
            // Otherwise, return a Text widget with the [display_name] field from the Map returned by the API
            if (!enabled) {
              return Text("Please enable location services.");
            }
            if (!hasPermission) {
              return Text("Please grant location permissions.");
            }
            return Text("Location: ${data?['display_name']}");
          }
        ),
      )
    );
  }
}