import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:metadata_god/metadata_god.dart';
import 'dart:typed_data';
import 'comps.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';

class MusicPage extends StatefulWidget {

  dynamic data;

  MusicPage({super.key, required this.data});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {

  late Future<Metadata?> _metadata;

  Future<Metadata?> get_metadata() async {
      Metadata? _meta = await MetadataGod.readMetadata(file: "${widget.data.path}");
      print('${_meta?.title}');
      return _meta;
  }


  @override
  void initState() {
    super.initState();
    _metadata = get_metadata();
    audio_setup();
  }

  Future<void> audio_setup() async {
    if (widget.data is PlatformFile) {
      String fpath = widget.data.path!;
      Provider.of<AudioManager>(context, listen: false).setPath(fpath, 1);
    } else {
      try {
        await Provider.of<AudioManager>(context, listen: false).setPath(widget.data, 0);
      } catch (e) {
        Navigator.pop(context, e);
      }
    }
    Provider.of<AudioManager>(context, listen: false).Play();
  }

  @override
  void dispose() {
    super.dispose();
  }
  
  String? mustard;

  @override
  Widget build(BuildContext context) {
    final ama = context.watch<AudioManager>();
    Duration pos = ama.player.position;
    Duration? dur = ama.player.duration;

    Widget page1 = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
          FutureBuilder<Metadata?>(
            future: _metadata,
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
              ), // since we need metadata data only in this area, the rest of the ui code doesn't need a FutureBuilder
          Row(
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
               IconButton(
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
               ),
               IconButton(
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
               )
             ],
          ),
          SizedBox(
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
          ),
          Gap(20),
          FutureBuilder<Metadata?>(
            future: _metadata,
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
                              builder: (context) => about_music(context, snap),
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
                }
              ),         
        ]
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: EdgeInsets.all(10.0),
            child: time_stream(context),
          ),

        ],
      ),
      body: Center(
        child: page1, 
      )
    );
  }
}

Widget about_music(context, snap) {
    final DateTime bussin = DateTime.now();

    Widget img = Icon(Icons.music_note, size: 100);

    try {
      if (snap.data!.picture!.data != null) {
        img = Image.memory(snap.data!.picture!.data);
      }
    } catch (e) {

    }

    Widget page = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text('Music Info', style: getTextStyling(2, context)),
        Gap(20),
        SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              img,
              Text('Title: ${snap.data?.title ?? 'Not Found'}', style: getTextStyling(3, context)),
              Text('Artist: ${snap.data?.artist ?? 'Not Found'}', style: getTextStyling(3, context)),
              Text('Album: ${snap.data?.album ?? 'Not Found'}', style: getTextStyling(3, context)),
              Text('Genre: ${snap.data?.genre ?? 'Not Found'}', style: getTextStyling(3, context)),
              Text('Year: ${snap.data?.year ?? 'Not Found'}', style: getTextStyling(3, context)),
            ],
          ),
        ),
      ], 
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: EdgeInsets.all(10.0),
            child: time_stream(context),
          ),
        ],
      ),
      body: Center(
        child: page, 
      )
    );

}
