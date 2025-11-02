import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:metadata_god/metadata_god.dart';
import 'dart:typed_data';
import 'comps.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';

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
  // ONE FILE PAGE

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
  
  @override
  Widget build(BuildContext context) {
    final ama = context.watch<AudioManager>();
    Duration pos = ama.player.position;
    Duration? dur = ama.player.duration;

    Widget page1 = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
          TitlePart(_metadata),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MainButtons(ama, context),
              speedButton(ama, context),
              loopButton(ama, context),
            ],
          ),
          ProgBar(ama),
          Gap(20),
          InfoButton(_metadata, context),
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

class PlaylistPage extends StatefulWidget {

  dynamic data;

  PlaylistPage({super.key, required this.data});

  @override
  State<PlaylistPage> createState() => _PlaylistState();
}

class _PlaylistState extends State<PlaylistPage> {

  late Future<Metadata?> _metadata;

  Future<Metadata?> get_metadata() async {
      final mango = context.watch<AudioManager>();
      Metadata? _meta = await MetadataGod.readMetadata(file: "${widget.data[mango.songIndex].path}");
      print('${_meta?.title}');
      return _meta;
  }

  // PLAYLIST PAGE
  @override
  void initState() {
    super.initState();
    _metadata = get_metadata();
    final audiosource = ConcatenatingAudioSource(
      children: [
        for (var file in widget.data) 
          AudioSource.file(file.path)
      ],
    );
    Provider.of<AudioManager>(context, listen: false).setPlaylist(audiosource);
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
          TitlePart(_metadata),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MainButtons(ama, context),
              speedButton(ama, context),
              loopButton(ama, context),
            ],
          ),
          ProgBar(ama),
          Gap(20),
          InfoButton(_metadata, context),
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
