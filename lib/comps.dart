import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:gap/gap.dart';
import 'dart:io';
import 'package:metadata_god/metadata_god.dart';
import 'dart:typed_data';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'pages.dart';
import 'dart:async';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  int songIndex = 0;
  dynamic metadataMap = {};
  bool isDataAvailable = false;

  Future<void> setPath(String path, int index) async {
    if (index == 0) {
      await player.setUrl(path);
    } else if (index == 1) {
      final file = File(path);
      await player.setAudioSource(AudioSource.file(file.path));
    }
  }

  Future<void> setPlaylist(List<File> pathsList) async {
    dynamic audiosource = ConcatenatingAudioSource(
      children: [
        for (var file in pathsList) 
          AudioSource.file(file.path)
      ],
    );

    await player.setAudioSource(
      audiosource,
      initialIndex: songIndex,
      initialPosition: Duration.zero,
    );
  }

  Future<void> buildMetadata(List<File> list) async {
    int _tmpInt = songIndex;
    
    for (var file in list) {
      Metadata? _meta = await MetadataGod.readMetadata(file: file.path);
      metadataMap[_tmpInt] = {'title': _meta.title ?? file.uri.pathSegments.last, 
                              'artist': _meta?.artist,
                              'album': _meta?.album,
                              'genre': _meta?.genre,
                              'year': _meta?.year,
                              'image': _meta?.picture?.data,};
      print('z title: ${metadataMap[0]?['title']}');
      _tmpInt++;
    }

    isDataAvailable = true;
    notifyListeners();
  }

  Future<void> Play() async {
    await player.play();
    isPaused = false;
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

  Future<void> SeektoTrack(int index) async {
    await player.seek(Duration.zero, index: index);
    songIndex = index;
    notifyListeners();
  }

  Future<void> Speed(double speed) async {
    await player.setSpeed(speed);
  }

  Future<void> SeekBack() async{
    await player.seekToPrevious();
    if (songIndex == 0) {
      
    } else {
      songIndex -= 1;
    }
    notifyListeners();
  }

  Future<void> SeekNext() async{
    await player.seekToNext();
    int _tmpInt = songIndex + 1;
    print('current int: $songIndex, tmp int: $_tmpInt');
    if (metadataMap[_tmpInt] != null) {
      songIndex += 1;
      print('now current int is: $songIndex');
    } else {

    }
    notifyListeners();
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

class SettingsManager with ChangeNotifier {

  Future<void> writePref(String key, var val) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    if (val is int) {
      await prefs.setInt(key, val);
    } else if (val is bool) {
      await prefs.setBool(key, val);
    } else if (val is double) {
      await prefs.setDouble(key, val);
    } else if (val is String) {
      await prefs.setString(key, val);
    } else if (val is List<String>) {
      await prefs.setStringList(key, val);
    }
  }

  Future<dynamic> getPref(String key, Type val) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    if (val is int) {
      final data = prefs.getInt(key);
    } else if (val is bool) {
      final data = prefs.getBool(key);
    } else if (val is double) {
      final data = prefs.getDouble(key);
    } else if (val is String) {
      final data = prefs.getString(key);
    } else if (val is List<String>) {
      final data = prefs.getStringList(key);
    }
  }

  AdaptiveThemeMode themeMode = AdaptiveThemeMode.system; 
  late int? themeIndex;
  final Map<AdaptiveThemeMode, int?> themeMap = {AdaptiveThemeMode.system: 0,
                                                   AdaptiveThemeMode.light: 1,
                                                   AdaptiveThemeMode.dark: 2};

  final List<AdaptiveThemeMode> themeList = [AdaptiveThemeMode.system, AdaptiveThemeMode.light, AdaptiveThemeMode.dark];

  void updateDefaultTheme(AdaptiveThemeMode? _mode) {
    _mode = themeMode;
    themeIndex = themeMap[_mode];
    notifyListeners();
  }

  void setTheme(dynamic _mode, BuildContext context) {
    if (_mode == 'System') {
      AdaptiveTheme.of(context).setSystem();
      themeIndex = 0;
    } else if (_mode == 'Light') {
      AdaptiveTheme.of(context).setLight();
      themeIndex = 1;
    } else if (_mode == 'Dark') {
      AdaptiveTheme.of(context).setDark();
      themeIndex = 2;
    }
    _mode = themeMode;
    notifyListeners();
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

Widget SettingsCard({required BuildContext context, IconData icon = Icons.question_mark, required void Function()? onTap, String title = '', double vPadding = 5, double hPadding = 8, Widget? trail = null}) {
    return Card(
       child: ListTile(
         contentPadding: EdgeInsets.symmetric(vertical: vPadding, horizontal: hPadding),
         leading: Icon(icon),
         onTap: onTap,
         trailing: trail ?? Text(''),
         title: Text(title, style: getTextStyling(1, context)),
       ),
    );
}

Widget ImageWidget(dynamic content, [int selector = 1, double? siez = 150]) {
  double? size = siez;
  if (selector == 0) {
    return FutureBuilder<Metadata?>(
      future: content,
      builder: (BuildContext context, AsyncSnapshot<Metadata?> snap) {
        if (snap.hasData) {
          if (snap.data?.picture?.data != null) {
            return Image.memory(snap.data!.picture!.data);
          } else {
            Widget img = Icon(Icons.music_note, size: size);
            return Card(child: img);
          }
        } else {
            Widget img = Icon(Icons.music_note, size: size);
            return Card(child: img);
        }
      }
    );
  } else if (selector == 1) {
    try {
      Widget img = Image.memory(content['image']);
      return Card(child: img);
    } catch (e) {
        Widget img = Icon(Icons.music_note, size: size);
        return Card(child: img);
    }
  } else {
    Widget img = Icon(Icons.music_note, size: size);
    return Card(child: img);
  }
}

Widget TitlePart(Future<Metadata?> metafuture) {
  return FutureBuilder<Metadata?>(
            future: metafuture,
            builder: (BuildContext context, AsyncSnapshot<Metadata?> snap) {
              if (snap.hasData || snap.hasError) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text('${snap.data?.title ?? 'Title Unavailable'}', style: getTextStyling(2, context)),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${snap.data?.artist ?? 'Unknown artist'}', style: getTextStyling(3, context)),
                          Text('  |  '),
                          Text('${snap.data?.album ?? 'Unknown album'}', style: getTextStyling(3, context)),
                        ],
                      ),
                    ),
                  ]
                  );
                } else {
                    return const CircularProgressIndicator();
                  }
                }
         ); // since we need metadata data only in this area, the rest of the ui code doesn't need a FutureBuilder
}

Widget playlistTitlePart() {
   return Consumer<AudioManager>(
     builder: (context, ama, child) {
       dynamic base = ama.metadataMap[ama.songIndex];
           return Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: <Widget>[
               Text('${base?['title'] ?? 'Title Unavailable'}', style: getTextStyling(2, context)),
               SingleChildScrollView(
                 scrollDirection: Axis.horizontal,
                 child: Row(
                   mainAxisSize: MainAxisSize.min,
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Text('${base?['artist'] ?? 'Unknown artist'}', style: getTextStyling(3, context)),
                     Text('  |  '),
                     Text('${base?['album'] ?? 'Unknown album'}', style: getTextStyling(3, context)),
                   ],
                 ),
               ),
             ]
           );
       } 
   );
}

Widget ProgBar(dynamic ama) {
  return SizedBox(
            width: 350.0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: StreamBuilder<PositionData>(
                    stream: ama.extraStream,
                    builder: (context, snapshot) {
                      final state = snapshot.data ?? PositionData(Duration.zero, Duration.zero, Duration.zero,);
                      if (snapshot.data == null || snapshot.data!.total == Duration.zero) {
                        return const LinearProgressIndicator(); // Show a loading indicator
                      }
                      return ProgressBar(
                        progress: state.position,
                        buffered: state.buffered,
                        total: state.total,
                        onSeek: (duration) {
                          Provider.of<AudioManager>(context, listen: false).Vseek(duration);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
         );
}

Widget MainButtons(dynamic ama, BuildContext context) {
  return Row(
             mainAxisSize: MainAxisSize.min,
             mainAxisAlignment: MainAxisAlignment.center,
             children: <Widget>[
               IconButton(
                 onPressed: () {
                   Provider.of<AudioManager>(context, listen: false).Vseek(Duration.zero);
                 },
                 icon: Icon(Icons.arrow_left)
               ),
               IconButton(
                 onPressed: () {
                   Provider.of<AudioManager>(context, listen: false).Playback();
                 },
                 icon: Icon(ama.isPaused ? Icons.music_note : Icons.pause),
               ),
               IconButton(
                 onPressed: () {
                   Provider.of<AudioManager>(context, listen: false).Vseek(ama.player.duration);
                 },
                 icon: Icon(Icons.arrow_right),
               ),
             ],
          );
}

Widget PlayListButtons(dynamic ama, BuildContext context) {
  return Row(
             mainAxisSize: MainAxisSize.min,
             mainAxisAlignment: MainAxisAlignment.center,
             children: <Widget>[
               IconButton(
                onPressed: () async {
                  await Provider.of<AudioManager>(context, listen: false).SeekBack();
                },
                icon: Icon(Icons.arrow_back),
               ),
               IconButton(
                 onPressed: () {
                   Provider.of<AudioManager>(context, listen: false).Vseek(Duration.zero);
                 },
                 icon: Icon(Icons.arrow_left)
               ),
               IconButton(
                 onPressed: () {
                   Provider.of<AudioManager>(context, listen: false).Playback();
                 },
                 icon: Icon(ama.isPaused ? Icons.music_note : Icons.pause),
               ),
               IconButton(
                 onPressed: () {
                   Provider.of<AudioManager>(context, listen: false).Vseek(ama.player.duration);
                 },
                 icon: Icon(Icons.arrow_right),
               ),
               IconButton(
                onPressed: () async {
                  await Provider.of<AudioManager>(context, listen: false).SeekNext();
                },
                icon: Icon(Icons.double_arrow),
               ),
             ],
          );
}

Widget speedButton(dynamic ama, BuildContext context) {
   return IconButton(
          onPressed: () {
             double speed = 0;
             showSheet(
               context: context,
               children: <Widget>[
                 Text('Set Audio Speed', style: getTextStyling(2, context)),
                 Gap(10),
                 Text('Numbers below 0.25, above 4, and 0 are not allowed.'),
                 Gap(10),
                 ListTile(
                   title: TextField(
                     decoration: InputDecoration(
                       border: OutlineInputBorder(),
                       hintText: 'Type a number',
                     ),
                     onChanged: (text) {
                         double hundred = double.parse(text);
                         print('speed textbox value is $hundred, speed val is $speed');
                         Provider.of<AudioManager>(context, listen: false).Speed(hundred);
                     },
                   ),
                 ),
                 FilledButton.tonal(
                   onPressed: () {
                     Provider.of<AudioManager>(context, listen: false).Speed(1);
                   },
                   child: Text('Reset to Default'),
                 )
               ],
             );
          },
          icon: Icon(Icons.speed),
      );
}

Widget loopButton(dynamic ama, BuildContext context) {
  return IconButton(
     onPressed: () async {
       Provider.of<AudioManager>(context, listen: false).Loop();
       var mango = ama.lmode;
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           content: Text('Loop mode set to $mango'),
           action: SnackBarAction(
             label: 'Ok',
             onPressed: () {},
           ), 
         ),
       );
     },
     icon: Icon(ama.loopIcon), 
  );
}

Widget InfoButton(Future<Metadata?> metafuture, BuildContext context) {
  return FutureBuilder<Metadata?>(
            future: metafuture,
            builder: (BuildContext context, AsyncSnapshot<Metadata?> snap) {
              if (snap.hasData) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                      FilledButton.tonal(
                        onPressed: () async {
                          final reso = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => about_music(context, snap, 0),
                            ),
                          );
                        },
                        child: Text('More Info')
                      ),
                    ]
                  );
                } else if (snap.hasError) {
                  return Text('');
                } else {
                    return const CircularProgressIndicator();
                  }
            },
         );         
}

Widget InfoButton2(BuildContext context) {
  dynamic ama = context.watch<AudioManager>();
  if (ama.metadataMap != null) {
    return FilledButton.tonal(
       onPressed: () async {
         final reso = await Navigator.push(
           context,
           MaterialPageRoute(
             builder: (context) => about_music(context, ama, 1),
           ),
         );
       },
       child: Text('More Info')
    );
  } else {
    return CircularProgressIndicator();
  }
}

Widget QueueButton(BuildContext context) {
  dynamic ama = context.watch<AudioManager>();
  dynamic base = ama.metadataMap;
  if (base[0] != null) {
    return FilledButton.tonal(
      onPressed: () async {
        showSheet(
          context: context,
          children: <Widget>[
                  Text('Playlist Queue', style: getTextStyling(2, context)),
                  Gap(10),
                  Expanded(
                    child: ListView(
                      children: <Widget>[
                        for (var key in base.keys)
                          ListTile(
                            leading: ImageWidget(ama, 1, 40),
                            title: Text('${base[key]['title']}', style: getTextStyling(1, context)),
                            subtitle: Text('${base[key]['artist'] ?? 'Unknown Artist'}'),
                            onTap: () async {
                              await Provider.of<AudioManager>(context, listen: false).SeektoTrack(key);
                              Navigator.pop(context);
                            },
                          )
                      ],
                    ),
                  ),
                ],
              ); 
      },
      child: Text('Queue'),
    );
  } else {
    return CircularProgressIndicator();
  }
}

Widget Alert(String title, String cons, BuildContext context) {
  Widget alert = AlertDialog(
    title: Text(title),
    content: Text(cons),
    actions: [
      TextButton(
        child: Text('Ok'),
        onPressed: () {
          Navigator.pop(context);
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
      final double sheetWidth = MediaQuery.of(context).size.width * 0.75;
      final double sheetHeight = MediaQuery.of(context).size.height * 0.4;
      return Container(
          padding: EdgeInsets.all(2.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.background,
            borderRadius: BorderRadius.all(
              Radius.circular(20),
            ),
          ),
          width: sheetWidth,
          height: sheetHeight,
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,        
            ) 
        );
    },
    );
}
