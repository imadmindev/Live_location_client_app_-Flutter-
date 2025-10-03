import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Logger logger = Logger();
  late IO.Socket socket;

  static final GlobalKey<FormState> globalKey = GlobalKey<FormState>();

  getCurrentLocationApp() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (serviceEnabled == false) {
      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      logger.d('Please turn on Location permission');
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        logger.d('Denied');
      }

      logger.d(permission);
    }
    if (permission == LocationPermission.whileInUse) {
      Position position = await Geolocator.getCurrentPosition();
      // logger.d("${position.altitude}");
      // logger.d("${position.longitude}");

      // positionStream =
      //     Geolocator.getPositionStream().listen((Position? position) {
      //   logger.d("${position!.altitude}");
      //   logger.d("${position.longitude}");
      //   var coords = {"lat": position.altitude, "lng": position.longitude};
      //   socket.emit('position-change', jsonEncode(coords));
      // });

      var coords = {"lat": position.latitude, "lng": position.longitude};

      logger.d("lat: ${position.latitude}, lng: ${position.longitude}}");
      socket.emit('position-change', jsonEncode(coords));
    }
  }

  @override
  void initState() {
    super.initState();

    initSocket();
  }

  Future<void> initSocket() async {
    try {
      socket = IO.io("http://[your_IPv4_address]:3700/", <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
      });

      socket.connect();

      socket.onConnect((data) => {logger.d("connect: ${socket.id}")});
    } catch (error) {
      throw ();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Form(
              key: globalKey,
              child: Column(
                children: [
                  const SizedBox(height: 8.0),
                  ElevatedButton.icon(
                    onPressed: () async {
                      getCurrentLocationApp();
                    },
                    icon: const Icon(Icons.location_pin),
                    label: const Text("Send My Location to the Driver"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    socket.disconnect();
    super.dispose();
  }
}
