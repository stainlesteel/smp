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
  @override
  void initState() {
    super.initState();
    get_metadata().then((Metadata result) {
      Metadata meta = result;
    });
    String fpath = widget.data.path!;
    if (widget.data is PlatformFile) {
      Provider.of<AudioManager>(context, listen: false).setPath(fpath, 1);
    } else {
      Provider.of<AudioManager>(context, listen: false).setPath(fpath, 0);
    }
    Provider.of<AudioManager>(context, listen: false).Play();
  }
  
  Metadata? mdata;

  Future<Metadata> get_metadata() async {
    Metadata _meta = await MetadataGod.readMetadata(file: "${widget.data.path}");
    print('${_meta?.title}');
    return _meta;
  }


  @override
  Widget build(BuildContext context) {
    final ama = context.watch<AudioManager>();

    Widget page1 = FutureBuilder<Metadata>(
      future: get_metadata(),
      builder: (BuildContext context, AsyncSnapshot<Metadata> snap) {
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
              FilledButton.tonal(
                onPressed: () {
                  print('${ama.isPlaying}');
                  if (ama.isPlaying == true) {
                    Provider.of<AudioManager>(context, listen: false).Pause();
                  } else if (ama.isPlaying == false) {
                    Provider.of<AudioManager>(context, listen: false).Play();
                  }
                },
                child: Text('${ama.isPlaying ? 'no': 'playing'}'),
              ),
            ]
          );
        } else {
          return const CircularProgressIndicator();
        }
      }
    );

    return Scaffold(
      body: Center(
        child: page1, 
      )
    );
  }
}
