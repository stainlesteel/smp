import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:metadata_god/metadata_god.dart';
import 'dart:typed_data';
import 'comps.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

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

    Widget page1 = SingleChildScrollView(
       scrollDirection: Axis.vertical,
       child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
              ImageWidget(_metadata, 0),
              Gap(10),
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
      ),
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

  // PLAYLIST PAGE
  @override
  void initState() {
    super.initState();
    starter();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> starter() async {
    await Provider.of<AudioManager>(context, listen: false).setPlaylist(widget.data);
    await Provider.of<AudioManager>(context, listen: false).buildMetadata(widget.data);
    print('real title: ${Provider.of<AudioManager>(context, listen: false).metadataMap[0]?['title']}');
    Provider.of<AudioManager>(context, listen: false).Play();
  }

  @override
  Widget build(BuildContext context) {
    final ama = context.watch<AudioManager>();

    Widget page1 = SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
            ImageWidget(ama.metadataMap[ama.songIndex], 1),
            Gap(5),
            playlistTitlePart(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PlayListButtons(ama, context),
                speedButton(ama, context),
                loopButton(ama, context),
              ],
            ),
            ProgBar(ama),
            Gap(20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                InfoButton2(context,),
                SizedBox(width: 15),
                QueueButton(context,),
              ],
            ),
          ]
      ),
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

class SettingsPage extends StatefulWidget {

  SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingState();
}

class _SettingState extends State<SettingsPage> {
  
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dynamic sma = context.watch<SettingsManager>();
    final List<String> _listOfThemes = ['System', 'Light', 'Dark'];

    Widget _page = SingleChildScrollView(
       scrollDirection: Axis.vertical,
       child: Column(
         mainAxisAlignment: MainAxisAlignment.center,
         children: <Widget>[
           SettingsCard(
             context: context,
             title: 'App Theme',
             onTap: () {},
             trail: DropdownMenu( 
               initialSelection: _listOfThemes[sma.themeIndex],
               onSelected: (dynamic index) {
                 Provider.of<SettingsManager>(context, listen: false).setTheme(index, context);
                 print('${sma.themeIndex}');
               },
               dropdownMenuEntries: [
                 for (var mode in _listOfThemes)
                   DropdownMenuEntry(
                     label: mode,
                     value: mode
                   )
               ],
             ),
           ),
           Gap(5),
         ],
       ),
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: EdgeInsets.all(10.0),
            child: time_stream(context),
          ),
        ],
        title: Text('Settings', style: getTextStyling(2, context)),
        centerTitle: true,
      ),
      body: Center(
        child: _page, 
      )
    );
  }
}

Widget about_music(BuildContext context, dynamic snap, [int selector = 0]) {
    final DateTime bussin = DateTime.now();

    Widget img = Icon(Icons.music_note, size: 100);

    late final _base;

    if (selector == 0) {
      _base = snap.data;
      try {
        if (snap.data!.picture!.data != null) {
          img = Image.memory(snap.data!.picture!.data);
        }
      } catch (e) {

      }
    } else if (selector == 1) {
      _base = snap.metadataMap[snap.songIndex];
    }

    late List<Widget> _widgetlist;

    try {
      _widgetlist = <Widget>[
          img,
          Text('Title: ${_base?['title'] ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Artist: ${_base?['artist'] ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Album: ${_base?['album'] ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Genre: ${_base?['genre'] ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Year: ${_base?['year'] ?? 'Not Found'}', style: getTextStyling(3, context)),
      ]; 
    } catch (e) {
      _widgetlist = <Widget>[
          img,
          Text('Title: ${_base?.title ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Artist: ${_base?.artist ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Album: ${_base?.album ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Genre: ${_base?.genre ?? 'Not Found'}', style: getTextStyling(3, context)),
          Text('Year: ${_base?.year ?? 'Not Found'}', style: getTextStyling(3, context)),
      ];
    }

    Widget page = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text('Music Info', style: getTextStyling(2, context)),
        Gap(20),
        SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _widgetlist,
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

Widget AboutPage(BuildContext context) {
    Widget _page = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('smp', style: getTextStyling(0, context)),
                  SizedBox(width: 15),
                  Text('simple music player', style: getTextStyling(1, context)),
                ],
              ),
              Gap(5),
              FilledButton.tonal(
                onPressed: () {},
                child: Text('1.0.0', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Gap(5),
              SettingsCard(
                context: context,
                icon: Icons.pageview,
                title: 'Credits',
                vPadding: 0,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) => Alert(
                      'Credits',
                      "Created by stainlesteel.\n Licensed under the Apache License.\n",
                      context,
                    ),
                  );
                },
              ),
              Gap(5),
              SettingsCard(
                context: context,
                icon: Icons.commit,
                title: 'Git Repository',
                vPadding: 0,
                onTap: () async {
                  final Uri url = Uri.parse('https://github.com/stainlesteel/smp');
                  if (!await launchUrl(url)) {
                    showDialog(
                      context: context,
                      builder: (BuildContext ctx) {
                        return Alert('BrowserError','Failed to open url in a browser.', ctx);
                      },
                    );
                  }
                },
              ),
              Gap(5),
              SettingsCard(
                context: context,
                icon: Icons.warning,
                title: 'Report an Issue',
                vPadding: 0,
                onTap: () async {
                  final Uri url = Uri.parse('https://github.com/stainlesteel/smp/issues');
                  if (!await launchUrl(url)) {
                    showDialog(
                      context: context,
                      builder: (BuildContext ctx) {
                        return Alert('BrowserError','Failed to open url in a browser.', ctx);
                      },
                    );
                  }
                },
              ),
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
        title: Text('About', style: getTextStyling(2, context)),
        centerTitle: true,
      ),
      body: Center(
        child: _page, 
      )
    );

}
