import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_info/audio_info.dart';
import 'dart:typed_data';
import 'comps.dart';
import 'package:file_picker/file_picker.dart';

class MusicPage extends StatefulWidget {

  PlatformFile data;

  MusicPage({super.key, required this.data});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
  @override
  void initState() {
    super.initState();
    get_metadata();
  }
  AudioData? mustard;
  Uint8List? image;

  Future<void> get_metadata() async {
    AudioData? mdata = await AudioInfo.getAudioInfo(widget.data.path!);
    Uint8List? dataPicture = await AudioInfo.getAudioImage(widget.data.path!);
    setState(() {
      mustard = mdata;
      image = dataPicture;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (image != null)
              Image.memory(image),
            Text('${mustard.title!}', style: getTextStyling(1, context)),

          ]
        )
      )
    );
  }
}
