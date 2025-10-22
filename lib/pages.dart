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
// TODO: complete this 
  @override
  void initState() {
    super.initState();
    super.didChangeDependencies();
    get_metadata();
  }
  
  final aum = Provider.of<AudioManager>(context, listen: true);

  Metadata? mdata;

  Future<void> get_metadata() async {
    Metadata meta = await MetadataGod.readMetadata(file: "${widget.data.path}");
    print('${meta?.title}');
    setState(() {
      meta = mdata!;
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
              Image.memory(image!),
            Text('${mdata?.title ?? widget.data.name}', style: getTextStyling(2, context)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${mdata?.artist ?? 'Unknown artist'}', style: getTextStyling(3, context)),
                Text('  |  '),
                Text('${mdata?.album ?? 'Unknown album'}', style: getTextStyling(3, context)),
              ],
            ),
          ]
        )
      )
    );
  }
}
