import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:io';

class AudioManager with ChangeNotifier {
  final player = AudioPlayer();
  bool isPlaying = true;

  Future<void> setPath(String path, int index) async {
    if (index == 0) {
      await player.setUrl(path);
    } else if (index == 1) {
      final file = File(path);
      await player.setAudioSource(AudioSource.file(file.path));
    }
  }

  Future<void> Play() async {
    await player.play();
    isPlaying = true;
    notifyListeners();
  }

  Future<void> Pause() async {
    await player.pause();
    isPlaying = false;
    notifyListeners();
  }

  Future<void> Seek(int number) async {
    await player.seek(Duration(seconds: number));
  }

  Future<void> Speed(double speed) async {
    await player.setSpeed(speed);
  }

  Future<void> Volume(double vol) async {
    await player.setVolume(vol);
  }

  Future<void> Stop() async {
    await player.stop();
  }

}

TextStyle getTextStyling(int index, BuildContext context) {
  if (index == 0) {
    return TextStyle(fontWeight: FontWeight.bold, fontSize: 60);
  } else if (index == 1) {
    return TextStyle(fontWeight: FontWeight.bold, fontSize: 20,);
  } else if (index == 2) {
    return TextStyle(fontWeight: FontWeight.bold, fontSize: 30,);
  } else if (index == 3) {
    return TextStyle(fontSize: 20,);
  } else {
    return TextStyle();
  }
}

Widget Alert(String title, String cons) {
  Widget alert = AlertDialog(
    title: Text(title),
    content: Text(cons),
    actions: [
      TextButton(
        child: Text('Ok'),
        onPressed: () {
         },
      )
    ]
  );

  return alert;
}
