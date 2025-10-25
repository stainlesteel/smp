import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:metadata_god/metadata_god.dart';
import 'dart:typed_data';
import 'comps.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

class MusicPage extends StatefulWidget {

  PlatformFile data;

  MusicPage({super.key, required this.data});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
// TODO: fix broken button (or broken bool)

  late Future<Metadata> _metadata;

  Future<Metadata> get_metadata() async {
    Metadata _meta = await MetadataGod.readMetadata(file: "${widget.data.path}");
    print('${_meta?.title}');
    return _meta;
  }

  @override
  void initState() {
    super.initState();
    String fpath = widget.data.path!;
    _metadata = get_metadata();
    if (widget.data is PlatformFile) {
      Provider.of<AudioManager>(context, listen: false).setPath(fpath, 1);
    } else {
      Provider.of<AudioManager>(context, listen: false).setPath(fpath, 0);
    }
    Provider.of<AudioManager>(context, listen: false).Play();
  }

  @override
  void dispose() {
    super.dispose();
  }
  
  Metadata? mdata;
  String? mustard;

  @override
  Widget build(BuildContext context) {

    Widget page1 = FutureBuilder<Metadata>(
      future: _metadata,
      builder: (BuildContext context, AsyncSnapshot<Metadata> snap) {
        final ama = context.watch<AudioManager>();
        if (snap.hasData) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text('${snap.data?.title }', style: getTextStyling(2, context)),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      Provider.of<AudioManager>(context, listen: false).Vseek(Duration.zero);
                    },
                    icon: Icon(Icons.arrow_back)
                  ),
                  IconButton(
                    onPressed: () {
                      Provider.of<AudioManager>(context, listen: false).Playback();
                    },
                    icon: Icon(ama.player.playing ? Icons.music_note : Icons.pause),
                  ),
                  IconButton(
                    onPressed: () {
                      Provider.of<AudioManager>(context, listen: false).Vseek(ama.player.duration);
                    },
                    icon: Icon(Icons.arrow_right),
                  ),

                ],
              ),

            ]
          );
        } else {
          return const CircularProgressIndicator();
        }
      }
    );

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: page1, 
      )
    );
  }
}
