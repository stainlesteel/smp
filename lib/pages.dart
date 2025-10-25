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

  void showSpeedDiag(BuildContext context) {
    showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      final double sheetWidth = MediaQuery.of(context).size.width * 0.8;
      final double speed = 0;
      return Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onPrimary,
          borderRadius: BorderRadius.all(
            Radius.circular(20),
          ),
        ),
        width: sheetWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Set Audio Speed', style: getTextStyling(2, context)),
            ListTile(
              title: TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Type a number',
                ),
                onChanged: (text) {
                  bool isNum = double.tryParse(text) != null;
                  if (isNum == null) {
                    
                  } else {
                    double hundred = double.parse(text);
                    setState(() {
                      hundred = speed; 
                    });
                  }
                },
              ),
              trailing: FilledButton.tonal(
                onPressed: () {
                  if (speed is double) {
                    Provider.of<AudioManager>(context, listen: false).Speed(speed);
                  } else {
                    print('val is not double!');
                  }
                },
                child: Text('Set'),
              ),
            ),
          ],
        ),

      );

    },
    );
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
                        showSpeedDiag(context);
                     },
                     icon: Icon(Icons.speed),
                   )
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
