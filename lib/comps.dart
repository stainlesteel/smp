import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:gap/gap.dart';
import 'dart:io';
import 'package:metadata_god/metadata_god.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';

class PositionData {
  final Duration position;
  final Duration buffered;
  final Duration total;

  PositionData(
    this.position,
    this.buffered,
    this.total,
  );
}

class AudioManager with ChangeNotifier {
  final player = AudioPlayer();
  late bool isPaused = player.playing; // track if player is paused
  LoopMode lmode = LoopMode.off;
  IconData loopIcon = Icons.loop;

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
    isPaused == false;
    notifyListeners();
  }

  Future<void> Playback() async {
    print('the bool is $isPaused');

    if (isPaused == true) {
      isPaused = false;
      await player.play();
      notifyListeners();
    } else if (isPaused == false) {
      isPaused = true;
      await player.pause();
      notifyListeners();
    }

    print('bool has changed to $isPaused');
  }

  Future<void> Seek(int number) async {
    await player.seek(Duration(seconds: number));
  }

  Future<void> Vseek(Duration? dur) async {
    await player.seek(dur);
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

  Future<void> Loop() async {
    if (lmode == LoopMode.off) {
      lmode = LoopMode.one;
      loopIcon = Icons.repeat_one;
      await player.setLoopMode(LoopMode.one);
    } else if (lmode == LoopMode.one) {
      lmode = LoopMode.all;
      loopIcon = Icons.loop;
      await player.setLoopMode(LoopMode.all);
    } else if (lmode == LoopMode.all) {
      lmode = LoopMode.off;
      loopIcon = Icons.loop;
      await player.setLoopMode(LoopMode.off);
    }
    notifyListeners();
    print('loopmode changed to $lmode');
  }

  Stream<PositionData> get extraStream => Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
    player.positionStream,
    player.bufferedPositionStream,
    player.durationStream,
    (position, buffered, duration) => PositionData(
      position,
      buffered,
      duration ?? Duration.zero,
    ),
  );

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

Widget time_stream(context) {
  return StreamBuilder(
    stream: Stream.periodic(const Duration(seconds: 1)),
    builder: (context, snapshot) {
      DateTime bussin = DateTime.now();
      return Text('${bussin.hour - 12}:${bussin.minute}');
    }
  );
}

Widget AvAlert(String title, String cons, List<Widget> mustard) {
  Widget alert = AlertDialog(
    title: Text(title),
    content: Text(cons),
    actions: mustard,
  );

  return alert;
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
void showSheet({required BuildContext context, required List<Widget> children}) {
    showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      final double sheetWidth = MediaQuery.of(context).size.width * 0.7;
      return Container(
          padding: EdgeInsets.all(5.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onPrimary,
            borderRadius: BorderRadius.all(
              Radius.circular(20),
            ),
          ),
          width: sheetWidth,
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,        
            ) 
        );
    },
    );
}
