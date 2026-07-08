import 'dart:developer';
import 'dart:io';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_win/video_player_win.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  await WindowManager.instance.ensureInitialized();
  await WindowManager.instance.setFullScreen(true);

  await SoLoud.instance.init();
  final bgAudio = await SoLoud.instance.loadAsset("assets/audio.mp3");

  runApp(MyApp(bgAudio));
}

class MyApp extends StatefulWidget {
  MyApp(this.audio, {super.key});

  AudioSource audio;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late VideoPlayerController controller;
  late VideoPlayerController controller2;
  bool isFinished = false;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.asset("assets/test.mp4")
      ..initialize().then((value) {
        if (!controller.value.isInitialized) {
          log("video file load failed");
          return;
        }
        controller.play();
        setState(() {});
      }).catchError((e) {
      log("controller.initialize() error occurs: $e");
    });
    controller.addListener(video1Listener);
    controller2 = VideoPlayerController.asset("assets/test2.mp4")
      ..initialize();
    setState(() {});
  }

  Future video1Listener() async {
    if (controller.value.isCompleted && !isFinished) {
      await SoLoud.instance.play(widget.audio, looping: true);
      setState(() {
        isFinished = true;
        controller2.setLooping(true);
        controller2.setVolume(0);
        controller2.play();
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    controller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget player = Container(
      color: Colors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: isFinished ? controller2.value.aspectRatio : controller.value.aspectRatio,
          child: VideoPlayer(isFinished ? controller2 : controller),
        ),
      ),
    );

    return MaterialApp(
      home: Scaffold(
        body: player,
      ),
    );
  }
}